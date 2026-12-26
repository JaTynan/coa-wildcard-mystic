# Balance round two, the two amounts that sit in scripts (26 Dec 2026; the rest is sql/enchants/496 and 500):
# - Esoteric Power (1556015): the bonus hit reads its amount from the spell (now 30%) instead of a fixed 15%.
# - Arc Aim of the Mystic Enchant Arc Aim Concentration (979103): 3.6 damage per level instead of 1.8. The talent Arcane
#   Aiming's arrow (284143) keeps 1.8.
# No setting. Run by the build from the workspace root, after G5. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: balance round two (Esoteric Power, Arc Aim)"

$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $enchants @'
                int64 const bonus = value * 15 / 100;
'@ @'
                // Wildcard (patch G6): the share is the enchant's own number.
                int64 const bonus = value * sSpellMgr->AssertSpellInfo(1556015)->Effects[EFFECT_0].CalcValue() / 100;
'@ 'Esoteric Power''s bonus'

Edit-Core $enchants @'
            int32 const bp = int32(level * 1.8f - (level - 1) * arcAim->Effects[EFFECT_0].RealPointsPerLevel);
'@ @'
            // Wildcard (patch G6): twice as much from the enchant as from the talent.
            float const perLevel = GetId() == 979102 ? 3.6f : 1.8f;
            int32 const bp = int32(level * perLevel - (level - 1) * arcAim->Effects[EFFECT_0].RealPointsPerLevel);
'@ 'Arc Aim''s damage'
