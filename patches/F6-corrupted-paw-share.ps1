# Corrupted Bear Form's extra Shadow hit (Corrupted Paw, 271411; 25 Dec 2026) deals the 25% of the hit it was scaled to in
# patch 55. The client's 1.2 damage a level was still added on top of that amount: 72 at level 60, about half of what the
# Paw dealt in the combat sim.
# No setting. Run by the build from the workspace root, after F1-bloodthirst-copies-inferno.ps1. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Corrupted Bear Form's extra Shadow hit is 25% of the hit, nothing added by level"

Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' @'
    ApplySpellFix({ 45297, 45284 }, [](SpellInfo* spellInfo)
    {
'@ @'
    // Wildcard: the Paw is a share of the bear's hit, so its level adds nothing.
    ApplySpellFix({ 271411 }, [](SpellInfo* spellInfo)
    {
        spellInfo->Effects[EFFECT_0].RealPointsPerLevel = 0.0f;
    });

    ApplySpellFix({ 45297, 45284 }, [](SpellInfo* spellInfo)
    {
'@ 'the Lightning Overload corrections'
