# Bots with personalities and goals (James, 11 Dec 2026: "Bots should have personalities like players, where some may
# have main and secondary goals"; shares approved the same day, hunters may be aggressive, players get no warning).
# Every random bot gets a main goal and a second goal, fixed from its character id like its build and ruleset, so a
# player meets the same kind of bot every time: leveller, social and city life, lore quester, battleground regular,
# player hunter, crafter and trader (AiPlayerbot.WildcardGoals.Shares). The goals tilt how often the bot picks each
# "new rpg" activity: the main goal fully, the second goal by half. While on, they replace the soul's own tilt and the
# soul shows the archetype of the main goal (SQUID's souls, AiPlayerbot.CoaSoul.Enable). A bot whose main goal is player
# hunter is always High Risk from level 15, as the core requires (War Mode below that), so it wears PvP gear all the
# time. Social and crafter bots are never High Risk, because a High Risk bot never takes the city activity. A Wildcard
# Hero hunter plays one of AiPlayerbot.WildcardGoals.HunterBuilds when its archetype has one (Fable's picks, 11 Dec).
# While goals are on, ".bot soul set" changes nothing a bot does. Games of bots only take bots with a battleground goal
# or a hunter's main goal (AiPlayerbot.WildcardGoals.BotGamesForRegulars), with the bot group such a bot leads; a
# battleground and bracket a real player is queued for or playing in still takes any bot. Goals are worked out from a hash when a bot picks an activity, rebuilds, checks its
# ruleset or looks at a battleground queue (about once a second while idle); nothing is stored. Hunting players across
# zones and brawlers in battlegrounds are a later step.
# Settings: AiPlayerbot.WildcardGoals (0 off), .Shares, .HunterBuilds, .BotGamesForRegulars. Read at server start and on
# .reload config. Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID's bots changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots with personalities and goals (AiPlayerbot.WildcardGoals)"
$src = 'core/modules/mod-playerbots/src'

$header = @'
/*
 * Wildcard (patch A8): the goals of the random bots. A main and a second goal per bot, drawn from its guid with the
 * configured shares, that tilt its "new rpg" activities, its ruleset, its build and the battlegrounds it joins.
 */

#ifndef PLAYERBOTS_WILDCARDGOALS_H
#define PLAYERBOTS_WILDCARDGOALS_H

#include "CoaSoulRules.h"
#include "PlayerbotAIConfig.h"

#include <algorithm>
#include <array>
#include <cstdint>
#include <string>
#include <vector>

namespace WildcardGoals
{
enum Goal : uint8_t
{
    LEVELLER = 0,
    SOCIAL,
    LORE,
    BATTLEGROUND,
    HUNTER,
    CRAFTER,
    GOAL_COUNT,
};

struct Goals
{
    uint8_t main = LEVELLER;
    uint8_t second = LORE;
};

inline std::vector<uint32_t> DefaultShares() { return {30, 20, 15, 15, 10, 10}; }

inline std::vector<uint32_t> ParseShares(std::string const& text)
{
    std::vector<uint32_t> shares;
    uint32_t total = 0;
    size_t start = 0;
    while (start <= text.size())
    {
        size_t end = text.find(',', start);
        if (end == std::string::npos)
            end = text.size();
        std::string value = text.substr(start, end - start);
        size_t const first = value.find_first_not_of(" \t\""), last = value.find_last_not_of(" \t\"");
        value = first == std::string::npos ? "" : value.substr(first, last - first + 1);
        if (value.empty() || value.size() > 4 || value.find_first_not_of("0123456789") != std::string::npos)
            return DefaultShares();
        shares.push_back(uint32_t(std::stoul(value)));
        total += shares.back();
        start = end + 1;
    }
    return shares.size() == GOAL_COUNT && total ? shares : DefaultShares();
}

inline std::vector<std::string> ParseNames(std::string const& text)
{
    std::vector<std::string> names;
    size_t start = 0;
    while (start <= text.size())
    {
        size_t end = text.find(',', start);
        if (end == std::string::npos)
            end = text.size();
        std::string name = text.substr(start, end - start);
        size_t const first = name.find_first_not_of(" \t\""), last = name.find_last_not_of(" \t\"");
        if (first != std::string::npos)
            names.push_back(name.substr(first, last - first + 1));
        start = end + 1;
    }
    return names;
}

inline bool Active() { return sPlayerbotAIConfig.wildcardGoals; }

inline uint64_t Mix(uint64_t z)
{
    z += 0x9E3779B97F4A7C15ull;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    return z ^ (z >> 31);
}

inline uint8_t Pick(uint64_t z, std::array<uint32_t, GOAL_COUNT> const& weights, uint8_t fallback)
{
    uint32_t total = 0;
    for (uint32_t w : weights)
        total += w;
    if (!total)
        return fallback;
    uint32_t roll = uint32_t(z % total);
    for (uint8_t goal = 0; goal < weights.size(); ++goal)
    {
        if (roll < weights[goal])
            return goal;
        roll -= weights[goal];
    }
    return fallback;
}

inline Goals For(uint32_t guid)
{
    std::vector<uint32_t> const& configured = sPlayerbotAIConfig.wildcardGoalShares;
    std::array<uint32_t, GOAL_COUNT> shares = {30, 20, 15, 15, 10, 10};
    if (configured.size() == GOAL_COUNT)
        std::copy(configured.begin(), configured.end(), shares.begin());
    uint64_t const z = Mix(uint64_t(guid) ^ 0x57434741ull);
    Goals goals;
    goals.main = Pick(z, shares, LEVELLER);
    shares[goals.main] = 0;
    if (goals.main == HUNTER)
        shares[LEVELLER] *= 3;
    if (goals.main == LORE)
        shares[CRAFTER] *= 2;
    goals.second = Pick(Mix(z + 1), shares, goals.main);
    return goals;
}

// Percent of the configured weight of each "new rpg" status (idle, grind, camp, wander, wander to an NPC, quest,
// flight, rest, outdoor PvP, city), for a bot's main goal.
inline uint32_t Percent(uint8_t goal, uint32_t status)
{
    static uint32_t const table[GOAL_COUNT][10] = {
        {100, 200, 150, 70, 70, 150, 100, 50, 100, 50},    // leveller
        {100, 50, 70, 150, 150, 70, 100, 200, 100, 300},   // social and city life
        {100, 30, 50, 100, 200, 200, 200, 100, 100, 100},  // lore quester
        {100, 70, 100, 100, 100, 100, 100, 100, 150, 150}, // battleground regular
        {100, 150, 100, 150, 50, 70, 100, 50, 300, 50},    // player hunter
        {100, 70, 100, 100, 250, 70, 100, 100, 100, 250},  // crafter and trader
    };
    return goal < GOAL_COUNT && status < 10 ? table[goal][status] : 100;
}

inline uint32_t RpgWeight(uint32_t guid, uint32_t status, int32_t configured)
{
    if (configured <= 0)
        return 0;
    Goals const goals = For(guid);
    uint64_t const main = Percent(goals.main, status);
    uint64_t const second = (100 + Percent(goals.second, status)) / 2;
    return uint32_t(std::max<uint64_t>(1, uint64_t(configured) * main * second / 10000));
}

inline bool IsHunter(uint32_t guid) { return Active() && For(guid).main == HUNTER; }

// The ruleset bucket of a random bot: hunters High Risk from the core's minimum level and War Mode below it; social and
// crafter bots War Mode, since a High Risk bot never takes the city activity; the rest keep their bucket.
inline uint32_t RulesetBucket(uint32_t guid, uint32_t bucket, uint32_t level, uint32_t highRiskMinLevel,
                              uint32_t highRiskPct)
{
    if (!Active())
        return bucket;
    uint8_t const main = For(guid).main;
    if (main == HUNTER)
        return level >= highRiskMinLevel ? 0 : highRiskPct;
    if (main == SOCIAL || main == CRAFTER)
        return bucket < highRiskPct ? highRiskPct : bucket;
    return bucket;
}

inline bool PlaysBotGames(uint32_t guid)
{
    Goals const goals = For(guid);
    return goals.main == BATTLEGROUND || goals.second == BATTLEGROUND || goals.main == HUNTER;
}

inline bool HunterBuild(char const* name)
{
    std::vector<std::string> const& names = sPlayerbotAIConfig.wildcardGoalHunterBuilds;
    return name && std::find(names.begin(), names.end(), std::string(name)) != names.end();
}

inline CoaSoul::Soul Tint(CoaSoul::Soul soul, uint32_t guid, bool randomBot)
{
    if (!Active() || !randomBot)
        return soul;
    static uint8_t const archetypes[GOAL_COUNT] = {CoaSoul::QUESTER, CoaSoul::LAZY,  CoaSoul::WANDERER,
                                                   CoaSoul::PVP,     CoaSoul::PVP,   CoaSoul::TRADER};
    soul.archetype = archetypes[For(guid).main];
    return soul;
}
}  // namespace WildcardGoals

#endif

'@
Set-Content "$src/Ai/Coa/Social/WildcardGoals.h" $header.Replace("`r`n", "`n") -NoNewline

$file = "$src/PlayerbotAIConfig.h"
$anchor = "    // ---- end of CoA Live ----`n"
Edit-Core $file $anchor (@'
    // Wildcard (patch A8): the goals of the random bots.
    bool wildcardGoals;
    std::vector<uint32> wildcardGoalShares;
    std::vector<std::string> wildcardGoalHunterBuilds;
    bool wildcardGoalBotGamesForRegulars;
'@ + "`n" + $anchor) 'the end of the CoA Live settings'

$file = "$src/Ai/Coa/Social/CoaLiveConfig.cpp"
$anchor = "void PlayerbotAIConfig::LoadCoaLiveConfig()`n{`n"
Edit-Core $file $anchor ($anchor + @'
    wildcardGoals = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardGoals", false);
    wildcardGoalShares = WildcardGoals::ParseShares(
        sConfigMgr->GetOption<std::string>("AiPlayerbot.WildcardGoals.Shares", "30,20,15,15,10,10"));
    wildcardGoalHunterBuilds = WildcardGoals::ParseNames(sConfigMgr->GetOption<std::string>(
        "AiPlayerbot.WildcardGoals.HunterBuilds",
        "Dragon Warrior,Master of Shadows,Hoplite,Dark Ranger,Paratrooper,Cryomancer,Stormcaller,Vampire Lord"));
    wildcardGoalBotGamesForRegulars =
        sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardGoals.BotGamesForRegulars", true);

'@) 'the start of LoadCoaLiveConfig'
$anchor = "#include `"CoaSurnameRules.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"WildcardGoals.h`"`n") 'the CoaSurnameRules include'

$file = "$src/Ai/Coa/Social/CoaSoul.cpp"
$anchor = "#include `"RandomPlayerbotMgr.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"WildcardGoals.h`"`n") 'the RandomPlayerbotMgr include'
$anchor = "            return it->second;`n    }`n    Soul const drawn = Draw(guid, weights);`n"
Edit-Core $file $anchor ("            return WildcardGoals::Tint(it->second, guid, sRandomPlayerbotMgr.IsRandomBot(guid));`n    }`n    Soul const drawn = Draw(guid, weights);`n") 'the kept soul in CoaSoul::Get'
$anchor = "    return it->second;`n}`n`nuint32 RpgWeight("
Edit-Core $file $anchor ("    return WildcardGoals::Tint(it->second, guid, sRandomPlayerbotMgr.IsRandomBot(guid));`n}`n`nuint32 RpgWeight(") 'the drawn soul in CoaSoul::Get'
$anchor = "    if (!Enabled() || !bot || !sRandomPlayerbotMgr.IsRandomBot(bot))`n        return uint32(configured);`n"
Edit-Core $file $anchor (@'
    if (WildcardGoals::Active() && bot && sRandomPlayerbotMgr.IsRandomBot(bot))
        return WildcardGoals::RpgWeight(bot->GetGUID().GetCounter(), status, configured);
'@ + "`n" + $anchor) 'the soul check in CoaSoul::RpgWeight'

$file = "$src/Bot/RandomPlayerbotMgr.cpp"
$anchor = "#include `"RandomPlayerbotMgr.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"WildcardGoals.h`"`n") 'the RandomPlayerbotMgr include'
$anchor = "    uint32 const bucket = (bot->GetGUID().GetCounter() * 2654435761u) % 100;`n"
Edit-Core $file $anchor (@'
    uint32 const bucket = WildcardGoals::RulesetBucket(bot->GetGUID().GetCounter(),
                                                       (bot->GetGUID().GetCounter() * 2654435761u) % 100,
                                                       bot->GetLevel(), COA_RULESET_HIGH_RISK_MIN_LEVEL, highRisk);
'@ + "`n") 'the ruleset bucket in CoaApplyRuleset'

$file = "$src/Ai/Class/Coa/CoaWildcardPicks.cpp"
$anchor = "#include `"CoaWildcardPicks.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"RandomPlayerbotMgr.h`"`n#include `"WildcardGoals.h`"`n") 'the CoaWildcardPicks include'
$anchor = "    if (builds.empty())`n        return NO_WILDCARD_BUILD;`n`n    // Another hash"
Edit-Core $file $anchor (@'
    if (builds.empty())
        return NO_WILDCARD_BUILD;

    if (WildcardGoals::IsHunter(guidCounter) && sRandomPlayerbotMgr.IsRandomBot(guidCounter))
    {
        std::vector<uint8> pvp;
        for (uint8 build : builds)
            if (WildcardGoals::HunterBuild(BUILDS[build].name))
                pvp.push_back(build);
        if (!pvp.empty())
            builds.swap(pvp);
    }

    // Another hash
'@) 'the build list in WildcardBuildFor'

$file = "$src/Ai/Base/Actions/BattleGroundJoinAction.cpp"
$anchor = "#include `"Playerbots.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"WildcardGoals.h`"`n") 'the Playerbots include'
$anchor = "bool BGJoinAction::shouldJoinBg(BattlegroundQueueTypeId queueTypeId, BattlegroundBracketId bracketId)`n{`n"
Edit-Core $file $anchor (@'
static bool WildcardGoalsKeepOutOfBotGame(Player* bot, BattlegroundQueueTypeId queueTypeId,
                                          BattlegroundBracketId bracketId)
{
    if (!WildcardGoals::Active() || !sPlayerbotAIConfig.wildcardGoalBotGamesForRegulars ||
        !sRandomPlayerbotMgr.IsRandomBot(bot) || WildcardGoals::PlaysBotGames(bot->GetGUID().GetCounter()))
        return false;
    BattlegroundInfo const& info = sRandomPlayerbotMgr.BattlegroundData[queueTypeId][bracketId];
    return !info.bgAlliancePlayerCount && !info.bgHordePlayerCount;
}

'@ + "`n" + $anchor) 'the start of BGJoinAction::shouldJoinBg'
$anchor = "    // Queues a real player waits in are filled above, as before.`n    if (LevelUnbalances(queueTypeId, bracketId))`n"
Edit-Core $file $anchor (@'
    if (WildcardGoalsKeepOutOfBotGame(bot, queueTypeId, bracketId))
        return false;

'@ + "`n" + $anchor) 'the bot-only fill in BGJoinAction::shouldJoinBg'
$anchor = "    // Not where a real player waits for the bot's faction: that queue fills as before.`n    if (!FactionMissing(queueTypeId) && LevelUnbalances(queueTypeId, bracketId))`n"
Edit-Core $file $anchor (@'
    if (!FactionMissing(queueTypeId) && WildcardGoalsKeepOutOfBotGame(bot, queueTypeId, bracketId))
        return false;

'@ + "`n" + $anchor) 'the bot-only fill in FreeBGJoinAction::shouldJoinBg'
