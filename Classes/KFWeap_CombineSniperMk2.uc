class KFWeap_CombineSniperMk2 extends KFWeap_RifleBase
	config(CSM);

struct WeaponSoundCueFireSoundInfo
{
	var() SoundCue ThirdpersonSoundCue;
	var() SoundCue FirstPersonSoundCue;
};

var(Sounds) array<WeaponSoundCueFireSoundInfo> WeaponSoundCueFireSound;

// ****************************** Scope Functions ******************************
// Toggles parascope to different ADS type
var bool ToggleParascope;
var vector IronSightPositionParascoped, IronSightPositionFreeAim;
// Unscopes user if damaged
var() config bool UnscopeOnDamaged;
// Colors for user to change in-game
var() config Color CrosshairColorNeutral, CrosshairColorEmpty, CrosshairColorTargetingZED, CrosshairColorTargetingFriendly, ScopeOutlineColor;
// Togglible UI elements
var() config bool EnableRangeFinder, EnableZoomLevelDisplay, EnableAmmoCounter;
var() config Color RangeFinderColor, ZoomLevelDisplayColor, AmmoCounterColor, AmmoCounterHalfColor, AmmoCounterEmptyColor;
// Controls position values with console commands
var() config float ZoomLevelPosX, ZoomLevelPosY;
// Scope ring overlay
var() config bool SeeThroughOverlay;
var() config float SeeThroughFloat;
// Zoom in\out sounds
var SoundCue IronsightZoomInSound, IronsightZoomOutSound;

// ****************************** Explosive Rounds ******************************
var bool EnableExplosiveRounds;
var int CurrentLevel;
var	Array< class<KFProjectile> > ProjectileClassByLevel;
// Animation that plays when ToggleExplosiveRounds is executed
var(Animations) const editconst name ExplosiveRoundsActivateAnim;
var() config float SelfDamageReductionValue;

// ****************************** Laser sight ******************************
// Laser sight color change
var transient MaterialInstanceConstant LaserDotMIC, LaserBeamMIC;
var LinearColor DotColor, BeamColor;

// ****************************** Misc ******************************
// Chance to display trader text in chat
var float SuperSecretMessageChance;
// Custom font
var Font CSFont;
// Oh shit thats me
var KFPlayerController KFPC;

// Called immediately before gameplay begins
simulated event PreBeginPlay()
{
	super.PreBeginPlay();
	CSFont = Font(DynamicLoadObject("WEP_CombineSniperMk2_MAT.ArameCS_Font", class'Font'));

	KFPC = KFPlayerController(Instigator.Controller);
    ToggleParascope = true; // a check between different ADS modes when equip unequiped
}

// ****************************** Explosive rounds ******************************

simulated event Tick( float DeltaTime )
{
	super.Tick( DeltaTime );

	// UpdateLaserSight();

	if( EnableExplosiveRounds )
		CurrentLevel = 1;
	else
		CurrentLevel = 0;
}

// This spams logs quite badly
/*simulated function UpdateLaserSight()
{
	local float Red, Green, Blue;
	local KFPawn KFPawn;
	local KFWeapAttach_CombineSniperMk2 KFWeapAttach;

	// Thirdperson laser sight update
	if( LaserSight != none )
	{
		// Dot
		Red = DotColor.R;
		Green = DotColor.G;
		Blue = DotColor.B;
		// Beam
		Red = BeamColor.R;
		Green = BeamColor.G;
		Blue = BeamColor.B;
		// Weapon
		KFPawn = KFPawn(Instigator);
		KFWeapAttach = KFWeapAttach_CombineSniperMk2(KFPawn.WeaponAttachment);
		if( KFWeapAttach != none )
			KFWeapAttach.UpdateLaserSight(Red, Green, Blue);
	}
}*/

exec function ToggleExplosiveRounds()
{
	EnableExplosiveRounds = !EnableExplosiveRounds;

    if( KFPC != none && FRand() <= SuperSecretMessageChance ) // VerySecret™
        KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Precision link...", "FF0000");

    if( KFPC != none && EnableExplosiveRounds )
        KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Explosive Rounds: ON", "AAFF00");
    else
        KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Explosive Rounds: OFF", "FF0000");

	PlayERAnim();
}

simulated function PlayERAnim()
{
	local float ModifiedAnimTime;

	ModifiedAnimTime = MySkelMesh.GetAnimLength( ExplosiveRoundsActivateAnim );
	PlayAnimation( GetERAnimName(), ModifiedAnimTime );
}

simulated function name GetERAnimName()
{
	return ExplosiveRoundsActivateAnim;
}

simulated function class<KFProjectile> GetKFProjectileClass()
{
    if( CurrentFireMode == DEFAULT_FIREMODE || CurrentFireMode == ALTFIRE_FIREMODE )
        return ProjectileClassByLevel[CurrentLevel];

    return super.GetKFProjectileClass();
}

//Reduce the damage received from self attacks
function AdjustDamage(out int InDamage, class<DamageType> DamageType, Actor DamageCauser)
{
    super.AdjustDamage(InDamage, DamageType, DamageCauser);
	
	// Unscope user if grabbed by ZED
	if( KFPC.bGrabEffectIsActive && bUsingSights )
		SetIronSights(false);

	// Unscope user if UnscopeOnDamaged is true
	if( KFPawn_Monster(DamageCauser) != none && UnscopeOnDamaged )
		SetIronSights(false);

	if( Instigator != none && DamageCauser.Instigator == Instigator )
		InDamage *= SelfDamageReductionValue;
}

// ****************************** Scope functions ******************************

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
    local Texture2D ScopeOverlay, ScopeOutline, ScopeCrosshair, ExplosiveRoundsIcon;
    local float ResModifier, SizeX, SizeY, ClipX;

    // Trace
    local vector TraceHitLocation, TraceHitNormal, TraceStart, TraceEnd;
    local rotator TraceAimDir;
    local float TraceDist;
	local Actor	TraceHitActor;
	// local TraceHitInfo HitInfo;

    // Don't draw canvas HUD in cinematic mode
    if( KFPC != none && KFPC.bCinematicMode )
        return;

	ResModifier = WorldInfo.static.GetResolutionBasedHUDScale();
    SizeX = C.SizeX * ResModifier;
    SizeY = C.SizeY * ResModifier;
    ClipX = C.ClipX * ResModifier;
    C.Font = CSFont;

    if( ToggleParascope )
    {
	    if( bUsingSights )
	    {
	    	// Weapon trace
		   	TraceDist = 1500000;
		    TraceStart = GetSafeStartTraceLocation();
			TraceAimDir = GetAdjustedAim(TraceStart);
		    TraceEnd = TraceStart + Vector(TraceAimDir) * TraceDist; // TraceAimDir
		    TraceHitActor = Trace( TraceHitLocation, TraceHitNormal, TraceEnd, TraceStart, true, vect(0,0,0), /*HitInfo*/, 1 ); //TRACEFLAG_Bullet

	        ScopeCrosshair = Texture2D'WEP_CombineSniperMk2_MAT.CSMK2_Parascoped_Crosshair_Tex';
			C.SetPos(C.SizeX * 0, C.SizeY * 0);
			if( KFPawn_Monster(TraceHitActor) != none && KFPawn_Monster(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingZED;
	        else if( KFPawn_Human(TraceHitActor) != none && KFPawn_Human(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingFriendly;
	        else if( AmmoCount[0] == 0 )
	        	C.DrawColor = CrosshairColorEmpty;
	        else
	        	C.DrawColor = CrosshairColorNeutral;
		    C.DrawTexture(ScopeCrosshair, C.ClipX/1920);

	        ScopeOutline = Texture2D'WEP_CombineSniperMk2_MAT.CSMK2_Parascope_Outline';
			C.SetPos(C.SizeX * 0, C.SizeY * 0);
			if( KFPawn_Monster(TraceHitActor) != none && KFPawn_Monster(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingZED;
	        else if( KFPawn_Human(TraceHitActor) != none && KFPawn_Human(TraceHitActor).IsAliveAndWell() )
	        	C.DrawColor = CrosshairColorTargetingFriendly;
	        else if( AmmoCount[0] == 0 )
	        	C.DrawColor = CrosshairColorEmpty;
	        else
	        	C.DrawColor = ScopeOutlineColor;
		    C.DrawTexture(ScopeOutline, C.ClipX/1920);

		    if( EnableRangeFinder )
		    {
			    // Range finder
				C.SetPos(SizeX * 0.3, SizeY * 0.5);
				C.DrawColor = RangeFinderColor;
			    C.DrawText("Target Range:",, ClipX/5000, ClipX/5000);
			    C.DrawText(int(VSize(TraceHitLocation - Instigator.Location)) / 100 $"m",, ClipX/4000, ClipX/4000);
			}

		    if( EnableZoomLevelDisplay )
		    {
			    // Zoom level display
				C.SetPos(SizeX * ZoomLevelPosX, SizeY * ZoomLevelPosY);
		   		C.DrawColor = ZoomLevelDisplayColor;
			    C.DrawText(int(PlayerIronSightFOV)@"FOV",, ClipX/5010, ClipX/5010);
			}

		    if( EnableAmmoCounter )
		    {
				// Ammo text
				C.SetPos(SizeX * 0.6, SizeY * 0.5);
				C.DrawColor = AmmoCounterColor;
			   	C.DrawText("Ammo",, ClipX/4500, ClipX/4500);
			   	// Bar separating ammo from numbers
				C.SetPos(SizeX * 0.646, SizeY * 0.51);
				C.DrawColor = AmmoCounterColor;
				C.DrawRect(ClipX * 0.0035, ClipX * 0.04);
				// Ammo number
				C.SetPos(SizeX * 0.655, SizeY * 0.494);
				if( AmmoCount[0] == 0 )
					C.DrawColor = AmmoCounterEmptyColor;
				else if( AmmoCount[0] <= 2 )
					C.DrawColor = AmmoCounterHalfColor;
				else
					C.DrawColor = AmmoCounterColor;
			   	C.DrawText(AmmoCount[0],, ClipX/1800, ClipX/1800);

			   	if( CurrentLevel == 1 )
			    {
			    	// Ammo icon
			        ExplosiveRoundsIcon = Texture2D'WEP_CombineSniperMk2_MAT.ExplosiveRounds_IconV1';
					C.SetPos(SizeX * 0.615, SizeY * 0.535);
					C.DrawColor = AmmoCounterColor;
				    C.DrawTexture(ExplosiveRoundsIcon, ClipX/5000);
			    }
			}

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
exec function ChangeCrosshairColorEmpty(float Red, float Green, float Blue)
{
	CrosshairColorEmpty.R = Red;
	CrosshairColorEmpty.G = Green;
	CrosshairColorEmpty.B = Blue;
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

exec function ChangeRangeFinderColor(float Red, float Green, float Blue)
{
	RangeFinderColor.R = Red;
	RangeFinderColor.G = Green;
	RangeFinderColor.B = Blue;
	SaveConfig();
}

exec function ChangeAmmoCounterColor(float Red, float Green, float Blue)
{
	AmmoCounterColor.R = Red;
	AmmoCounterColor.G = Green;
	AmmoCounterColor.B = Blue;
	SaveConfig();
}
exec function ChangeAmmoCounterHalfColor(float Red, float Green, float Blue)
{
	AmmoCounterHalfColor.R = Red;
	AmmoCounterHalfColor.G = Green;
	AmmoCounterHalfColor.B = Blue;
	SaveConfig();
}
exec function ChangeAmmoCounterEmptyColor(float Red, float Green, float Blue)
{
	AmmoCounterEmptyColor.R = Red;
	AmmoCounterEmptyColor.G = Green;
	AmmoCounterEmptyColor.B = Blue;
	SaveConfig();
}

exec function ChangeLaserSightColor(float Red, float Green, float Blue)
{
	local KFPawn KFPawn;
	local KFWeapAttach_CombineSniperMk2 KFWeapAttach;

	KFPawn = KFPawn(Instigator);
	KFWeapAttach = KFWeapAttach_CombineSniperMk2(KFPawn.WeaponAttachment);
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

exec function ToggleRangeFinder()
{
	EnableRangeFinder = !EnableRangeFinder;
	if( EnableRangeFinder )
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Range finder is:"@EnableRangeFinder, "AAFF00");
    else
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Range finder is:"@EnableRangeFinder, "FF0000");
	SaveConfig();
}

exec function ToggleZoomLevelDisplay()
{
	EnableZoomLevelDisplay = !EnableZoomLevelDisplay;
	if( EnableZoomLevelDisplay )
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Zoom level display is:"@EnableZoomLevelDisplay, "AAFF00");
    else
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Zoom level display is:"@EnableZoomLevelDisplay, "FF0000");
	SaveConfig();
}
exec function ZoomLevelDisplayPosition(float LeftRight, float UpDown)
{
	if( EnableZoomLevelDisplay )
	{
		ZoomLevelPosX = LeftRight;
		ZoomLevelPosY = UpDown;
		SaveConfig();
	}
	else
        KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Can't adjust postion if EnableZoomLevelDisplay is Disabled", "FF0000");
}

exec function ToggleAmmoCounter()
{
	EnableAmmoCounter = !EnableAmmoCounter;
	if( EnableAmmoCounter )
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Ammo counter is:"@EnableAmmoCounter, "AAFF00");
    else
    	KFPC.MyGFxHUD.HudChatBox.AddChatMessage("Ammo counter is:"@EnableAmmoCounter, "FF0000");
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
    	WeaponSoundCueFireSound[0].FirstPersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 500;
    	WeaponSoundCueFireSound[0].ThirdpersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 500;
    	WeaponSoundCueFireSound[1].FirstPersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 500;
    	WeaponSoundCueFireSound[1].ThirdpersonSoundCue.VolumeMultiplier = KFEngine.SFxVolumeMultiplier / 500;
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
	local vector StartTrace, EndTrace, RealStartLoc, AimDir;
	local ImpactInfo TestImpact;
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
	InventorySize=6 // 7
	GroupPriority=21 // funny number
	WeaponSelectTexture=Texture2D'WEP_CombineSniperMk2_MAT.UI_WeaponSelect_CombineSniperMk2'
   	AssociatedPerkClasses(0)=class'KFPerk_Sharpshooter'

    // FOV
    MeshFOV=70
	MeshIronSightFOV=60
    PlayerIronSightFOV=25 //30

	// Zooming/Position
	PlayerViewOffset=(X=15.0,Y=11.5,Z=-4)
	IronSightPosition=(X=0,Y=0,Z=-30)
    IronSightPositionParascoped=(X=0,Y=0,Z=-30) // same as ironsightpos but we need defaults
    IronSightPositionFreeAim=(X=6,Y=6,Z=2)
    IronsightZoomInSound=SoundCue'WEP_CombineSniperMk2_SND.CSMK2_zoomin_Cue'
    IronsightZoomOutSound=SoundCue'WEP_CombineSniperMk2_SND.CSMK2_zoomout_Cue'

	// Content
	PackageKey="CombineSniperMk2"
	FirstPersonMeshName="WEP_CombineSniperMk2_MESH.WEP_1stP_CombineSniperMk2_Rig"
	FirstPersonAnimSetNames(0)="WEP_CombineSniperMk2_ARCH.Wep_1stP_CombineSniperMk2_Anim"
	PickupMeshName="WEP_CombineSniperMk2_MESH.Wep_CombineSniperMk2_Pickup"
	AttachmentArchetypeName="WEP_CombineSniperMk2_ARCH.Wep_CombineSniperMk2_Trail_3P" // Wep_CombineSniperMk2_3P
	MuzzleFlashTemplateName="WEP_CombineSniperMk2_ARCH.Wep_CombineSniperMk2_MuzzleFlash"

	// Ammo
	MagazineCapacity[0]=5
	SpareAmmoCapacity[0]=115 //1920
	InitialSpareMags[0]=2
	bCanBeReloaded=true
	bReloadFromMagazine=true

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
	InstantHitDamage(DEFAULT_FIREMODE)=125 // 150 200
	FireInterval(DEFAULT_FIREMODE)=0.4 // 150 RPM //0.65 // 80 RPM
	Spread(DEFAULT_FIREMODE)=0.006
	PenetrationPower(DEFAULT_FIREMODE)=2.0
	FireOffset=(X=30,Y=3.0,Z=-2.5)

	EnableExplosiveRounds=false
	// EnableAmmoCounter=true
	// EnableRangeFinder=true
	ExplosiveRoundsActivateAnim=Equip
	CurrentLevel=0
    ProjectileClassByLevel(0)=class'KFProj_Bullet_CombineSniperMk2'
    ProjectileClassByLevel(1)=class'KFProj_Bullet_CombineSniperMk2_Explosive'

	// ALT_FIREMODE
	FiringStatesArray(ALTFIRE_FIREMODE)=WeaponSingleFiring
	WeaponFireTypes(ALTFIRE_FIREMODE)=EWFT_None

	// BASH_FIREMODE
	InstantHitDamageTypes(BASH_FIREMODE)=class'KFDT_Bludgeon_M14EBR'
	InstantHitDamage(BASH_FIREMODE)=27

	// Fire Effects
	WeaponSoundCueFireSound(DEFAULT_FIREMODE)=(ThirdpersonSoundCue=SoundCue'WEP_CombineSniperMk2_SND.CSMK2_Fire_3P_Cue', FirstPersonSoundCue=SoundCue'WEP_CombineSniperMk2_SND.CSMK2_Fire_1P_Cue')
	WeaponDryFireSnd(DEFAULT_FIREMODE)=AkEvent'WW_WEP_SA_EBR.Play_WEP_SA_EBR_Handling_DryFire'

	// Custom animations
	FireSightedAnims=(Shoot_Iron, Shoot_Iron2, Shoot_Iron3)

	// Attachments
	bHasIronSights=true
	bHasFlashlight=false
	bHasLaserSight=true
	LaserSightTemplate=KFLaserSightAttachment'WEP_CombineSniperMk2_ARCH.CombineSniperMk2_LaserSight_1P'

	WeaponFireWaveForm=ForceFeedbackWaveform'FX_ForceFeedback_ARCH.Gunfire.Heavy_Recoil'

	WeaponUpgrades[1]=(Stats=((Stat=EWUS_Damage0, Scale=1.15f), (Stat=EWUS_Weight, Add=1)))

    SuperSecretMessageChance=0.01
}