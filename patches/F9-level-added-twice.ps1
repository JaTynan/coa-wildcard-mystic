# Level damage added on top of finished amounts (25 Dec 2026, found by the combat sim). These hits are cast with an amount
# our scripts have worked out in full, and the core still added the spell's own growth per level to it. At level 60:
# - Unleashed Fuego and Unleashed Arctis (302048, 302049; Warden of Demonreach): 427 on top of 20% of the hit.
# - Ice Prism Shatter (990057; Snowblind): 236 on top of your Cone of Cold damage.
# - Spider Bomb Explosion (801982; Build: Spider Bomb and Spider Bomb Factory): it grew by the level of the bomb, and a bomb
#   gets a random level from 1 to 80, so each one added 0 to 310. Build: Spider Bomb adds nothing now, its rank names the
#   base; the Factory's bombs take the explosion's own amount for the player's level (249 at level 60). The Tinker class
#   casts it by its own numbers, so only our cast is corrected.
# - Crusader's Justice (985974): 118 on top of the text's heal, and a roll of up to 24.
# - Blessing of Creation (965479; Blessing of the Divines): 70 mana on top of 5 a level.
# - Eternity's healing wave (986173; Steward of Eternity): 86, already counted in the wave.
# - Toxic Surge (984674): 80. Icicle (830445): 69, already counted. Saber Fangs (984698): 59 a tick, already counted.
#   Elemental Dagger (274670): 40 on top of its share of the hit. Lucifron's Rage from Inferno Barrier (524623): 14.
# No setting. Run by the build from the workspace root, after F6-corrupted-paw-share.ps1. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: no level damage on top of finished amounts"

Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' @'
    ApplySpellFix({ 45297, 45284 }, [](SpellInfo* spellInfo)
    {
'@ @'
    // Wildcard: cast only with an amount that is already complete, so their level adds nothing.
    ApplySpellFix({ 274670, 302048, 302049, 830445, 965479, 984674, 984698, 985974, 990057 }, [](SpellInfo* spellInfo)
    {
        spellInfo->Effects[EFFECT_0].RealPointsPerLevel = 0.0f;
    });

    // Wildcard: Crusader's Justice heals for its text's amount, the client's roll of up to 24 is not added.
    ApplySpellFix({ 985974 }, [](SpellInfo* spellInfo)
    {
        spellInfo->Effects[EFFECT_0].DieSides = 1;
    });

    ApplySpellFix({ 45297, 45284 }, [](SpellInfo* spellInfo)
    {
'@ 'the Lightning Overload corrections'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        int32 const amount = (_base ? _base : explosion->Effects[EFFECT_0].CalcValue()) + // 29 with the roll, or the Build rank's
'@ @'
        int32 const none = explosion->Effects[EFFECT_0].CalcBaseValue(0);
        int32 const added = explosion->Effects[EFFECT_0].CalcValue(me, &none); // the bomb's level, added again by the cast
        int32 const amount = (_base ? _base : explosion->Effects[EFFECT_0].CalcValue(player)) - added + // the player's level, or the Build rank's base
'@ 'the Spider Bomb damage'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        int32 damage = aurEff->GetAmount() + int32(caster->GetStat(STAT_SPIRIT) * WcmeB35A::InfernoSpiritShare);

'@ @'
        int32 damage = aurEff->GetAmount() + int32(caster->GetStat(STAT_SPIRIT) * WcmeB35A::InfernoSpiritShare);
        if (SpellInfo const* rage = sSpellMgr->GetSpellInfo(WcmeB35A::InfernoRetaliation))
        {
            int32 const none = rage->Effects[EFFECT_0].CalcBaseValue(0);
            damage -= rage->Effects[EFFECT_0].CalcValue(GetTarget(), &none); // the level's part, added again by the cast
        }

'@ 'the Inferno Barrier retaliation'

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
            owner->CastCustomSpell(ETERNITY_WAVE, SPELLVALUE_BASE_POINT0, wave->Effects[EFFECT_0].CalcValue(owner) * (100 + 13 * released) / 100, owner, true);
'@ @'
        {
            SpellEffectInfo const& healing = wave->Effects[EFFECT_0];
            int32 const amount = healing.CalcValue(owner) * (100 + 13 * released) / 100;
            int32 const none = healing.CalcBaseValue(0);
            owner->CastCustomSpell(ETERNITY_WAVE, SPELLVALUE_BASE_POINT0, amount - healing.CalcValue(owner, &none), owner, true);
        }
'@ 'Eternity''s healing wave'
