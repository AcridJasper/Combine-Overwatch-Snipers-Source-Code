class KFProj_Bullet_CombineSniperMk2_Explosive extends KFProj_BallisticExplosive
    config(CSM);

var() config float ExplosionDamage, ExplosionDamageRadius;

simulated event PostBeginPlay()
{
    super.PostBeginPlay();

    if( ExplosionTemplate != none )
    {
        ExplosionTemplate.Damage = ExplosionDamage * UpgradeDamageMod;
        ExplosionTemplate.DamageRadius = ExplosionDamageRadius;
    }
}

simulated function ProcessTouch(Actor Other, Vector HitLocation, Vector HitNormal)
{
    PenetrationPower = 0;
    Super.ProcessTouch(Other, HitLocation, HitNormal);
}

simulated protected function StopSimulating()
{
    if( Role == ROLE_Authority )
        PenetrationPower = 0;
    
    Super.StopSimulating();
}

simulated function TriggerExplosion(Vector HitLocation, Vector HitNormal, Actor HitActor)
{
    PenetrationPower = 0;
    Super.TriggerExplosion(HitLocation, HitNormal, HitActor);
}

// simulated protected function PrepareExplosionTemplate()
// {
//     super.PrepareExplosionTemplate();
//     // Since bIgnoreInstigator is transient, its value must be defined here 
//     ExplosionTemplate.bIgnoreInstigator = true;
// }

defaultproperties
{
    Physics=PHYS_Projectile
	MaxSpeed=64000
	Speed=64000
    TossZ=0
    GravityScale=1.0
    MomentumTransfer=50000.0f
    ArmDistSquared=0

	DamageRadius=0

    ProjFlightTemplate=ParticleSystem'CSM_EMIT.FX_InvisibleTracer'
    ProjFlightTemplateZedTime=ParticleSystem'CSM_EMIT.FX_InvisibleTracer'

    bCanDisintegrate=true
    ProjDisintegrateTemplate=ParticleSystem'ZED_Siren_EMIT.FX_Siren_grenade_disable_01'

    // Explosion light
    Begin Object Class=PointLightComponent Name=ExplosionPointLight
        LightColor=(R=252,G=218,B=171,A=255)
        Brightness=4.f
        Radius=2000.f
        FalloffExponent=10.f
        CastShadows=False
        CastStaticShadows=FALSE
        CastDynamicShadows=False
        bCastPerObjectShadows=false
        bEnabled=FALSE
        LightingChannels=(Indoor=TRUE,Outdoor=TRUE,bInitialized=TRUE)
    End Object

    // Explosion
    Begin Object Class=KFGameExplosion Name=ExploTemplate0
        // Damage=60 //155
        // DamageRadius=350
        DamageFalloffExponent=2
        DamageDelay=0.f
        MyDamageType=class'KFDT_Explosive_CombineSniperMk2'

        MomentumTransferScale=0

        // Damage Effects
        KnockDownStrength=0
        FractureMeshRadius=200.0
        FracturePartVel=500.0
        ExplosionEffects=KFImpactEffectInfo'WEP_SeekerSix_ARCH.FX_SeekerSix_Explosion'
        ExplosionSound=SoundCue'WEP_CombineSniperMk2_SND.explsw_rnd_csmk_Cue'

        // Dynamic Light
        ExploLight=ExplosionPointLight
        ExploLightStartFadeOutTime=0.0
        ExploLightFadeOutTime=0.2

        // Camera Shake
        CamShake=CameraShake'FX_CameraShake_Arch.Misc_Explosions.Light_Explosion_Rumble'
        CamShakeInnerRadius=0
        CamShakeOuterRadius=500
        CamShakeFalloff=3.f
        bOrientCameraShakeTowardsEpicenter=true
    End Object
    ExplosionTemplate=ExploTemplate0
}