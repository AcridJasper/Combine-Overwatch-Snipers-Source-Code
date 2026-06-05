class KFDT_Ballistic_CombineSniperMk2 extends KFDT_Ballistic_Rifle
	abstract
	hidedropdown;

// Allows the damage type to customize exactly which hit zones it can dismember 
static simulated function bool CanDismemberHitZone( name InHitZoneName )
{
	if( super.CanDismemberHitZone( InHitZoneName ) )
		return true;

	switch ( InHitZoneName )
	{
		case 'lupperarm':
		case 'rupperarm':
	 		return true;
	}

	return false;
}

defaultproperties
{
	KDamageImpulse=2750
	KDeathUpKick=750
	KDeathVel=450

    KnockdownPower=30
	StunPower=180
	StumblePower=50
	GunHitPower=150

	WeaponDef=class'KFWeapDef_CombineSniperMk2'
	ModifierPerkList(0)=class'KFPerk_Sharpshooter'
}