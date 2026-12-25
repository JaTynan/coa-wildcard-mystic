# Two gaps found beside sql/enchants/491-double-spell-power.sql (25 Dec 2026):
# 1. Desperation (talent 37223, 282063; Epic enchant 81503) worked for spells named Bloodthirst only. The six copies
#    (Flamethirst, Hailthirst, Stormthirst, Duskthirst, Dawnthirst, Manathirst) share Bloodthirst's modifiers and its
#    script, which is bound to nothing else, so the name test goes.
# 2. Inferno's extra Hellfire explosion (1588255) is half of a finished hit, but the caster's and the target's damage
#    bonuses and a critical strike counted on it again. It now does half, like Lightning Overload's copies; the enemy's
#    resistance still applies to it as to any hit.
# No setting. Run by the build from the workspace root, after 55-talent-fixes.ps1. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Desperation with the Bloodthirst copies, Inferno's explosion at half"

$warrior = 'core/src/server/scripts/Spells/spell_warrior.cpp'
foreach ($aura in '81503', '282063') {
    Edit-Core $warrior `
        ('if (GetCaster()->HasAura(' + $aura + ') && std::strcmp(GetSpellInfo()->SpellName[0], "Bloodthirst") == 0)') `
        ('if (GetCaster()->HasAura(' + $aura + '))') `
        "the name test for Desperation $aura"
}

Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' `
    'if (spellProto->Id == 45284 || spellProto->Id == 45297)' `
    'if (spellProto->Id == 45284 || spellProto->Id == 45297 || spellProto->Id == 1588255) // and Inferno''s explosion' `
    'the Lightning Overload test in Unit::SpellDamageBonusDone'

Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' @'
    ApplySpellFix({ 45297, 45284 }, [](SpellInfo* spellInfo)
    {
'@ @'
    // Wildcard: Inferno's explosion is half of a finished Hellfire hit, nothing is added to it or rolled on it.
    ApplySpellFix({ 1588255 }, [](SpellInfo* spellInfo)
    {
        spellInfo->Effects[EFFECT_0].RealPointsPerLevel = 0.0f;
        spellInfo->Effects[EFFECT_0].DieSides = 1;
        spellInfo->AscensionInheritsResolvedAmount = true;
        spellInfo->AscensionInheritsPowerScaling = true;
        spellInfo->AttributesEx2 |= SPELL_ATTR2_CANT_CRIT;
    });

    ApplySpellFix({ 45297, 45284 }, [](SpellInfo* spellInfo)
    {
'@ 'the Lightning Overload corrections'
