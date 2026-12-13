# Who else is on, at login (James, 13 Dec 2026: "it is really hard to know who is logged in when we always appear
# offline to each other"). Two changes, each with its own setting:
# - Wildcard.LoginPlayersOnline: at login a real player gets one line naming the other real players online (bots never
#   counted). A player the viewer could not see in the friends list (an invisible GM above the viewer's level) is
#   left out. At most 15 names, then "and N more".
# - Wildcard.GMsOnFriendsList: GM accounts show online on friends lists like anyone else. Stock AzerothCore always
#   shows a GM account offline there, whatever the GM.* settings say. An invisible GM (.gm visible off) still shows
#   offline to players below the GM's level.
# Both read live (1 on, 0 off): the first at each login, the second at each friends-list update. Run by the build
# from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: players online at login, GMs on friends lists"

$anchor = '    if (!pFriend || pFriend->GetSession()->IsGMAccount())'
Edit-Core 'core/src/server/game/Entities/Player/SocialMgr.cpp' $anchor (
    '    if (!pFriend || (pFriend->GetSession()->IsGMAccount() && !sConfigMgr->GetOption<bool>("Wildcard.GMsOnFriendsList", true)))'
) 'the GM-account offline check in GetFriendInfo'

$file = 'core/src/server/game/Entities/Player/SocialMgr.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
if (-not $text.Contains('#include "Config.h"')) {
    Edit-Core $file '#include "SocialMgr.h"' "#include `"SocialMgr.h`"`n#include `"Config.h`"" 'the SocialMgr.h include'
}

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
$class = @'
// Wildcard (patch D1): the other real players online, named at login.
class wcme_login_players_online : public PlayerScript
{
public:
    wcme_login_players_online() : PlayerScript("wcme_login_players_online", {PLAYERHOOK_ON_LOGIN}) { }

    void OnPlayerLogin(Player* player) override
    {
        if (!player->GetSession() || player->GetSession()->IsBot() ||
            !sConfigMgr->GetOption<bool>("Wildcard.LoginPlayersOnline", true))
            return;
        std::vector<std::string> names;
        for (auto const& entry : sWorldSessionMgr->GetAllSessions())
        {
            WorldSession* session = entry.second;
            Player* other = session ? session->GetPlayer() : nullptr;
            if (!other || other == player || session->IsBot() || !other->IsInWorld() || !other->IsVisibleGloballyFor(player))
                continue;
            names.push_back(other->GetName());
        }
        std::string line;
        if (names.empty())
            line = "|cff00ccffPlayers online:|r only you.";
        else
        {
            std::sort(names.begin(), names.end());
            size_t const shown = std::min<size_t>(names.size(), 15);
            line = "|cff00ccffPlayers online (" + std::to_string(names.size() + 1) + "):|r you";
            for (size_t i = 0; i < shown; ++i)
                line += ", " + names[i];
            if (names.size() > shown)
                line += " and " + std::to_string(names.size() - shown) + " more";
            line += ".";
        }
        ChatHandler(player->GetSession()).SendSysMessage(line);
    }
};

'@
Edit-Core $file $loader ($class + $loader + "    new wcme_login_players_online();`n") 'the AddSC_AscensionAdventurerCache loader'
foreach ($include in @('WorldSessionMgr.h', 'Chat.h', 'Config.h')) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (-not $text.Contains("#include `"$include`"")) {
        $first = [regex]::Match($text, '(?m)^#include .*$').Value
        if (-not $first) { throw "Core changed: AscensionAdventurerCache.cpp has no #include line" }
        Set-Content $file ($text.Replace($first, $first + "`n#include `"$include`"")) -NoNewline
    }
}
