# Shadow layer prototype (James, 11 and 16 Dec 2026, thread "Split continents across CPU cores"). The map timing
# patch (C1) showed that with a player online the heavy game-loop passes take 42-73 ms and wait on one job: Eastern
# Kingdoms. Each map is one job on one map thread, so a continent cannot use more than one core.
#
# This adds a second copy of each listed continent, the shadow copy, updated as its own job next to the real one.
# Bots that are far from every real player (and not grouped with one) live in the shadow copy; a bot comes into the
# real map once a real player is within Wildcard.ShadowLayer.SwapInRange yards (or a group member is), and goes back
# once none is within SwapOutRange. The move is a same-place teleport outside view range, so nobody sees it.
# Real players never enter a shadow copy. Everything that looks up "the" continent (world events, CoA Live, caravans,
# boats, GM commands) keeps finding the real map, which is unchanged.
#
# The shadow copy: loads database spawns around its bots only (its grids load lazily; the real map's terrain, vmap and
# mmap tiles are all loaded once at start, on the world thread, because they are shared and load without a lock),
# never saves respawn times or an instance id to the database, has no boats or zeppelins, gets a game event's spawns only
# where its grids load after the event starts, and stays loaded until shutdown. Bots log in to the real map and the check moves the far ones out;
# a bot saved in the shadow copy logs back in at the same place. Moves happen out of combat, out of duels, off
# flights and boats; moves into the real map go nearest-first (SwapsInPerCheck a check), moves out SwapsPerCheck a
# check. Grouped bots, and bots CoA World borrows for an event, stay in the real map (a grouped bot found in the copy
# moves back at the next check, even dead or in combat, unless it is on a flight or boat). Crow's Cache
# spawns in the real map only. Once a minute Timing.log (logger time.update) gets one "Shadow layer:" line per map.
#
# Swap ranges sit past the nearby-bots ring (D9, 500 yd), and D9 counts and brings only real-map bots, so bots it
# brings near a player stay in the real map.
#
# Off by default: Wildcard.ShadowLayer.Enable = 0 (read once at start). Needs C1-map-timing-log.ps1 first (its
# include line in MapMgr.cpp is part of an anchor) and D9-bots-near-players.ps1 (edits its code). Run by the build from the workspace root. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or C1-map-timing-log.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: shadow copies of continents for bots far from players (Wildcard.ShadowLayer.Enable, off by default)"

$header = @'
#ifndef WCME_SHADOW_LAYER_H
#define WCME_SHADOW_LAYER_H

// Wildcard (patch E2): settings of the shadow copies of continents, read once at start.

#include "Config.h"
#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <set>
#include <sstream>
#include <string>

struct WcmeShadowLayerConfig
{
    bool enabled = false;
    std::set<uint32_t> maps;
    float swapInRange = 550.0f;
    float swapOutRange = 650.0f;
    uint32_t checkMs = 1000;
    uint32_t swapsPerCheck = 10;
    uint32_t swapsInPerCheck = 30;

    static WcmeShadowLayerConfig const& Get()
    {
        static WcmeShadowLayerConfig const config = Load();
        return config;
    }

    bool Covers(uint32_t mapId) const { return enabled && maps.count(mapId) != 0; }

private:
    static WcmeShadowLayerConfig Load()
    {
        WcmeShadowLayerConfig config;
        config.enabled = sConfigMgr->GetOption<bool>("Wildcard.ShadowLayer.Enable", false);
        std::istringstream list(sConfigMgr->GetOption<std::string>("Wildcard.ShadowLayer.Maps", "0"));
        std::string item;
        while (std::getline(list, item, ','))
        {
            char* end = nullptr;
            unsigned long const id = std::strtoul(item.c_str(), &end, 10);
            if (end != item.c_str())
                config.maps.insert(uint32_t(id));
        }
        config.swapInRange = sConfigMgr->GetOption<float>("Wildcard.ShadowLayer.SwapInRange", 550.0f);
        config.swapOutRange = (std::max)(sConfigMgr->GetOption<float>("Wildcard.ShadowLayer.SwapOutRange", 650.0f),
                                         config.swapInRange + 50.0f);
        if (sConfigMgr->GetOption<uint32_t>("AiPlayerbot.WildcardNearbyBots", 0, false) > 0)
        {
            uint32_t const nearbyRange = std::clamp<uint32_t>(
                sConfigMgr->GetOption<uint32_t>("AiPlayerbot.WildcardNearbyBots.Range", 500, false), 250, 600);
            config.swapInRange = (std::max)(config.swapInRange, float(nearbyRange) + 50.0f);
            config.swapOutRange = (std::max)(config.swapOutRange, float(nearbyRange) + 150.0f);
        }
        config.checkMs = (std::max)(sConfigMgr->GetOption<uint32_t>("Wildcard.ShadowLayer.CheckMs", 1000), 100u);
        config.swapsPerCheck = (std::max)(sConfigMgr->GetOption<uint32_t>("Wildcard.ShadowLayer.SwapsPerCheck", 10), 1u);
        config.swapsInPerCheck = (std::max)(sConfigMgr->GetOption<uint32_t>("Wildcard.ShadowLayer.SwapsInPerCheck", 30),
                                            1u);
        return config;
    }
};

#endif

'@
Set-Content 'core/src/server/game/Maps/WcmeShadowLayer.h' $header.Replace("`r`n", "`n") -NoNewline

# 1. Map: the shadow flag; no eager grid loading and no respawn rows for a shadow copy.
$mapH = 'core/src/server/game/Maps/Map.h'
Edit-Core $mapH @'
    bool IsScriptedPrivateInstance() const;
'@ @'
    bool IsScriptedPrivateInstance() const;
    // Wildcard (patch E2): a shadow copy of a continent, for bots far from every real player.
    bool IsWcmeShadowLayer() const { return _wcmeShadowLayer; }
    void SetWcmeShadowLayer() { _wcmeShadowLayer = true; }
'@ 'the IsScriptedPrivateInstance declaration in Map'
Edit-Core $mapH @'
    uint32 _scriptedPrivateUnloadDelay = 120000;
'@ @'
    uint32 _scriptedPrivateUnloadDelay = 120000;
    bool _wcmeShadowLayer = false;
'@ 'the scripted-private unload delay member of Map'

$map = 'core/src/server/game/Maps/Map.cpp'
Edit-Core $map @'
    if (GetInstanceId() &&
        !(IsScriptedPrivateInstance() && !IsDungeon()))
'@ @'
    if (GetInstanceId() && !IsWcmeShadowLayer() &&
        !(IsScriptedPrivateInstance() && !IsDungeon()))
'@ 'the eager grid loading in Map::OnCreateMap'
foreach ($statement in 'CHAR_REP_CREATURE_RESPAWN', 'CHAR_DEL_CREATURE_RESPAWN', 'CHAR_REP_GO_RESPAWN', 'CHAR_DEL_GO_RESPAWN') {
    Edit-Core $map @"
    if (IsScriptedPrivateInstance())
        return;

    CharacterDatabasePreparedStatement* stmt = CharacterDatabase.GetPreparedStatement($statement);
"@ @"
    if (IsScriptedPrivateInstance() || IsWcmeShadowLayer())
        return;

    CharacterDatabasePreparedStatement* stmt = CharacterDatabase.GetPreparedStatement($statement);
"@ "the private-map return before $statement"
}

# 2. MapMgr: create the shadow copies, route bots to them, update and unload them.
$mgrH = 'core/src/server/game/Maps/MapMgr.h'
Edit-Core $mgrH @'
    Map* FindMap(uint32 mapId, uint32 instanceId) const;
'@ @'
    Map* FindMap(uint32 mapId, uint32 instanceId) const;
    // Wildcard (patch E2): the shadow copy of a continent, or nullptr. Created on the world thread at the first
    // update and never changed after, so map threads may read it.
    Map* FindWcmeShadowMap(uint32 mapId) const;
'@ 'the FindMap declaration in MapMgr'
Edit-Core $mgrH @'
    ScriptedPrivateMapType _scriptedPrivateWorldMaps;
'@ @'
    ScriptedPrivateMapType _scriptedPrivateWorldMaps;

    void CreateWcmeShadowMaps();
    MapMapType _wcmeShadowMaps;
    bool _wcmeShadowMapsCreated = false;
'@ 'the scripted-private map store in MapMgr'

$mgr = 'core/src/server/game/Maps/MapMgr.cpp'
Edit-Core $mgr "#include `"MapMgr.h`"`n" "#include `"MapMgr.h`"`n#include `"WcmeShadowLayer.h`"`n" 'the MapMgr.h include'
Edit-Core $mgr @'
Map* MapMgr::CreateMap(uint32 id, Player* player)
{
'@ @'
Map* MapMgr::CreateMap(uint32 id, Player* player)
{
'@ 'the start of MapMgr::CreateMap'
Edit-Core $mgr @'
    Map* m = CreateBaseMap(id);

    if (m && m->Instanceable())
'@ @'
    // Wildcard (patch E2): a bot the swap check placed in the shadow layer enters the continent's shadow copy.
    if (entry && player && !entry->Instanceable() && player->WcmeInShadowLayer && !player->WcmeKeepInRealMap &&
        player->GetScriptedPrivateMapId() != id && player->GetSession() && player->GetSession()->IsBot() &&
        !player->GetGroup())
    {
        if (Map* shadow = FindWcmeShadowMap(id))
            return shadow;
    }

    Map* m = CreateBaseMap(id);

    if (m && m->Instanceable())
'@ 'the base map step of MapMgr::CreateMap'
Edit-Core $mgr @'
Map* MapMgr::FindMap(uint32 mapid, uint32 instanceId) const
{
'@ @'
Map* MapMgr::FindWcmeShadowMap(uint32 mapId) const
{
    auto itr = _wcmeShadowMaps.find(mapId);
    return itr == _wcmeShadowMaps.end() ? nullptr : itr->second;
}

void MapMgr::CreateWcmeShadowMaps()
{
    if (_wcmeShadowMapsCreated)
        return;

    _wcmeShadowMapsCreated = true;
    WcmeShadowLayerConfig const& config = WcmeShadowLayerConfig::Get();
    if (!config.enabled || GameTime::IsSimulated())
        return;

    for (uint32 mapId : config.maps)
    {
        MapEntry const* entry = sMapStore.LookupEntry(mapId);
        if (!entry || entry->Instanceable())
        {
            LOG_ERROR("maps", "Shadow layer: map {} is not a continent, so it gets no shadow copy", mapId);
            continue;
        }

        // The real map's terrain, vmap and mmap tiles are shared and loaded without a lock; load every one now, on
        // the world thread, so the shadow copy's thread never loads a tile while the real map's thread reads them.
        // Grids are never unloaded while the server runs, so they stay.
        Map* parent = CreateBaseMap(mapId);
        for (uint32 gridX = 0; gridX < MAX_NUMBER_OF_GRIDS; ++gridX)
            for (uint32 gridY = 0; gridY < MAX_NUMBER_OF_GRIDS; ++gridY)
                parent->EnsureGridCreated(GridCoord(gridX, gridY));

        Map* shadow = new Map(mapId, GenerateInstanceId(), REGULAR_DIFFICULTY, parent);
        shadow->SetWcmeShadowLayer();
        _wcmeShadowMaps[mapId] = shadow;
        shadow->OnCreateMap();
        LOG_INFO("maps", "Shadow layer: created the shadow copy of map {} ({}) as instance {}", mapId,
            shadow->GetMapName(), shadow->GetInstanceId());
    }
}

Map* MapMgr::FindMap(uint32 mapid, uint32 instanceId) const
{
    if (instanceId)
        if (Map* shadow = FindWcmeShadowMap(mapid))
            if (shadow->GetInstanceId() == instanceId)
                return shadow;

'@ 'the start of MapMgr::FindMap'
Edit-Core $mgr @'
void MapMgr::Update(uint32 diff)
{
'@ @'
void MapMgr::Update(uint32 diff)
{
    CreateWcmeShadowMaps();

'@ 'the start of MapMgr::Update'
Edit-Core $mgr @'
        ++privateItr;
    }
'@ @'
        ++privateItr;
    }

    for (auto const& [shadowMapId, shadow] : _wcmeShadowMaps)
    {
        uint32 const shadowDiff = mapUpdateStep == 0 ? uint32(i_timer[0].GetCurrent()) : 0;
        if (m_updater.activated())
            m_updater.schedule_update(*shadow, shadowDiff, diff);
        else
            shadow->Update(shadowDiff, diff);
    }
'@ 'the end of the private world map loop in MapMgr::Update'
Edit-Core $mgr @'
                privatePair.second->DelayedUpdate(
                    uint32(i_timer[0].GetCurrent()));
            }
'@ @'
                privatePair.second->DelayedUpdate(
                    uint32(i_timer[0].GetCurrent()));
            }

            for (auto const& [shadowMapId, shadow] : _wcmeShadowMaps)
                shadow->DelayedUpdate(uint32(i_timer[0].GetCurrent()));
'@ 'the private world map DelayedUpdate in MapMgr::Update'
Edit-Core $mgr @'
void MapMgr::UnloadAll()
{
'@ @'
void MapMgr::UnloadAll()
{
    for (auto const& [shadowMapId, shadow] : _wcmeShadowMaps)
    {
        shadow->UnloadAll();
        delete shadow;
    }
    _wcmeShadowMaps.clear();

'@ 'the start of MapMgr::UnloadAll'

$mgrH2 = 'core/src/server/game/Maps/MapMgr.h'
Edit-Core $mgrH2 @'
    for (auto& privatePair :
        _scriptedPrivateWorldMaps)
    {
        worker(privatePair.second);
    }
}
'@ @'
    for (auto& privatePair :
        _scriptedPrivateWorldMaps)
    {
        worker(privatePair.second);
    }

    for (auto& shadowPair : _wcmeShadowMaps)
        worker(shadowPair.second);
}
'@ 'the private world maps in MapMgr::DoForAllMaps'
Edit-Core $mgrH2 @'
            worker(privatePair.second);
        }
    }
}
'@ @'
            worker(privatePair.second);
        }
    }

    auto shadowItr = _wcmeShadowMaps.find(mapId);
    if (shadowItr != _wcmeShadowMaps.end())
        worker(shadowItr->second);
}
'@ 'the private world maps in MapMgr::DoForAllMapsWithMapId'

# 3. Player: which layer a bot belongs to, and no shadow instance id saved to the database.
$playerH = 'core/src/server/game/Entities/Player/Player.h'
Edit-Core $playerH @'
    explicit Player(WorldSession* session);
'@ @'
    explicit Player(WorldSession* session);
    // Wildcard (patch E2): a bot the swap check placed in the shadow layer enters a continent's shadow copy; a bot
    // CoA World has borrowed for an event stays in the real map.
    bool WcmeInShadowLayer = false;
    bool WcmeKeepInRealMap = false;
'@ 'the Player constructor declaration'
$player = 'core/src/server/game/Entities/Player/Player.cpp'
Edit-Core $player @'
        stmt->SetData(index++, (uint16)GetMapId());
        stmt->SetData(index++, (uint32)GetInstanceId());
'@ @'
        stmt->SetData(index++, (uint16)GetMapId());
        stmt->SetData(index++, (uint32)(FindMap() && FindMap()->IsWcmeShadowLayer() ? 0 : GetInstanceId()));
'@ 'the map and instance of a new character in Player::SaveToDB'
Edit-Core $player @'
            stmt->SetData(index++, (uint16)GetMapId());
            stmt->SetData(index++, (uint32)GetInstanceId());
'@ @'
            stmt->SetData(index++, (uint16)GetMapId());
            stmt->SetData(index++, (uint32)(FindMap() && FindMap()->IsWcmeShadowLayer() ? 0 : GetInstanceId()));
'@ 'the map and instance of a saved character in Player::SaveToDB'

# 4. The swap check, on the world thread after the maps have updated.
$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache @'
void AddSC_AscensionAdventurerCache()
{
'@ @'
#include "Group.h"
#include "MapMgr.h"
#include "WcmeShadowLayer.h"
#include "ObjectAccessor.h"
#include "WorldSession.h"
#include <algorithm>
#include <limits>
#include <unordered_map>
#include <utility>
#include <vector>

// Wildcard (patch E2): once a second, bots near a real player (or grouped with one, or with a bot that is) move to
// the real map; bots far from every real player move to the shadow copy. Same place, out of view.
class wcme_shadow_layer_swaps : public WorldScript
{
public:
    wcme_shadow_layer_swaps() : WorldScript("wcme_shadow_layer_swaps") { }

    void OnUpdate(uint32 diff) override
    {
        WcmeShadowLayerConfig const& config = WcmeShadowLayerConfig::Get();
        if (!config.enabled)
            return;

        _logTimer += diff;
        _checkTimer += diff;
        if (_checkTimer < config.checkMs)
            return;
        _checkTimer = 0;

        std::unordered_map<uint32, std::vector<Position>> humans;
        std::vector<Player*> bots;
        for (auto const& [guid, player] : ObjectAccessor::GetPlayers())
        {
            WorldSession* session = player ? player->GetSession() : nullptr;
            if (!session || !player->IsInWorld() || !player->FindMap() || !config.Covers(player->GetMapId()))
                continue;
            if (session->IsBot())
            {
                if (sMapMgr->FindWcmeShadowMap(player->GetMapId()))
                    bots.push_back(player);
            }
            else
                humans[player->GetMapId()].push_back(player->GetPosition());
        }

        std::vector<std::pair<float, Player*>> toReal;
        uint32 toShadowMoves = 0;
        for (Player* bot : bots)
        {
            bool const inShadow = bot->GetMap()->IsWcmeShadowLayer();
            Counts& counts = _counts[bot->GetMapId()];
            ++(inShadow ? counts.shadowSeen : counts.realSeen);
            if (inShadow && !bot->IsAlive())
                ++counts.ghostsSeen;
            if (inShadow && (bot->GetGroup() || bot->WcmeKeepInRealMap))
            {
                if (CanMove(bot) && Swap(bot, false))
                    ++counts.toReal;
                continue;
            }
            if (!CanSwap(bot))
                continue;

            float const distance = RealPlayerDistance(bot, humans);
            bool const wantReal = distance < (inShadow ? config.swapInRange : config.swapOutRange);
            if (inShadow && wantReal)
                toReal.emplace_back(distance, bot);
            else if (!inShadow && !wantReal && !bot->GetGroup() && toShadowMoves < config.swapsPerCheck && Swap(bot, true))
            {
                ++toShadowMoves;
                ++counts.toShadow;
            }
        }

        std::sort(toReal.begin(), toReal.end(), [](auto const& a, auto const& b) { return a.first < b.first; });
        if (toReal.size() > config.swapsInPerCheck)
            toReal.resize(config.swapsInPerCheck);
        for (auto const& [distance, bot] : toReal)
            if (Swap(bot, false))
                ++_counts[bot->GetMapId()].toReal;

        ++_checks;
        if (_logTimer >= 60000)
        {
            for (uint32 mapId : config.maps)
            {
                Counts const& counts = _counts[mapId];
                LOG_INFO("time.update", "Shadow layer: map {}: about {} bots in the shadow copy ({} dead) and {} in the "
                         "real map; {} moved to the real map and {} to the shadow copy in {} checks; {} real players",
                         mapId, counts.shadowSeen / _checks, counts.ghostsSeen / _checks, counts.realSeen / _checks,
                         counts.toReal, counts.toShadow, _checks, humans[mapId].size());
            }
            _counts.clear();
            _checks = 0;
            _logTimer = 0;
        }
    }

private:
    struct Counts
    {
        uint64 shadowSeen = 0;
        uint64 realSeen = 0;
        uint64 ghostsSeen = 0;
        uint32 toReal = 0;
        uint32 toShadow = 0;
    };

    static bool CanMove(Player* bot)
    {
        return !bot->IsBeingTeleported() && !bot->IsInFlight() && !bot->GetTransport() &&
               !bot->GetMap()->IsScriptedPrivateInstance() && bot->GetSession() && !bot->GetSession()->PlayerLogout();
    }

    static bool CanSwap(Player* bot)
    {
        return CanMove(bot) && bot->IsAlive() && !bot->IsInCombat() && !bot->duel;
    }

    static bool Swap(Player* bot, bool toShadow)
    {
        bot->WcmeInShadowLayer = toShadow;
        if (bot->TeleportTo(bot->GetMapId(), bot->GetPositionX(), bot->GetPositionY(), bot->GetPositionZ(),
                            bot->GetOrientation(), 0, nullptr, true))
            return true;
        bot->WcmeInShadowLayer = !toShadow;
        return false;
    }

    static float NearestHuman(Player* player, std::unordered_map<uint32, std::vector<Position>> const& humans)
    {
        float nearest = std::numeric_limits<float>::max();
        auto itr = humans.find(player->GetMapId());
        if (itr == humans.end())
            return nearest;
        for (Position const& human : itr->second)
            nearest = (std::min)(nearest, player->GetExactDist2d(human.GetPositionX(), human.GetPositionY()));
        return nearest;
    }

    // 0 when the bot must be in the real map (a real player in its group, or borrowed by CoA World); otherwise the
    // distance from it, or from any bot of its group on the same map, to the nearest real player.
    static float RealPlayerDistance(Player* bot, std::unordered_map<uint32, std::vector<Position>> const& humans)
    {
        if (bot->WcmeKeepInRealMap)
            return 0.0f;
        Group* group = bot->GetGroup();
        if (!group)
            return NearestHuman(bot, humans);
        float nearest = NearestHuman(bot, humans);
        for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
        {
            Player* member = ref->GetSource();
            if (!member || member == bot)
                continue;
            if (!member->GetSession() || !member->GetSession()->IsBot() || member->WcmeKeepInRealMap)
                return 0.0f;
            if (member->IsInWorld() && member->GetMapId() == bot->GetMapId())
                nearest = (std::min)(nearest, NearestHuman(member, humans));
        }
        return nearest;
    }

    uint32 _checkTimer = 0;
    uint32 _logTimer = 0;
    uint32 _checks = 0;
    std::unordered_map<uint32, Counts> _counts;
};

void AddSC_AscensionAdventurerCache()
{
'@ 'the AddSC_AscensionAdventurerCache function'
Edit-Core $cache @'
    new world_pvp_kill_xp();
'@ @'
    new world_pvp_kill_xp();
    new wcme_shadow_layer_swaps();
'@ 'the world_pvp_kill_xp registration'

# 5. Crow's Cache spawns its crow and chest in the real map only.
Edit-Core 'core/src/server/coa/AscensionCrowsCache.cpp' @'
        if (!enabled || map->Instanceable())
            return;
        std::lock_guard lock(mutex);
'@ @'
        if (!enabled || map->Instanceable() || map->IsWcmeShadowLayer())
            return;
        std::lock_guard lock(mutex);
'@ "the map check in Crow's Cache OnMapUpdate"

# 5b. High Risk chests refresh on the real map's timer only (the shadow copy shares the map id key).
Edit-Core 'core/src/server/coa/AscensionHighRisk.cpp' @'
        if (!loaded || map->Instanceable())
            return;
        std::lock_guard<std::mutex> lock(mutex);
        uint32& elapsed = refresh[map->GetId()];
'@ @'
        if (!loaded || map->Instanceable() || map->IsWcmeShadowLayer())
            return;
        std::lock_guard<std::mutex> lock(mutex);
        uint32& elapsed = refresh[map->GetId()];
'@ 'the map check in High Risk OnMapUpdate'

# 6. A bot CoA World borrows for an event (gold rush, invasion, capital raid) stays in the real map, where the
#    event spawns.
$borrow = 'core/modules/mod-playerbots/src/Ai/Coa/World/CoaWorldBots.cpp'
function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}
Edit-Squid $borrow @'
            g_borrowed[owner].push_back(borrowed);
            g_borrowedSet.insert(borrowed.guid);
'@ @'
            g_borrowed[owner].push_back(borrowed);
            g_borrowedSet.insert(borrowed.guid);
            bot->WcmeKeepInRealMap = true;  // Wildcard (patch E2)
'@ 'the borrow in SendOne'
Edit-Squid $borrow @'
            g_borrowedSet.erase(b.guid);
            Player* bot = ObjectAccessor::FindPlayer(b.guid);
'@ @'
            g_borrowedSet.erase(b.guid);
            Player* bot = ObjectAccessor::FindPlayer(b.guid);
            if (bot)
                bot->WcmeKeepInRealMap = false;  // Wildcard (patch E2)
'@ 'the release in ReleaseBots'
Edit-Squid $borrow @'
        g_borrowedSet.erase(guid);
        if (itr->second.empty())
'@ @'
        g_borrowedSet.erase(guid);
        if (Player* forgotten = ObjectAccessor::FindPlayer(guid))
            forgotten->WcmeKeepInRealMap = false;  // Wildcard (patch E2)
        if (itr->second.empty())
'@ 'the release in ForgetBot'


# 7. Nearby bots (D9-bots-near-players.ps1) do not count bots in the shadow copy, and
#    a bot it brings from the shadow copy arrives in the real map in one move.
$nearby = 'core/modules/mod-playerbots/src/Ai/Coa/World/WildcardNearbyBots.h'
if (-not (Test-Path $nearby)) { throw "D9-bots-near-players.ps1 did not run: $nearby is missing" }
Edit-Squid $nearby @'
                if (bot && bot->IsInWorld() && bot->GetMapId() == player->GetMapId() &&
                    (!player->GetGroup() || bot->GetGroup() != player->GetGroup()) &&
'@ @'
                if (bot && bot->IsInWorld() && bot->GetMapId() == player->GetMapId() &&
                    !(bot->FindMap() && bot->FindMap()->IsWcmeShadowLayer()) &&
                    (!player->GetGroup() || bot->GetGroup() != player->GetGroup()) &&
'@ 'the bot count in CountInRange'
Edit-Squid $nearby @'
            if (!bot->TeleportTo(mapId, at.x, at.y, ground + 0.1f, facing))
                return false;
'@ @'
            bool const fromShadow = bot->WcmeInShadowLayer;
            bot->WcmeInShadowLayer = false;  // Wildcard (patch E2)
            if (!bot->TeleportTo(mapId, at.x, at.y, ground + 0.1f, facing, 0, nullptr,
                                 bot->FindMap() && bot->FindMap()->IsWcmeShadowLayer() && bot->GetMapId() == mapId))
            {
                bot->WcmeInShadowLayer = fromShadow;
                return false;
            }
'@ 'the teleport in Move'
