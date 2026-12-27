# Compound Shot (984925, and 1574987 of the later version) adds 20% of ranged attack power to its weapon damage, as its
# text says. spell_bonus_data does not reach weapon attacks, so the share is added beside the one of Big Game Shot
# (patch J3). No setting. Run by the build from the workspace root, after J3. Throws if an anchor is gone. Listed in
# CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Compound Shot's share of ranged attack power"

Edit-Core 'core/src/server/game/Spells/SpellEffects.cpp' @'
    // Wildcard (patch J3): the Big Game Shot any hero can roll (284517 and ranks) adds 15% of attack and spell power.
'@ @'
    // Wildcard (patch J9): Compound Shot (984925, 1574987) adds 20% of ranged attack power.
    if (m_spellInfo->Id == 984925 || m_spellInfo->Id == 1574987)
        spell_bonus += int32(m_caster->GetTotalAttackPowerValue(RANGED_ATTACK) * 0.2f);
    // Wildcard (patch J3): the Big Game Shot any hero can roll (284517 and ranks) adds 15% of attack and spell power.
'@ "the share of Big Game Shot"
