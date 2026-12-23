# Player-hunter bots hunt players and brawl in battlegrounds (James, 11 Dec 2026: hunters "can be aggressive, no warning
# for players"; in battlegrounds "a small amount of bots less interested in objectives and more looking for fights",
# "If we can yes"). Needs A8-bot-goals.ps1 (WildcardGoals.h and its settings), which runs first.
# World: every 30 s the world thread lists the real players out in the open world who can be attacked (High Risk, or
# War Mode without the PvE marker; level MinTargetLevel or more; not resting in a city or inn, not in a sanctuary, a
# PvP-prohibited zone, an instance, on a flight path, a flying mount or a boat). For each one that no hunter has gone
# after lately, up to PerPlayer free player-hunter bots (main goal player hunter, random, awake with the "new rpg"
# strategy, out of combat, not borrowed by a CoA World event, not led by a real player, on the same map, within
# LevelRange levels and MaxDistance yards, of the other faction or facing a free-for-all player) are sent towards the
# player with SQUID's own "go grind" travel. Every 30 s for HuntMinutes, a hunter still travelling, or wandering more
# than 60 yards from the player, is sent to the player's new position. Then the player is left alone for
# CooldownMinutes. Hunters roam and fight whoever they meet, by the usual rules. Players get no warning. Players on
# a challenge that a death can end are left out (D9-bots-near-players.ps1). A hunter that
# cannot reach a player who stands still is moved there by SQUID's own stuck recovery after about 90 s, unless
# WildcardNearbyBots is on (D9-bots-near-players.ps1): then it picks something else to do.
# Battlegrounds: up to BgBrawlersPerTeam player-hunter bots of each team (lowest character ids first) leave the
# objective while an enemy player they can see is within BgBrawlRange yards and go for them; with no one in reach, with
# no path to them, and while carrying a flag, they play the objective as before.
# Settings: AiPlayerbot.WildcardHunters (0 off), .PerPlayer, .HuntMinutes, .CooldownMinutes, .LevelRange,
# .MinTargetLevel, .MaxDistance,
# .BgBrawlersPerTeam (0 off), .BgBrawlRange. Read at server start and on .reload config. Run by the build from the
# workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID's bots changed (or A8-bot-goals.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: player-hunter bots hunt players and brawl in battlegrounds (AiPlayerbot.WildcardHunters)"
$src = 'core/modules/mod-playerbots/src'

$file = "$src/PlayerbotAIConfig.h"
$anchor = "    // ---- end of CoA Live ----`n"
Edit-Core $file $anchor (@'
    // Wildcard (patch B0): player-hunter bots.
    bool wildcardHunters;
    uint32 wildcardHuntersPerPlayer;
    uint32 wildcardHuntersHuntMinutes;
    uint32 wildcardHuntersCooldownMinutes;
    uint32 wildcardHuntersLevelRange;
    uint32 wildcardHuntersMinTargetLevel;
    uint32 wildcardHuntersMaxDistance;
    uint32 wildcardHuntersBgBrawlersPerTeam;
    uint32 wildcardHuntersBgBrawlRange;
'@ + "`n" + $anchor) 'the end of the CoA Live settings'

$file = "$src/Ai/Coa/Social/CoaLiveConfig.cpp"
$anchor = "void PlayerbotAIConfig::LoadCoaLiveConfig()`n{`n"
Edit-Core $file $anchor ($anchor + @'
    wildcardHunters = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardHunters", false);
    wildcardHuntersPerPlayer = std::min<uint32>(5, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.PerPlayer", 2));
    wildcardHuntersHuntMinutes =
        std::clamp<uint32>(sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.HuntMinutes", 10), 1, 60);
    wildcardHuntersCooldownMinutes =
        std::max<uint32>(1, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.CooldownMinutes", 15));
    wildcardHuntersLevelRange = sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.LevelRange", 5);
    wildcardHuntersMinTargetLevel = sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.MinTargetLevel", 10);
    wildcardHuntersMaxDistance =
        std::clamp<uint32>(sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.MaxDistance", 1500), 100, 5000);
    wildcardHuntersBgBrawlersPerTeam =
        std::min<uint32>(10, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.BgBrawlersPerTeam", 0));
    wildcardHuntersBgBrawlRange =
        std::clamp<uint32>(sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardHunters.BgBrawlRange", 150), 30, 300);

'@) 'the start of LoadCoaLiveConfig'

$file = "$src/Ai/Coa/World/CoaWorldPvp.cpp"
$anchor = "#include `"WorldSession.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"GameTime.h`"`n#include `"WildcardGoals.h`"`n#include <unordered_map>`n") 'the WorldSession include'
$anchor = "void AddSC_coa_world_pvp()`n{`n    new CoaWorldPvpWorldScript();`n"
Edit-Core $file $anchor (@'
namespace
{
    constexpr uint32 HUNT_CHECK_MS = 30 * IN_MILLISECONDS;

    struct WildcardHunt
    {
        uint64 huntUntilMs = 0;
        uint64 quietUntilMs = 0;
        std::vector<ObjectGuid> hunters;
    };

    bool WildcardPvpRuleset(Player* player)
    {
        return player->HasAura(1004019) || (player->HasAura(1004119) && !player->HasAura(9931032));
    }

    bool WildcardHuntable(Player* player)
    {
        if (!IsHumanPlayer(player) || !player->IsAlive() || player->IsInFlight() || player->IsFlying() ||
            player->GetTransport() || !player->IsPvP() || !WildcardPvpRuleset(player) ||
            player->GetLevel() < sPlayerbotAIConfig.wildcardHuntersMinTargetLevel)
            return false;
        Map* map = player->GetMap();
        if (!map || map->Instanceable() || player->InBattleground() || player->InArena())
            return false;
        if (player->HasPlayerFlag(PLAYER_FLAGS_RESTING) || player->IsInSanctuary())
            return false;
        return !sPlayerbotAIConfig.IsPvpProhibited(player->GetZoneId(), player->GetAreaId());
    }

    bool WildcardCanHunt(Player* bot, PlayerbotAI* botAI, Player* target)
    {
        if (!bot->IsInWorld() || !bot->IsAlive() || bot->IsInCombat() || bot->IsInFlight() || bot->InBattleground() ||
            bot->InArena() || bot->GetMapId() != target->GetMapId() || !bot->GetMap() || bot->GetMap()->Instanceable() ||
            CoaWorld::IsBorrowedBot(bot->GetGUID()))
            return false;
        if (!botAI->IsActivityAllowedCached() && !botAI->coaForcedActive)
            return false;
        if (bot->GetGroup() && !bot->GetGroup()->IsLeader(bot->GetGUID()))
            return false;
        if (IsRealPlayer(botAI->GetMaster()) || !botAI->HasStrategy("new rpg", BOT_STATE_NON_COMBAT))
            return false;
        if (bot->GetTeamId() == target->GetTeamId() && !target->HasAura(9930874))
            return false;
        uint32 const low = bot->GetLevel(), high = target->GetLevel();
        if ((low > high ? low - high : high - low) > sPlayerbotAIConfig.wildcardHuntersLevelRange)
            return false;
        return bot->GetExactDist2d(target) <= float(sPlayerbotAIConfig.wildcardHuntersMaxDistance);
    }

    class WildcardHuntManager
    {
    public:
        void Update(uint32 diff)
        {
            _timer += diff;
            if (_timer < HUNT_CHECK_MS)
                return;
            _timer = 0;
            uint64 const nowMs = GameTime::GetGameTimeMS().count();

            std::vector<Player*> targets;
            for (auto const& [guid, player] : ObjectAccessor::GetPlayers())
                if (WildcardHuntable(player))
                    targets.push_back(player);

            for (auto it = _hunts.begin(); it != _hunts.end();)
            {
                Player* target = ObjectAccessor::FindPlayer(it->first);
                bool const keep = it->second.quietUntilMs > nowMs || (target && WildcardHuntable(target));
                it = keep ? std::next(it) : _hunts.erase(it);
            }
            if (targets.empty())
                return;

            std::vector<std::pair<Player*, PlayerbotAI*>> freeHunters;
            std::vector<ObjectGuid> busy;
            for (auto const& [guid, hunt] : _hunts)
                if (hunt.huntUntilMs > nowMs)
                    busy.insert(busy.end(), hunt.hunters.begin(), hunt.hunters.end());
            for (auto const& [guid, bot] : sRandomPlayerbotMgr.GetAllBotsRef())
            {
                if (!bot || !WildcardGoals::IsHunter(bot->GetGUID().GetCounter()))
                    continue;
                if (std::find(busy.begin(), busy.end(), bot->GetGUID()) != busy.end())
                    continue;
                if (PlayerbotAI* botAI = GET_PLAYERBOT_AI(bot))
                    freeHunters.emplace_back(bot, botAI);
            }

            for (Player* target : targets)
            {
                WildcardHunt& hunt = _hunts[target->GetGUID()];
                if (hunt.huntUntilMs > nowMs)
                {
                    Retarget(hunt, target);
                    continue;
                }
                if (hunt.quietUntilMs > nowMs)
                    continue;
                std::vector<std::pair<float, size_t>> candidates;
                for (size_t i = 0; i < freeHunters.size(); ++i)
                    if (freeHunters[i].first && WildcardCanHunt(freeHunters[i].first, freeHunters[i].second, target))
                        candidates.emplace_back(freeHunters[i].first->GetExactDist2d(target), i);
                if (candidates.empty())
                    continue;
                std::sort(candidates.begin(), candidates.end());
                hunt.hunters.clear();
                for (auto const& [distance, index] : candidates)
                {
                    if (hunt.hunters.size() >= sPlayerbotAIConfig.wildcardHuntersPerPlayer)
                        break;
                    freeHunters[index].second->rpgInfo.ChangeToGoGrind(WorldPosition(target));
                    hunt.hunters.push_back(freeHunters[index].first->GetGUID());
                    freeHunters[index].first = nullptr;
                }
                hunt.huntUntilMs = nowMs + uint64(sPlayerbotAIConfig.wildcardHuntersHuntMinutes) * MINUTE_MS;
                hunt.quietUntilMs = hunt.huntUntilMs + uint64(sPlayerbotAIConfig.wildcardHuntersCooldownMinutes) * MINUTE_MS;
                LOG_DEBUG("playerbots", "Wildcard hunters: {} bot(s) sent after {}", hunt.hunters.size(), target->GetName());
            }
        }

    private:
        static void Retarget(WildcardHunt& hunt, Player* target)
        {
            for (ObjectGuid const& guid : hunt.hunters)
            {
                Player* bot = ObjectAccessor::FindPlayer(guid);
                PlayerbotAI* botAI = bot ? GET_PLAYERBOT_AI(bot) : nullptr;
                if (!botAI || !bot->IsAlive() || bot->IsInCombat() || bot->GetMapId() != target->GetMapId())
                    continue;
                NewRpgStatus const status = botAI->rpgInfo.GetStatus();
                if (status != RPG_GO_GRIND && (status != RPG_WANDER_RANDOM || bot->GetExactDist2d(target) < 60.0f))
                    continue;
                botAI->rpgInfo.ChangeToGoGrind(WorldPosition(target));
            }
        }

        uint32 _timer = 0;
        std::unordered_map<ObjectGuid, WildcardHunt> _hunts;
    };

    WildcardHuntManager& Hunters()
    {
        static WildcardHuntManager manager;
        return manager;
    }
}

class WildcardHuntersWorldScript : public WorldScript
{
public:
    WildcardHuntersWorldScript() : WorldScript("WildcardHuntersWorldScript", { WORLDHOOK_ON_UPDATE }) { }

    void OnUpdate(uint32 diff) override
    {
        if (sPlayerbotAIConfig.wildcardHunters && WildcardGoals::Active())
            Hunters().Update(diff);
    }
};


'@ + $anchor + "    new WildcardHuntersWorldScript();`n") 'the registration in AddSC_coa_world_pvp'

$file = "$src/Ai/Base/Actions/BattleGroundTactics.cpp"
$anchor = "#include `"Playerbots.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"WildcardGoals.h`"`n") 'the Playerbots include'
$anchor = "bool BGTactics::Execute(Event /*event*/)`n{`n"
Edit-Core $file $anchor (@'
static Player* WildcardBrawlTarget(Player* bot, Battleground* bg)
{
    uint32 const perTeam = sPlayerbotAIConfig.wildcardHuntersBgBrawlersPerTeam;
    if (!perTeam || !bot->IsAlive() || !WildcardGoals::IsHunter(bot->GetGUID().GetCounter()) ||
        !sRandomPlayerbotMgr.IsRandomBot(bot))
        return nullptr;
    if (bot->HasAura(BG_WS_SPELL_WARSONG_FLAG) || bot->HasAura(BG_WS_SPELL_SILVERWING_FLAG) ||
        bot->HasAura(BG_EY_NETHERSTORM_FLAG_SPELL))
        return nullptr;
    TeamId const team = bot->GetBgTeamId();
    uint32 ahead = 0;
    Player* nearest = nullptr;
    float nearestDistance = float(sPlayerbotAIConfig.wildcardHuntersBgBrawlRange);
    for (auto const& [guid, player] : bg->GetPlayers())
    {
        if (!player || player == bot || !player->IsInWorld())
            continue;
        if (player->GetBgTeamId() == team)
        {
            if (guid.GetCounter() < bot->GetGUID().GetCounter() && WildcardGoals::IsHunter(guid.GetCounter()) &&
                sRandomPlayerbotMgr.IsRandomBot(player))
                ++ahead;
            continue;
        }
        if (!player->IsAlive() || !bot->CanSeeOrDetect(player))
            continue;
        float const distance = bot->GetExactDist(player);
        if (distance < nearestDistance)
        {
            nearestDistance = distance;
            nearest = player;
        }
    }
    return ahead < perTeam ? nearest : nullptr;
}

'@ + "`n" + $anchor) 'the start of BGTactics::Execute'
$anchor = "        if (bgType == BATTLEGROUND_WS && wsFollowRoute(bg))`n"
Edit-Core $file $anchor (@'
        if (Player* brawl = WildcardBrawlTarget(bot, bg))
            if (MoveTo(brawl->GetMapId(), brawl->GetPositionX(), brawl->GetPositionY(), brawl->GetPositionZ()))
                return true;

'@ + "`n" + $anchor) 'the route step in BGTactics::Execute'
