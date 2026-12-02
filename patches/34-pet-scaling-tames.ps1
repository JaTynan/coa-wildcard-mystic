# Tamed pets take their owner's stats, for every kind (James, 3 Dec 2026: a Dominate Undead ghoul did about 100 DPS,
# gear on or off and an elite tame made no difference; pet audit, pet damage pass). A Hero's tames are hunter pets.
# Three faults, three edits:
# 1. No stat sharing for non-beast tames. Pets learn their passives from their family's skill line; undead get CoA's
#    copy of the hunter scaling aura (80258), whose effects are all 0 and which no script reads, and tamed demons,
#    elementals and dragonkin get none. Every tamed pet now gets the working hunter pet scaling auras (34902-34904 and
#    61017 for hit and expertise) when it learns its family passives (after them, so a beast that learns these keeps one
#    copy; a loaded pet already has its owner, a fresh tame gets its share at the 2 sec recalculation).
# 2. Undead, demon, elemental and dragonkin tames can never be fed (their families have no diet), so they stayed
#    unhappy for ever and did 75% damage (a happy pet does 125%). A Hero's tamed pets are now always happy, as CoA
#    already does for its Primalist (Wildwalker) class.
# 3. The scaling reads the owner's ranged attack power only, and a Hero's ranged attack power is just Agility, so a
#    Strength or caster Hero gave the pet almost nothing. For a Hero it now reads the higher of melee and ranged.
# 4. (3 Dec, James: "Enslaved, if temporary should get the pet bonuses"; niche, kept simple.) A creature a player charms
#    (Enslave Demon, Dominate Undead and other charm spells; not possession, not vehicles) is not a pet to the core, so
#    it took no share of its master's stats. While charmed it now carries the scaling auras 34902-34904 (armour,
#    resistances, attack and spell power from the master; the script reads the charmer as the owner) and gets 45% of
#    the master's stamina as health (a plain creature turns no stamina into health, so it is added directly, once, at
#    the start of the charm). Only what was added is taken off when the charm ends. With patch 38 the death knight and
#    warlock talents feed it too. Pet talent trees and family passives stay with real pets. Setting:
#    Wildcard.PetTalentsAllKinds (the pet-widening switch of patches 22 and 38), read once; parts 1-3 are always on.
# The tamed creature's own template stats stay ignored (stock: every tame uses the generic pet level stats; letting
# elite stats through made tames hit up to 18 times harder, patch 24's review).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: tamed pets of every kind take their owner's stats, and a Hero's tames are always happy"

$pet = 'core/src/server/game/Entities/Pet/Pet.cpp'
Edit-Core $pet "void Pet::LearnPetPassives()`n{`n" @'
void Pet::LearnPetPassives()
{
    // Wildcard (patch 34): every tame shares its owner's stats, not only beasts whose skill line teaches the scaling
    // auras. Added when this function ends, by any of its returns: after the family passives (so a beast keeps one
    // copy of each) and, when a pet is loaded, after it has its owner (the scaling reads the owner) and before its
    // health is restored. A fresh tame has no owner yet here: its share applies at the scripts' 2 sec recalculation,
    // as a stock hunter's new beast does.
    struct WcmeTameScaling
    {
        Pet* pet;
        ~WcmeTameScaling()
        {
            if (pet->getPetType() != HUNTER_PET)
                return;
            for (uint32 scaling : { uint32(SPELL_HUNTER_PET_SCALING_01), uint32(SPELL_HUNTER_PET_SCALING_02),
                    uint32(SPELL_HUNTER_PET_SCALING_03), uint32(SPELL_HUNTER_PET_SCALING_04) })
                if (!pet->HasAura(scaling))
                    pet->AddAura(scaling, pet);
        }
    } wcmeTameScaling{ this };

'@ 'the start of Pet::LearnPetPassives'
Edit-Core $pet '                if (getPetType() == HUNTER_PET && GetOwner()->getClass() == CLASS_WILDWALKER)' `
    '                if (getPetType() == HUNTER_PET && (GetOwner()->getClass() == CLASS_WILDWALKER || GetOwner()->getClass() == CLASS_HERO)) // Wildcard: patch 34' `
    'the always-happy rule in Pet::Update'

$hunter = 'core/src/server/scripts/Spells/spell_hunter.cpp'
Edit-Core $hunter '            float ownerAP = owner->GetTotalAttackPowerValue(RANGED_ATTACK);' `
    ("            float ownerAP = owner->GetTotalAttackPowerValue(RANGED_ATTACK);`n" +
     "            if (owner->getClass() == CLASS_HERO) // Wildcard (patch 34): a Hero's pet uses the higher of melee and ranged`n" +
     "                ownerAP = std::max(ownerAP, owner->GetTotalAttackPowerValue(BASE_ATTACK));") 'the owner attack power in spell_hun_generic_scaling::CalculateAPAmount'
Edit-Core $hunter '            amount = CalculatePct(std::max<int32>(0, owner->GetTotalAttackPowerValue(RANGED_ATTACK)), modifier);' `
    ("            float ownerAP = owner->GetTotalAttackPowerValue(RANGED_ATTACK);`n" +
     "            if (owner->getClass() == CLASS_HERO) // Wildcard (patch 34): as the attack power above`n" +
     "                ownerAP = std::max(ownerAP, owner->GetTotalAttackPowerValue(BASE_ATTACK));`n" +
     "            amount = CalculatePct(std::max<int32>(0, int32(ownerAP)), modifier);") 'the owner attack power in spell_hun_generic_scaling::CalculateSPAmount'

# 4. Charmed creatures.
$unith = 'core/src/server/game/Entities/Unit/Unit.h'
Edit-Core $unith "    ~Unit() override;`n" @'
    ~Unit() override;

    uint8 WcmeCharmAuras = 0;      // Wildcard (patch 34): which of the charm scaling auras we added (bit per aura)
    float WcmeCharmHealth = 0.0f;  // Wildcard (patch 34): health added for the charm

'@ 'the Unit destructor declaration'

$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
Edit-Core $unit "    AddUnitState(UNIT_STATE_CHARMED);`n" @'
    AddUnitState(UNIT_STATE_CHARMED);

    // Wildcard (patch 34): a creature a player charms takes the pet share of its master's stats while charmed.
    static bool const wcmeCharmScaling = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
    if (wcmeCharmScaling && type == CHARM_TYPE_CHARM && charmer->IsPlayer() && IsCreature() && !IsPet())
    {
        static uint32 const scaling[] = {34902, 34903, 34904};
        for (uint8 index = 0; index < 3; ++index)
            if (!HasAura(scaling[index]) && AddAura(scaling[index], this))
                WcmeCharmAuras |= uint8(1 << index);
        WcmeCharmHealth = CalculatePct(std::max(0.0f, charmer->GetStat(STAT_STAMINA)), 45) * 10.0f;
        if (WcmeCharmHealth > 0.0f)
        {
            HandleStatFlatModifier(UNIT_MOD_HEALTH, TOTAL_VALUE, WcmeCharmHealth, true);
            UpdateMaxHealth();
        }
    }

'@ 'the charmed state in Unit::SetCharmedBy'

Edit-Core $unit "    CharmType type;`n    if (HasUnitState(UNIT_STATE_POSSESSED))`n" @'
    // Wildcard (patch 34): take off only what the charm added.
    if (WcmeCharmAuras)
    {
        static uint32 const scaling[] = {34902, 34903, 34904};
        for (uint8 index = 0; index < 3; ++index)
            if (WcmeCharmAuras & (1 << index))
                RemoveAurasDueToSpell(scaling[index]);
        WcmeCharmAuras = 0;
    }
    if (WcmeCharmHealth > 0.0f)
    {
        HandleStatFlatModifier(UNIT_MOD_HEALTH, TOTAL_VALUE, WcmeCharmHealth, false);
        UpdateMaxHealth();
        WcmeCharmHealth = 0.0f;
    }

    CharmType type;
    if (HasUnitState(UNIT_STATE_POSSESSED))

'@ 'the charm type in Unit::RemoveCharmedBy'

# The hunter scaling script reads the charmer as the owner of a charmed creature (a pet's owner is its charmer-or-owner).
$file = 'core/src/server/scripts/Spells/spell_hunter.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$start = $text.IndexOf("class spell_hun_generic_scaling : public AuraScript`n")
if ($start -lt 0) { throw "Core changed: spell_hun_generic_scaling was not found in $file" }
$end = $text.IndexOf("`n};`n", $start)
$body = $text.Substring($start, $end - $start)
$old = 'GetUnitOwner()->GetOwner()'
$count = ([regex]::Matches($body, [regex]::Escape($old))).Count
if ($count -ne 4) { throw "Core changed: spell_hun_generic_scaling no longer reads its owner in exactly 4 places in $file ($count)" }
$body = $body.Replace($old, 'GetUnitOwner()->GetCharmerOrOwner() /* Wildcard (patch 34) */')
Set-Content $file ($text.Substring(0, $start) + $body + $text.Substring($end)) -NoNewline
