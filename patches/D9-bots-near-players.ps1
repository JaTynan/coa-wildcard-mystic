# Idle bots turn up around real players in the open world (James, 22 Dec 2026: lively capitals with 800 bots online
# but about 3 bots seen while roaming; "Yes, build it"). No extra logins: bots already online are moved. Every 60 /
# MovesPerMinute seconds the world thread looks at each real player out in the open world (alive, not a game master,
# not resting in a city or inn, not in an instance or sanctuary, not on a flight path, flying mount or boat). With
# fewer than WildcardNearbyBots bots within Range yards (the player's own group not counted), one free random bot is
# brought to a creature spawn in any direction where the map is loaded, MinRange yards or more from every real player,
# and walks from there (SQUID's own "go grind" travel) to another spawn 40 to 120 yards away, also MinRange or more
# from every real player (James, 22 Dec: "push the bots further away"), then goes on with its usual life. It stays
# free: SQUID's own moves, city visits and quests can take it away again, and it is not sent home. Which bot: on its
# own, out of combat, not in a dungeon, battleground, queue (dungeon finder too), duel, mission or CoA World event,
# not a player hunter (B0-bot-hunters.ps1 sends those), no real player within Range yards of it, not moved by this in
# the last CooldownMinutes, and of a level that fits the creatures there (SQUID's own range: up to 1 level below a
# creature, up to 3 above). Bots on the player's map come first, bots in a capital last. EnemyPct of the moves pick
# the other faction, never for a player under level 10 or in a home zone of the player's faction, at most one every
# EnemyMinutes for a player and the real players within Range, and at most 2 levels above the player. Bots of a
# mercenary's own faction attack them too, so every bot brought to a mercenary, or to a player within Range of one,
# counts as an enemy: they see few. Players on a challenge that a death can end (limited lives or shared fate:
# Hardcore, Ironman, Nightmare; James, 22 Dec: player fatigue) get no other-faction bot brought near them, nor does
# anyone within twice Range of them (no bot at all while that player is a mercenary), and the player hunters
# (B0-bot-hunters.ps1) leave them alone too (AiPlayerbot.WildcardSpareLimitedLives, 0 = no exception). Enemy bots they
# meet by chance still attack them if they are in a PvP ruleset. The way from the arrival point to that next spawn
# must be walkable (one navmesh path); an unloaded map grid is skipped, so nothing is read from disk. No full Refresh:
# that is the slow part of SQUID's own moves. At most 8 paths are worked out per pass, all players together, and a
# pass is skipped after a world tick of 200 ms or more. SQUID's stuck recovery (a bot that gets nowhere for 90 s is
# teleported to its goal) no longer does so on the way to a grind spot in view of a real player while this is on: the
# bot picks something else to do. Player hunters included. Once a minute per player, one line in
# Core\Logs\BotTiming.log: bots in range, bots moved, why others were not, time. Settings:
# AiPlayerbot.WildcardNearbyBots (0 off), .MinRange, .Range, .MovesPerMinute, .EnemyPct, .EnemyMinutes,
# .CooldownMinutes; AiPlayerbot.WildcardSpareLimitedLives. Read at server start and on .reload config. New files
# WildcardNearbyBots.h and WildcardLimitedLives.h; the first is included and registered in SQUID's
# CoaWorldScripts.cpp. Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
# Needs A8-bot-goals.ps1 (WildcardGoals.h) and B0-bot-hunters.ps1 (the hunt target check).
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID's bots changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: idle bots turn up around real players in the open world (AiPlayerbot.WildcardNearbyBots)"
$src = 'core/modules/mod-playerbots/src/Ai/Coa/World'

$file = "$src/CoaWorldScripts.cpp"
$anchor = "void AddSC_coa_world_density();`n"
Edit-Core $file $anchor ("#include `"WildcardNearbyBots.h`"`n" + $anchor) 'the declaration of AddSC_coa_world_density'
$anchor = "    AddSC_coa_world_density();`n"
Edit-Core $file $anchor ($anchor + "    new WildcardNearbyBotsWorldScript();`n") 'the call of AddSC_coa_world_density'

$file = 'core/modules/mod-playerbots/src/Ai/World/Rpg/Action/NewRpgBaseAction.cpp'
$anchor = "#include `"Creature.h`"`n"
Edit-Core $file $anchor ("#include `"Config.h`"`n" + $anchor) 'the Creature include'
$anchor = "        return bot->TeleportTo(dest);`n"
Edit-Core $file $anchor (@'
        // Wildcard (patch D9): never in view of a real player.
        if (botAI->rpgInfo.GetStatus() == RPG_GO_GRIND &&
            sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardNearbyBots", 0, false) &&
            (botAI->HasPlayerNearby(120.0f) || botAI->HasPlayerNearby(&dest, 120.0f)))
        {
            botAI->rpgInfo.ChangeToIdle();
            return false;
        }
'@ + "`n" + $anchor) 'the stuck recovery teleport in MoveFarTo'

$file = "$src/CoaWorldPvp.cpp"
$anchor = "#include `"WildcardGoals.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"WildcardLimitedLives.h`"`n") 'the WildcardGoals include'
$anchor = "            player->GetLevel() < sPlayerbotAIConfig.wildcardHuntersMinTargetLevel)`n"
Edit-Core $file $anchor "            player->GetLevel() < sPlayerbotAIConfig.wildcardHuntersMinTargetLevel || WildcardLimitedLives::Spared(player))`n" 'the hunt target level check'

$file = "$src/WildcardLimitedLives.h"
Set-Content $file (@'
/*
 * Wildcard (patch D9): players on a challenge that a death can end (limited lives or shared fate) are left out of the
 * bots' own hunting. World thread only.
 */
#ifndef WILDCARD_LIMITED_LIVES_H
#define WILDCARD_LIMITED_LIVES_H

#include "Config.h"
#include "Player.h"
#include <set>
#include <unordered_map>

namespace CoAChallenges
{
bool ChallengesEnabled();
std::set<uint32> ActiveChallenges(uint32 guid);
uint32 LivesTotal(uint32 challengeID);
bool IsSharedFate(uint32 challengeID);
uint32 CachedGameModeMask(uint32 guid);
std::unordered_map<uint32, uint32> GameModeBaseSnapshot();
}

namespace WildcardLimitedLives
{
    inline bool AtStake(Player* player)
    {
        if (!CoAChallenges::ChallengesEnabled())
            return false;
        uint32 const guid = player->GetGUID().GetCounter();
        for (uint32 const challenge : CoAChallenges::ActiveChallenges(guid))
            if (CoAChallenges::LivesTotal(challenge) || CoAChallenges::IsSharedFate(challenge))
                return true;
        uint32 const mask = CoAChallenges::CachedGameModeMask(guid);
        for (auto const& [bit, base] : CoAChallenges::GameModeBaseSnapshot())
            if ((mask & bit) && CoAChallenges::LivesTotal(base))
                return true;
        return false;
    }

    inline bool Spared(Player* player)
    {
        return sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardSpareLimitedLives", true, false) && AtStake(player);
    }
}

#endif
'@ -replace "`r`n", "`n") -NoNewline

$file = "$src/WildcardNearbyBots.h"
if (Test-Path $file) { throw "SQUID's bots changed: $file already exists" }
Set-Content $file (@'
/*
 * Wildcard (patch D9): idle random bots brought near the real players out in the open world.
 * World thread only. Config: AiPlayerbot.WildcardNearbyBots.*, 0 (off) without a setting.
 */

#ifndef WILDCARD_NEARBY_BOTS_H
#define WILDCARD_NEARBY_BOTS_H

#include "CityDuels.h"
#include "CoaMissionMgr.h"
#include "CoaWorldBots.h"

#include "Config.h"
#include "CreatureData.h"
#include "DBCStores.h"
#include "GameTime.h"
#include "Group.h"
#include "LFGMgr.h"
#include "Log.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PathGenerator.h"
#include "Player.h"
#include "PlayerbotAI.h"
#include "PlayerbotAIConfig.h"
#include "Playerbots.h"
#include "Random.h"
#include "RandomBotLevelMgr.h"
#include "RandomPlayerbotMgr.h"
#include "ScriptMgr.h"
#include "WildcardGoals.h"
#include "WildcardLimitedLives.h"
#include "WorldSession.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <unordered_map>
#include <utility>
#include <vector>

namespace
{
    constexpr float NEARBY_CELL = 100.0f;
    constexpr uint32 NEARBY_UNSEEN = 130;    // creatures and players are seen up to 100 yards away
    constexpr float NEARBY_WALK_MIN = 40.0f;
    constexpr float NEARBY_WALK_MAX = 120.0f;
    constexpr uint32 NEARBY_MERCENARY = 9930874;    // bots of the player's own faction attack a mercenary too
    constexpr float NEARBY_MAX_CLIMB = 60.0f;
    constexpr uint32 NEARBY_SPOT_TRIES = 4;
    constexpr uint32 NEARBY_BOT_TRIES = 6;
    constexpr uint32 NEARBY_PATHS_PER_PASS = 8;
    constexpr uint32 NEARBY_SLOW_TICK_MS = 200;
    constexpr uint32 NEARBY_ENEMY_MIN_LEVEL = 10;
    constexpr uint32 NEARBY_ENEMY_MAX_ABOVE = 2;

    struct NearbySettings
    {
        uint32 target = 0;
        float minRange = 200.0f;
        float range = 500.0f;
        uint32 passMs = 5000;
        uint32 enemyPct = 15;
        uint64 enemyMs = 3600000;
        uint64 cooldownMs = 180000;
    };

    struct NearbySpawn
    {
        float x, y, z;
        uint32 level;
    };

    struct NearbyArrival
    {
        ObjectGuid bot;
        WorldPosition goal;
        uint64 untilMs;
    };

    struct NearbyStats
    {
        uint32 passes = 0;
        uint32 inRange = 0;
        uint32 moved = 0;
        uint32 noBot = 0;
        uint32 noSpot = 0;
        uint32 held = 0;
        uint64 micros = 0;
        uint64 maxMicros = 0;
        uint64 sinceMs = 0;
    };

    struct NearbyCandidate
    {
        Player* bot;
        uint32 mapId;
        bool capital;
    };

    uint64 NearbyCellKey(uint32 mapId, int32 cellX, int32 cellY)
    {
        return (uint64(mapId) << 32) | (uint64(uint16(int16(cellX))) << 16) | uint64(uint16(int16(cellY)));
    }

    int32 NearbyCellOf(float coordinate)
    {
        return int32(std::floor(coordinate / NEARBY_CELL));
    }

    bool NearbyHuman(Player* player)
    {
        return player && player->IsInWorld() && player->GetSession() && !player->GetSession()->IsBot() &&
               (!GET_PLAYERBOT_AI(player) || IsSelfBot(player)) && !CoaWorld::IsTestDriver(player);
    }

    bool NearbyWanted(Player* player)
    {
        if (!player->IsAlive() || player->IsGameMaster() || player->IsBeingTeleported() || player->IsInFlight() ||
            player->IsFlying() || player->GetTransport() || player->InBattleground() || player->InArena())
            return false;
        Map* map = player->GetMap();
        if (!map || map->Instanceable())
            return false;
        if (player->HasPlayerFlag(PLAYER_FLAGS_RESTING) || player->IsInSanctuary())
            return false;
        AreaTableEntry const* zone = sAreaTableStore.LookupEntry(player->GetZoneId());
        return zone && !(zone->flags & AREA_FLAG_CAPITAL);
    }

    class NearbyBotManager
    {
    public:
        void Load()
        {
            auto option = [](char const* name, uint32 value)
            { return sConfigMgr->GetOption<uint32>(std::string("AiPlayerbot.WildcardNearbyBots") + name, value, false); };
            _settings.target = std::min<uint32>(option("", 0), 30);
            _settings.range = float(std::clamp<uint32>(option(".Range", 500), 250, 600));
            _settings.minRange = std::min(float(std::max<uint32>(option(".MinRange", 200), NEARBY_UNSEEN)),
                _settings.range - 100.0f);
            _settings.passMs = 60000 / std::clamp<uint32>(option(".MovesPerMinute", 12), 1, 30);
            _settings.enemyPct = std::min<uint32>(option(".EnemyPct", 15), 100);
            _settings.enemyMs = uint64(std::min<uint32>(option(".EnemyMinutes", 60), 1440)) * 60000;
            _settings.cooldownMs = uint64(std::clamp<uint32>(option(".CooldownMinutes", 3), 1, 60)) * 60000;
            if (_settings.target && _spawns.empty())
                LoadSpawns();
        }

        void Update(uint32 diff)
        {
            if (!_settings.target)
                return;
            _arrivalTimer += diff;
            if (_arrivalTimer >= 1000)
            {
                _arrivalTimer = 0;
                FinishArrivals();
            }
            _timer += diff;
            if (_timer < _settings.passMs || diff >= NEARBY_SLOW_TICK_MS)
                return;
            _timer = 0;
            Pass();
        }

    private:
        void LoadSpawns()
        {
            uint32 count = 0;
            for (auto const& [guid, data] : sObjectMgr->GetAllCreatureData())
            {
                CreatureTemplate const* creature = sObjectMgr->GetCreatureTemplate(data.id);
                if (!creature || creature->npcflag || !creature->lootid || creature->rank ||
                    creature->maxlevel - creature->minlevel >= 3 || data.spawntimesecs >= 1000 ||
                    !(data.phaseMask & PHASEMASK_NORMAL) || (creature->unit_flags & (UNIT_FLAG_IMMUNE_TO_PC | 4096)))
                    continue;
                std::vector<uint32> const& maps = sPlayerbotAIConfig.randomBotMaps;
                if (std::find(maps.begin(), maps.end(), data.mapid) == maps.end())
                    continue;
                _spawns[NearbyCellKey(data.mapid, NearbyCellOf(data.posX), NearbyCellOf(data.posY))].push_back(
                    { data.posX, data.posY, data.posZ, uint32(creature->minlevel + creature->maxlevel + 1) / 2 });
                ++count;
            }
            LOG_INFO("playerbots.timing", "Nearby bots: {} creature spawns usable as arrival points", count);
        }

        void FinishArrivals()
        {
            uint64 const nowMs = GameTime::GetGameTimeMS().count();
            std::erase_if(_arrivals, [nowMs](NearbyArrival const& arrival)
            {
                Player* bot = ObjectAccessor::FindConnectedPlayer(arrival.bot);
                if (!bot || nowMs > arrival.untilMs)
                    return true;
                if (!bot->IsInWorld() || bot->IsBeingTeleported() || bot->IsInCombat())
                    return false;
                PlayerbotAI* botAI = GET_PLAYERBOT_AI(bot);
                if (botAI && CoaWorld::IsFreeBot(bot) && bot->GetMapId() == arrival.goal.GetMapId() &&
                    bot->GetExactDist2d(&arrival.goal) < 500.0f)
                    botAI->rpgInfo.ChangeToGoGrind(arrival.goal);
                return true;
            });
        }

        void Pass()
        {
            uint64 const nowMs = GameTime::GetGameTimeMS().count();
            std::vector<Player*> humans;
            std::vector<Player*> wanted;
            for (auto const& [guid, player] : ObjectAccessor::GetPlayers())
            {
                if (!NearbyHuman(player))
                    continue;
                humans.push_back(player);
                if (!IsSelfBot(player) && NearbyWanted(player))
                    wanted.push_back(player);
            }

            std::erase_if(_movedAt, [nowMs, this](auto const& entry) { return nowMs - entry.second >= _settings.cooldownMs; });
            std::erase_if(_enemyAt, [nowMs, this](auto const& entry) { return nowMs - entry.second >= _settings.enemyMs; });
            std::erase_if(_stats, [](auto const& entry) { return !ObjectAccessor::FindConnectedPlayer(entry.first); });

            std::vector<NearbyCandidate> candidates;
            bool collected = false;
            _pathsLeft = NEARBY_PATHS_PER_PASS;
            ++_firstPlayer;
            for (size_t i = 0; i < wanted.size(); ++i)
            {
                Player* player = wanted[(i + _firstPlayer) % wanted.size()];
                auto const started = std::chrono::steady_clock::now();
                NearbyStats& stats = _stats[player->GetGUID()];
                if (!stats.sinceMs)
                    stats.sinceMs = nowMs;
                uint32 const inRange = CountInRange(player);
                ++stats.passes;
                stats.inRange += inRange;
                if (inRange < _settings.target)
                {
                    if (!collected)
                    {
                        collected = true;
                        candidates = Candidates(humans);
                    }
                    BringOne(player, humans, candidates, stats, nowMs);
                }
                uint64 const micros = uint64(std::chrono::duration_cast<std::chrono::microseconds>(
                    std::chrono::steady_clock::now() - started).count());
                stats.micros += micros;
                stats.maxMicros = std::max(stats.maxMicros, micros);
                if (nowMs - stats.sinceMs >= 60000)
                {
                    LOG_INFO("playerbots.timing", "Nearby bots: {} (level {}, zone {}): {:.1f} in range on average over {} "
                        "checks, {} moved, {} without a fitting bot, {} without a spot, {} held back; {:.2f} ms a check (max {:.2f})",
                        player->GetName(), uint32(player->GetLevel()), player->GetZoneId(),
                        float(stats.inRange) / stats.passes, stats.passes, stats.moved, stats.noBot, stats.noSpot,
                        stats.held, float(stats.micros) / stats.passes / 1000.0f, float(stats.maxMicros) / 1000.0f);
                    stats = NearbyStats();
                }
            }
        }

        uint32 CountInRange(Player* player) const
        {
            uint32 count = 0;
            for (auto const& [guid, bot] : CoaWorld::RandomBots())
                if (bot && bot->IsInWorld() && bot->GetMapId() == player->GetMapId() &&
                    (!player->GetGroup() || bot->GetGroup() != player->GetGroup()) &&
                    bot->GetExactDist2d(player) <= _settings.range)
                    ++count;
            for (NearbyArrival const& arrival : _arrivals)
            {
                Player* bot = ObjectAccessor::FindConnectedPlayer(arrival.bot);
                if (bot && bot->IsBeingTeleported() && arrival.goal.GetMapId() == player->GetMapId() &&
                    player->GetExactDist2d(&arrival.goal) <= _settings.range &&
                    (bot->GetMapId() != player->GetMapId() || bot->GetExactDist2d(player) > _settings.range))
                    ++count;
            }
            return count;
        }

        std::vector<NearbyCandidate> Candidates(std::vector<Player*> const& humans) const
        {
            std::vector<NearbyCandidate> candidates;
            for (auto const& [guid, bot] : CoaWorld::RandomBots())
            {
                if (!CoaWorld::IsFreeBot(bot) || _movedAt.count(guid) || bot->GetTransport() ||
                    CityDuels::IsDuellist(guid) || sCoaMissionMgr.IsOnMission(bot) ||
                    WildcardGoals::IsHunter(guid.GetCounter()) || RandomBotLevelMgr::IsHeld(guid) ||
                    sLFGMgr->GetState(guid) != lfg::LFG_STATE_NONE)
                    continue;
                PlayerbotAI* botAI = GET_PLAYERBOT_AI(bot);
                if (!botAI || !botAI->HasStrategy("new rpg", BOT_STATE_NON_COMBAT))
                    continue;
                bool const seen = std::any_of(humans.begin(), humans.end(), [this, bot = bot](Player* human)
                {
                    return human->GetMapId() == bot->GetMapId() &&
                           human->GetExactDist2d(bot) < _settings.range;
                });
                if (seen)
                    continue;
                AreaTableEntry const* zone = sAreaTableStore.LookupEntry(bot->GetZoneId());
                candidates.push_back({ bot, bot->GetMapId(), zone && (zone->flags & AREA_FLAG_CAPITAL) });
            }
            for (size_t i = candidates.size(); i > 1; --i)
                std::swap(candidates[i - 1], candidates[urand(0, uint32(i - 1))]);
            return candidates;
        }

        void BringOne(Player* player, std::vector<Player*> const& humans, std::vector<NearbyCandidate>& candidates,
            NearbyStats& stats, uint64 nowMs)
        {
            bool mercenary = false;
            uint32 enemyMaxLevel = player->GetLevel() + NEARBY_ENEMY_MAX_ABOVE;
            for (Player* human : humans)
                if (human->GetMapId() == player->GetMapId() && human->HasAura(NEARBY_MERCENARY) &&
                    human->GetExactDist2d(player) <= _settings.range)
                {
                    mercenary = true;
                    enemyMaxLevel = std::min<uint32>(enemyMaxLevel, human->GetLevel() + NEARBY_ENEMY_MAX_ABOVE);
                }
            bool const enemyAllowed = EnemyAllowed(player, humans, nowMs);
            if ((mercenary && !enemyAllowed) || SparedMercenaryNear(player, humans))
            {
                ++stats.held;
                return;
            }
            std::vector<NearbySpawn const*> const arrivals = SpawnsAround(player);
            if (arrivals.empty())
            {
                ++stats.noSpot;
                return;
            }

            TeamId team = player->GetTeamId();
            AreaTableEntry const* zone = sAreaTableStore.LookupEntry(player->GetZoneId());
            bool const home = zone && zone->team == (team == TEAM_ALLIANCE ? 2u : 4u);
            bool const enemy = !home && player->GetLevel() >= NEARBY_ENEMY_MIN_LEVEL &&
                urand(1, 100) <= _settings.enemyPct && enemyAllowed;
            if (enemy)
                team = team == TEAM_ALLIANCE ? TEAM_HORDE : TEAM_ALLIANCE;

            std::vector<size_t> order;
            for (int32 tier = 0; tier < 3; ++tier)
                for (size_t i = 0; i < candidates.size(); ++i)
                {
                    NearbyCandidate const& candidate = candidates[i];
                    if (!candidate.bot || candidate.bot->GetTeamId() != team)
                        continue;
                    int32 const own = candidate.capital ? 2 : candidate.mapId == player->GetMapId() ? 0 : 1;
                    if (own == tier)
                        order.push_back(i);
                }

            uint32 botTries = 0;
            for (size_t const index : order)
            {
                Player* bot = candidates[index].bot;
                uint32 const level = bot->GetLevel();
                if ((enemy || mercenary) && level > enemyMaxLevel)
                    continue;
                std::vector<NearbySpawn const*> fitting;
                for (NearbySpawn const* spawn : arrivals)
                    if (spawn->level <= level + 1 && spawn->level + 3 >= level)
                        fitting.push_back(spawn);
                if (fitting.empty())
                    continue;
                if (++botTries > NEARBY_BOT_TRIES)
                    break;

                for (uint32 attempt = 0; attempt < NEARBY_SPOT_TRIES; ++attempt)
                {
                    NearbySpawn const& at = *fitting[urand(0, uint32(fitting.size() - 1))];
                    if (!_pathsLeft)
                    {
                        ++stats.noSpot;
                        return;
                    }
                    NearbySpawn const* const next = SpawnBeside(at, arrivals);
                    if (!next)
                        continue;
                    WorldPosition const goal(player->GetMapId(), next->x, next->y, next->z);
                    float ground = 0.0f;
                    if (!UsableSpot(player, humans, at, goal, ground))
                        continue;
                    if (Move(bot, player->GetMapId(), at, ground, goal, nowMs))
                    {
                        ++stats.moved;
                        if (enemy || mercenary)
                            _enemyAt[player->GetGUID()] = nowMs;
                        candidates[index].bot = nullptr;
                        return;
                    }
                    break;
                }
            }
            ++(botTries ? stats.noSpot : stats.noBot);
        }

        std::vector<NearbySpawn const*> SpawnsAround(Player* player) const
        {
            std::vector<NearbySpawn const*> spawns;
            float const x = player->GetPositionX(), y = player->GetPositionY(), z = player->GetPositionZ();
            float const reach = _settings.range - 20.0f;
            for (int32 cellX = NearbyCellOf(x - reach); cellX <= NearbyCellOf(x + reach); ++cellX)
                for (int32 cellY = NearbyCellOf(y - reach); cellY <= NearbyCellOf(y + reach); ++cellY)
                {
                    auto const cell = _spawns.find(NearbyCellKey(player->GetMapId(), cellX, cellY));
                    if (cell == _spawns.end())
                        continue;
                    for (NearbySpawn const& spawn : cell->second)
                    {
                        float const distance = player->GetExactDist2d(spawn.x, spawn.y);
                        if (distance >= _settings.minRange && distance <= reach &&
                            std::fabs(spawn.z - z) <= NEARBY_MAX_CLIMB && player->GetMap()->IsGridLoaded(spawn.x, spawn.y))
                            spawns.push_back(&spawn);
                    }
                }
            return spawns;
        }

        static NearbySpawn const* SpawnBeside(NearbySpawn const& at, std::vector<NearbySpawn const*> const& spawns)
        {
            std::vector<NearbySpawn const*> beside;
            for (NearbySpawn const* spawn : spawns)
            {
                float const distance = std::hypot(spawn->x - at.x, spawn->y - at.y);
                if (distance >= NEARBY_WALK_MIN && distance <= NEARBY_WALK_MAX)
                    beside.push_back(spawn);
            }
            return beside.empty() ? nullptr : beside[urand(0, uint32(beside.size() - 1))];
        }

        bool EnemyAllowed(Player* player, std::vector<Player*> const& humans, uint64 nowMs) const
        {
            return std::none_of(humans.begin(), humans.end(), [this, player, nowMs](Player* human)
            {
                if (human->GetMapId() != player->GetMapId())
                    return false;
                float const distance = human->GetExactDist2d(player);
                auto const last = _enemyAt.find(human->GetGUID());
                if (distance <= _settings.range && last != _enemyAt.end() && nowMs - last->second < _settings.enemyMs)
                    return true;
                return distance < 2.0f * _settings.range && WildcardLimitedLives::Spared(human);
            });
        }

        bool SparedMercenaryNear(Player* player, std::vector<Player*> const& humans) const
        {
            return std::any_of(humans.begin(), humans.end(), [this, player](Player* human)
            {
                return human->GetMapId() == player->GetMapId() && human->HasAura(NEARBY_MERCENARY) &&
                       human->GetExactDist2d(player) < 2.0f * _settings.range && WildcardLimitedLives::Spared(human);
            });
        }

        bool UsableSpot(Player* player, std::vector<Player*> const& humans, NearbySpawn const& at,
            WorldPosition const& goal, float& ground)
        {
            for (Player* human : humans)
                if (human->GetMapId() == player->GetMapId() &&
                    (human->GetExactDist2d(at.x, at.y) < _settings.minRange ||
                     human->GetExactDist2d(goal.GetPositionX(), goal.GetPositionY()) < _settings.minRange))
                    return false;
            Map* map = player->GetMap();
            ground = map->GetHeight(PHASEMASK_NORMAL, at.x, at.y, at.z + 2.0f);
            if (ground <= INVALID_HEIGHT || std::fabs(ground - at.z) > 3.0f ||
                map->IsInWater(PHASEMASK_NORMAL, at.x, at.y, ground, player->GetCollisionHeight()))
                return false;
            --_pathsLeft;
            PathGenerator path(player);
            path.CalculatePath(at.x, at.y, ground, goal.GetPositionX(), goal.GetPositionY(), goal.GetPositionZ(), false);
            return path.GetPathType() == PATHFIND_NORMAL;
        }

        bool Move(Player* bot, uint32 mapId, NearbySpawn const& at, float ground, WorldPosition const& goal, uint64 nowMs)
        {
            PlayerbotAI* botAI = GET_PLAYERBOT_AI(bot);
            bot->GetMotionMaster()->Clear();
            botAI->Reset(true);
            bot->RemoveAurasWithInterruptFlags(AURA_INTERRUPT_FLAG_TELEPORTED | AURA_INTERRUPT_FLAG_CHANGE_MAP);
            float const facing = std::atan2(goal.GetPositionY() - at.y, goal.GetPositionX() - at.x);
            _movedAt[bot->GetGUID()] = nowMs;
            if (!bot->TeleportTo(mapId, at.x, at.y, ground + 0.1f, facing))
                return false;
            _arrivals.push_back({ bot->GetGUID(), goal, nowMs + 30000 });
            return true;
        }

        NearbySettings _settings;
        uint32 _timer = 0;
        uint32 _arrivalTimer = 0;
        uint32 _pathsLeft = 0;
        size_t _firstPlayer = 0;
        std::unordered_map<uint64, std::vector<NearbySpawn>> _spawns;
        std::unordered_map<ObjectGuid, uint64> _movedAt;
        std::unordered_map<ObjectGuid, uint64> _enemyAt;
        std::unordered_map<ObjectGuid, NearbyStats> _stats;
        std::vector<NearbyArrival> _arrivals;
    };

    NearbyBotManager& NearbyBots()
    {
        static NearbyBotManager manager;
        return manager;
    }
}

class WildcardNearbyBotsWorldScript : public WorldScript
{
public:
    WildcardNearbyBotsWorldScript() : WorldScript("WildcardNearbyBotsWorldScript",
        { WORLDHOOK_ON_AFTER_CONFIG_LOAD, WORLDHOOK_ON_STARTUP, WORLDHOOK_ON_UPDATE }) { }

    void OnAfterConfigLoad(bool reload) override
    {
        if (reload)
            NearbyBots().Load();
    }

    void OnStartup() override { NearbyBots().Load(); }

    void OnUpdate(uint32 diff) override { NearbyBots().Update(diff); }
};

#endif
'@.Replace("`r`n", "`n") + "`n") -NoNewline
