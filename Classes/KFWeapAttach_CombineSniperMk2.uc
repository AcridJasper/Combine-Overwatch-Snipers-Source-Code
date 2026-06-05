class KFWeapAttach_CombineSniperMk2 extends KFWeaponAttachment;
	// config(CSM);

/** Toggle Enable or Disable Parascopic Display Headset */
// var config bool AttachPDH;
// var config int PDHSkin;

// var StaticMeshComponent PDH_Attachment;
/** Static mesh that attaches to player */
// var() StaticMesh PDH_Static_Mesh;
// Material for Parascopic Display Headset 
// var() MaterialInstanceConstant PDH_Material;
/** Socket for that Static mesh */
// var() name PDH_Mesh_Socket;

// Laser sight color change
var transient MaterialInstanceConstant LaserDotMIC, LaserBeamMIC;
var LinearColor DotColor, BeamColor;

simulated function UpdateLaserSight(float Red, float Green, float Blue)
{
	if( LaserSight != none )
	{
		if( LaserDotMIC == none )
			LaserDotMIC = LaserSight.LaserDotMeshComp.CreateAndSetMaterialInstanceConstant(0);
		if( LaserBeamMIC == none )
			LaserBeamMIC = LaserSight.LaserBeamMeshComp.CreateAndSetMaterialInstanceConstant(0);
	}
	if( LaserDotMIC != none )
	{
		DotColor.R = Red;
		DotColor.G = Green;
		DotColor.B = Blue;
		LaserDotMIC.SetVectorParameterValue('Vector_Color', DotColor);
	}
	if( LaserBeamMIC != none )
	{
		BeamColor.R = Red;
		BeamColor.G = Green;
		BeamColor.B = Blue;
		LaserBeamMIC.SetVectorParameterValue('Vector_Color', BeamColor);
	}
}

/*simulated function AttachTo(KFPawn P)
{
    Super.AttachTo(P);

    if( AttachPDH )
		ApplyStaticMesh(P);
}

simulated function ApplyStaticMesh(KFPawn P)
{
	PDH_Attachment = new(P) class'StaticMeshComponent';
    if( PDH_Attachment != none )
    {
		PDH_Attachment.SetStaticMesh( PDH_Static_Mesh );
		PDH_Attachment.CastShadow=true;
		PDH_Attachment.bCastDynamicShadow=true;
		PDH_Attachment.bAllowPerObjectShadowBatching=true;
		PDH_Attachment.SetTraceBlocking(false, false);
		PDH_Attachment.SetActorCollision(false, false);
		PDH_Attachment.CreateAndSetMaterialInstanceConstant(0);
		// PDH_Attachment.SetMaterial(0, PDH_Material);
		if( PDHSkin == 1 )
			PDH_Attachment.SetMaterial(0, MaterialInstanceConstant'CHR_CosmeticSet05_MAT.Tormentor_Headgear.CHR_Tormentor_Headgear_Black_Cosmetic_MIC');
		if( PDHSkin == 2 )
			PDH_Attachment.SetMaterial(0, MaterialInstanceConstant'CHR_CosmeticSet05_MAT.Tormentor_Headgear.CHR_Tormentor_Headgear_Blue_Cosmetic_MIC');
		if( PDHSkin == 3 )
			PDH_Attachment.SetMaterial(0, MaterialInstanceConstant'CHR_CosmeticSet05_MAT.Tormentor_Headgear.CHR_Tormentor_Headgear_Green_Cosmetic_MIC');
		if( PDHSkin == 4 )
			PDH_Attachment.SetMaterial(0, MaterialInstanceConstant'CHR_CosmeticSet05_MAT.Tormentor_Headgear.CHR_Tormentor_Headgear_Red_Cosmetic_MIC');
		if( PDHSkin <= 0 )
			PDHSkin = 1; //default in case values are bellow 0
		if( PDHSkin >= 4 )
			PDHSkin = 1; //default in case values are above 4

		P.Mesh.AttachComponentToSocket( PDH_Attachment, PDH_Mesh_Socket );
    }
}

// Set the lighting channels on all the appropriate weapon attachment mesh(es)
simulated function SetMeshLightingChannels(LightingChannelContainer NewLightingChannels)
{
	if( !bWeapMeshIsPawnMesh )
		WeapMesh.SetLightingChannels(NewLightingChannels);

	if( PDH_Attachment != none )
		PDH_Attachment.SetLightingChannels(NewLightingChannels);
}

simulated function DetachFrom(KFPawn P)
{
	P.Mesh.DetachComponent(PDH_Attachment);
	DetachComponent(PDH_Attachment);

    Super.DetachFrom(P);
}*/

// Spawn tracer effects for this weapon
simulated function SpawnTracer(vector EffectLocation, vector HitLocation)
{
	local ParticleSystemComponent PSC;
	local vector Dir;
	local float DistSQ;
	local float TracerDuration;
	local KFTracerInfo TracerInfo;

	if( Instigator == None || Instigator.FiringMode >= TracerInfos.Length )
		return;

	TracerInfo = TracerInfos[Instigator.FiringMode];
	if (((`NotInZedTime(self) && TracerInfo.bDoTracerDuringNormalTime)
		|| (`IsInZedTime(self) && TracerInfo.bDoTracerDuringZedTime))
		&& TracerInfo.TracerTemplate != none )
	{
		Dir = HitLocation - EffectLocation;
		DistSQ = VSizeSq(Dir);
		if (DistSQ > TracerInfo.MinTracerEffectDistanceSquared)
		{
			// Lifetime scales based on the distance from the impact point. Subtract a frame so it doesn't clip.
			TracerDuration = fMin((Sqrt(DistSQ) - 100.f) / TracerInfo.TracerVelocity, 1.f);
			if (TracerDuration > 0.f)
			{
				PSC = WorldInfo.MyEmitterPool.SpawnEmitter(TracerInfo.TracerTemplate, EffectLocation, rotator(Dir));
				PSC.SetFloatParameter('Tracer_Lifetime', TracerDuration);
				PSC.SetVectorParameter('Shotend', HitLocation);
			}
		}
	}
}

defaultproperties
{

}