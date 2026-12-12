# Warsong Gulch bots vary their routes (James, 11 Dec 2026: "they take the same path to and from one base to
# another ... incorporate the two paths into a base and three paths out of the base"). SQUID scored its waypoint
# paths the same way for every bot (distance from the bot plus distance to the target), picked again at every step,
# and walked the last 100 yards by the shortest path, so every bot went in and out through the same door.
# Now each attacker heading for the enemy flag commits to one of two ways in (the main tunnel, or the flank and ramp),
# and a flag carrier leaving the enemy base commits to one of three ways out (the tunnel; the ramp and the far flank;
# the ramp, the graveyard and its cliff jump). Attackers split by role so they still travel in small groups; a flag
# carrier rolls 35/35/30 and avoids a way out where enemies stand. A bot keeps its route through fights and only drops
# it when it dies, its objective changes or it ends up far from the route. All routes are SQUID's own WSG waypoints.
# A bot that gets no closer to its next waypoint for 6 s (a spot the navmesh cannot reach) gives the route up, logs
# the waypoint under wcme.bg, and is moved by SQUID for 30 s (James, 12 Dec: bots stood still on the new routes).
# Also: the random spread around a spot (midfield roam, graveyard camping, defenders' hiding spots) had its height
# check backwards, so every bot stood on the same point; a spread spot is now used only on the same level as the
# spot, in its line of sight and on the navmesh.
# Each route picked is logged under wcme.bg (Server.log). Setting AiPlayerbot.WildcardWsgRoutes (1 on, 0 = as before),
# read at server start. Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Warsong Gulch bots take two ways into a base and three ways out"
$src = 'core/modules/mod-playerbots/src'

$anchor = '    bool fastReactInBG;'
Edit-Core "$src/PlayerbotAIConfig.h" $anchor ($anchor + @'

    // Wildcard (patch A7): Warsong Gulch attackers and flag carriers commit to one of several routes.
    bool wildcardWsgRoutes;
'@) 'the fastReactInBG member'

$anchor = '        pvpProhibitedAreaIds);'
Edit-Core "$src/PlayerbotAIConfig.cpp" $anchor ($anchor + @'

    wildcardWsgRoutes = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardWsgRoutes", true);
'@) 'the end of the pvpProhibitedAreaIds read'

$anchor = '    uint32 lastStep = 0;    // getMSTime() of its last few steps out'
Edit-Core "$src/Ai/Base/Actions/BattleGroundTactics.h" $anchor ($anchor + @'

    // Wildcard (patch A7): the Warsong Gulch route this bot follows and its next waypoint.
    bool wsFollowRoute(Battleground* bg);
    bool wsStartRoute(Position const& goal);
    bool wsHoldRoute();
    uint8 wsRoute = 0;
    uint32 wsRouteNext = 0;
    uint32 wsRouteInstance = 0;
    uint32 wsRouteDroppedAt = 0;  // getMSTime() when a route was given up as unwalkable; none is picked for 10 s
    uint32 wsRouteRefusedSince = 0;  // getMSTime() of the first of the refused moves in a row; dropped after 8 s
    uint32 wsRouteLastStepAt = 0;     // getMSTime() of the last route step; a longer gap restarts the progress watch
    uint32 wsRouteProgressAt = 0;     // getMSTime() the bot last got 3 yd closer to its next waypoint
    uint32 wsRouteProgressIndex = 0;
    float wsRouteBestDistance = 0.0f;
    uint32 wsRoutePause = 0;          // ms SQUID moves the bot after a route is given up
'@) 'the lastStep member of BGTactics'

$anchor = '#include <mutex>'
Edit-Core "$src/Ai/Base/Actions/BattleGroundTactics.cpp" $anchor ($anchor + "`n#include <array>") 'the mutex include'

$anchor = 'static std::vector<std::pair<uint8, uint32>> AV_AttackObjectives_Horde = {'
Edit-Core "$src/Ai/Base/Actions/BattleGroundTactics.cpp" $anchor (@'
// Wildcard (patch A7): Warsong Gulch routes built from the waypoint paths above. "Into" routes end in the enemy flag
// room; "out of" routes start in the enemy flag room and end in the bot's own.
namespace
{
enum WsgRoute : uint8
{
    WSG_ROUTE_NONE,
    WSG_ROUTE_INTO_ALLIANCE_TUNNEL,
    WSG_ROUTE_INTO_ALLIANCE_RAMP,
    WSG_ROUTE_INTO_HORDE_TUNNEL,
    WSG_ROUTE_INTO_HORDE_RAMP,
    WSG_ROUTE_OUT_OF_ALLIANCE_TUNNEL,
    WSG_ROUTE_OUT_OF_ALLIANCE_RAMP,
    WSG_ROUTE_OUT_OF_ALLIANCE_GRAVEYARD,
    WSG_ROUTE_OUT_OF_HORDE_TUNNEL,
    WSG_ROUTE_OUT_OF_HORDE_RAMP,
    WSG_ROUTE_OUT_OF_HORDE_GRAVEYARD,
    WSG_ROUTE_COUNT
};

char const* const WsgRouteNames[WSG_ROUTE_COUNT] = {
    "none",
    "into the Alliance base by the tunnel",
    "into the Alliance base by the south flank and ramp",
    "into the Horde base by the tunnel",
    "into the Horde base by the north flank and ramp",
    "out of the Alliance base by the tunnel",
    "out of the Alliance base by the ramp and south flank",
    "out of the Alliance base by the graveyard jump",
    "out of the Horde base by the tunnel",
    "out of the Horde base by the ramp and north flank",
    "out of the Horde base by the graveyard jump",
};

using WsgRoutePoints = std::vector<Position>;

void AddWsgLeg(WsgRoutePoints& route, BattleBotPath const& path, bool reverse, size_t first = 0,
               size_t last = SIZE_MAX)
{
    if (path.empty())
        return;
    last = std::min(last, path.size() - 1);
    if (first > last)
        return;
    for (size_t step = 0; step <= last - first; ++step)
    {
        BattleBotWaypoint const& point = path[reverse ? last - step : first + step];
        route.emplace_back(point.x, point.y, point.z);
    }
}

struct WsgRouteTable
{
    std::array<WsgRoutePoints, WSG_ROUTE_COUNT> routes;
    std::array<uint32, WSG_ROUTE_COUNT> jumpTops;
};

WsgRouteTable const& WsgTable()
{
    static WsgRouteTable const table = []
    {
        WsgRouteTable result;
        result.jumpTops.fill(UINT32_MAX);
        std::array<WsgRoutePoints, WSG_ROUTE_COUNT>& built = result.routes;

        AddWsgLeg(built[WSG_ROUTE_INTO_ALLIANCE_TUNNEL], vPath_WSG_AllianceTunnel_to_HordeTunnel, false);
        AddWsgLeg(built[WSG_ROUTE_INTO_ALLIANCE_TUNNEL], vPath_WSG_AllianceTunnel_to_AllianceFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_INTO_ALLIANCE_RAMP], vPath_WSG_HordeGraveyardLower_to_AllianceFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_INTO_HORDE_TUNNEL], vPath_WSG_AllianceTunnel_to_HordeTunnel, true);
        AddWsgLeg(built[WSG_ROUTE_INTO_HORDE_TUNNEL], vPath_WSG_HordeTunnel_to_HordeFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_INTO_HORDE_RAMP], vPath_WSG_AllianceGraveyardLower_to_HordeFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_TUNNEL], vPath_WSG_AllianceTunnel_to_AllianceFlagRoom, true);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_TUNNEL], vPath_WSG_AllianceTunnel_to_HordeTunnel, true);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_TUNNEL], vPath_WSG_HordeTunnel_to_HordeFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_RAMP], vPath_WSG_AllianceFlagRoom_to_AllianceGraveyard, false, 0, 5);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_RAMP], vPath_WSG_AllianceGraveyard_to_AllianceTunnel, false, 5, 12);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_RAMP], vPath_WSG_HordeGraveyardLower_to_AllianceFlagRoom, true, 0, 5);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_RAMP], vPath_WSG_HordeTunnel_to_HordeFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_GRAVEYARD], vPath_WSG_AllianceFlagRoom_to_AllianceGraveyard, false);
        result.jumpTops[WSG_ROUTE_OUT_OF_ALLIANCE_GRAVEYARD] =
            uint32(built[WSG_ROUTE_OUT_OF_ALLIANCE_GRAVEYARD].size()) + 1;
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_GRAVEYARD], vPath_WSG_AllianceGraveyardJump, false);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_ALLIANCE_GRAVEYARD], vPath_WSG_AllianceGraveyardLower_to_HordeFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_TUNNEL], vPath_WSG_HordeTunnel_to_HordeFlagRoom, true);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_TUNNEL], vPath_WSG_AllianceTunnel_to_HordeTunnel, false);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_TUNNEL], vPath_WSG_AllianceTunnel_to_AllianceFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_RAMP], vPath_WSG_HordeFlagRoom_to_HordeGraveyard, false, 0, 5);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_RAMP], vPath_WSG_HordeGraveyard_to_HordeTunnel, false, 3, 11);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_RAMP], vPath_WSG_AllianceGraveyardLower_to_HordeFlagRoom, true, 0, 6);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_RAMP], vPath_WSG_AllianceTunnel_to_AllianceFlagRoom, false);

        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_GRAVEYARD], vPath_WSG_HordeFlagRoom_to_HordeGraveyard, false);
        result.jumpTops[WSG_ROUTE_OUT_OF_HORDE_GRAVEYARD] =
            uint32(built[WSG_ROUTE_OUT_OF_HORDE_GRAVEYARD].size()) + 1;
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_GRAVEYARD], vPath_WSG_HordeGraveyardJump, false);
        AddWsgLeg(built[WSG_ROUTE_OUT_OF_HORDE_GRAVEYARD], vPath_WSG_HordeGraveyardLower_to_AllianceFlagRoom, false);

        return result;
    }();
    return table;
}

std::array<WsgRoutePoints, WSG_ROUTE_COUNT> const& WsgRoutes()
{
    return WsgTable().routes;
}

uint32 WsgJumpTop(WsgRoutePoints const& route)
{
    return WsgTable().jumpTops[&route - WsgRoutes().data()];
}

bool IsWsgJumpTop(WsgRoutePoints const& route, uint32 index)
{
    return index == WsgJumpTop(route);
}

bool IsWsgSpotReachable(Player* bot, Position const& origin, float x, float y, float z)
{
    if (z == VMAP_INVALID_HEIGHT_VALUE || std::fabs(z - origin.GetPositionZ()) > 6.0f)
        return false;

    float const eyes = 2.0f;
    if (!bot->GetMap()->isInLineOfSight(origin.GetPositionX(), origin.GetPositionY(), origin.GetPositionZ() + eyes, x,
                                        y, z + eyes, bot->GetPhaseMask(), LINEOFSIGHT_ALL_CHECKS,
                                        VMAP::ModelIgnoreFlags::Nothing))
        return false;

    PathGenerator path(bot);
    path.CalculatePath(x, y, z, false);
    return !(path.GetPathType() & (PATHFIND_NOPATH | PATHFIND_FARFROMPOLY_END));
}
}

'@ + $anchor) 'the AV attack objectives for the Horde'

$anchor = @'
        if (!moveToObjective(false))
            if (!selectObjectiveWp(*vPaths))
                return moveToObjective(true);
'@
Edit-Core "$src/Ai/Base/Actions/BattleGroundTactics.cpp" $anchor (@'
        if (bgType == BATTLEGROUND_WS && wsFollowRoute(bg))
            return true;

'@ + $anchor) 'the waypoint fallback in "move to objective"'

$anchor = '                    if (rz == VMAP_INVALID_HEIGHT_VALUE)'
Edit-Core "$src/Ai/Base/Actions/BattleGroundTactics.cpp" $anchor @'
                    if (sPlayerbotAIConfig.wildcardWsgRoutes ? IsWsgSpotReachable(bot, origin, rx, ry, rz)
                                                             : rz == VMAP_INVALID_HEIGHT_VALUE)
'@.TrimEnd("`n") 'the height check in the Warsong Gulch SetSafePos'

$anchor = 'uint8 BGTactics::StuckState(Battleground* bg)'
Edit-Core "$src/Ai/Base/Actions/BattleGroundTactics.cpp" $anchor (@'
// Wildcard (patch A7): picks a route when an attacker sets off for the enemy flag (120 yards or more away, off its
// own graveyard's ledge) or a flag carrier leaves the enemy flag room, starting at the route's nearest waypoint.
bool BGTactics::wsStartRoute(Position const& goal)
{
    TeamId const team = bot->GetTeamId();
    bool const alliance = team == TEAM_ALLIANCE;
    Position const enemyFlag = alliance ? WS_FLAG_POS_HORDE : WS_FLAG_POS_ALLIANCE;
    Position const ownFlag = alliance ? WS_FLAG_POS_ALLIANCE : WS_FLAG_POS_HORDE;
    Position const ownGraveyard = alliance ? WS_GY_CAMPING_ALLIANCE : WS_GY_CAMPING_HORDE;
    bool const hasFlag = bot->HasAura(BG_WS_SPELL_WARSONG_FLAG) || bot->HasAura(BG_WS_SPELL_SILVERWING_FLAG);

    std::vector<std::pair<uint8, float>> choices;
    if (hasFlag)
    {
        if (bot->GetExactDist2d(enemyFlag) > 60.0f || goal.GetExactDist2d(ownFlag) > 60.0f)
            return false;

        uint8 const first = alliance ? WSG_ROUTE_OUT_OF_HORDE_TUNNEL : WSG_ROUTE_OUT_OF_ALLIANCE_TUNNEL;
        float const weights[3] = {35.0f, 35.0f, 30.0f};
        TeamId const enemy = alliance ? TEAM_HORDE : TEAM_ALLIANCE;
        for (uint8 offset = 0; offset < 3; ++offset)
        {
            WsgRoutePoints const& route = WsgRoutes()[first + offset];
            uint32 enemies = 0;
            for (uint32 index : {3u, 7u, 11u})
                if (index < route.size())
                    enemies += getPlayersInArea(enemy, route[index], 20.0f);
            choices.emplace_back(first + offset, weights[offset] / (1.0f + 2.0f * enemies));
        }
    }
    else
    {
        if (goal.GetExactDist2d(enemyFlag) > 60.0f || bot->GetExactDist2d(enemyFlag) < 120.0f ||
            bot->GetExactDist2d(ownGraveyard) < 40.0f)
            return false;

        uint8 const tunnel = alliance ? WSG_ROUTE_INTO_HORDE_TUNNEL : WSG_ROUTE_INTO_ALLIANCE_TUNNEL;
        uint8 const ramp = alliance ? WSG_ROUTE_INTO_HORDE_RAMP : WSG_ROUTE_INTO_ALLIANCE_RAMP;
        uint32 const role = context->GetValue<uint32>("bg role")->Get();
        bool const prefersTunnel = ((role + bot->GetGUID().GetCounter()) & 1) == 0;
        choices.emplace_back(tunnel, prefersTunnel ? 70.0f : 30.0f);
        choices.emplace_back(ramp, prefersTunnel ? 30.0f : 70.0f);
    }

    float total = 0.0f;
    std::vector<std::pair<uint8, uint32>> reachable;
    std::vector<float> weights;
    for (auto const& [route, weight] : choices)
    {
        WsgRoutePoints const& points = WsgRoutes()[route];
        uint32 const searched = hasFlag ? 3 : std::max<uint32>(1, uint32(points.size() * 6 / 10));
        uint32 nearest = 0;
        float nearestDistance = FLT_MAX;
        for (uint32 index = 0; index < searched; ++index)
        {
            float const distance = bot->GetExactDist2d(points[index]);
            if (distance < nearestDistance)
            {
                nearestDistance = distance;
                nearest = index;
            }
        }
        if (nearestDistance > 130.0f)
            continue;
        reachable.emplace_back(route, nearest);
        weights.push_back(weight);
        total += weight;
    }
    if (reachable.empty() || (!hasFlag && reachable.size() < choices.size()))
        return false;

    float roll = frand(0.0f, total);
    size_t chosen = 0;
    while (chosen + 1 < reachable.size() && roll >= weights[chosen])
        roll -= weights[chosen++];

    wsRoute = reachable[chosen].first;
    wsRouteNext = reachable[chosen].second;
    wsRouteRefusedSince = 0;
    wsRouteLastStepAt = 0;
    LOG_INFO("wcme.bg", "Warsong Gulch: {} ({}, {}) goes {}", bot->GetName(), alliance ? "Alliance" : "Horde",
             hasFlag ? "flag carrier" : "attacker", WsgRouteNames[wsRoute]);
    return true;
}

// Wildcard (patch A7): one step along the bot's Warsong Gulch route. False hands the bot back to SQUID's own
// movement: no route, the route is over, the objective moved elsewhere or the bot is far off the route.
bool BGTactics::wsFollowRoute(Battleground* bg)
{
    if (!sPlayerbotAIConfig.wildcardWsgRoutes)
        return false;

    if (wsRouteInstance != bg->GetInstanceID() || !bot->IsAlive())
    {
        wsRouteInstance = bg->GetInstanceID();
        wsRoute = WSG_ROUTE_NONE;
        if (!bot->IsAlive())
            return false;
    }

    PositionInfo objective = context->GetValue<PositionMap&>("position")->Get()["bg objective"];
    if (!objective.isSet())
    {
        wsRoute = WSG_ROUTE_NONE;
        return false;
    }
    Position const goal(objective.x, objective.y, objective.z);

    if (wsRoute == WSG_ROUTE_NONE)
    {
        if (wsRouteDroppedAt && getMSTimeDiff(wsRouteDroppedAt, getMSTime()) < wsRoutePause)
            return false;
        wsRouteDroppedAt = 0;
        if (!wsStartRoute(goal))
            return false;
    }

    WsgRoutePoints const& route = WsgRoutes()[wsRoute];
    Position const ownGraveyard = bot->GetTeamId() == TEAM_ALLIANCE ? WS_GY_CAMPING_ALLIANCE : WS_GY_CAMPING_HORDE;
    if (route.back().GetExactDist2d(goal) > 60.0f || bot->GetExactDist2d(ownGraveyard) < 40.0f)
    {
        wsRoute = WSG_ROUTE_NONE;
        return false;
    }

    if (wsRouteNext < route.size() && bot->GetExactDist2d(route[wsRouteNext]) > 30.0f)
    {
        uint32 nearest = wsRouteNext;
        for (uint32 index = wsRouteNext + 1; index < route.size(); ++index)
            if (bot->GetExactDist2d(route[index]) < bot->GetExactDist2d(route[nearest]))
                nearest = index;
        wsRouteNext = nearest;
    }

    uint32 const jumpTop = WsgJumpTop(route);
    if (jumpTop != UINT32_MAX && wsRouteNext > jumpTop &&
        bot->GetPositionZ() > route[jumpTop + 1].GetPositionZ() + 6.0f && bot->GetExactDist2d(route[jumpTop]) < 60.0f)
        wsRouteNext = jumpTop;

    uint32 const window = std::min<uint32>(wsRouteNext + 6, route.size());
    for (uint32 index = window; index-- > wsRouteNext;)
    {
        if (bot->GetExactDist2d(route[index]) < (IsWsgJumpTop(route, index) ? 3.5f : 8.0f))
        {
            wsRouteNext = index + 1;
            wsRouteRefusedSince = 0;
            break;
        }
    }

    if (wsRouteNext >= route.size())
    {
        wsRoute = WSG_ROUTE_NONE;
        return false;
    }

    if (bot->GetExactDist2d(route[wsRouteNext]) > 130.0f)
    {
        wsRoute = WSG_ROUTE_NONE;
        wsRouteDroppedAt = getMSTime();
        wsRoutePause = 10 * IN_MILLISECONDS;
        return false;
    }

    uint32 const now = getMSTime();
    float const distance = bot->GetExactDist2d(route[wsRouteNext]);
    if (!wsRouteLastStepAt || getMSTimeDiff(wsRouteLastStepAt, now) > 2 * IN_MILLISECONDS ||
        wsRouteProgressIndex != wsRouteNext || distance < wsRouteBestDistance - 3.0f || !botAI->CanMove())
    {
        wsRouteProgressIndex = wsRouteNext;
        wsRouteBestDistance = distance;
        wsRouteProgressAt = now;
    }
    wsRouteLastStepAt = now;
    if (getMSTimeDiff(wsRouteProgressAt, now) > 6 * IN_MILLISECONDS)
    {
        Position const& stuckAt = route[wsRouteNext];
        LOG_INFO("wcme.bg", "Warsong Gulch: {} stuck {:.0f} yd from waypoint {} ({:.1f}, {:.1f}, {:.1f}) going {}; "
                 "route given up", bot->GetName(), distance, wsRouteNext, stuckAt.GetPositionX(),
                 stuckAt.GetPositionY(), stuckAt.GetPositionZ(), WsgRouteNames[wsRoute]);
        wsRoute = WSG_ROUTE_NONE;
        wsRouteDroppedAt = now;
        wsRoutePause = 30 * IN_MILLISECONDS;
        return false;
    }

    uint32 const mapId = bg->GetMapId();
    if (wsRouteNext > 0 && IsWsgJumpTop(route, wsRouteNext - 1) && bot->GetExactDist2d(route[wsRouteNext - 1]) < 3.5f)
    {
        Position const& landing = route[wsRouteNext];
        if (JumpTo(mapId, landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ()))
        {
            wsRouteRefusedSince = 0;
            return true;
        }
        return wsHoldRoute();
    }

    uint32 target = wsRouteNext;
    if (!IsWsgJumpTop(route, target) && target + 1 < route.size() && !IsWsgJumpTop(route, target + 1))
        ++target;

    Position const& point = route[target];
    float x = point.GetPositionX();
    float y = point.GetPositionY();
    if (!IsWsgJumpTop(route, target))
    {
        x += frand(-1.0f, 1.0f);
        y += frand(-1.0f, 1.0f);
    }
    if (MoveTo(mapId, x, y, point.GetPositionZ()))
    {
        wsRouteRefusedSince = 0;
        return true;
    }
    return wsHoldRoute();
}

// Wildcard (patch A7): a refused move (rooted, waiting on its last move) keeps the route; after 8 s of refusals
// while it could move, the route is given up as unwalkable.
bool BGTactics::wsHoldRoute()
{
    if (!botAI->CanMove())
        return true;

    uint32 const now = getMSTime();
    if (!wsRouteRefusedSince)
        wsRouteRefusedSince = now;
    if (getMSTimeDiff(wsRouteRefusedSince, now) < 8 * IN_MILLISECONDS)
        return true;

    wsRoute = WSG_ROUTE_NONE;
    wsRouteRefusedSince = 0;
    wsRouteDroppedAt = now;
    wsRoutePause = 10 * IN_MILLISECONDS;
    return false;
}

'@ + $anchor) 'the StuckState definition'
