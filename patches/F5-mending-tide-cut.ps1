# Mending Tide (talent 36577, 272657, and Mystic Enchant 1692593; 25 Dec 2026): its heal (Mending Tides, 272661) gives
# 60% less. James's call: the combat sim had Restoration Shaman about 40% above the other healers, a third of its group
# healing from this talent. The spell and attack power share is cut in sql/enchants/367-review-batch49.sql, the tooltip in
# client-patch/spell_texts.py. The Legendary enchants of the same name, 965309 (heal 944826) and the Reborn 1570865 (heal
# 1570867), have their own heals and keep their strength.
# No setting. Run by the build from the workspace root, after 55-talent-fixes.ps1. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Mending Tide heals for 60% less"

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        if (info->Id == WcmeB49N::MendingTidesHeal)
            info->MaxAffectedTargets = 0;
'@ @'
        if (info->Id == WcmeB49N::MendingTidesHeal)
        {
            info->MaxAffectedTargets = 0;
            // 40% of the client's 64 to 73, plus 3.16 a level above 20.
            info->Effects[EFFECT_0].BasePoints = 25;
            info->Effects[EFFECT_0].DieSides = 4;
            info->Effects[EFFECT_0].RealPointsPerLevel = 1.264f;
        }
'@ 'the Mending Tides heal in wcme_b49n_spell_data'
