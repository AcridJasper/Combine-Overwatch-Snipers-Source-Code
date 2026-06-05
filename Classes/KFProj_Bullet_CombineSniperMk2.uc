class KFProj_Bullet_CombineSniperMk2 extends KFProj_Bullet
	hidedropdown;

var ParticleSystem AddedImpactEffect;

// Ballistics
/*simulated event Tick( float DeltaTime )
{
    super.Tick( DeltaTime );

    // Aim rotation towards velocity every frame
    if( Physics == PHYS_Falling && Velocity != vect(0,0,0) )
        SetRotation( rotator(Velocity) );
}*/

simulated static function PlayAddedImpactEffect(Vector HitLocation, Vector HitNormal)
{
    local WorldInfo WI;
    
    if( default.AddedImpactEffect != none )
    {
        WI = Class'WorldInfo'.static.GetWorldInfo();
        WI.MyEmitterPool.SpawnEmitter(default.AddedImpactEffect, HitLocation, rotator(HitNormal));
    }
}

defaultproperties
{
    // Physics=PHYS_Falling ballistics
	MaxSpeed=64000 //100000 ballistics
	Speed=64000
    // TossZ=150
    // GravityScale=0.15

	DamageRadius=0

    // Ballistics
    // ProjFlightTemplate=ParticleSystem'CSM_EMIT.FX_CombineSniperMk2_Projectile_Ballistic'
    // ProjFlightTemplateZedTime=ParticleSystem'CSM_EMIT.FX_CombineSniperMk2_Projectile_Ballistic'

    ProjFlightTemplate=ParticleSystem'CSM_EMIT.FX_InvisibleTracer'
    ProjFlightTemplateZedTime=ParticleSystem'CSM_EMIT.FX_InvisibleTracer'

    ImpactEffects=KFImpactEffectInfo'FX_Impacts_ARCH.Heavy_bullet_impact'
    AddedImpactEffect=ParticleSystem'CSM_EMIT.FX_CombineSniperMk2_Impact_Extra'
}