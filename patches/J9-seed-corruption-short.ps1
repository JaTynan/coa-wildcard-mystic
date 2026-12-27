# Growing Corruption (talent 283922): the Corruption that Seed of Corruption's explosion leaves lasts 6 sec as well, on
# every enemy, as it already does from Wave of Despair (patch J7), and never shortens one that has longer to go (James,
# 27 Dec, from the final balance pass). The numbers are in docs/balance/rulebook.md. No setting. Run by the build from the workspace
# root, after patch J7. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Growing Corruption's short Corruption from Seed of Corruption"

Edit-Core 'core/src/server/coa/AscensionMysticEnchantScripts.cpp' @'
        // Wildcard (patch J7): Growing Corruption's Corruption from Wave of Despair is a short one
        SpellInfo const* source = eventInfo.GetSpellInfo();
        bool const shortOne = GetId() == 283922 && source &&
            (source->Id == 283182 || source->Id == 283186 || source->Id == 901047 || source->Id == 901054);
'@ @'
        // Wildcard (patches J7 and J9): Growing Corruption's Corruption is a short one
        bool const shortOne = GetId() == 283922;
'@ "which Corruption is short"
