# A rolled Wildcard talent came at a random rank, every rank equally likely (AscensionWildcard.cpp, RollLevelEntry), and
# every talent costs the same 1 point whatever its rank. So the right talent often arrived at 1/3 and had to be rolled
# again: a 3-rank talent at full rank took 3 times the rolls on average, a 5-rank talent 5 times (James, 2 December).
# Now the rank is drawn Wildcard.TalentRankRolls times and the highest kept: with 2, full rank is 56% for a 3-rank
# talent (was 33%) and 36% for a 5-rank one (was 20%). 1 = the stock single draw; at most 5. Abilities, slotted cards
# and talents with one rank are unchanged. Read once per roll (rolls are player actions, not every tick); bots roll
# through the same code. Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: a rolled Wildcard talent keeps the best of Wildcard.TalentRankRolls rank draws"
$file = 'core/src/server/coa/AscensionWildcard.cpp'

$anchor = "    std::uint32_t const rank = talent ? random(std::uint32_t(picked->RankSpells.size())) + 1 : 1;`n"
$replacement = @'
    // Wildcard (patch 14): draw a talent's rank Wildcard.TalentRankRolls times and keep the highest (1 = stock).
    std::uint32_t rank = 1;
    if (talent)
    {
        std::uint32_t const ranks = std::uint32_t(picked->RankSpells.size());
        std::uint32_t const draws = std::clamp<std::uint32_t>(
            sConfigMgr->GetOption<uint32>("Wildcard.TalentRankRolls", 2), 1, 5);
        for (std::uint32_t draw = 0; draw < draws; ++draw)
            rank = std::max(rank, random(ranks) + 1);
    }

'@
Edit-Core $file $anchor $replacement 'the talent rank draw in RollLevelEntry'
