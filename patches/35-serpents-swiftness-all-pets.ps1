# Serpent's Swiftness hastes every tamed pet (James, 3 Dec 2026: "Widen the serpents swiftness for all pets"; pet
# audit). The talent's second effect raises the pet's attack speed by changing the beast pet passive "Tamed Pet Passive
# 10" (34675) through a class mask. Undead, demon, treant, mechanical, elemental and dragonkin tames have their own copy
# of that passive with no class mask, so they gained nothing. This script makes the second effect of every copy of
# Serpent's Swiftness (stock 34466-34470, and CoA's 934466-934470, 1134466-1134470, 1209869-1209873, 1234466-1234470)
# also change those copies (80249, 80267, 93548, 93600, 93679, 104492, 106934, 109382). The owner's own haste (first
# effect) is unchanged. Setting: Wildcard.PetTalentsAllKinds, the same switch as patch 22 (0 = stock).
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Serpent's Swiftness hastes every tamed pet kind"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Serpent's Swiftness (patch 35): the talent's pet haste (second effect) also changes the tamed undead, demon, treant,
// mechanical, elemental and dragonkin copies of the beast pet passive it names by class mask (34675).
class wcme_serpents_swiftness_all_pets : public GlobalScript
{
public:
    wcme_serpents_swiftness_all_pets()
        : GlobalScript("wcme_serpents_swiftness_all_pets", {GLOBALHOOK_ON_IS_AFFECTED_BY_SPELL_MOD_CHECK}) { }

    bool OnIsAffectedBySpellModCheck(SpellInfo const* affectSpell, SpellInfo const* checkSpell,
        SpellModifier const* mod) override
    {
        static std::unordered_set<uint32> const talents = { 34466, 34467, 34468, 34469, 34470, 934466, 934467, 934468,
            934469, 934470, 1134466, 1134467, 1134468, 1134469, 1134470, 1209869, 1209870, 1209871, 1209872, 1209873,
            1234466, 1234467, 1234468, 1234469, 1234470 };
        static std::unordered_set<uint32> const passives = { 80249, 80267, 93548, 93600, 93679, 104492, 106934,
            109382 };
        if (!mod || !affectSpell || !checkSpell || !talents.count(affectSpell->Id) || !passives.count(checkSpell->Id))
            return true;
        static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
        SpellEffectInfo const& second = affectSpell->Effects[EFFECT_1];
        if (!enabled || second.ApplyAuraName != SPELL_AURA_ADD_FLAT_MODIFIER || int32(mod->op) != second.MiscValue ||
            mod->mask != second.SpellClassMask)
            return true;
        return false; // affected
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_serpents_swiftness_all_pets(); // patch 35

'@ 'the start of AddSC_WcmeEnchantScripts'
