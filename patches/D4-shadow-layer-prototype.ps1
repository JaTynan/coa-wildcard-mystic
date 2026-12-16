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
# The shadow copy: loads database spawns around its bots only (grids load lazily), never saves respawn times or an
# instance id to the database, has no boats or zeppelins, and stays loaded until shutdown. A bot saved while in it
# logs back in at the same place (instance id 0); bots log in to the shadow copy and come out within a second if a
# player is near. Once a minute Timing.log (logger time.update) gets one "Shadow layer:" line per map.
#
# Off by default: Wildcard.ShadowLayer.Enable = 0 (read once at start). Needs C1-map-timing-log.ps1 first (its
# include line in MapMgr.cpp is part of an anchor). Run by the build from the workspace root. Listed in CHANGES.md.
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

// Wildcard (patch D4): settings of the shadow copies of continents, read once at start.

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
    float swapInRange = 250.0f;
    float swapOutRange = 350.0f;
    uint32_t checkMs = 1000;
    uint32_t swapsPerCheck = 10;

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
        config.swapInRange = sConfigMgr->GetOption<float>("Wildcard.ShadowLayer.SwapInRange", 250.0f);
        config.swapOutRange = (std::max)(sConfigMgr->GetOption<float>("Wildcard.ShadowLayer.SwapOutRange", 350.0f),
                                         config.swapInRange + 50.0f);
        config.checkMs = (std::max)(sConfigMgr->GetOption<uint32_t>("Wildcard.ShadowLayer.CheckMs", 1000), 100u);
        config.swapsPerCheck = (std::max)(sConfigMgr->GetOption<uint32_t>("Wildcard.ShadowLayer.SwapsPerCheck", 10), 1u);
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
    // Wildcard (patch D4): a shadow copy of a continent, for bots far from every real player.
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
    // Wildcard (patch D4): the shadow copy of a continent, or nullptr. Created on the world thread at the first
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
    Map* m = CreateBaseMap(id);

    if (m && m->Instanceable())
'@ @'
    // Wildcard (patch D4): a bot the swap check placed in the shadow layer enters the continent's shadow copy.
    if (entry && player && !entry->Instanceable() && player->WcmeInShadowLayer &&
        player->GetScriptedPrivateMapId() != id && player->GetSession() && player->GetSession()->IsBot())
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
    if (!config.enabled)
        return;

    for (uint32 mapId : config.maps)
    {
        MapEntry const* entry = sMapStore.LookupEntry(mapId);
        if (!entry || entry->Instanceable())
        {
            LOG_ERROR("maps", "Shadow layer: map {} is not a continent, so it gets no shadow copy", mapId);
            continue;
        }

        Map* parent = CreateBaseMap(mapId);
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

# 3. Player: which layer a bot belongs to, and no shadow instance id saved to the database.
$playerH = 'core/src/server/game/Entities/Player/Player.h'
Edit-Core $playerH @'
    explicit Player(WorldSession* session);
'@ @'
    explicit Player(WorldSession* session);
    // Wildcard (patch D4): a bot in the shadow layer enters a continent's shadow copy (bots only, set by the swap
    // check; true so bots log in to the shadow copy and come out at once when a real player is near).
    bool WcmeInShadowLayer = true;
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
#include "WorldSessionMgr.h"
#include <unordered_map>
#include <vector>

// Wildcard (patch D4): once a second, bots near a real player (or grouped with one, or with a bot that is) move to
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
        for (auto const& [accountId, session] : sWorldSessionMgr->GetAllSessions())
        {
            Player* player = session ? session->GetPlayer() : nullptr;
            if (!player || !player->IsInWorld() || !player->FindMap() || !config.Covers(player->GetMapId()))
                continue;
            if (session->IsBot())
                bots.push_back(player);
            else
                humans[player->GetMapId()].push_back(player->GetPosition());
        }

        uint32 swaps = 0;
        for (Player* bot : bots)
        {
            Map* map = bot->GetMap();
            bool const inShadow = map->IsWcmeShadowLayer();
            Counts& counts = _counts[bot->GetMapId()];
            ++(inShadow ? counts.shadowSeen : counts.realSeen);
            if (swaps >= config.swapsPerCheck || !CanSwap(bot))
                continue;

            bool const wantReal = WantsReal(bot, humans, inShadow ? config.swapInRange : config.swapOutRange);
            if (wantReal != inShadow || (!wantReal && bot->IsInCombat()))
                continue;

            bot->WcmeInShadowLayer = !wantReal;
            if (bot->TeleportTo(bot->GetMapId(), bot->GetPositionX(), bot->GetPositionY(), bot->GetPositionZ(),
                                bot->GetOrientation(), 0, nullptr, true))
            {
                ++swaps;
                ++(wantReal ? counts.toReal : counts.toShadow);
            }
            else
                bot->WcmeInShadowLayer = inShadow;
        }

        ++_checks;
        if (_logTimer >= 60000)
        {
            for (auto const& [mapId, counts] : _counts)
                LOG_INFO("time.update", "Shadow layer: map {}: about {} bots in the shadow copy and {} in the real map; "
                         "{} moved to the real map and {} to the shadow copy in {} checks; {} real players",
                         mapId, counts.shadowSeen / _checks, counts.realSeen / _checks, counts.toReal,
                         counts.toShadow, _checks, humans[mapId].size());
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
        uint32 toReal = 0;
        uint32 toShadow = 0;
    };

    static bool CanSwap(Player* bot)
    {
        return bot->IsAlive() && !bot->IsBeingTeleported() && !bot->IsInFlight() && !bot->GetTransport() &&
               !bot->GetMap()->IsScriptedPrivateInstance() && bot->GetSession() && !bot->GetSession()->PlayerLogout();
    }

    static bool NearHuman(Player* player, std::unordered_map<uint32, std::vector<Position>> const& humans, float range)
    {
        auto itr = humans.find(player->GetMapId());
        if (itr == humans.end())
            return false;
        for (Position const& human : itr->second)
            if (player->GetExactDist2d(human.GetPositionX(), human.GetPositionY()) < range)
                return true;
        return false;
    }

    static bool WantsReal(Player* bot, std::unordered_map<uint32, std::vector<Position>> const& humans, float range)
    {
        Group* group = bot->GetGroup();
        if (!group)
            return NearHuman(bot, humans, range);
        for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
        {
            Player* member = ref->GetSource();
            if (!member)
                continue;
            if (!member->GetSession() || !member->GetSession()->IsBot())
                return true;
            if (member->IsInWorld() && member->GetMapId() == bot->GetMapId() && NearHuman(member, humans, range))
                return true;
        }
        return false;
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
