# Verdant Convergence (902122): Earthpulse Agony (902129) deals 70% less. Its script adds 3.75% of attack power and 5.8%
# of spell power a tick, not 12.5% and 19.3%. The flat part, and Sunburst's 35% less, are in client-patch/tuning_rows.py
# (sql/enchants/496-balance-numbers.sql). No setting. Run by the build from the workspace root, after J3 and after the
# enchant scripts are in place. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Verdant Convergence's cut"

$scripts = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $scripts @'
            amount += int32(0.125f * caster->GetTotalAttackPowerValue(BASE_ATTACK) + 0.193f * WcmeSpellPower(caster));
'@ @'
            // Wildcard (patch J6): 70% less, the balance pass of 27 Dec 2026
            amount += int32(0.0375f * caster->GetTotalAttackPowerValue(BASE_ATTACK) + 0.058f * WcmeSpellPower(caster));
'@ "Earthpulse Agony's shares"

Edit-Core $scripts @'
// Earthpulse Agony (902129): each tick adds 12.5% of attack power and 19.3% of spell power, as its tooltip says.
'@ @'
// Earthpulse Agony (902129): each tick adds 3.75% of attack power and 5.8% of spell power, as its tooltip says.
'@ "Earthpulse Agony's description"
