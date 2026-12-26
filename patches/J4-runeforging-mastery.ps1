# Runeforging Mastery (53428) teaches the eight weapon runes its text lists when you reach their level (20), the way
# Tracking Mastery hands out the Track spells (patch 55, wave 2 batch 02). Before, it only taught the Runeforging
# profession. Checked at login, when you gain a level and when you learn a spell; it only adds spells. No setting. Run
# from the workspace root, after patch 55. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Runeforging Mastery teaches the runes it lists"

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache @'
// Tracking Mastery: CoA's draft-mode wording of its tooltip (the one that fits Wildcard's draft) teaches every listed
'@ @'
// Wildcard (patch J4): Runeforging Mastery teaches the runes of its text the same way: Swordshattering, Lichbane,
// Cinderglacier, Spellshattering, Razorice, Fallen Crusader, Stoneskin Gargoyle and Nerubian Carapace.
constexpr uint32 RUNEFORGING_MASTERY = 53428;
constexpr uint8 RUNE_LEVEL = 20;
constexpr std::array<uint32, 8> RUNES = {{ 53323, 53331, 53341, 53342, 53343, 53344, 62158, 70164 }};

void GrantRunes(Player* player)
{
    if (player->GetLevel() < RUNE_LEVEL || !player->HasSpell(RUNEFORGING_MASTERY))
        return;
    for (uint32 rune : RUNES)
        if (!player->HasSpell(rune))
            player->learnSpell(rune);
}

// Tracking Mastery: CoA's draft-mode wording of its tooltip (the one that fits Wildcard's draft) teaches every listed
'@ 'the Tracking Mastery grant'

Edit-Core $cache @'
        WcmeW2b02::TeachEvacuate(player);
        WcmeW2b02::GrantTracks(player);
    }
'@ @'
        WcmeW2b02::TeachEvacuate(player);
        WcmeW2b02::GrantTracks(player);
        WcmeW2b02::GrantRunes(player);
    }
'@ 'the login hook'

Edit-Core $cache @'
    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        WcmeW2b02::GrantTracks(player);
'@ @'
    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        WcmeW2b02::GrantTracks(player);
        WcmeW2b02::GrantRunes(player);
'@ 'the level hook'

Edit-Core $cache @'
        else if (spellId == WcmeW2b02::TRACKING_MASTERY)
            WcmeW2b02::GrantTracks(player);
'@ @'
        else if (spellId == WcmeW2b02::TRACKING_MASTERY)
            WcmeW2b02::GrantTracks(player);
        else if (spellId == WcmeW2b02::RUNEFORGING_MASTERY)
            WcmeW2b02::GrantRunes(player);
'@ 'the learn hook'
