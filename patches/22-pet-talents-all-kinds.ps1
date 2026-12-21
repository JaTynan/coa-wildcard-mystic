# Pet talents reach every pet kind (James, 2 Dec 2026: "all pets benefit from all pet talents and abilities where
# possible"; pet audit of 2 Dec, fix group 3). The pet-boosting talents Bestial Discipline, Ferocity, Frenzy, Unleashed
# Fury and Demonic Tactics work by changing a pet's passive spell. The client data (SpellAffect.dbc) lists which passives
# each one changes: the beast passive and its copies for tamed demons, undead, elementals and dragonkin, and for Ferocity
# also the warlock demons' crit passive. The core reads that list only when the talent effect has no class mask, and
# these talents have one, so only beasts gained anything. Demonic Tactics is the other way round: ranks 1-3 read the
# list (beasts and tamed kinds) but the list leaves out the warlock demons' crit passive 35695, and ranks 4-5 reach only
# 35695. This patch adds a script that honours the listed passives for these talents only, and adds 35695 for Demonic
# Tactics, so every rank reaches beasts, tamed kinds and warlock demons. Unleashed Fury's list also names the warlock
# demons' damage passives (18727-18730, 30147), so it now raises their damage too. Only the first effect of each talent is widened
# (Unleashed Fury's second effect and Bestial Discipline's Intimidation cost are left as they were).
# Companion SQL: sql/enchants/190-pet-frenzy-crit-only.sql keeps Frenzy's copies on crits only, like the beast passive.
# Setting: Wildcard.PetTalentsAllKinds (1 = on, 0 = stock), read once at the first check after start.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: pet talents reach tamed demons, undead, elementals, dragonkin and warlock demons"

$file = 'core/src/server/coa/AscensionProfessionSpellAffect.cpp'

Edit-Core $file "#include `"DBCStores.h`"`n" "#include `"Config.h`"`n#include `"DBCStores.h`"`n" 'the DBCStores include'

$class = @'
// Wildcard (patch 22): pet talents change every pet kind's passive that SpellAffect.dbc lists for them, although their
// first effect carries a class mask (the core reads the list only for a zero mask). Demonic Tactics also reaches the
// warlock demons' crit passive 35695. Only the talent's first effect is widened. Wildcard.PetTalentsAllKinds = 0: stock.
class wcme_pet_talents_all_kinds : public GlobalScript
{
public:
    wcme_pet_talents_all_kinds()
        : GlobalScript("wcme_pet_talents_all_kinds", {GLOBALHOOK_ON_IS_AFFECTED_BY_SPELL_MOD_CHECK}) { }

    bool OnIsAffectedBySpellModCheck(SpellInfo const* affectSpell, SpellInfo const* checkSpell,
        SpellModifier const* mod) override
    {
        static std::unordered_set<uint32> const talents = {
            19590, 19592,                       // Bestial Discipline
            19598, 19599, 19600,                // Ferocity
            19621, 19622, 19623,                // Frenzy
            19616, 19617, 19618, 19619, 19620,  // Unleashed Fury
            30242, 30245, 30246, 30247, 30248,  // Demonic Tactics
            919616, 930242,                     // the Mystic Enchant copies of Unleashed Fury and Demonic Tactics (3 Dec)
            1319602};                           // the Mystic Enchant copy of Ferocity (21 Dec, review batch 62)
        if (!mod || !talents.count(affectSpell->Id))
            return true;
        static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
        SpellEffectInfo const& first = affectSpell->Effects[EFFECT_0];
        if (!enabled || first.ApplyAuraName != SPELL_AURA_ADD_FLAT_MODIFIER || mod->type != SPELLMOD_FLAT ||
            int32(mod->op) != first.MiscValue || mod->mask != first.SpellClassMask)
            return true;
        static std::unordered_set<uint64> const pairs = []
        {
            std::unordered_set<uint64> result;
            for (SpellAffectEntry const* entry : sSpellAffectStore)
                if (talents.count(entry->ModifierSpellID) && entry->AffectedSpellID > 0)
                    result.insert(PairKey(entry->ModifierSpellID, uint32(entry->AffectedSpellID)));
            for (uint32 rank : {30242u, 30245u, 30246u, 30247u, 30248u})
                result.insert(PairKey(rank, 35695)); // Demonic Tactics -> warlock demons' crit passive
            // The enchant copies reach what their stock talent reaches (3 Dec: their own SpellAffect rows name the
            // beast passive only, or nothing).
            std::vector<std::pair<uint32, uint32>> const copies = {{919616, 19616}, {930242, 30242}, {1319602, 19598}};
            std::unordered_set<uint64> extra;
            for (auto const& [copy, stock] : copies)
                for (uint64 key : result)
                    if (uint32(key >> 32) == stock)
                        extra.insert(PairKey(copy, uint32(key & 0xFFFFFFFF)));
            result.insert(extra.begin(), extra.end());
            return result;
        }();
        return !pairs.count(PairKey(affectSpell->Id, checkSpell->Id)); // false = this passive is affected
    }
};

class ascension_khazgoroths_blessing : public AllSpellScript

'@
Edit-Core $file "class ascension_khazgoroths_blessing : public AllSpellScript`n" $class 'the Khazgoroth''s Blessing class'

Edit-Core $file "    new ascension_khazgoroths_blessing();`n" "    new ascension_khazgoroths_blessing();`n    new wcme_pet_talents_all_kinds(); // Wildcard (patch 22)`n" 'the Khazgoroth''s Blessing registration'
