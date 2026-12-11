# Bot rebuild experiments (James, 11 Dec 2026, thread "Make bot rebuilds cheap"): a level-bracket rebuild of a
# Wildcard bot costs about 0.57 s on the world thread, and the pooled build and gear (patch 21) cover only 35 ms of
# it. James chose to queue experiments, each behind its own switch, to be tried one at a time once patch 21's step
# timing (Rebuilds.log "steps ms") shows where the time goes. Both are off by default; with both off nothing changes
# except the log line.
#   AiPlayerbot.WildcardRebuildSkipSteps: a comma list of rebuild steps a bracket-check rebuild of an existing random
#   Wildcard bot (not a new one: its old level above 1) leaves out; logins, commands and recruits rebuild in full. Names: Quests, Reputation, Spells3, Mounts, Bags, Ammo, Food,
#   Potions, Reagents, Keys, Enchants, Consumable, Glyphs, Guilds, Arenas (exact case; a wrong name skips nothing and
#   the log says "skipped: none"). Empty = off. Read at each rebuild. Careful:
#   the rebuild's reset empties the bags (ClearInventory) and gives new gear, so skipping Bags, Ammo, Food, Potions,
#   Reagents, Keys or Consumable leaves the bot without them, skipping Enchants leaves its new gear bare, and skipping
#   Quests leaves a 60+ bot without attunements (the reset wipes quest status). Reputation, Arenas, Spells3 and Glyphs
#   keep what the bot had (a first move to 70+ misses the heroic-key standings; a guilded bot skipping Guilds loses
#   its tabard); Mounts keeps the mount spells (riding skill not checked).
#   AiPlayerbot.WildcardRebuildMaxTickMs: the bracket check's queue (RandomBotLevelMgr, every
#   LevelBrackets.CheckFlaggedFrequency seconds) rebuilds only when the last world tick and the average of the last
#   500 were both at or under this many ms; otherwise the queued bots wait for the next try and Rebuilds.log notes
#   the wait (at most once a minute). Set it above the server's normal average tick, or bracket moves stop. 0 = off.
# The Rebuilds.log line also says why a bot was rebuilt ("bracket" for the bracket check, "level reset" for
# ResetBotLevel, "other" for anything else:
# a login, the periodic re-roll, a command, a recruit or dungeon-clear provisioning) and which steps it skipped, so each switch's effect can be read from the log alone.
# Needs patch 21 (anchors on its step timing in PlayerbotFactory::Randomize). Run by the build from the workspace
# root. Throws if an anchor is gone. Listed in CHANGES.md; settings in server-settings.txt (both off).
$ErrorActionPreference = 'Stop'

function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed (or 21-bot-build-pool.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bot rebuild experiments (AiPlayerbot.WildcardRebuildSkipSteps, AiPlayerbot.WildcardRebuildMaxTickMs)"
$src = 'core/modules/mod-playerbots/src'
$factoryHeader = "$src/Bot/Factory/PlayerbotFactory.h"
$factory = "$src/Bot/Factory/PlayerbotFactory.cpp"
$levelMgr = "$src/Bot/RandomBotLevelMgr.cpp"

# 1. Why a bot is rebuilt, for the log.
Edit-Squid $factoryHeader @'
class PlayerbotFactory
{
'@ @'
// Wildcard (patch B3): why the current rebuild runs, for Rebuilds.log; null means any other caller.
inline thread_local char const* WildcardRebuildReason = nullptr;

class PlayerbotFactory
{
'@ 'the PlayerbotFactory class in PlayerbotFactory.h'

foreach ($reset in @('levelToResetTo', 'levelToSkipTo')) {
    Edit-Squid $levelMgr @"
    PlayerbotFactory newFactory(player, $reset);
    newFactory.Randomize(false);
"@ @"
    PlayerbotFactory newFactory(player, $reset);
    WildcardRebuildReason = "level reset";
    newFactory.Randomize(false);
    WildcardRebuildReason = nullptr;
"@ "the level reset rebuild to $reset in RandomBotLevelMgr.cpp"
}

Edit-Squid $levelMgr @'
    PlayerbotFactory newFactory(bot, newLevel);
    newFactory.Randomize(false);
'@ @'
    PlayerbotFactory newFactory(bot, newLevel);
    WildcardRebuildReason = "bracket";
    newFactory.Randomize(false);
    WildcardRebuildReason = nullptr;
'@ 'the rebuild in RandomBotLevelMgr::AdjustBotToRange'

# 2. Steps a rebuild of an existing bot may skip.
Edit-Squid $factory @'
    uint32 oldLevel = bot->GetLevel();
    Prepare();
'@ @'
    uint32 oldLevel = bot->GetLevel();
    std::string rebuildSkipList;
    if (!incremental && oldLevel > 1 && WildcardRebuildReason && std::string(WildcardRebuildReason) == "bracket" &&
        IsWildcardHeroBot(bot) && sRandomPlayerbotMgr.IsRandomBot(bot))
    {
        std::string const skipSetting =
            sConfigMgr->GetOption<std::string>("AiPlayerbot.WildcardRebuildSkipSteps", "", false);
        if (!skipSetting.empty())
            for (char const c : "," + skipSetting + ",")
                if (c != ' ')
                    rebuildSkipList += c;
    }
    std::string rebuildSkipped;
    auto const rebuildSkips = [&](char const* step)
    {
        if (rebuildSkipList.find("," + std::string(step) + ",") == std::string::npos)
            return false;
        if (rebuildSkipped.find(step) == std::string::npos)
            rebuildSkipped += (rebuildSkipped.empty() ? "" : ",") + std::string(step);
        return true;
    };
    Prepare();
'@ 'the old level in PlayerbotFactory::Randomize'

$factoryText = (Get-Content $factory -Raw) -replace "`r`n", "`n"
$randomizeStart = $factoryText.IndexOf('void PlayerbotFactory::Randomize(bool incremental)')
$randomizeEnd = $factoryText.IndexOf("`n}`n", $randomizeStart)
if ($randomizeStart -lt 0 -or $randomizeEnd -lt 0) { throw 'SQUID changed: PlayerbotFactory::Randomize was not found' }
$randomizeBody = $factoryText.Substring($randomizeStart, $randomizeEnd - $randomizeStart)
foreach ($skip in @(
        @('InitInstanceQuests();', 'Quests', 1),
        @('InitAttunementQuests();', 'Quests', 2),
        @('InitReputation();', 'Reputation', 1),
        @('InitSpecialSpells();', 'Spells3', 1),
        @('InitMounts();', 'Mounts', 1),
        @('InitBags();', 'Bags', 1),
        @('InitAmmo();', 'Ammo', 1),
        @('InitFood();', 'Food', 1),
        @('InitPotions();', 'Potions', 1),
        @('InitReagents();', 'Reagents', 1),
        @('InitKeyring();', 'Keys', 1),
        @('ApplyEnchantAndGemsNew();', 'Enchants', 1),
        @('InitConsumables();', 'Consumable', 1),
        @('InitGlyphs();', 'Glyphs', 1),
        @('InitGuild();', 'Guilds', 1),
        @('RandomPlayerbotFactory::AssignBotToArenaTeam(bot);', 'Arenas', 1))) {
    $pattern = '(?m)^( +)' + [regex]::Escape($skip[0]) + '$'
    $found = ([regex]::Matches($randomizeBody, $pattern)).Count
    if ($found -ne $skip[2]) { throw "SQUID changed: $($skip[0]) was found $found time(s) in PlayerbotFactory::Randomize, expected $($skip[2])" }
    $randomizeBody = [regex]::Replace($randomizeBody, $pattern,
        '$1if (!rebuildSkips("' + $skip[1] + '"))' + "`n" + '$1    ' + $skip[0].Replace('$', '$$'))
}
$factoryText = $factoryText.Substring(0, $randomizeStart) + $randomizeBody + $factoryText.Substring($randomizeEnd)
Set-Content $factory $factoryText -NoNewline

Edit-Squid $factory @'
                 "Rebuild of {} to level {} (from {}): build {} ms ({}), gear {} ms ({}), total {} ms (thread CPU {} ms); "
                 "steps ms: {}",
                 bot->GetName(), bot->GetLevel(), oldLevel, buildMs, WildcardBuildPoolScope::LastSource(), gearMs,
                 gearSource, msSince(rebuildStart), RebuildThreadCpuMs() - rebuildCpuStart, rebuildSteps);
'@ @'
                 "Rebuild of {} to level {} (from {}, {}): build {} ms ({}), gear {} ms ({}), total {} ms "
                 "(thread CPU {} ms); steps ms: {}; skipped: {}",
                 bot->GetName(), bot->GetLevel(), oldLevel, WildcardRebuildReason ? WildcardRebuildReason : "other",
                 buildMs, WildcardBuildPoolScope::LastSource(), gearMs, gearSource, msSince(rebuildStart),
                 RebuildThreadCpuMs() - rebuildCpuStart, rebuildSteps,
                 rebuildSkipped.empty() ? "none" : rebuildSkipped);
'@ 'the rebuild log line patch 21 writes in PlayerbotFactory::Randomize'

# 3. The bracket check's queue waits while the world tick is slow.
Edit-Squid $levelMgr @'
#include "RandomBotLevelMgr.h"
'@ @'
#include "RandomBotLevelMgr.h"
#include "Config.h"
#include "UpdateTime.h"
'@ 'the RandomBotLevelMgr.h include in RandomBotLevelMgr.cpp'

Edit-Squid $levelMgr @'
void RandomBotLevelMgr::ProcessPendingLevelResets()
{
    if (_pendingLevelResets.empty())
        return;
'@ @'
void RandomBotLevelMgr::ProcessPendingLevelResets()
{
    if (_pendingLevelResets.empty())
        return;

    // Wildcard (patch B3): rebuild only while the world tick has room (AiPlayerbot.WildcardRebuildMaxTickMs, 0 = off).
    uint32 const rebuildMaxTickMs = sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardRebuildMaxTickMs", 0, false);
    if (rebuildMaxTickMs && (sWorldUpdateTime.GetLastUpdateTime() > rebuildMaxTickMs ||
                             sWorldUpdateTime.GetAverageUpdateTime() > rebuildMaxTickMs))
    {
        static uint32 lastWaitNote = 0;
        uint32 const now = getMSTime();
        if (!lastWaitNote || getMSTimeDiff(lastWaitNote, now) >= MINUTE * IN_MILLISECONDS)
        {
            lastWaitNote = now;
            LOG_INFO("playerbots.rebuild", "Bracket rebuilds wait: {} queued, last tick {} ms, average {} ms, limit {} ms",
                     _pendingLevelResets.size(), sWorldUpdateTime.GetLastUpdateTime(),
                     sWorldUpdateTime.GetAverageUpdateTime(), rebuildMaxTickMs);
        }
        return;
    }
'@ 'the start of RandomBotLevelMgr::ProcessPendingLevelResets'
