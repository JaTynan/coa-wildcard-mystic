# Smoother, cheaper bot rebuilds (James, 16 Dec 2026, thread "Make bot rebuilds cheap": "smooth out the rare bursts
# then speed up strategy resets"). Two findings from Rebuilds.log (11-15 Dec):
#
# 1. The bursts. On 11 Dec at 13:44, 7 bots were rebuilt to level 54 within 3 s and the world tick took 3.7 s. Seven
#    is the CoA LFG offer count (3 damage, 2 tanks, 2 healers): a player asking for a group in chat gets offers from
#    free bots, and every offered bot more than AiPlayerbot.CoaLfgLevelRange levels away is rebuilt at the player's
#    level on the spot (PrepareCoaRecruit), all in the same tick, before the player has invited anyone. Recruiting
#    also preferred a bot on the player's map over one already at the player's level.
#      AiPlayerbot.CoaLfgRebuildsPerAsk: at most this many offered bots of one LFG ask are rebuilt; past it, only bots
#      already in level range are offered (so an ask may get fewer offers, and a role left without one says more bots
#      are getting ready). 0 = no limit (before). Works with CoaRecruitPreferNoRebuild = 1.
#      AiPlayerbot.CoaRecruitPreferNoRebuild: when 1, every recruit (LFG offers, recruit and raid commands) picks a
#      bot that needs no rebuild first, then one already of the asked role (no redraft), then one on the player's map.
#      Read once at startup. 0 = before (map first).
#
# 2. The slow strategy resets. StrategyReset took about 400 ms in half the rebuilds of bots moved down a bracket, and
#    under 10 ms in the rest. ResetStrategies drafts the Wildcard build (AiFactory calls DraftWildcardBuild), so a bot
#    with no build left takes a pooled build there (patch 21), not in the "build" step: the slow ones drafted a new
#    pool variant (about 0.4 s each), the fast ones copied one. The pool is in memory and starts empty after each
#    restart, and with 58 builds of 8 variants and about 25 such rebuilds a day it never fills.
#      AiPlayerbot.WildcardBuildPoolPrefill: when 1, the first full rebuild after a start launches one background
#      thread that drafts every build's missing variants (58 builds x AiPlayerbot.WildcardBuildPool, about 3-4 min of
#      one core, 20 ms pause between variants), so later rebuilds copy one. The draft reads only the loaded Wildcard
#      tables, spell data and the synergy settings (which now carry Wildcard.Synergy.MaxSharePercent and
#      Wildcard.TalentRankRolls, read at config load, so no draft reads the config map a reload rewrites; the ability
#      pool setting is atomic). The thread stops when the world stops and is joined at exit. Rebuilds.log notes its start and end.
#      Read once at startup. 0 = before.
#    The Rebuilds.log "build N ms" now counts every DraftWildcardBuild of the rebuild (the first one runs inside the
#    StrategyReset step, so the two overlap), and the source in brackets is the first one's ("pool copy",
#    "pool draft" or "draft"), where it used to always say "draft" with 0 ms.
#
# Needs patch 21 (the pool and the step timing). Run by the build from the workspace root. Throws if an anchor is
# gone. Listed in CHANGES.md; settings in server-settings.txt.
$ErrorActionPreference = 'Stop'

function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed (or 21-bot-build-pool.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: smoother bot rebuilds (AiPlayerbot.CoaLfgRebuildsPerAsk, CoaRecruitPreferNoRebuild, WildcardBuildPoolPrefill)"
$src = 'core/modules/mod-playerbots/src'
$spec = "$src/Ai/Class/Coa/CoaSpecialization.cpp"
$wildcard = "$src/Ai/Class/Coa/CoaWildcard.cpp"
$wildcardHeader = "$src/Ai/Class/Coa/CoaWildcard.h"
$picks = "$src/Ai/Class/Coa/CoaWildcardPicks.cpp"
$picksHeader = "$src/Ai/Class/Coa/CoaWildcardPicks.h"
$factory = "$src/Bot/Factory/PlayerbotFactory.cpp"
$coreWildcard = 'core/src/server/coa/AscensionWildcard.cpp'
$coreWildcardHeader = 'core/src/server/coa/AscensionWildcard.h'

# 1a. Recruits: a bot that needs no rebuild first.
Edit-Squid $spec @'
    uint32 chosenLevelGap = 0;
    float chosenDistance = 0.0f;
'@ @'
    uint32 chosenLevelGap = 0;
    float chosenDistance = 0.0f;
    bool chosenReady = false;
    static bool const preferReady = sConfigMgr->GetOption<bool>("AiPlayerbot.CoaRecruitPreferNoRebuild", false);
'@ 'the chosen recruit state in FindCoaRecruit'

Edit-Squid $spec @'
        bool better = !chosen;
        if (!better && sameMap != chosenSameMap)
'@ @'
        bool const ready = preferReady && !CoaRecruitNeedsRebuild(master, bot, levelTolerance);
        bool better = !chosen;
        if (!better && ready != chosenReady)
            better = ready;
        else if (!better && preferReady && fits != chosenFits)
            better = fits;
        else if (!better && sameMap != chosenSameMap)
'@ 'the recruit ranking in FindCoaRecruit'

Edit-Squid $spec @'
            chosenLevelGap = levelGap;
'@ @'
            chosenLevelGap = levelGap;
            chosenReady = ready;
'@ 'the chosen recruit update in FindCoaRecruit'

# 1b. LFG offers: a cap on rebuilds per ask.
Edit-Squid $spec @'
    uint32 levelRange = 2;
    uint32 offerSeconds = 2 * MINUTE;
'@ @'
    uint32 levelRange = 2;
    uint32 rebuildsPerAsk = 0;
    uint32 offerSeconds = 2 * MINUTE;
'@ 'the CoaLfgSettings level range'

Edit-Squid $spec @'
    settings.levelRange = sConfigMgr->GetOption<uint32>("AiPlayerbot.CoaLfgLevelRange", 2);
'@ @'
    settings.levelRange = sConfigMgr->GetOption<uint32>("AiPlayerbot.CoaLfgLevelRange", 2);
    settings.rebuildsPerAsk = sConfigMgr->GetOption<uint32>("AiPlayerbot.CoaLfgRebuildsPerAsk", 0);
'@ 'the CoaLfgLevelRange setting in LoadLfgSettings'

Edit-Squid $spec @'
    auto offer = [&](CoaRole role, uint8 classId) -> uint32
'@ @'
    uint32 rebuildsThisAsk = 0;
    bool rebuildsCapped = false;
    auto offer = [&](CoaRole role, uint8 classId) -> uint32
'@ 'the LFG offer lambda'

Edit-Squid $spec @'
            std::string reason;
            if (!PrepareCoaRecruit(player, bot, role, fits, settings.levelRange, reason))
'@ @'
            bool const rebuilds = CoaRecruitNeedsRebuild(player, bot, settings.levelRange);
            if (rebuilds && settings.rebuildsPerAsk && rebuildsThisAsk >= settings.rebuildsPerAsk)
            {
                rebuildsCapped = true;
                continue;
            }
            rebuildsThisAsk += rebuilds ? 1 : 0;

            std::string reason;
            if (!PrepareCoaRecruit(player, bot, role, fits, settings.levelRange, reason))
'@ 'the LFG offer PrepareCoaRecruit call'

Edit-Squid $spec @'
    for (CoaRole const role : wanted)
    {
        if (offer(role, 0))
            continue;
        if (CoaRecruitKeepsLevels(player))
'@ @'
    for (CoaRole const role : wanted)
    {
        rebuildsCapped = false;
        if (offer(role, 0))
            continue;
        if (rebuildsCapped)
            chat.PSendSysMessage("More {} bots are getting ready: ask again in a moment.", RoleName(role));
        else if (CoaRecruitKeepsLevels(player))
'@ 'the no-offer messages of an LFG ask'

# 2-pre. The prefill thread must not read the config map (a reload rewrites it unlocked): the two settings the roll
# reads per draw come with the synergy settings, copied under their lock, and the ability pool is atomic.
Edit-Core $coreWildcardHeader @'
    bool TalentsNeedTarget = true;
    bool LogRolls = true;
};
'@ @'
    bool TalentsNeedTarget = true;
    bool LogRolls = true;
    std::uint32_t MaxSharePercent = 0; // Wildcard (patch B9, setting of patch B8)
    std::uint32_t TalentRankRolls = 2; // Wildcard (patch B9, setting of patch 14)
};
'@ 'SynergySettings in AscensionWildcard.h'

Edit-Core $coreWildcard @'
    settings.LogRolls = sConfigMgr->GetOption<bool>("Wildcard.Synergy.LogRolls", settings.LogRolls);
'@ @'
    settings.LogRolls = sConfigMgr->GetOption<bool>("Wildcard.Synergy.LogRolls", settings.LogRolls);
    settings.MaxSharePercent = std::min<uint32>(100,
        sConfigMgr->GetOption<uint32>("Wildcard.Synergy.MaxSharePercent", settings.MaxSharePercent));
    settings.TalentRankRolls = std::clamp<uint32>(
        sConfigMgr->GetOption<uint32>("Wildcard.TalentRankRolls", settings.TalentRankRolls), 1, 5);
'@ 'LoadSynergySettings in AscensionWildcard.cpp'

Edit-Core $coreWildcard @'
    std::uint32_t const maxShare = std::min<std::uint32_t>(100,
        sConfigMgr->GetOption<uint32>("Wildcard.Synergy.MaxSharePercent", 0));
'@ @'
    std::uint32_t const maxShare = std::min<std::uint32_t>(100, synergy.MaxSharePercent);
'@ 'the synergy share cap read in RollLevelEntry (patch B8)'

Edit-Core $coreWildcard @'
        std::uint32_t const draws = std::clamp<std::uint32_t>(
            sConfigMgr->GetOption<uint32>("Wildcard.TalentRankRolls", 2), 1, 5);
'@ @'
        std::uint32_t const draws = std::clamp<std::uint32_t>(synergy.TalentRankRolls, 1, 5);
'@ 'the talent rank rolls read in RollLevelEntry (patch 14)'

Edit-Core $coreWildcard @'
AbilityPool Pool = AbilityPool::All;
'@ @'
std::atomic<AbilityPool> Pool{ AbilityPool::All };
'@ 'the ability pool setting in AscensionWildcard.cpp'

# 2a. The builds of the table, for the prefill.
Edit-Squid $picksHeader @'
char const* WildcardBuildName(uint8 build);
'@ @'
char const* WildcardBuildName(uint8 build);

uint8 WildcardBuildCount();

WildcardArchetype WildcardBuildArchetype(uint8 build);
'@ 'WildcardBuildName in CoaWildcardPicks.h'

Edit-Squid $picks @'
char const* WildcardBuildName(uint8 build)
{
    return build < BUILD_COUNT ? BUILDS[build].name : "no";
}
'@ @'
char const* WildcardBuildName(uint8 build)
{
    return build < BUILD_COUNT ? BUILDS[build].name : "no";
}

uint8 WildcardBuildCount()
{
    return BUILD_COUNT;
}

WildcardArchetype WildcardBuildArchetype(uint8 build)
{
    return build < BUILD_COUNT ? BUILDS[build].archetype : WildcardArchetype::Melee;
}
'@ 'WildcardBuildName in CoaWildcardPicks.cpp'

# 2b. Draft time of the whole rebuild, and the first draft's source.
Edit-Squid $wildcardHeader @'
    static char const* LastSource();
'@ @'
    static char const* LastSource();

    // Milliseconds spent in DraftWildcardBuild since this scope began (patch B9).
    static uint32 DraftMs();
'@ 'LastSource in CoaWildcard.h'

Edit-Squid $wildcard @'
#include "SpellMgr.h"
'@ @'
#include "SpellMgr.h"
#include "World.h"

#include <atomic>
#include <chrono>
#include <thread>
'@ 'the SpellMgr include in CoaWildcard.cpp'

Edit-Squid $wildcard @'
thread_local char const* BuildPoolSource = "draft";
'@ @'
thread_local char const* BuildPoolSource = "draft";
thread_local uint32 BuildDraftMs = 0;
'@ 'BuildPoolSource in CoaWildcard.cpp'

Edit-Squid $wildcard @'
    CoaRole const target = TargetRoleOf(bot);
    WildcardArchetype archetype = WildcardArchetype::Melee;
    uint8 build = NO_WILDCARD_BUILD;
    BuildPoolSource = "draft";
    if (!DraftFromPool(bot, target, archetype, build))
'@ @'
    auto const draftStart = std::chrono::steady_clock::now();
    CoaRole const target = TargetRoleOf(bot);
    WildcardArchetype archetype = WildcardArchetype::Melee;
    uint8 build = NO_WILDCARD_BUILD;
    if (!DraftFromPool(bot, target, archetype, build))
'@ 'the pool call in DraftWildcardBuild'

Edit-Squid $wildcard @'
        AscensionWildcard::ApplyBuildUpload(bot, upload);
    }

    ForgetWildcardKit(bot);
    return role != GetWildcardRole(bot) || style != GetWildcardStyle(bot);
}

WildcardBuildPoolScope::WildcardBuildPoolScope
'@ @'
        AscensionWildcard::ApplyBuildUpload(bot, upload);
    }

    BuildDraftMs += uint32(std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now() - draftStart).count());
    ForgetWildcardKit(bot);
    return role != GetWildcardRole(bot) || style != GetWildcardStyle(bot);
}

WildcardBuildPoolScope::WildcardBuildPoolScope
'@ 'the end of DraftWildcardBuild'

Edit-Squid $wildcard @'
    BuildPoolActive = active;
    BuildPoolSource = "draft";
}
'@ @'
    BuildPoolActive = active;
    BuildPoolSource = "draft";
    BuildDraftMs = 0;
}
'@ 'the WildcardBuildPoolScope constructor'

Edit-Squid $wildcard @'
char const* WildcardBuildPoolScope::LastSource()
{
    return BuildPoolSource;
}
'@ @'
char const* WildcardBuildPoolScope::LastSource()
{
    return BuildPoolSource;
}

uint32 WildcardBuildPoolScope::DraftMs()
{
    return BuildDraftMs;
}
'@ 'WildcardBuildPoolScope::LastSource'

# 2c. The prefill thread.
Edit-Squid $wildcard @'
bool DraftFromPool(Player* bot, CoaRole target, WildcardArchetype& archetype, uint8& build)
{
    if (!BuildPoolActive || !BuildPoolSize() || PlayerbotFactory::IsSelfFoundBot(bot))
        return false;
'@ @'
// Wildcard (patch B9): every build's missing variants, drafted on a thread of its own.
void PrefillBuildPool()
{
    auto const start = std::chrono::steady_clock::now();
    uint32 drafted = 0;
    for (uint8 build = 0; build < WildcardBuildCount() && !World::IsStopped(); ++build)
    {
        WildcardArchetype const archetype = WildcardBuildArchetype(build);
        uint32 const key = (uint32(archetype) << 8) | build;
        while (!World::IsStopped())
        {
            {
                std::lock_guard<std::mutex> lock(BuildPoolLock);
                if (BuildPool[key].size() >= BuildPoolSize())
                    break;
            }
            PooledBuild variant = DraftPooledBuild(archetype, build);
            {
                std::lock_guard<std::mutex> lock(BuildPoolLock);
                std::vector<PooledBuild>& variants = BuildPool[key];
                if (variants.size() < BuildPoolSize())
                    variants.push_back(std::move(variant));
            }
            ++drafted;
            std::this_thread::sleep_for(std::chrono::milliseconds(20));
        }
    }
    LOG_INFO("playerbots.rebuild", "Build pool prefill {}: {} variants drafted in {} s",
             World::IsStopped() ? "stopped" : "done", drafted,
             std::chrono::duration_cast<std::chrono::seconds>(std::chrono::steady_clock::now() - start).count());
}

void StartBuildPoolPrefill()
{
    static bool const enabled = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardBuildPoolPrefill", false);
    static std::atomic<bool> started{ false };
    if (!enabled || started.exchange(true))
        return;
    LOG_INFO("playerbots.rebuild", "Build pool prefill started: {} builds, up to {} variants each",
             uint32(WildcardBuildCount()), BuildPoolSize());
    // Joined at exit, before the spell store and the tables it reads are freed.
    static struct Joiner
    {
        std::thread thread;
        ~Joiner()
        {
            if (thread.joinable())
                thread.join();
        }
    } prefill;
    prefill.thread = std::thread(PrefillBuildPool);
}

bool DraftFromPool(Player* bot, CoaRole target, WildcardArchetype& archetype, uint8& build)
{
    if (!BuildPoolActive || !BuildPoolSize() || PlayerbotFactory::IsSelfFoundBot(bot))
        return false;
    StartBuildPoolPrefill();
'@ 'DraftFromPool in CoaWildcard.cpp'

# 2d. The log's build time: every draft of the rebuild.
Edit-Squid $factory @'
    auto const buildStart = RebuildClock::now();
    DraftWildcardBuild(bot);
    buildMs = msSince(buildStart);
'@ @'
    DraftWildcardBuild(bot);
    buildMs = WildcardBuildPoolScope::DraftMs();
'@ 'the build timing in PlayerbotFactory::Randomize'
