# Death knight and warlock pet talents feed every pet (James, 3 Dec 2026: "the death knight talents should feed any
# pet"; finish widening Unholy Power and Fel Vitality). DK pet audit of 3 Dec:
# - Ravenous Dead and Glyph of the Ghoul raise the share of the owner's stats a pet gets, but only the Raise Dead ghoul
#   read them (spell_dk_pet_scaling). Now hunter-style pets (tames, a Hero's tamed demons, undead, elementals and
#   dragonkin: spell_hun_generic_scaling, stamina and attack power), warlock demons (stamina) and the water elemental
#   (stamina) get a boost relative to their own share: rank 3 Ravenous Dead +60% of it, the glyph +40% of it (the
#   ghoul gets the glyph as 40 flat points). The boosts multiply: all three on a tame take its stamina share 45 -> 131%.
# - Fel Vitality raised only warlock demons' stamina (through their own passives). Tames have no such passive, so it now
#   raises their stamina share by the talent's amount too (rank 3: +30% of the share).
# - Unholy Power raised only warlock demons' melee damage (their passives). It now raises the damage passive of every
#   tamed kind too, as Unleashed Fury does (patch 22). Like Unleashed Fury it also reaches that passive's second effect
#   (damage over time).
# - Death Pact: ranks 2 and 3 had no script (sql/enchants/210-death-pact-ranks.sql binds it) and kept the "not the
#   caster" rule rank 1 loses; and it could sacrifice only an undead pet. Now every rank prefers your own undead
#   (the Raise Dead ghoul) and, with none in range, takes any pet of your own. Bots keep the stock rule (undead only), so
#   their rotation never sacrifices a tamed pet or demon for the heal.
# - Night of the Dead: the ghoul's area damage reduction (62137, 90%) was overwritten with the talent's third effect,
#   which on this server is +1/+2% damage, leaving the ghoul with 1-2% reduction instead of 90%. It now keeps the 90%
#   (James, 3 Dec: go ahead without an in-game read). Always on: it removes a fault, not a feature.
# Setting: Wildcard.PetTalentsAllKinds (1 = on, 0 = stock), the same as patch 22, read once.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: death knight and warlock pet talents feed every pet"

$spells = 'core/src/server/scripts/Spells'

# The shared helper, a header of our own next to the scripts that include it.
$header = @'
// Wildcard (patch 38): the death knight's Ravenous Dead and Glyph of the Ghoul raise any permanent pet's share of its
// owner's stats, relative to that share; Fel Vitality raises a pet's stamina share when the pet
// has no passive of its own for it. Wildcard.PetTalentsAllKinds = 0: stock.
#ifndef WCME_PET_SHARES_H
#define WCME_PET_SHARES_H

#include "Config.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "Unit.h"
#include "Util.h"

inline void WcmePetShareBonus(Unit const* owner, int32& modifier, bool felVitality)
{
    static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
    if (!enabled || !owner)
        return;
    // Ravenous Dead: found as spell_dk_pet_scaling finds it; its second effect is the share boost (20/40/60).
    if (AuraEffect const* ravenous = owner->GetAuraEffect(SPELL_AURA_MOD_TOTAL_STAT_PERCENTAGE, SPELLFAMILY_DEATHKNIGHT,
        3010, 0))
        AddPct(modifier, ravenous->GetSpellInfo()->Effects[EFFECT_1].CalcValue());
    if (AuraEffect const* glyph = owner->GetAuraEffectOfRankedSpellOrTwin(58686, EFFECT_0)) // Glyph of the Ghoul
        AddPct(modifier, glyph->GetAmount());
    if (felVitality)
        if (AuraEffect const* vitality = owner->GetAuraEffectOfRankedSpellOrTwin(18731, EFFECT_0)) // Fel Vitality
            AddPct(modifier, vitality->GetAmount());
}

#endif

'@
Set-Content "$spells/WcmePetShares.h" $header.Replace("`r`n", "`n") -NoNewline

# Hunter-style pets: stamina (with Fel Vitality) and attack power.
$file = "$spells/spell_hunter.cpp"
Edit-Core $file "#include `"SpellScriptLoader.h`"`n" "#include `"SpellScriptLoader.h`"`n#include `"WcmePetShares.h`"`n" 'the SpellScriptLoader include of spell_hunter.cpp'
Edit-Core $file "                AddPct(modifier, wildHuntEff->GetAmount());`n`n            amount = CalculatePct(std::max<int32>(0, owner->GetStat(Stats(" `
    "                AddPct(modifier, wildHuntEff->GetAmount());`n            WcmePetShareBonus(owner, modifier, true); // Wildcard (patch 38)`n`n            amount = CalculatePct(std::max<int32>(0, owner->GetStat(Stats(" `
    'the stamina share in spell_hun_generic_scaling'
Edit-Core $file "            float ownerAP = owner->GetTotalAttackPowerValue(RANGED_ATTACK);`n            if (owner->getClass() == CLASS_HERO) // Wildcard (patch 34): a Hero's pet uses the higher" `
    "            WcmePetShareBonus(owner, modifier, false); // Wildcard (patch 38)`n            float ownerAP = owner->GetTotalAttackPowerValue(RANGED_ATTACK);`n            if (owner->getClass() == CLASS_HERO) // Wildcard (patch 34): a Hero's pet uses the higher" `
    'the attack power share in spell_hun_generic_scaling (after patch 34)'

# Warlock demons: stamina only (Fel Vitality already reaches them through their passives).
$file = "$spells/spell_warlock.cpp"
Edit-Core $file "#include `"SpellScriptLoader.h`"`n" "#include `"SpellScriptLoader.h`"`n#include `"WcmePetShares.h`"`n" 'the SpellScriptLoader include of spell_warlock.cpp'
Edit-Core $file "        // by default warlock pet inherits 75% of stamina and 30% of intellect`n        if (Unit* owner = GetUnitOwner()->GetOwner())`n        {`n            Stats stat = Stats(aurEff->GetSpellInfo()->Effects[aurEff->GetEffIndex()].MiscValue);`n            int32 modifier = stat == STAT_STAMINA ? 75 : 30;`n" `
    "        // by default warlock pet inherits 75% of stamina and 30% of intellect`n        if (Unit* owner = GetUnitOwner()->GetOwner())`n        {`n            Stats stat = Stats(aurEff->GetSpellInfo()->Effects[aurEff->GetEffIndex()].MiscValue);`n            int32 modifier = stat == STAT_STAMINA ? 75 : 30;`n            if (stat == STAT_STAMINA)`n                WcmePetShareBonus(owner, modifier, false); // Wildcard (patch 38)`n" `
    'the stamina share in spell_warl_generic_scaling'

# Water elemental: stamina.
$file = "$spells/spell_mage.cpp"
Edit-Core $file "#include `"SpellScriptLoader.h`"`n" "#include `"SpellScriptLoader.h`"`n#include `"WcmePetShares.h`"`n" 'the SpellScriptLoader include of spell_mage.cpp'
Edit-Core $file "            amount = CalculatePct(std::max<int32>(0, owner->GetStat(stat)), 30);`n" `
    "            int32 modifier = 30;`n            if (stat == STAT_STAMINA)`n                WcmePetShareBonus(owner, modifier, false); // Wildcard (patch 38)`n            amount = CalculatePct(std::max<int32>(0, owner->GetStat(stat)), modifier);`n" `
    'the stat share in the mage pet scaling'

# Unholy Power reaches every tamed kind's damage passive.
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Wildcard (patch 38): Unholy Power (warlock) raises the damage passive of every tamed kind, as it does the warlock
// demons'. The tamed passives are not in its class mask and SpellAffect.dbc lists none for it, so the check is here.
class wcme_unholy_power_all_pets : public GlobalScript
{
public:
    wcme_unholy_power_all_pets()
        : GlobalScript("wcme_unholy_power_all_pets", {GLOBALHOOK_ON_IS_AFFECTED_BY_SPELL_MOD_CHECK}) { }

    bool OnIsAffectedBySpellModCheck(SpellInfo const* affectSpell, SpellInfo const* checkSpell,
        SpellModifier const* mod) override
    {
        static std::unordered_set<uint32> const talents = { // Unholy Power: stock ranks and CoA's copies
            18769, 18770, 18771, 18772, 18773, 918769, 918770, 918771, 918772, 918773,
            1118769, 1118770, 1118771, 1118772, 1118773, 1209458, 1209459, 1209460, 1209461, 1209462,
            1218769, 1218770, 1218771, 1218772, 1218773, 1318773};
        static std::unordered_set<uint32> const passives = {
            8875, 1108875,                                                  // beast, and CoA's copy
            80247, 80265, 93546, 93598, 93677, 104490, 106932, 109380};     // tamed demon, undead, elemental, dragonkin
        if (!mod || !talents.count(affectSpell->Id) || !passives.count(checkSpell->Id))
            return true;
        static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
        SpellEffectInfo const& first = affectSpell->Effects[EFFECT_0];
        if (!enabled || first.ApplyAuraName != SPELL_AURA_ADD_FLAT_MODIFIER || mod->type != SPELLMOD_FLAT ||
            int32(mod->op) != first.MiscValue || mod->mask != first.SpellClassMask)
            return true;
        return false; // affected
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_unholy_power_all_pets(); // patch 38

'@ 'the start of AddSC_WcmeEnchantScripts'

# Death Pact: every rank may hit the caster's own pet, and any own pet (not just undead) may be sacrificed.
Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' "    ApplySpellFix({ 48743 }, [](SpellInfo* spellInfo)`n" `
    "    ApplySpellFix({ 48743, 48843, 48844 }, [](SpellInfo* spellInfo) // Wildcard (patch 38): every rank`n" 'the Death Pact spell fix'
$file = "$spells/spell_dk.cpp"
Edit-Core $file "                            undeadPet->GetCreatureType() == CREATURE_TYPE_UNDEAD &&`n" `
    "                            (undeadPet->GetCreatureType() == CREATURE_TYPE_UNDEAD || (undeadPet->IsPet() && !player->IsBot())) && // Wildcard (patch 38): bots keep stock`n" `
    'the Death Pact cast check'
Edit-Core $file "        targetList.clear();`n        if (target)`n" @'
        Player const* wcmePlayer = GetCaster()->ToPlayer();
        if (!target && wcmePlayer && !wcmePlayer->IsBot()) // Wildcard (patch 38): no undead of yours in range, so any pet of yours (not for bots)
            for (WorldObject* object : targetList)
                if (Unit* unit = object->ToUnit(); unit && unit->GetOwnerGUID() == GetCaster()->GetGUID() && unit->IsPet())
                {
                    target = unit;
                    break;
                }

        targetList.clear();
        if (target)

'@ 'the Death Pact target choice'

# Night of the Dead no longer overwrites the ghoul's area damage reduction with an unrelated value.
$nod = "aur->GetEffect(0)->SetAmount(-aurEff->GetSpellInfo()->Effects[EFFECT_2].CalcValue());"
$keep = "{ (void)aurEff; } // Wildcard (patch 38): keep 62137's 90%; this talent's effect 2 is +1/2% damage here"
Edit-Core 'core/src/server/game/Entities/Pet/Pet.cpp' $nod $keep 'the Night of the Dead avoidance in Pet::InitStatsForLevel'
Edit-Core "$spells/spell_dk.cpp" $nod $keep 'the Night of the Dead avoidance in the Raise Ally ghoul script'
