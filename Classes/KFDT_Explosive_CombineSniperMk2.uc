class KFDT_Explosive_CombineSniperMk2 extends KFDT_Explosive
	abstract
	hidedropdown;

defaultproperties
{
	bShouldSpawnPersistentBlood=true
	ObliterationHealthThreshold=-500
	ObliterationDamageThreshold=500

	// physics impact
	RadialDamageImpulse=10000
	KDeathUpKick=2000
	KDeathVel=500

	KnockdownPower=10
	StumblePower=60 //70

	ModifierPerkList(0)=class'KFPerk_Sharpshooter'
	ModifierPerkList(1)=class'KFPerk_Demolitionist'

	WeaponDef=class'KFWeapDef_CombineSniperMk2'
}