# Ol' Bloodsurge (Epic 983600) does not work with In Sword We Trust or Gurubashi Berserker, as its text says: with any
# version of either active, no hit gives Bloodsurge. File 499 puts the enchant in the scrolls (26 Dec 2026).
# No setting. Run by the build from the workspace root, after G4. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Ol' Bloodsurge's limits"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
        if (caster->HasAura(983600) && WcmeNamedAny(info, { "Mongoose Bite",
'@.TrimEnd("`r", "`n") @'
        if (caster->HasAura(983600) && !WcmeHasAnyAura(caster, { 979062, 284118, 1586495, 983135, 275914, 1575900 }) &&
            WcmeNamedAny(info, { "Mongoose Bite",
'@.TrimEnd("`r", "`n") 'Ol'' Bloodsurge''s trigger'
