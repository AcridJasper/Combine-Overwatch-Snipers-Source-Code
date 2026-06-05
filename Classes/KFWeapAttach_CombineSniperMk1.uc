class KFWeapAttach_CombineSniperMk1 extends KFWeaponAttachment;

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