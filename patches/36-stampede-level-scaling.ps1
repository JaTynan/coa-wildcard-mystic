# Stampede's hit scales with level (James, 3 Dec 2026: "Resolve the stampede not scaling with level"; balance review of
# PR #373). The core scales the base damage of the spells in its table AscensionScalingBaseSpells by the caster's (or
# the summon's owner's) level, about x0.5 at 40, x1.0 at 60 and x1.6 at 80. CoA's Reborn Stampede hit (1180065) is in
# the table; the Wildcard one (290065) is not, so it hit for 225 to 259 at every level. Its first effect (the damage) now
# scales the same way, from that base: about 125 at level 40, 240 at 60, 390 at 80 (softer than before below 60).
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Wildcard Stampede's hit scales with level"

Edit-Core 'core/src/server/coa/AscensionScalingBase.cpp' @'
        if (entry == AscensionCompatData::ScalingBaseSpells.end() || entry->Spell != info->Id ||
            !(entry->EffectMask & (1 << index)))
            return;
'@ @'
        // Wildcard (patch 36): the Wildcard Stampede's hit (290065) scales like the Reborn one (1180065).
        bool const wcmeStampede = info->Id == 290065 && index == 0;
        if (!wcmeStampede && (entry == AscensionCompatData::ScalingBaseSpells.end() || entry->Spell != info->Id ||
            !(entry->EffectMask & (1 << index))))
            return;
'@ 'the table check in ascension_scaling_base::ModifySpellEffectBaseValue'
