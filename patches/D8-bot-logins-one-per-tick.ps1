# Bot logins one per tick (James, 22 Dec 2026: "throttling or staggering them"). The database answers a batch of bot
# logins almost together, and the world finished all of them in one tick: 45 at about 42 ms each froze it for about
# 2 s, every 40 s, while the bots came online (BotTiming.log and Timing.log, 13-21 Dec).
# A random bot's finished login now waits in a queue, and each world tick completes AiPlayerbot.WildcardLoginsPerTick
# of them. Bots a player adds (alts, .playerbots bot add) do not wait. A queued bot still counts as logging in, so the
# manager sends no new batch before the queue is empty. The queue is used on the world thread only.
# Setting AiPlayerbot.WildcardLoginsPerTick (0 = off, all at once as before), read at server start and on a
# playerbots config reload.
# No anchor comes from another patch. Run by the build from the workspace root. Throws if an anchor is gone. Listed in
# CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: random bots finish logging in a few per tick instead of a whole batch at once"
$src = 'core/modules/mod-playerbots/src'

Edit-Squid "$src/PlayerbotAIConfig.h" '    uint32 randomBotsPerInterval;' @'
    uint32 randomBotsPerInterval;
    // Wildcard (patch D8): random bot logins completed per world tick, 0 = all that are ready.
    uint32 wildcardLoginsPerTick;
'@ 'the randomBotsPerInterval member'

$anchor = '    randomBotsPerInterval = sConfigMgr->GetOption<int32>("AiPlayerbot.RandomBotsPerInterval", 60);'
Edit-Squid "$src/PlayerbotAIConfig.cpp" $anchor ($anchor + @'

    wildcardLoginsPerTick = sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardLoginsPerTick", 0);
'@) 'the RandomBotsPerInterval read'

$anchor = '    static bool HasPendingLogins();'
Edit-Squid "$src/Bot/PlayerbotMgr.h" $anchor ($anchor + @'

    // Wildcard (patch D8): random bot logins whose data is loaded wait here for their tick. World thread only.
    static void WildcardFinishQueuedLogins();
    static void WildcardDropQueuedLogins();
'@) 'the HasPendingLogins declaration'

$mgr = "$src/Bot/PlayerbotMgr.cpp"
Edit-Squid $mgr '#include <cstring>' @'
#include <cstring>
#include <deque>
'@ 'the cstring include'

$anchor = 'void PlayerbotHolder::AddPlayerBot(ObjectGuid playerGuid, uint32 masterAccountId)'
Edit-Squid $mgr $anchor (@'
// Wildcard (patch D8): loaded random bot logins, completed a few per tick.
namespace
{
std::deque<std::shared_ptr<PlayerbotLoginQueryHolder>> wildcardQueuedLogins;
}

void PlayerbotHolder::WildcardFinishQueuedLogins()
{
    uint32 const perTick = sPlayerbotAIConfig.wildcardLoginsPerTick;
    for (uint32 done = 0; !wildcardQueuedLogins.empty() && (!perTick || done < perTick); ++done)
    {
        std::shared_ptr<PlayerbotLoginQueryHolder> const next = std::move(wildcardQueuedLogins.front());
        wildcardQueuedLogins.pop_front();
        RandomPlayerbotMgr::instance().HandlePlayerBotLoginCallback(*next);
    }
}

void PlayerbotHolder::WildcardDropQueuedLogins()
{
    for (auto const& queued : wildcardQueuedLogins)
        botLoading.erase(queued->GetGuid());
    wildcardQueuedLogins.clear();
}


'@ + $anchor) 'the start of PlayerbotHolder::AddPlayerBot'

Edit-Squid $mgr @'
            [](SQLQueryHolderBase const& queryHolder)
            {
                PlayerbotLoginQueryHolder const& holder = static_cast<PlayerbotLoginQueryHolder const&>(queryHolder);
'@ @'
            [loaded = holder](SQLQueryHolderBase const& queryHolder)
            {
                PlayerbotLoginQueryHolder const& holder = static_cast<PlayerbotLoginQueryHolder const&>(queryHolder);
'@ 'the login query callback in AddPlayerBot'

Edit-Squid $mgr @'
                RandomPlayerbotMgr ::instance().HandlePlayerBotLoginCallback(holder);
'@ @'
                if (!masterAccountId && sPlayerbotAIConfig.wildcardLoginsPerTick && !sPlayerbotAIConfig.validationMode)
                {
                    wildcardQueuedLogins.push_back(loaded);
                    return;
                }

                RandomPlayerbotMgr ::instance().HandlePlayerBotLoginCallback(holder);
'@ 'the random bot branch of the login query callback'

$script = "$src/Script/Playerbots.cpp"
$anchor = '        PlayerbotWorldThreadProcessor::instance().Update(diff);'
Edit-Squid $script $anchor (@'
        PlayerbotHolder::WildcardFinishQueuedLogins();  // Wildcard (patch D8)

'@.TrimEnd("`r", "`n") + "`n" + $anchor) 'the world thread processor update in OnUpdate'

$anchor = '        PlayerbotCommandServer::instance().Stop();'
Edit-Squid $script $anchor ($anchor + @'

        PlayerbotHolder::WildcardDropQueuedLogins();  // Wildcard (patch D8)
'@) 'the command server stop in OnShutdown'
