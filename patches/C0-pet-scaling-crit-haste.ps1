# Pets keep up with their owner's gear (James, 11 Dec 2026, steps 1 and 2 of the pet scaling plan; balance view by
# Fable). On a level 60 test the pet took about 25% of its damage from its owner, so it stayed near 135 DPS while
# builds grow toward 10k: the owner multiplies with crit, haste and percentage bonuses, the pet took only 22% of the
# owner's attack power.
# 1. Glyph of the Ghoul and Ravenous Dead give the attack power share their tooltips state. The glyph promises an
#    additional 40% of the owner's stats; patch 38 applied it as 40% OF the 22% share (22 -> 30%). Now the glyph adds
#    its amount as points (22 + 40 = 62%) and Ravenous Dead raises the result by its share boost (rank 3: x1.6), capped
#    at 100% of the owner's attack power (about 99% with both; the order and cap are Fable's ruling of 11 Dec, which
#    James chose). Attack power only: the stamina share keeps patch 38's rule, so pets do not out-tank players. The
#    Raise Dead ghoul keeps its own script, which adds Ravenous Dead first and the glyph after (22 x 1.6 + 40 would be
#    75% here). Setting: Wildcard.PetTalentsAllKinds, as patch 38.
# 2. Every permanent pet (tames, warlock demons, the permanent ghoul and water elemental; not guardians, totems or
#    charmed creatures) with a player owner uses the owner's melee crit chance (the higher of melee and ranged) as its
#    base physical crit in place of the flat 5%; the pet's own crit talents and passives still add on top, and a crit
#    aura both carry (Leader of the Pack and other party or raid buffs) counts once (PR 550 review). It also
#    attacks faster by the owner's haste rating (gear, enchants and rating procs; the higher of melee and ranged rating; not the permanent
#    ghoul, whose scaling aura 51996 already copies the owner's whole haste). Buffs are left out
#    of the haste on purpose: party and raid haste buffs already reach the pet directly. The pet's character sheet
#    keeps showing its base attack speed; the swings are faster. Setting: Wildcard.PetsInheritCritHaste, read once.
# Needs patch 34 (Hero attack power line) and patch 38 (WcmePetShares.h and its call in the attack power share).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Glyph of the Ghoul and Ravenous Dead give tamed pets their tooltip share; pets use their owner's crit and haste rating"

# 1. The attack power share.
$shares = 'core/src/server/scripts/Spells/WcmePetShares.h'
Edit-Core $shares "`n#endif" @'

// Wildcard (patch C0): the attack power share as the tooltips state it. Glyph of the Ghoul adds its amount as points,
// Ravenous Dead raises the result by its share boost, and the share never passes 100% of the owner's attack power.
inline void WcmePetAttackPowerShare(Unit const* owner, int32& modifier)
{
    static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
    if (!enabled || !owner)
        return;
    if (AuraEffect const* glyph = owner->GetAuraEffectOfRankedSpellOrTwin(58686, EFFECT_0)) // Glyph of the Ghoul
        modifier += glyph->GetAmount();
    if (AuraEffect const* ravenous = owner->GetAuraEffect(SPELL_AURA_MOD_TOTAL_STAT_PERCENTAGE, SPELLFAMILY_DEATHKNIGHT,
        3010, 0))
        AddPct(modifier, ravenous->GetSpellInfo()->Effects[EFFECT_1].CalcValue());
    modifier = std::min<int32>(modifier, 100);
}

#endif
'@ 'the end of WcmePetShares.h (patch 38 did not run?)'

Edit-Core 'core/src/server/scripts/Spells/spell_hunter.cpp' `
    '            WcmePetShareBonus(owner, modifier, false); // Wildcard (patch 38)' `
    '            WcmePetAttackPowerShare(owner, modifier); // Wildcard (patch C0, was patch 38)' `
    "patch 38's attack power share in spell_hun_generic_scaling"

# 2. Crit and haste from the owner.
$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
Edit-Core $unit "void Unit::resetAttackTimer(WeaponAttackType type)`n{`n    m_attackTimer[type] = int32(GetAttackTime(type) * m_modAttackSpeedPct[type]);`n" @'
// Wildcard (patch C0): a permanent pet uses its player owner's crit chance and haste rating.
static Player const* WcmeInheritingPetOwner(Unit const* unit)
{
    if (!unit->IsPet())
        return nullptr;
    static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetsInheritCritHaste", true);
    if (!enabled)
        return nullptr;
    Unit const* owner = unit->GetOwner();
    return owner ? owner->ToPlayer() : nullptr;
}

static float WcmePetBaseMeleeCrit(Unit const* unit)
{
    Player const* owner = WcmeInheritingPetOwner(unit);
    if (!owner)
        return 5.0f;
    float ownerCrit = std::max(owner->GetFloatValue(PLAYER_CRIT_PERCENTAGE), owner->GetFloatValue(PLAYER_RANGED_CRIT_PERCENTAGE));
    ownerCrit -= unit->GetTotalAuraModifier(SPELL_AURA_MOD_CRIT_PCT,
        [owner](AuraEffect const* shared) { return owner->HasAura(shared->GetId()); });
    return std::max(5.0f, ownerCrit);
}

static float WcmePetOwnerHasteFactor(Unit const* unit)
{
    if (Player const* owner = WcmeInheritingPetOwner(unit))
    {
        if (unit->HasAura(51996)) // the permanent ghoul already copies its owner's whole melee haste (spell_dk_pet_scaling)
            return 1.0f;
        float const haste = std::max(owner->GetRatingBonusValue(CR_HASTE_MELEE), owner->GetRatingBonusValue(CR_HASTE_RANGED));
        if (haste > 0.0f)
            return 100.0f / (100.0f + haste);
    }
    return 1.0f;
}

void Unit::resetAttackTimer(WeaponAttackType type)
{
    m_attackTimer[type] = int32(GetAttackTime(type) * m_modAttackSpeedPct[type] * WcmePetOwnerHasteFactor(this)); // Wildcard (patch C0)

'@ 'Unit::resetAttackTimer'

Edit-Core $unit "        crit = 5.0f;`n        crit += GetTotalAuraModifier(SPELL_AURA_MOD_WEAPON_CRIT_PERCENT);`n" `
    "        crit = WcmePetBaseMeleeCrit(this); // Wildcard (patch C0)`n        crit += GetTotalAuraModifier(SPELL_AURA_MOD_WEAPON_CRIT_PERCENT);`n" `
    'the creature melee crit in Unit::GetUnitCriticalChance'

Edit-Core $unit "                    crit_chance = 5.0f;`n                    crit_chance += GetTotalAuraModifier(SPELL_AURA_MOD_WEAPON_CRIT_PERCENT);`n" `
    "                    crit_chance = WcmePetBaseMeleeCrit(this); // Wildcard (patch C0)`n                    crit_chance += GetTotalAuraModifier(SPELL_AURA_MOD_WEAPON_CRIT_PERCENT);`n" `
    'the creature melee and ranged ability crit in Unit::SpellDoneCritChance'
