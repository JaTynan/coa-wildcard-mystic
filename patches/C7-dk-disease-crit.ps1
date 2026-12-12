# Virulent Dominion covers every disease (James, 12 Dec 2026, after his target dummy run: "Rimebound + VD covers all
# diseases"; Wildcard compatibility, his "all diseases" rule). Its crit aura names only Blood Plague and Frost Fever by
# class mask, so Unholy Blight (which its tooltip names) and every other disease of yours could not crit through it.
# - While you have Virulent Dominion (288985), the periodic damage of any disease of yours (dispel type disease,
#   periodic damage or leech) and Unholy Blight (50536, 1150536) can critically strike, when nothing else already
#   lets it. Melee and ranged class diseases use your melee or ranged crit, magic class ones your spell crit for
#   their school, as the core does for Blood Plague and Frost Fever; diseases with no damage class (several Frost
#   Fever copies) use your spell crit for their school (Ascension school crit auras included) and crit for 150%, like
#   a spell; a player target's resilience still lowers their chance. Unholy Blight's Reborn copy (1150536) was flagged
#   cannot-crit; file 315 clears that.
# Companion data PR: sql/enchants/315-rimebound-shadow-crit.sql (the Rimebound Shadow burst can crit).
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Virulent Dominion lets every disease and Unholy Blight crit"

$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$anchor = @'
float AuraEffect::CalcPeriodicCritChance(Unit const* caster, Unit const* target) const
{
'@
$replacement = @'
// Wildcard (patch C7): Virulent Dominion (288985) covers every disease of yours and Unholy Blight
static bool WcmeVirulentDominionCovers(SpellInfo const* spellInfo)
{
    if (spellInfo->Id == 50536 || spellInfo->Id == 1150536)
        return true;

    if (spellInfo->Dispel != DISPEL_DISEASE || spellInfo->IsPassive() || spellInfo->IsChanneled())
        return false;

    for (SpellEffectInfo const& effect : spellInfo->GetEffects())
        if (effect.ApplyAuraName == SPELL_AURA_PERIODIC_DAMAGE || effect.ApplyAuraName == SPELL_AURA_PERIODIC_LEECH ||
            effect.ApplyAuraName == SPELL_AURA_PERIODIC_DAMAGE_PERCENT)
            return true;

    return false;
}

static float WcmeDiseaseCritChance(Player* owner, SpellInfo const* spellInfo)
{
    SpellSchoolMask const schoolMask = spellInfo->GetSchoolMask();
    if (spellInfo->DmgClass != SPELL_DAMAGE_CLASS_NONE)
        return owner->SpellDoneCritChance(nullptr, spellInfo, schoolMask,
            spellInfo->DmgClass == SPELL_DAMAGE_CLASS_RANGED ? RANGED_ATTACK : BASE_ATTACK, true);

    if (spellInfo->HasAttribute(SPELL_ATTR2_CANT_CRIT))
        return 0.0f;

    float chance = (schoolMask & SPELL_SCHOOL_MASK_NORMAL) ? owner->GetFloatValue(PLAYER_CRIT_PERCENTAGE) :
        owner->GetFloatValue(static_cast<uint16>(PLAYER_SPELL_CRIT_PERCENTAGE1) + GetFirstSchoolInMask(schoolMask)) +
        owner->GetTotalAuraModifierByMiscMask(SPELL_AURA_ASCENSION_MOD_CRIT_CHANCE, schoolMask);
    owner->ApplySpellMod(spellInfo->Id, SPELLMOD_CRITICAL_CHANCE, chance);
    return chance;
}

float AuraEffect::CalcPeriodicCritChance(Unit const* caster, Unit const* target) const
{
'@
Edit-Core $file $anchor $replacement 'the start of AuraEffect::CalcPeriodicCritChance'

$anchor = @'
                // Rupture - since 3.3.3 can crit
                case SPELLFAMILY_ROGUE:
                    if (GetSpellInfo()->SpellFamilyFlags[0] & 0x100000)
                        critChance = modOwner->SpellDoneCritChance(nullptr, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(), BASE_ATTACK, true);
                    break;
            }
'@
$replacement = $anchor + @'

            // Wildcard (patch C7): Virulent Dominion lets every disease of yours and Unholy Blight crit
            if (critChance <= 0.0f && modOwner->HasAura(288985) && WcmeVirulentDominionCovers(GetSpellInfo()))
                critChance = WcmeDiseaseCritChance(modOwner, GetSpellInfo());
'@
Edit-Core $file $anchor $replacement 'the Rupture crit case in CalcPeriodicCritChance'

$anchor = @'
    if (target && critChance > 0.0f)
        critChance = target->SpellTakenCritChance(caster, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(), critChance, BASE_ATTACK, true);
'@
$replacement = @'
    // Wildcard (patch C7): a no-class disease keeps its chance (the core gives no crit taken to that class)
    if (target && critChance > 0.0f && GetSpellInfo()->DmgClass != SPELL_DAMAGE_CLASS_NONE)
        critChance = target->SpellTakenCritChance(caster, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(), critChance, BASE_ATTACK, true);
    else if (target && critChance > 0.0f && target->IsPlayer())
        Unit::ApplyResilience(target, &critChance, nullptr, false, CR_CRIT_TAKEN_SPELL);
'@
Edit-Core $file $anchor $replacement 'the crit taken step in CalcPeriodicCritChance'
