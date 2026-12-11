# Bots stop turning up inside walls, on roofs and over the canal in the capitals (James, 11 Dec 2026, Stormwind: "keep
# seeing bots walk through walls and buildings or fall of the bridges"). A bot visiting a city aims at a random spot 2
# to 8 yards from one of the city's fixed points, at the point's height, and nothing checked that spot: some fell inside
# a building, on a roof or above the canal. A bot too far away to walk is teleported straight onto the spot, and a bot
# that cannot reach a spot for 90 seconds is teleported onto it too, in full view of players. Now a city spot on the
# bot's own map, in a grid already loaded, must stand on floor within 3 yards of the point's height, out of water, with
# the point in line of sight; after four failed tries the fixed point itself is used (the check is skipped when SQUID
# only asks whether a city visit is possible). And the 90-second stuck-teleport
# is skipped while a real player is within view of the bot or of where it would land; the bot takes a random step
# instead and goes idle when its activity times out. At most every 10 minutes Server.log (wcme.citybots) counts the
# spots checked, the spots that fell back to the fixed point, the stuck-teleports made, those made in view of a real
# player and those skipped, so switching the setting off gives the before figures. Setting
# AiPlayerbot.WildcardSafeCitySpots (1 on, 0 = as before), read at server start. Run by the build from the workspace
# root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: city bots aim at standable spots and do not teleport in view of players"
$src = 'core/modules/mod-playerbots/src'

$anchor = '    uint32 coaCityStayMaxMinutes;'
Edit-Core "$src/PlayerbotAIConfig.h" $anchor ($anchor + @'

    // Wildcard (patch B4): city spots are checked for floor and line of sight; no stuck-teleport in view of players.
    bool wildcardSafeCitySpots;
'@) 'the coaCityStayMaxMinutes member'

$anchor = '    coaCityStayMaxMinutes = sConfigMgr->'
Edit-Core "$src/PlayerbotAIConfig.cpp" $anchor (@'
    wildcardSafeCitySpots = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardSafeCitySpots", true);

'@ + $anchor) 'the CoaCityStayMaxMinutes read'

$rpg = "$src/Ai/World/Rpg/Action/NewRpgBaseAction.cpp"

$anchor = '#include "PathGenerator.h"'
Edit-Core $rpg $anchor ($anchor + @'

#include "CellImpl.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
'@) 'the PathGenerator include'

$anchor = 'bool NewRpgBaseAction::MoveFarTo(WorldPosition dest)'
Edit-Core $rpg $anchor (@'
// Wildcard (patch B4): stuck-teleports out of view of real players, and the 10-minute city bot counts.
namespace
{
constexpr uint32 WildcardCitySpotTries = 4;
constexpr float WildcardCitySpotMaxRise = 3.0f;
constexpr float WildcardEyeHeight = 2.0f;
constexpr uint32 WildcardCityReportMs = 10 * MINUTE * IN_MILLISECONDS;

std::atomic<uint32> wildcardSpotsChecked{0};
std::atomic<uint32> wildcardSpotsFellBack{0};
std::atomic<uint32> wildcardStuckTeleports{0};
std::atomic<uint32> wildcardStuckTeleportsSeen{0};
std::atomic<uint32> wildcardStuckTeleportsSkipped{0};
std::atomic<uint32> wildcardLastCityReport{0};

void WildcardReportCityBots()
{
    uint32 const now = getMSTime();
    uint32 last = wildcardLastCityReport.load();
    if (!last)
    {
        wildcardLastCityReport.compare_exchange_strong(last, now);
        return;
    }
    if (getMSTimeDiff(last, now) < WildcardCityReportMs || !wildcardLastCityReport.compare_exchange_strong(last, now))
        return;
    LOG_INFO("wcme.citybots",
             "City bots since the last report (safe spots {}): {} city spots checked, {} fell back to the fixed point; {} "
             "stuck-teleports, {} of them in view of a real player, {} skipped",
             sPlayerbotAIConfig.wildcardSafeCitySpots ? "on" : "off", wildcardSpotsChecked.exchange(0),
             wildcardSpotsFellBack.exchange(0), wildcardStuckTeleports.exchange(0),
             wildcardStuckTeleportsSeen.exchange(0), wildcardStuckTeleportsSkipped.exchange(0));
}

struct WildcardRealPlayerWithin
{
    float x;
    float y;
    float z;
    float range;
    bool operator()(Player* player) const
    {
        return player->IsInWorld() && player->GetSession() && !player->GetSession()->IsBot() &&
               player->GetExactDist(x, y, z) <= range;
    }
};

bool WildcardRealPlayerNear(Player* bot, float x, float y, float z, float range)
{
    WildcardRealPlayerWithin check{x, y, z, range};
    Player* found = nullptr;
    Acore::PlayerSearcher<WildcardRealPlayerWithin> searcher(bot, found, check);
    Cell::VisitObjects(x, y, bot->GetMap(), searcher, range);
    return found != nullptr;
}

bool WildcardTeleportInView(Player* bot, WorldPosition const& dest)
{
    float const range = bot->GetMap()->GetVisibilityRange();
    if (WildcardRealPlayerNear(bot, bot->GetPositionX(), bot->GetPositionY(), bot->GetPositionZ(), range))
        return true;
    return dest.GetMapId() == bot->GetMapId() &&
           WildcardRealPlayerNear(bot, dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ(), range);
}
}

'@ + $anchor) 'the MoveFarTo definition'

$anchor = 'WorldPosition NewRpgBaseAction::SelectRandomCityPos(Player* bot, char const** city)'
Edit-Core $rpg $anchor (@'
// Wildcard (patch B4): city spots that stand on floor in line of sight of the city's fixed point.
namespace
{
thread_local bool wildcardCityAvailabilityOnly = false;

bool WildcardStandableSpot(Map const* map, uint32 phaseMask, CityPoint const& point, float x, float y, float& z)
{
    float const ground = map->GetHeight(phaseMask, x, y, point.z + WildcardEyeHeight, true, 10.0f);
    if (ground <= INVALID_HEIGHT || std::fabs(ground - point.z) > WildcardCitySpotMaxRise)
        return false;
    if (map->IsInWater(phaseMask, x, y, ground, DEFAULT_COLLISION_HEIGHT))
        return false;
    if (!map->isInLineOfSight(point.x, point.y, point.z + WildcardEyeHeight, x, y, ground + WildcardEyeHeight,
                              phaseMask, LINEOFSIGHT_ALL_CHECKS, VMAP::ModelIgnoreFlags::Nothing))
        return false;
    z = ground;
    return true;
}

WorldPosition WildcardCitySpot(Player* bot, CityPoint const& point)
{
    WorldPosition const fixedPoint(point.mapId, point.x, point.y, point.z);
    Map* map = bot->GetMap();
    if (point.mapId != bot->GetMapId() || !map->IsGridCreated(point.x, point.y))
        return fixedPoint;

    ++wildcardSpotsChecked;
    for (uint32 attempt = 0; attempt < WildcardCitySpotTries; ++attempt)
    {
        float const angle = frand(0.0f, 2 * float(M_PI));
        float const radius = frand(2.0f, 8.0f);
        float const x = point.x + radius * std::cos(angle);
        float const y = point.y + radius * std::sin(angle);
        float z = point.z;
        if (map->IsGridCreated(x, y) && WildcardStandableSpot(map, bot->GetPhaseMask(), point, x, y, z))
            return WorldPosition(point.mapId, x, y, z);
    }
    ++wildcardSpotsFellBack;
    return fixedPoint;
}

}

'@ + $anchor) 'the SelectRandomCityPos definition'

$anchor = @'
    CityPoint const* point = pool[urand(0, pool.size() - 1)];
    if (city)
        *city = point->city;
'@
Edit-Core $rpg $anchor ($anchor + @'
    WildcardReportCityBots();
    if (sPlayerbotAIConfig.wildcardSafeCitySpots && !wildcardCityAvailabilityOnly)
        return WildcardCitySpot(bot, *point);
'@) 'the city point pick in SelectRandomCityPos'

$anchor = @'
        botAI->rpgInfo.stuckAttempts = 0;
        AreaTableEntry const* entry = sAreaTableStore.LookupEntry(bot->GetZoneId());
'@
Edit-Core $rpg $anchor (@'
        botAI->rpgInfo.stuckAttempts = 0;
        WildcardReportCityBots();
        bool const inView = WildcardTeleportInView(bot, dest);
        if (inView && sPlayerbotAIConfig.wildcardSafeCitySpots)
        {
            ++wildcardStuckTeleportsSkipped;
            return false;
        }
        ++wildcardStuckTeleports;
        if (inView)
            ++wildcardStuckTeleportsSeen;
        AreaTableEntry const* entry = sAreaTableStore.LookupEntry(bot->GetZoneId());
'@) 'the stuck-teleport in MoveFarTo'

$anchor = '                   SelectRandomCityPos(bot) != WorldPosition();'
Edit-Core $rpg $anchor @'
                   [&]
                   {
                       wildcardCityAvailabilityOnly = true;
                       bool const available = SelectRandomCityPos(bot) != WorldPosition();
                       wildcardCityAvailabilityOnly = false;
                       return available;
                   }();
'@.TrimEnd("`n") 'the city availability check in CheckRpgStatusAvailable'
