# Two faults the test-server sweep found in Mystic Enchants that already work in game as talents (26 Dec 2026):
# - Blood Drinker (talent 283624, Epic 965389) stopped the server: Bloodthirst with Taste for Blood up healed without
#   naming a spell, and the core reads the spell's number for the combat log. The heal now carries Blood Drinker's own
#   spell; the amount is unchanged.
# - Fire Walk With Me (talent 283296, Epic 952120): its field 411155 names allies in its first target slot only, and
#   the core picks enemies for a field unless the second slot names allies, so it sped up enemies by 50%.
# With this build the scrolls can also roll both Epic versions, which the dud check left out. They are named here and
# not in wcme_enchant_override so that an older build never offers them.
# No setting. Run by the build from the workspace root, after G3. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Blood Drinker's heal, Fire Walk With Me's field"

$scripts = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $scripts @'
                caster->m_Events.AddEventAtOffset([caster, heal]()
                {
                    HealInfo healInfo(caster, caster, heal, nullptr, SPELL_SCHOOL_MASK_NORMAL);
                    caster->HealBySpell(healInfo);
                }, 1ms);
'@ @'
                SpellInfo const* const drinker = sSpellMgr->AssertSpellInfo(caster->HasAura(965389) ? 965389 : 283624);
                caster->m_Events.AddEventAtOffset([caster, heal, drinker]()
                {
                    HealInfo healInfo(caster, caster, heal, drinker, SPELL_SCHOOL_MASK_NORMAL);
                    caster->HealBySpell(healInfo);
                }, 1ms);
'@ 'Blood Drinker''s heal'

Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' @'
    // Wildcard (patch 15): Mystic Enchants that stack to 3 on Ascension but once in Spell.dbc. Read at start.
'@ @'
    // Wildcard (patch G4): Fire Walk With Me's field is for allies
    ApplySpellFix({ 411155 }, [](SpellInfo* spellInfo)
    {
        spellInfo->Effects[EFFECT_1].TargetB = SpellImplicitTargetInfo(TARGET_UNIT_DEST_AREA_ALLY);
    });

    // Wildcard (patch 15): Mystic Enchants that stack to 3 on Ascension but once in Spell.dbc. Read at start.
'@ 'the spell corrections'

Edit-Core 'core/src/server/coa/AscensionMysticEnchant.cpp' @'
    std::unordered_map<uint32, bool> overrides;
    if (!WorldTableExists("wcme_enchant_override"))
'@ @'
    // Wildcard (patch G4): Fire Walk With Me and Blood Drinker, safe only from this build on
    std::unordered_map<uint32, bool> overrides = { { 952120, true }, { 965389, true } };
    if (!WorldTableExists("wcme_enchant_override"))
'@ 'the scroll exceptions'
