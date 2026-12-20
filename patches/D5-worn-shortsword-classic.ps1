# Worn Shortsword (item 25) needed level 45 (James and friends, 20 Dec 2026). Every new character gets it, and a
# level 1 character could not equip it. The database row is item level 3, requires level 1; mod-coa-content-scaling
# rewrites item templates at start-up, and its generated item profile list tags item 25 as Burning Crusade world
# gear from map 530 (it also drops in the Blood Elf and Draenei starting zones there). With the realm's layout
# (Classic 1-45, Burning Crusade 45-55, Wrath 55-60) that lifts the sword to the bottom of the Burning Crusade band:
# item level 45, requires level 45. It is the only item below item level 45 that the list tags as Burning Crusade
# world gear. This marks it Classic world gear, like the other starting items. Check in game with .coascale item 25.
# Run by the build (step "Apply our patch scripts") from the workspace root. It edits the _scaling checkout: the
# workflow copies that into core/modules/mod-coa-content-scaling only after the scripts have run, so the module is
# not under core/ yet (the pre-flight checks _scaling out at the release's commit too). Throws if the anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Content Scaling changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Worn Shortsword (item 25) is Classic gear for content scaling, so it stays a level 1 item"
Edit-Core '_scaling/src/GeneratedItemProfiles.cpp' `
    '    GeneratedItemSourceProfile{ 25, ContentEra::TBC, ContentTier::WORLD, 530, 0, 0 },' `
    '    GeneratedItemSourceProfile{ 25, ContentEra::Classic, ContentTier::WORLD, 0, 0, 0 },' `
    'the Worn Shortsword (25) item profile'
