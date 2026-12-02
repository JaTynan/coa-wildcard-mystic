# Fetch Me Their Bones! enchant charges too (James, 3 Dec 2026: "fix the leftover enchant copies of fetch me their
# bones"). Patch 25 made the talent (284454) send the pet to charge on Kill Command (Fetch!, 1587368: 400% of its attack
# damage to the target and enemies near it). The Epic enchant 1587364 promises the same charge for 300% to the target
# only, and nothing cast it. This widens patch 25's script: a holder of the enchant also triggers it, and casts our copy
# 1587371 (Fetch! with the damage on the target alone, 300%; sql/enchants/209-fetch-me-their-bones-enchants.sql). A
# holder of both gets the talent's version. The rest of the enchant fix is data, in file 209.
# Builds on 25-fetch-me-their-bones.ps1 (and so on mystic-enchants-scripts.patch).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 25-fetch-me-their-bones.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Fetch Me Their Bones! enchant makes your pet charge on Kill Command"
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $file "        if (!player || !player->HasAura(284454))`n" @'
        // Patch 37: the enchant (1587364) charges too, for 300% to the target only (1587371).
        bool const wcmeTalent = player && player->HasAura(284454);
        if (!player || (!wcmeTalent && !player->HasAura(1587364)))

'@ "patch 25's talent check in wcme_fetch_me_their_bones"

Edit-Core $file "        pet->CastSpell(target, 1587368, true);`n" @'
        pet->CastSpell(target, wcmeTalent ? 1587368 : 1587371, true);

'@ "patch 25's Fetch! cast in wcme_fetch_me_their_bones"
