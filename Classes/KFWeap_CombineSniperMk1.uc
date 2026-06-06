class KFWeap_CombineSniperMk1 extends KFWeap_RifleBase
	config(CSM);

struct WeaponSoundCueFireSoundInfo
{
	var() SoundCue ThirdpersonSoundCue;
	var() SoundCue FirstPersonSoundCue;
};

var(Sounds) array<WeaponSoundCueFireSoundInfo> WeaponSoundCueFireSound;

var KFPlayerController KFPC;

// ****************************** Laser sight test ******************************
// var KFParticleSystemComponent LaserPSC;
// var ParticleSystem LaserFX;
// var name LaserFXSocket;

// ****************************** Scope Functions ******************************
// Toggles parascope to different ADS type
var bool ToggleParascope;
var vector IronSightPositionParascoped, IronSightPositionFreeAim;
// Unscopes user if damaged
var() config bool UnscopeOnDamaged;
// Colors for user to change in-game
var() config Color CrosshairColorNeutral, CrosshairColorTargetingZED, CrosshairColorTargetingFriendly, ScopeOutlineColor;
// Scope ring overlay
var() config bool SeeThroughOverlay;
var() config float SeeThroughFloat;
// Zoom in\out sounds
var SoundCue IronsightZoomInSound, IronsightZoomOutSound;

// ****************************** Laser sight ******************************
// Laser sight color change
var transient MaterialInstanceConstant LaserDotMIC, LaserBeamMIC;
var LinearColor DotColor, BeamColor;

// ****************************** Battery ******************************

var() config float BatteryFullRechargeSeconds;
var transient float BatteryRechargePerSecond, BatteryIncrement;
var repnotify byte BatteryAmmo;

replication
{
	if( bNetDirty && Role == ROLE_Authority )
		BatteryAmmo;
}

simulated event ReplicatedEvent(name VarName)
{
	if( VarName == nameof(BatteryAmmo) )
		AmmoCount[DEFAULT_FIREMODE] = BatteryAmmo;
	else
		Super.ReplicatedEvent(VarName);
}

simulated event PreBeginPlay()
{
	super.PreBeginPlay();
	StartBatteryRecharge();

	KFPC = KFPlayerController(Instigator.Controller);
    ToggleParascope = true; // a check between different ADS modes when equip unequiped
}

function StartBatteryRecharge()
{
	// local KFPerk InstigatorPerk;
	local float UsedBatteryRechargeTime;

	// begin ammo recharge on server
	if( Role == ROLE_Authority )
	{
		UsedBatteryRechargeTime = BatteryFullRechargeSeconds;
	    BatteryRechargePerSecond = MagazineCapacity[DEFAULT_FIREMODE] / UsedBatteryRechargeTime;
		BatteryIncrement = 0;
	}
}

function RechargeBattery(float DeltaTime)
{
	if( Role == ROLE_Authority )
	{
		BatteryIncrement += BatteryRechargePerSecond * DeltaTime;

		if( BatteryIncrement >= 1.0 && AmmoCount[DEFAULT_FIREMODE] < MagazineCapacity[DEFAULT_FIREMODE] )
		{
			AmmoCount[DEFAULT_FIREMODE]++;
			BatteryIncrement -= 1.0;
			BatteryAmmo = AmmoCount[DEFAULT_FIREMODE];
		}
	}
}

// Overridden to call StartHealRecharge on server 
function GivenTo( Pawn thisPawn, optional bool bDoNotActivate )
{
	super.GivenTo( thisPawn, bDoNotActivate );

	if( Role == ROLE_Authority && !thisPawn.IsLocallyControlled() )
		StartBatteryRecharge();
}

/*simulated state WeaponEquipping
{
	simulated function BeginState(Name PreviousStateName)
	{
		super.BeginState(PreviousStateName);
		ActivatePSC(LaserPSC, LaserFX, LaserFXSocket);
	}
}

simulated function ActivatePSC(out KFParticleSystemComponent OutPSC, ParticleSystem ParticleEffect, name SocketName)
{
	if (MySkelMesh != none)
	{
		MySkelMesh.AttachComponentToSocket(OutPSC, SocketName);
		OutPSC.SetFOV(MySkelMesh.FOV);
	}
	else
	{
		AttachComponent(OutPSC);
	}

	OutPSC.ActivateSystem();

	if (OutPSC != none)
	{
		OutPSC.SetTemplate(ParticleEffect);
		OutPSC.SetDepthPriorityGroup(SDPG_Foreground);
		// OutPSC.SetAbsolute(false, false, false);
	}
}

simulated event SetFOV( float NewFOV )
{
	super.SetFOV(NewFOV);

	if( LaserPSC != none )
		LaserPSC.SetFOV(NewFOV);
}

simulated function DetachWeapon()
{
	if( LaserPSC != none )
		LaserPSC.DeactivateSystem();

    Super.DetachWeapon();
}*/

simulated event Tick( FLOAT DeltaTime )
{
	// Trace
	// local vector TraceHitLocation, TraceHitNormal, TraceStart, TraceEnd;
	// local rotator TraceAimDir;
	// local float TraceDist;

    super.Tick( DeltaTime );

	// TraceDist = 1500000;
	// TraceStart = MySkelMesh.GetPosition();
	// TraceAimDir = MySkelMesh.GetRotation();
	// TraceEnd = TraceStart + Vector(TraceAimDir) * TraceDist; // TraceAimDir
	// Trace( TraceHitLocation, TraceHitNormal, TraceEnd, TraceStart, true, vect(0,0,0), /*HitInfo*/, 1 ); //TRACEFLAG_Bullet
	// LaserPSC.SetVectorParameter('LaserEndpoint', TraceHitLocation);

	if( AmmoCount[DEFAULT_FIREMODE] < MagazineCapacity[DEFAULT_FIREMODE] )
        RechargeBattery(DeltaTime);
}

simulated function bool HasAnyAmmo()
{
	return HasSpareAmmo() || HasAmmo(ALTFIRE_FIREMODE);
}

simulated function bool CanReload(optional byte FireModeNum)
{
	return false;
}

function int AddAmmo(int Amount)
{
	return 0;
}

simulated function bool CanBuyAmmo()
{
	return false;
}

simulated function string GetSpecialAmmoForHUD()
{
	return int(BatteryAmmo)$"%";
}

// ****************************** Scope functions ******************************

function AdjustDamage(out int InDamage, class<DamageType> DamageType, Actor DamageCauser)
{
    super.AdjustDamage(InDamage, DamageType, DamageCauser);
	
	// Unscope user if grabbed by ZED
	if( KFPC.bGrabEffectIsActive && bUsingSights )
		SetIronSights(false);

	// Unscope user if UnscopeOnDamaged is true
	if( KFPawn_Monster(DamageCauser) != none && UnscopeOnDamaged )
		SetIronSights(false);
}

simulated function ZoomIn(bool bAnimateTransition, float ZoomTimeToGo)
{
	local KFGameEngine KFEngine;

    super.ZoomIn(bAnimateTransition, ZoomTimeToGo);

    if( IronsightZoomInSound != none && Instigator != none && Instigator.IsLocallyControlled() )
    {
		KFEngine = KFGameEngine(class'Engine'.static.GetEngine());
    	if( KFEngine != none )
    		IronsightZoomInSound.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 200;

        if( ToggleParascope )
        {
			PlaySoundBase(IronsightZoomInSound, false);
			LaserSight.ChangeVisibility(false);
        }
        else
			LaserSight.ChangeVisibility(true);
    }
}

simulated function ZoomOut( bool bAnimateTransition, float ZoomTimeToGo )
{
	local KFGameEngine KFEngine;

	super.ZoomOut( bAnimateTransition, ZoomTimeToGo );

    if( IronsightZoomOutSound != none && Instigator != none && Instigator.IsLocallyControlled() )
    {
		KFEngine = KFGameEngine(class'Engine'.static.GetEngine());
    	if( KFEngine != none )
    		IronsightZoomOutSound.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 200;

        if( ToggleParascope )
        {
			PlaySoundBase(IronsightZoomOutSound, false);
			LaserSight.ChangeVisibility(true);
        }
        else
			LaserSight.ChangeVisibility(true);
    }
}

simulated state WeaponPuttingDown
{
    simulated function BeginState(name PreviousStateName)
    {
        Super.BeginState(PreviousStateName);

		if( bUsingSights )
			SetIronSights(false);
    }
}

exec function ZoomAmount(float ZoomAmount)
{
	PlayerIronSightFOV = ZoomAmount;

	// Kick user out of iron sight if zoom fov changed
	if( bUsingSights )
		SetIronSights(false);
}

exec function ToggleParascopeZoom()
{
    if( bUsingSights )
        SetIronSights(false);

    ToggleParascope = !ToggleParascope;
    if( ToggleParascope )
    {
        IronSightPosition = IronSightPositionParascoped;
        PlayerIronSightFOV = 25;
        KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Parascope Enabled", "AAFF00");
    }
    else
    {
        IronSightPosition = IronSightPositionFreeAim;
        PlayerIronSightFOV = 60;
        KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Parascope Disabled", "FF0000");
    }
}

// ****************************** HUD ******************************

simulated function DrawHUD( HUD H, Canvas C )
{
    local Texture2D ScopeOverlay, ScopeOutline, ScopeCrosshair;

    // Trace
    local vector TraceHitLocation, TraceHitNormal, TraceStart, TraceEnd;
    local rotator TraceAimDir;
    local float TraceDist;
	local Actor	TraceHitActor;

    // Don't draw canvas HUD in cinematic mode
    if( KFPC != none && KFPC.bCinematicMode )
        return;

    if( ToggleParascope )
	{
	    if( bUsingSights )
	    {
	    	// Weapon trace
		   	TraceDist = 1500000;
		    TraceStart = GetSafeStartTraceLocation();
			TraceAimDir = GetAdjustedAim(TraceStart);
		    TraceEnd = TraceStart + Vector(TraceAimDir) * TraceDist; // TraceAimDir
		    TraceHitActor = Trace( TraceHitLocation, TraceHitNormal, TraceEnd, TraceStart, true, vect(0,0,0),, 1 ); //TRACEFLAG_Bullet

	        ScopeCrosshair = Texture2D'WEP_CombineSniperMk1_MAT.CSMK1_Parascoped_Crosshair_Tex';
			C.SetPos(C.SizeX * 0, C.SizeY * 0);
			if( KFPawn_Monster(TraceHitActor) != none && KFPawn_Monster(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingZED;
	        else if( KFPawn_Human(TraceHitActor) != none && KFPawn_Human(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingFriendly;
	        else
	        	C.DrawColor = ScopeOutlineColor;
		    C.DrawTexture(ScopeCrosshair, C.ClipX/1920);

	        ScopeOutline = Texture2D'WEP_CombineSniperMk2_MAT.CSMK2_Parascope_Outline';
			C.SetPos(C.SizeX * 0, C.SizeY * 0);
			if( KFPawn_Monster(TraceHitActor) != none && KFPawn_Monster(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingZED;
	        else if( KFPawn_Human(TraceHitActor) != none && KFPawn_Human(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingFriendly;
	        else
	        	C.DrawColor = ScopeOutlineColor;
		    C.DrawTexture(ScopeOutline, C.ClipX/1920);

	        ScopeOverlay = Texture2D'WEP_CombineSniperMk2_MAT.CSMK2_Parascoped_Tex';
			C.SetPos(C.SizeX * 0, C.SizeY * 0);
			if( SeeThroughOverlay )
	        	C.SetDrawColor(255,255,255,SeeThroughFloat);
	        else
	        	C.SetDrawColor(255,255,255,255);
		    C.DrawTexture(ScopeOverlay, C.ClipX/1920);
	    }
	}
}

// ****************************** Colorization ******************************

exec function ChangeCrosshairColorNeutral(float Red, float Green, float Blue)
{
	CrosshairColorNeutral.R = Red;
	CrosshairColorNeutral.G = Green;
	CrosshairColorNeutral.B = Blue;
	SaveConfig();
}
exec function ChangeTargetingZEDColor(float Red, float Green, float Blue)
{
	CrosshairColorTargetingZED.R = Red;
	CrosshairColorTargetingZED.G = Green;
	CrosshairColorTargetingZED.B = Blue;
	SaveConfig();
}
exec function ChangeTargetingFriendlyColor(float Red, float Green, float Blue)
{
	CrosshairColorTargetingFriendly.R = Red;
	CrosshairColorTargetingFriendly.G = Green;
	CrosshairColorTargetingFriendly.B = Blue;
	SaveConfig();
}
exec function ChangeScopeOutlineColor(float Red, float Green, float Blue)
{
	ScopeOutlineColor.R = Red;
	ScopeOutlineColor.G = Green;
	ScopeOutlineColor.B = Blue;
	SaveConfig();
}

exec function ChangeLaserSightColor(float Red, float Green, float Blue)
{
	local KFPawn KFPawn;
	local KFWeapAttach_CombineSniperMk1 KFWeapAttach;

	KFPawn = KFPawn(Instigator);
	KFWeapAttach = KFWeapAttach_CombineSniperMk1(KFPawn.WeaponAttachment);
	if( KFWeapAttach != none )
		KFWeapAttach.UpdateLaserSight(Red, Green, Blue);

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

// ****************************** Executable commands ******************************

exec function ToggleUnscopeOnDamage()
{
	UnscopeOnDamaged = !UnscopeOnDamaged;
	if( UnscopeOnDamaged )
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Unscope user on damage:"@UnscopeOnDamaged, "AAFF00");
    else
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Unscope user on damage:"@UnscopeOnDamaged, "FF0000");
	SaveConfig();
}

exec function ToggleSeeThroughOverlay()
{
	SeeThroughOverlay = !SeeThroughOverlay;
	if( SeeThroughOverlay )
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("See through overlay is:"@SeeThroughOverlay, "AAFF00");
    else
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("See through overlay is:"@SeeThroughOverlay, "FF0000");
	SaveConfig();
}

exec function SeeThroughOverlayAmount(float SeeThroughAmount)
{
	SeeThroughFloat = SeeThroughAmount;
    KFPC.MyGFxHUD.HudChatBox.AddChatMessage("See through overlay amount is:"@int(SeeThroughFloat), "AAFF00");
	SaveConfig();
}

// ****************************** Misc ******************************

simulated function PlayFiringSound( byte FireModeNum )
{
    local byte UsedFireModeNum;

	MakeNoise(1.0,'PlayerFiring'); // AI

	if( MedicComp != none && FireModeNum == ALTFIRE_FIREMODE )
		MedicComp.PlayFiringSound();
	else
	if( !bPlayingLoopingFireSnd )
	{
		UsedFireModeNum = FireModeNum;

		// Use the single fire sound if we're in zed time and want to play single fire sounds
		if( FireModeNum < bLoopingFireSnd.Length && bLoopingFireSnd[FireModeNum] && ShouldForceSingleFireSound() )
            UsedFireModeNum = SingleFireSoundIndex;
        // AKEvents
        if( UsedFireModeNum < WeaponFireSnd.Length )
			WeaponPlayFireSound(WeaponFireSnd[UsedFireModeNum].DefaultCue, WeaponFireSnd[UsedFireModeNum].FirstPersonCue);

		// SoundCues
        if( UsedFireModeNum < WeaponSoundCueFireSound.Length )
        {
			WeaponPlayFireSound(WeaponSoundCueFireSound[UsedFireModeNum].ThirdpersonSoundCue, WeaponSoundCueFireSound[UsedFireModeNum].FirstPersonSoundCue);
			UpdateWeaponFireVolume();
        }
	}
}

simulated function UpdateWeaponFireVolume()
{
	local KFGameEngine KFEngine;

	KFEngine = KFGameEngine(class'Engine'.static.GetEngine());
    if( KFEngine != none )
    {
    	WeaponSoundCueFireSound[0].FirstPersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 300;
    	WeaponSoundCueFireSound[0].ThirdpersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 300;
    	WeaponSoundCueFireSound[1].FirstPersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 300;
    	WeaponSoundCueFireSound[1].ThirdpersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 300;
    }
}

exec function ChangePrimaryFirstPersonVolume(float VolumeLevel)
{
	WeaponSoundCueFireSound[0].FirstPersonSoundCue.VolumeMultiplier = VolumeLevel;
}
exec function ChangePrimaryThirdPersonVolume(float VolumeLevel)
{
	WeaponSoundCueFireSound[0].ThirdpersonSoundCue.VolumeMultiplier = VolumeLevel;
}

// Overriden to use instant hit vfx.Basically, calculate the hit location so vfx can play
simulated function Projectile ProjectileFire()
{
	local vector		StartTrace, EndTrace, RealStartLoc, AimDir;
	local ImpactInfo	TestImpact;
	local vector DirA, DirB;
	local Quat Q;
	local class<KFProjectile> MyProjectileClass;

    MyProjectileClass = GetKFProjectileClass();

	StartTrace = GetSafeStartTraceLocation();
	AimDir = Vector(GetAdjustedAim( StartTrace ));

	RealStartLoc = GetPhysicalFireStartLoc(AimDir);

	EndTrace = StartTrace + AimDir * GetTraceRange();
	TestImpact = CalcWeaponFire( StartTrace, EndTrace );
	
	if( Instigator != None )
		Instigator.SetFlashLocation( Self, CurrentFireMode, TestImpact.HitLocation );

	if( Role == ROLE_Authority || (MyProjectileClass.default.bUseClientSideHitDetection
        && MyProjectileClass.default.bNoReplicationToInstigator && Instigator != none
        && Instigator.IsLocallyControlled()) )
	{
		if( StartTrace != RealStartLoc )
		{	
            DirB = AimDir;

			AimDir = Normal(TestImpact.HitLocation - RealStartLoc);

    		DirA = AimDir;

    		if( (DirA dot DirB) < MaxAimAdjust_Cos )
    		{
    			Q = QuatFromAxisAndAngle(Normal(DirB cross DirA), MaxAimAdjust_Angle);
    			AimDir = QuatRotateVector(Q,DirB);
    		}
		}

		return SpawnAllProjectiles(MyProjectileClass, RealStartLoc, AimDir);
	}

	return None;
}

defaultproperties
{
	// Inventory / Grouping
	InventorySize=7
	GroupPriority=21 // funny number
	WeaponSelectTexture=Texture2D'WEP_CombineSniperMk1_MAT.UI_WeaponSelect_CombineSniperMk1'
   	AssociatedPerkClasses(0)=class'KFPerk_Sharpshooter'

    // FOV
    MeshFOV=70
	MeshIronSightFOV=52
    PlayerIronSightFOV=20 //30

	// Zooming/Position
	PlayerViewOffset=(X=1,Y=12,Z=-1)
	IronSightPosition=(X=0,Y=0,Z=-35)
    IronSightPositionParascoped=(X=0,Y=0,Z=-35) // same as ironsightpos but we need defaults
    IronSightPositionFreeAim=(X=6,Y=6,Z=2)
    IronsightZoomInSound=SoundCue'WEP_CombineSniperMk2_SND.CSMK2_zoomin_Cue'
    IronsightZoomOutSound=SoundCue'WEP_CombineSniperMk2_SND.CSMK2_zoomout_Cue'

	// Content
	PackageKey="CombineSniperMk1"
	FirstPersonMeshName="WEP_CombineSniperMk1_MESH.WEP_1stP_CombineSniperMk1_Rig"
	FirstPersonAnimSetNames(0)="WEP_CombineSniperMk1_ARCH.Wep_1stP_CombineSniperMk1_Anim"
	PickupMeshName="WEP_CombineSniperMk1_MESH.WEP_CombineSniperMk1_Pickup"
	AttachmentArchetypeName="WEP_CombineSniperMk1_ARCH.Wep_CombineSniperMk1_Trail_3P" // Wep_CombineSniperMk1_3P
	MuzzleFlashTemplateName="WEP_CombineSniperMk1_ARCH.Wep_CombineSniperMk1_MuzzleFlash"

	// Ammo
	AmmoCost(DEFAULT_FIREMODE)=35 //40
	BatteryAmmo=100
	// BatteryFullRechargeSeconds=14 //10
	MagazineCapacity[0]=100
	SpareAmmoCapacity[0]=0
	InitialSpareMags[0]=0
	bCanBeReloaded=false
	bReloadFromMagazine=false

	// AI warning system
	bWarnAIWhenAiming=true
	AimWarningDelay=(X=0.4f, Y=0.8f)
	AimWarningCooldown=0.0f

	// Recoil
	maxRecoilPitch=350
	minRecoilPitch=340
	maxRecoilYaw=200
	minRecoilYaw=-200
	RecoilRate=0.08
	RecoilMaxYawLimit=500
	RecoilMinYawLimit=65035
	RecoilMaxPitchLimit=900
	RecoilMinPitchLimit=65035
	RecoilISMaxYawLimit=150
	RecoilISMinYawLimit=65385
	RecoilISMaxPitchLimit=375
	RecoilISMinPitchLimit=65460
	RecoilViewRotationScale=0.6

	// DEFAULT_FIREMODE
	FireModeIconPaths(DEFAULT_FIREMODE)=Texture2D'ui_firemodes_tex.UI_FireModeSelect_BulletSingle'
	FiringStatesArray(DEFAULT_FIREMODE)=WeaponSingleFiring
	WeaponFireTypes(DEFAULT_FIREMODE)=EWFT_Projectile //EWFT_InstantHit
	WeaponProjectiles(DEFAULT_FIREMODE)=class'KFProj_Bullet_CombineSniperMk2'
	InstantHitDamageTypes(DEFAULT_FIREMODE)=class'KFDT_Ballistic_CombineSniperMk2'
	InstantHitDamage(DEFAULT_FIREMODE)=220 //250
	FireInterval(DEFAULT_FIREMODE)=0.65 // 80 RPM
	Spread(DEFAULT_FIREMODE)=0.006
	PenetrationPower(DEFAULT_FIREMODE)=4.0
	FireOffset=(X=30,Y=3.0,Z=-2.5)

	// ALT_FIREMODE
	FiringStatesArray(ALTFIRE_FIREMODE)=WeaponSingleFiring
	WeaponFireTypes(ALTFIRE_FIREMODE)=EWFT_None

	// BASH_FIREMODE
	InstantHitDamageTypes(BASH_FIREMODE)=class'KFDT_Bludgeon_M14EBR'
	InstantHitDamage(BASH_FIREMODE)=27

	// Fire Effects
	WeaponSoundCueFireSound(DEFAULT_FIREMODE)=(ThirdpersonSoundCue=SoundCue'WEP_CombineSniperMk1_SND.CSMK1_Fire_3P_Cue', FirstPersonSoundCue=SoundCue'WEP_CombineSniperMk1_SND.CSMK1_Fire_1P_Cue')
	WeaponDryFireSnd(DEFAULT_FIREMODE)=AkEvent'WW_WEP_SA_EBR.Play_WEP_SA_EBR_Handling_DryFire'

	// Custom animations
	FireSightedAnims=(Shoot)

	// Attachments
	bHasIronSights=true
	bHasFlashlight=false
	bHasLaserSight=true
	LaserSightTemplate=KFLaserSightAttachment'WEP_CombineSniperMk2_ARCH.CombineSniperMk2_LaserSight_1P'

	// Begin Object Class=KFParticleSystemComponent Name=BasePSC0
	// 	TickGroup=TG_PostUpdateWork
	// End Object
	// LaserPSC=BasePSC0
	// LaserFX=ParticleSystem'CSM_EMIT.CombineSniperMk1_LaserSight_LOCK'
	// LaserFXSocket=LaserSight
	
	WeaponFireWaveForm=ForceFeedbackWaveform'FX_ForceFeedback_ARCH.Gunfire.Heavy_Recoil'

	WeaponUpgrades[1]=(Stats=((Stat=EWUS_Damage0, Scale=1.1f), (Stat=EWUS_Weight, Add=1)))
	WeaponUpgrades[2]=(Stats=((Stat=EWUS_Damage0, Scale=1.2f), (Stat=EWUS_Weight, Add=2)))
}