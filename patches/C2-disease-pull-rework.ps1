# A disease Death Knight needed three global cooldowns to infect a pack (James, 12 Dec 2026): Icy Touch, Plague Strike,
# then Pestilence, before Death and Decay; dungeon packs died first. James: new mechanics go on Mystic Enchants; making
# an ability work with every disease (Wildcard compatibility) may change the base ability. So:
# - Blighted Earth, a new Epic Mystic Enchant (9990075, client-patch/custom_spells.py and custom_cards.py): while it is
#   on, each time Death and Decay's damage (stock 52212 or CoA's 1152212; new script spell_wcme_blighted_earth, bound
#   in sql/enchants/150-custom-spells.sql) hits an enemy, that enemy gets the caster's Blood Plague and Frost Fever if
#   it lacks them. A disease already there is left alone (copies under other
#   ids count, matched by name), so a tick never refreshes one; immune enemies are skipped.
# - Pestilence spreads all diseases (compatibility): besides Blood Plague and Frost Fever, every other disease
#   damage-over-time aura the caster has on the main target (dispel type Disease with a periodic damage or leech
#   effect, such as Plague Swarm or Lichplague; Unholy Blight is not a disease in the data; never bleeds or Magic
#   DoTs) is copied to each nearby enemy that lacks it, at the same tick amount, with a fresh duration. Player-controlled casters only. Setting Wildcard.PestilenceSpreadsAllDiseases.
#   Blood Plague and Frost Fever spread under the id they have, the CoA and glyph copies included (review batch 133).
# - Glyph of Scourge Strike extends all diseases (compatibility): the glyph's +3 s per Scourge Strike, up to 9 s (plus
#   Epidemic) over the normal duration, now covers every disease damage-over-time aura of the caster's on the target,
#   each once, not only Blood Plague and Frost Fever. Setting Wildcard.GlyphOfScourgeStrikeAllDiseases. Its Mystic
#   Enchant copy (118595) reaches the stock glyph through sql/enchants/312-glyph-of-scourge-strike.sql.
# Settings: 1 = on, 0 = stock, read once. Run by the build from the workspace root, after patch 38 (which also edits
# spell_dk.cpp, elsewhere). Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: disease pull rework (Blighted Earth card, Pestilence spreads and Glyph of Scourge Strike extends all diseases)"

$file = 'core/src/server/scripts/Spells/spell_dk.cpp'

Edit-Core $file "#include `"AreaDefines.h`"`n" "#include `"AreaDefines.h`"`n#include `"Config.h`"`n#include <cstring>`n#include <set>`n#include <vector>`n" 'the AreaDefines include of spell_dk.cpp'

$anchor = @'
// -43265, 52212 - Death and Decay
class spell_dk_death_and_decay : public SpellScript
'@
$replacement = @'
// Wildcard (patch C2): the Blighted Earth Mystic Enchant (client-patch/custom_spells.py)
constexpr uint32 WILDCARD_SPELL_BLIGHTED_EARTH = 9990075;

// Wildcard (patch C2): a disease damage-over-time aura that Pestilence spreads and Glyph of Scourge Strike extends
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

// Wildcard (patch C2): 52212, 1152212 - Death and Decay's damage: with the Blighted Earth card, each enemy it hits gets
// the caster's missing Blood Plague and Frost Fever (bound in sql/enchants/150-custom-spells.sql)
class spell_wcme_blighted_earth : public SpellScript
{
    PrepareSpellScript(spell_wcme_blighted_earth);

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !caster->HasAura(WILDCARD_SPELL_BLIGHTED_EARTH) || !target->IsAlive() ||
            !caster->IsControlledByPlayer() || !caster->IsValidAttackTarget(target))
            return;

        for (uint32 diseaseId : { uint32(SPELL_DK_BLOOD_PLAGUE), uint32(SPELL_DK_FROST_FEVER) })
        {
            SpellInfo const* diseaseInfo = sSpellMgr->GetSpellInfo(diseaseId);
            if (diseaseInfo && !HasWildcardDiseaseNamed(target, caster, diseaseInfo) && !target->IsImmunedToSpell(diseaseInfo, caster))
                caster->CastSpell(target, diseaseId, true);
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_blighted_earth::HandleAfterHit);
    }
};

// -43265, 52212 - Death and Decay
class spell_dk_death_and_decay : public SpellScript
'@
Edit-Core $file $anchor $replacement 'the Death and Decay script header'

Edit-Core $file "    RegisterSpellAndAuraScriptPair(spell_dk_death_and_decay, spell_dk_death_and_decay_aura);`n" "    RegisterSpellAndAuraScriptPair(spell_dk_death_and_decay, spell_dk_death_and_decay_aura);`n    RegisterSpellScript(spell_wcme_blighted_earth);`n" 'the Death and Decay script registration'

$anchor = @'
            // Frost Fever
            if (target->GetAura(SPELL_DK_FROST_FEVER, caster->GetGUID()))
                caster->CastSpell(hitUnit, SPELL_DK_FROST_FEVER, true);
        }
'@
$replacement = @'
            // Frost Fever, under the id it has (the CoA copy stays the CoA copy)
            Aura const* fever = target->GetAura(SPELL_DK_FROST_FEVER, caster->GetGUID());
            if (fever)
                caster->CastSpell(hitUnit, fever->GetId(), true);

            // Wildcard (patch C2): every other disease of the caster's on the target spreads too
            static bool const spreadsAll = sConfigMgr->GetOption<bool>("Wildcard.PestilenceSpreadsAllDiseases", true);
            if (spreadsAll && caster->IsControlledByPlayer())
            {
                Aura const* plague = target->GetAuraOfRankedSpell(SPELL_DK_BLOOD_PLAGUE, caster->GetGUID());
                std::vector<Aura const*> diseases;
                for (auto const& [auraId, aurApp] : target->GetAppliedAuras())
                {
                    Aura const* disease = aurApp->GetBase();
                    SpellInfo const* diseaseInfo = disease->GetSpellInfo();
                    if (disease->GetCasterGUID() != caster->GetGUID() || !IsWildcardDiseaseDot(diseaseInfo))
                        continue;
                    // the two spread above; another copy of them only where the enemy has none of that name
                    if (IsWildcardPlagueOrFever(diseaseInfo) && (disease == plague || disease == fever ||
                        HasWildcardDiseaseNamed(hitUnit, caster, diseaseInfo)))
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
        Unit::AuraEffectList const& mPeriodic = target->GetAuraEffectsByType(SPELL_AURA_PERIODIC_DAMAGE);
        for (Unit::AuraEffectList::const_iterator i = mPeriodic.begin(); i != mPeriodic.end(); ++i)
        {
            AuraEffect const* aurEff = *i;
            SpellInfo const* spellInfo = aurEff->GetSpellInfo();
            // Search Blood Plague and Frost Fever on target
            if (spellInfo->SpellFamilyName == SPELLFAMILY_DEATHKNIGHT && (spellInfo->SpellFamilyFlags[2] & 0x2) &&
                aurEff->GetCasterGUID() == caster->GetGUID())
            {
'@
$replacement = @'
        // Wildcard (patch C2): the glyph extends every disease damage-over-time aura of the caster's, once each
        static bool const allDiseases = sConfigMgr->GetOption<bool>("Wildcard.GlyphOfScourgeStrikeAllDiseases", true);
        std::set<Aura const*> extended;
        std::vector<AuraEffect const*> periodic;
        for (AuraType type : { SPELL_AURA_PERIODIC_DAMAGE, SPELL_AURA_PERIODIC_LEECH, SPELL_AURA_PERIODIC_DAMAGE_PERCENT })
            for (AuraEffect const* effect : target->GetAuraEffectsByType(type))
                periodic.push_back(effect);
        for (std::vector<AuraEffect const*>::const_iterator i = periodic.begin(); i != periodic.end(); ++i)
        {
            AuraEffect const* aurEff = *i;
            SpellInfo const* spellInfo = aurEff->GetSpellInfo();
            bool const plagueOrFever = spellInfo->SpellFamilyName == SPELLFAMILY_DEATHKNIGHT && (spellInfo->SpellFamilyFlags[2] & 0x2);
            if ((plagueOrFever || (allDiseases && IsWildcardDiseaseDot(spellInfo))) &&
                aurEff->GetCasterGUID() == caster->GetGUID() && extended.insert(aurEff->GetBase()).second)
            {
'@
Edit-Core $file $anchor $replacement 'the disease search in spell_dk_glyph_of_scourge_strike_script'
