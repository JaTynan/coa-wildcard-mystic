# Tamed pets take their owner's stats, for every kind (James, 3 Dec 2026: a Dominate Undead ghoul did about 100 DPS,
# gear on or off and an elite tame made no difference; pet audit, pet damage pass). A Hero's tames are hunter pets.
# Three faults, three edits:
# 1. No stat sharing for non-beast tames. Pets learn their passives from their family's skill line; undead get CoA's
#    copy of the hunter scaling aura (80258), whose effects are all 0 and which no script reads, and tamed demons,
#    elementals and dragonkin get none. Every tamed pet now gets the working hunter pet scaling auras (34902-34904 and
#    61017 for hit and expertise) when its stats are set, as the core already does for the water elemental. A beast that
#    already has them keeps one copy.
# 2. Undead, demon, elemental and dragonkin tames can never be fed (their families have no diet), so they stayed
#    unhappy for ever and did 75% damage (a happy pet does 125%). A Hero's tamed pets are now always happy, as CoA
#    already does for its Primalist (Wildwalker) class.
# 3. The scaling reads the owner's ranged attack power only, and a Hero's ranged attack power is just Agility, so a
#    Strength or caster Hero gave the pet almost nothing. For a Hero it now reads the higher of melee and ranged.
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
Edit-Core $pet "                SetUInt32Value(UNIT_FIELD_PETNEXTLEVELEXP, uint32(sObjectMgr->GetXPForLevel(petlevel)* sWorld->getRate(RATE_XP_PET_NEXT_LEVEL)));`n                break;`n" `
    ("                SetUInt32Value(UNIT_FIELD_PETNEXTLEVELEXP, uint32(sObjectMgr->GetXPForLevel(petlevel)* sWorld->getRate(RATE_XP_PET_NEXT_LEVEL)));`n" +
     "                // Wildcard (patch 34): every tame shares its owner's stats, not only beasts whose skill line teaches it.`n" +
     "                for (uint32 scaling : { uint32(SPELL_HUNTER_PET_SCALING_01), uint32(SPELL_HUNTER_PET_SCALING_02),`n" +
     "                        uint32(SPELL_HUNTER_PET_SCALING_03), uint32(SPELL_HUNTER_PET_SCALING_04) })`n" +
     "                    if (!HasAura(scaling))`n" +
     "                        AddAura(scaling, this);`n" +
     "                break;`n") 'the hunter pet branch of Guardian::InitStatsForLevel'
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
