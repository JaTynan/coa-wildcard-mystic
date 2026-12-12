# A disease Death Knight needed three global cooldowns to infect a pack (James, 12 Dec 2026): Icy Touch, Plague Strike,
# then Pestilence, before Death and Decay; dungeon packs died first. James gave each disease ability one role:
# - Death and Decay is the quick starter: each time its damage (52212, spell_dk_death_and_decay) hits an enemy, that
#   enemy gets the caster's Blood Plague and Frost Fever if it lacks them. A disease already there is left alone, so a
#   tick never refreshes or resets one; the next tick fills in whichever fell off.
#   Setting Wildcard.DeathAndDecayInfects.
# - Pestilence spreads all diseases: besides Blood Plague and Frost Fever, every other disease damage-over-time aura
#   the caster has on the main target (dispel type Disease with a periodic damage or leech effect, such as Unholy
#   Blight; never bleeds or Magic DoTs) is copied to each nearby enemy that lacks it, at the same tick amount, with a
#   fresh duration. Setting Wildcard.PestilenceSpreadsAllDiseases.
# - Scourge Strike extends all diseases: each hit adds 3 s to every disease damage-over-time aura of the caster's on
#   the target, up to 9 s (plus Epidemic) over its normal duration, the rule Glyph of Scourge Strike uses. With that
#   glyph, Blood Plague and Frost Fever are left to the glyph so they are not extended twice.
#   Setting Wildcard.ScourgeStrikeExtendsAllDiseases.
# The diseases are the caster's own (Crypt Fever, Ebon Plague, Wandering Plague and the rest see them as usual).
# Applies to player-controlled casters of the stock spells (Heroes, their bots, Death Knights); creature Death Knights
# keep stock behaviour. Blood Plague and Frost Fever copies under other ids (Reborn, crossover twins) count as those
# diseases: Death and Decay matches them by name, Pestilence and Scourge Strike by the family flag the glyph uses.
# Pestilence spreads only the stock Blood Plague and Frost Fever (as before); copies under other ids are not spread. Each setting: 1 = on,
# 0 = stock, read once. Run by the build from the workspace root, after patch 38 (which also edits spell_dk.cpp,
# elsewhere). Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: disease pull rework (Death and Decay infects, Pestilence spreads all, Scourge Strike extends all)"

$file = 'core/src/server/scripts/Spells/spell_dk.cpp'

Edit-Core $file "#include `"AreaDefines.h`"`n" "#include `"AreaDefines.h`"`n#include `"Config.h`"`n#include <cstring>`n" 'the AreaDefines include of spell_dk.cpp'

$anchor = @'
// -43265, 52212 - Death and Decay
class spell_dk_death_and_decay : public SpellScript
'@
$replacement = @'
// Wildcard (patch C2): a disease damage-over-time aura that Pestilence spreads and Scourge Strike extends
static bool IsWildcardDiseaseDot(SpellInfo const* spellInfo)
{
    if (spellInfo->Dispel != DISPEL_DISEASE || spellInfo->IsPassive() || spellInfo->IsChanneled())
        return false;

    for (SpellEffectInfo const& effect : spellInfo->GetEffects())
        if (effect.ApplyAuraName == SPELL_AURA_PERIODIC_DAMAGE || effect.ApplyAuraName == SPELL_AURA_PERIODIC_LEECH ||
            effect.ApplyAuraName == SPELL_AURA_PERIODIC_DAMAGE_PERCENT)
            return true;

    return false;
}

// Wildcard (patch C2): Blood Plague and Frost Fever, stock or a copy under another id (Reborn, crossover twins)
static bool IsWildcardPlagueOrFever(SpellInfo const* spellInfo)
{
    return spellInfo->SpellFamilyName == SPELLFAMILY_DEATHKNIGHT && (spellInfo->SpellFamilyFlags[2] & 0x2);
}

// Wildcard (patch C2): the target has the caster's copy of this disease under any id with the same name
static bool HasWildcardDiseaseNamed(Unit* target, Unit* caster, SpellInfo const* disease)
{
    for (auto const& [auraId, aurApp] : target->GetAppliedAuras())
    {
        Aura const* aura = aurApp->GetBase();
        SpellInfo const* auraInfo = aura->GetSpellInfo();
        if (aura->GetCasterGUID() == caster->GetGUID() && auraInfo->SpellName[0] && disease->SpellName[0] &&
            !strcmp(auraInfo->SpellName[0], disease->SpellName[0]))
            return true;
    }
    return false;
}

// -43265, 52212 - Death and Decay
class spell_dk_death_and_decay : public SpellScript
'@
Edit-Core $file $anchor $replacement 'the Death and Decay script header'

$anchor = @'
        // Xinef: include AOE damage reducing auras
        if (target)
            damage = target->CalculateAOEDamageReduction(damage, GetSpellInfo()->SchoolMask, false);

        SetHitDamage(damage);
    }

'@
$replacement = @'
        // Xinef: include AOE damage reducing auras
        if (target)
            damage = target->CalculateAOEDamageReduction(damage, GetSpellInfo()->SchoolMask, false);

        SetHitDamage(damage);

        // Wildcard (patch C2): Death and Decay gives each enemy it hits the caster's missing diseases
        static bool const infects = sConfigMgr->GetOption<bool>("Wildcard.DeathAndDecayInfects", true);
        if (infects && target && target->IsAlive() && caster->IsControlledByPlayer() && caster->IsValidAttackTarget(target))
        {
            for (uint32 diseaseId : { uint32(SPELL_DK_BLOOD_PLAGUE), uint32(SPELL_DK_FROST_FEVER) })
            {
                SpellInfo const* diseaseInfo = sSpellMgr->GetSpellInfo(diseaseId);
                if (diseaseInfo && !HasWildcardDiseaseNamed(target, caster, diseaseInfo) && !target->IsImmunedToSpell(diseaseInfo, caster))
                    caster->CastSpell(target, diseaseId, true);
            }
        }
    }

'@
Edit-Core $file $anchor $replacement 'the damage recalculation in spell_dk_death_and_decay'

$anchor = @'
            // Frost Fever
            if (target->GetAura(SPELL_DK_FROST_FEVER, caster->GetGUID()))
                caster->CastSpell(hitUnit, SPELL_DK_FROST_FEVER, true);
        }
'@
$replacement = @'
            // Frost Fever
            if (target->GetAura(SPELL_DK_FROST_FEVER, caster->GetGUID()))
                caster->CastSpell(hitUnit, SPELL_DK_FROST_FEVER, true);

            // Wildcard (patch C2): every other disease of the caster's on the target spreads too
            static bool const spreadsAll = sConfigMgr->GetOption<bool>("Wildcard.PestilenceSpreadsAllDiseases", true);
            if (spreadsAll && caster->IsControlledByPlayer())
            {
                std::vector<Aura const*> diseases;
                for (auto const& [auraId, aurApp] : target->GetAppliedAuras())
                {
                    Aura const* disease = aurApp->GetBase();
                    SpellInfo const* diseaseInfo = disease->GetSpellInfo();
                    if (disease->GetCasterGUID() != caster->GetGUID() || !IsWildcardDiseaseDot(diseaseInfo))
                        continue;
                    if (IsWildcardPlagueOrFever(diseaseInfo))
                        continue;
                    if (hitUnit->GetAura(auraId, caster->GetGUID()))
                        continue;
                    diseases.push_back(disease);
                }

                for (Aura const* disease : diseases)
                {
                    Aura* copy = caster->AddAura(disease->GetId(), hitUnit);
                    if (!copy)
                        continue;
                    for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
                        if (AuraEffect* copyEffect = copy->GetEffect(i))
                            if (AuraEffect const* sourceEffect = disease->GetEffect(i))
                                copyEffect->ChangeAmount(sourceEffect->GetAmount());
                }
            }
        }
'@
Edit-Core $file $anchor $replacement 'the spread branch of spell_dk_pestilence'

$anchor = @'
            multiplier = disease_amt * unitTarget->GetDiseasesByCaster(caster->GetGUID(), mode) / 100.0f;
            guid = unitTarget->GetGUID();
'@
$replacement = @'
            multiplier = disease_amt * unitTarget->GetDiseasesByCaster(caster->GetGUID(), mode) / 100.0f;
            guid = unitTarget->GetGUID();

            // Wildcard (patch C2): Scourge Strike extends every disease of the caster's on the target
            static bool const extendsAll = sConfigMgr->GetOption<bool>("Wildcard.ScourgeStrikeExtendsAllDiseases", true);
            if (extendsAll && caster->IsControlledByPlayer())
            {
                bool const glyphed = caster->GetAuraEffectDummy(SPELL_DK_GLYPH_OF_SCOURGE_STRIKE) != nullptr;
                int32 extraCap = 9000;
                if (AuraEffect const* epidemic = caster->GetAuraEffect(SPELL_AURA_ADD_FLAT_MODIFIER, SPELLFAMILY_DEATHKNIGHT, DK_ICON_ID_EPIDEMIC, EFFECT_0))
                    extraCap += epidemic->GetAmount();

                for (auto const& [auraId, aurApp] : unitTarget->GetAppliedAuras())
                {
                    Aura* disease = aurApp->GetBase();
                    SpellInfo const* diseaseInfo = disease->GetSpellInfo();
                    if (disease->GetCasterGUID() != caster->GetGUID() || !IsWildcardDiseaseDot(diseaseInfo))
                        continue;
                    if (glyphed && IsWildcardPlagueOrFever(diseaseInfo))
                        continue;
                    if (disease->GetMaxDuration() <= 0 || disease->GetMaxDuration() >= diseaseInfo->GetMaxDuration() + extraCap)
                        continue;
                    disease->SetDuration(disease->GetDuration() + 3000);
                    disease->SetMaxDuration(disease->GetMaxDuration() + 3000);
                }
            }
'@
Edit-Core $file $anchor $replacement 'the disease count in spell_dk_scourge_strike'
