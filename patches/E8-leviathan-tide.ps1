# The Leviathan Tide, lite (fishing spec piece 5; James chose the lite version 24 Dec 2026). Every
# Fishing.Event.IntervalMinutes (120) Tidewrath (creature 9760011, sql/enchants/488-leviathan-tide.sql) rises off the
# Booty Bay coast or the Ratchet coast, in turn, with a warning 5 minutes before in that zone and in the six capitals.
# It raises 4 storm pools where the stock pools are and a tether totem on the shore beside each:
# - every catch within 25 yards of a storm pool cuts Tidewrath's Fury (its health bar) by 1 fish, plus 1 for each 100
#   fishing skill over 150, up to 3. The Fury is 40 fish for each person there when it rose;
# - a Storm Wave every 60 sec (warned 5 sec before) knocks everyone within 100 yards who is not at a totem into the
#   sea; standing at one scores;
# - when the Fury is spent, Tidewrath (at the level of the highest player there, 5000 health per player) is stunned
#   for 30 sec and can be attacked. Killed: every player with 50 points
#   (fish and waves) gets 300 to 600 Anglers reputation by points and a 10% chance of Stormcaller's Lure. After
#   Fishing.Event.DurationMinutes (10) it sinks, and only the reputation is given.
# Up to Fishing.Event.Bots (15) random bots in the zone with Fishing are sent to the totems to fish (the playerbots
# hook reads core/src/server/coa/WcmeTide.h); their catches cut the Fury, and they take no rewards.
# Fishing.Event.Enable (0 = off). Run by the build from the workspace root, after E7-angler-tackle.ps1 (same file).
# Throws if an anchor is gone. Listed in CHANGES.md. Needs the client patch (the item) and E5-anglers.ps1.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Leviathan Tide (Fishing.Event.Enable)"

$header = @'
#ifndef WCME_TIDE_H
#define WCME_TIDE_H

#include "Position.h"
#include <atomic>
#include <mutex>
#include <unordered_map>

class Player;

namespace WcmeTide
{
    enum class Order : uint8 { None, Go, Stay, Leave };

    struct Call
    {
        Position spot;
        uint32 map = 0;
        bool started = false;
        bool released = false;
    };

    inline std::mutex CallLock;
    inline std::unordered_map<uint64, Call> Calls;
    inline std::atomic<uint32> Pending{0};
    inline std::atomic<uint32> Zone{0};
    inline std::atomic<bool> Risen{false};

    inline bool Concerns(uint32 zone)
    {
        if (!Pending.load(std::memory_order_relaxed))
            return false;
        uint32 const active = Zone.load(std::memory_order_relaxed);
        return !active || active == zone;
    }

    inline void Summon(uint64 bot, uint32 map, Position const& spot)
    {
        std::lock_guard<std::mutex> guard(CallLock);
        Calls[bot] = Call{spot, map, false, false};
        Pending.store(uint32(Calls.size()), std::memory_order_relaxed);
    }

    inline void Clear()
    {
        std::lock_guard<std::mutex> guard(CallLock);
        Calls.clear();
        Pending.store(0, std::memory_order_relaxed);
    }

    inline void ReleaseAll()
    {
        std::lock_guard<std::mutex> guard(CallLock);
        for (auto it = Calls.begin(); it != Calls.end();)
        {
            if (!it->second.started)
                it = Calls.erase(it);
            else
            {
                it->second.released = true;
                ++it;
            }
        }
        Pending.store(uint32(Calls.size()), std::memory_order_relaxed);
        Zone.store(0, std::memory_order_relaxed);
    }

    inline void Answered(uint64 bot, bool came)
    {
        std::lock_guard<std::mutex> guard(CallLock);
        auto const found = Calls.find(bot);
        if (found == Calls.end())
            return;
        if (came && !found->second.released)
            found->second.started = true;
        else
            Calls.erase(found);
        Pending.store(uint32(Calls.size()), std::memory_order_relaxed);
    }

    inline Order Next(uint64 bot, Position& spot, uint32& map)
    {
        std::lock_guard<std::mutex> guard(CallLock);
        auto const found = Calls.find(bot);
        if (found == Calls.end())
            return Order::None;
        if (found->second.released)
        {
            bool const started = found->second.started;
            Calls.erase(found);
            Pending.store(uint32(Calls.size()), std::memory_order_relaxed);
            return started ? Order::Leave : Order::None;
        }
        spot = found->second.spot;
        map = found->second.map;
        return found->second.started ? Order::Stay : Order::Go;
    }

    void Catch(Player* player, uint16 lootMode);
}

#endif
'@
Set-Content 'core/src/server/coa/WcmeTide.h' $header.Replace("`r`n", "`n") -NoNewline

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache "#include `"Weather.h`"`n" "#include `"Weather.h`"`n#include `"MapMgr.h`"`n#include `"ScriptedCreature.h`"`n#include `"WcmeTide.h`"`n" 'the Weather.h include (E4)'

$fishing = @'
        if (loot && owner && WcmeMastery::GatherSkill(*loot, store, owner) == SKILL_FISHING)
            WcmeTrophy::Catch(loot, owner, lootMode);
'@
$fishingWithTide = @'
        if (loot && owner && WcmeMastery::GatherSkill(*loot, store, owner) == SKILL_FISHING)
        {
            WcmeTide::Catch(owner, lootMode);
            WcmeTrophy::Catch(loot, owner, lootMode);
        }
'@
Edit-Core $cache $fishing $fishingWithTide 'the fishing loot hook (E4)'

$tide = @'
namespace WcmeTide
{
    uint32 const Tidewrath = 9760011;
    uint32 const StormPool = 9770011;
    uint32 const TetherTotem = 9770012;
    uint32 const StormcallerLure = 9311004;
    uint32 const FishPerPerson = 40;
    uint32 const KillHealthPerPerson = 5000;
    uint32 const WaveMs = 60 * IN_MILLISECONDS;
    uint32 const WaveWarningMs = 5 * IN_MILLISECONDS;
    uint32 const StunMs = 30 * IN_MILLISECONDS;
    uint64 const WarningMs = 5 * MINUTE * IN_MILLISECONDS;
    uint32 const QualifyingPoints = 50;
    uint32 const WavePoints = 5;
    uint32 const LureChance = 10;
    float const PoolReach = 25.0f;
    float const TotemReach = 5.0f;
    float const WaveReach = 100.0f;
    float const CrowdReach = 100.0f;
    float const CallReach = 150.0f;
    float const SpotSlack = 6.0f;
    uint64 const ReleaseMs = MINUTE * IN_MILLISECONDS;

    struct Capital
    {
        uint32 map;
        uint32 zone;
    };

    Capital const Capitals[] = { {0, 1519}, {0, 1537}, {0, 1497}, {1, 1637}, {1, 1638}, {1, 1657} };

    struct Coast
    {
        uint32 map;
        uint32 zone;
        char const* name;
        Position rise;
        Position pools[4];
    };

    Coast const Coasts[2] = {
        { 0, 33, "the Booty Bay coast", { -14373.0f, 478.0f, 0.0f, 0.0f },
            { { -14345.0f, 481.2f, 0.0f, 0.0f }, { -14401.4f, 438.5f, 0.0f, 0.0f },
              { -14424.6f, 465.6f, 0.0f, 0.0f }, { -14320.4f, 529.5f, 0.0f, 0.0f } } },
        { 1, 17, "the Ratchet coast", { -979.0f, -3773.0f, 0.0f, 0.0f },
            { { -957.2f, -3778.9f, 0.0f, 0.0f }, { -988.9f, -3775.5f, 0.0f, 0.0f },
              { -1001.7f, -3733.5f, 0.0f, 0.0f }, { -969.8f, -3805.1f, 0.0f, 0.0f } } },
    };

    uint64 NextRise = 0;
    uint64 NextSettings = 0;
    uint64 ClearAt = 0;
    uint64 RisenAt = 0;
    bool Warned = false;
    uint32 NextCoast = 0;
    uint32 RisenCoast = 0;
    std::atomic<bool> On{false};

    bool Enabled() { return On.load(std::memory_order_relaxed); }

    uint32 DurationMs()
    {
        return std::clamp(sConfigMgr->GetOption<uint32>("Fishing.Event.DurationMinutes", 10), 1u, 60u) * MINUTE *
            IN_MILLISECONDS;
    }

    uint64 IntervalMs()
    {
        uint32 const minutes = std::max(15u, sConfigMgr->GetOption<uint32>("Fishing.Event.IntervalMinutes", 120));
        return std::max<uint64>(uint64(minutes) * MINUTE * IN_MILLISECONDS, DurationMs() + WarningMs);
    }

    uint32 Bots() { return std::min(sConfigMgr->GetOption<uint32>("Fishing.Event.Bots", 15), 40u); }

    uint32 FishPerCast(Player* player)
    {
        uint32 const skill = player->GetSkillValue(SKILL_FISHING);
        return std::min(3u, 1u + (skill > 150 ? (skill - 150) / 100 : 0u));
    }

    void Announce(Coast const& coast, std::string const& text)
    {
        if (Map* map = sMapMgr->FindBaseNonInstanceMap(coast.map))
            map->SendZoneText(coast.zone, text.c_str());
        std::string const shout = "Angler Quartermaster shouts: " + text;
        for (Capital const& capital : Capitals)
            if (Map* map = sMapMgr->FindBaseNonInstanceMap(capital.map))
                map->SendZoneText(capital.zone, shout.c_str());
    }

    void Rise(Coast const& coast)
    {
        Map* map = sMapMgr->CreateBaseMap(coast.map);
        if (!map)
            return;
        map->LoadGrid(coast.rise.GetPositionX(), coast.rise.GetPositionY());
        TempSummon* tide = map->SummonCreature(Tidewrath, coast.rise);
        if (!tide)
        {
            LOG_ERROR("scripts", "WcmeTide: Tidewrath ({}) could not rise off {}", Tidewrath, coast.name);
            return;
        }
        tide->setActive(true);
        Announce(coast, Acore::StringFormat("Tidewrath rises off {}! Fish its storm pools to break its Fury.",
            coast.name));
    }

    void Tick()
    {
        uint64 const now = GameTime::GetGameTimeMS().count();
        if (now >= NextSettings)
        {
            NextSettings = now + MINUTE * IN_MILLISECONDS;
            On.store(sConfigMgr->GetOption<bool>("Fishing.Event.Enable", false), std::memory_order_relaxed);
        }
        if (!Risen.load(std::memory_order_relaxed) && Pending.load(std::memory_order_relaxed) && !Zone.load())
        {
            if (!ClearAt)
                ClearAt = now + ReleaseMs;
            else if (now >= ClearAt)
            {
                Clear();
                ClearAt = 0;
            }
        }
        else
            ClearAt = 0;
        if (RisenAt && Risen.load(std::memory_order_relaxed) && now >= RisenAt + DurationMs() + 2 * WarningMs)
        {
            LOG_ERROR("scripts", "WcmeTide: Tidewrath never finished; releasing its bots");
            ReleaseAll();
            Risen.store(false, std::memory_order_relaxed);
            RisenAt = 0;
        }
        if (!Enabled())
            return;
        if (!NextRise)
        {
            NextRise = now + IntervalMs();
            return;
        }
        Coast const& coast = Coasts[NextCoast];
        if (!Warned && now + WarningMs >= NextRise)
        {
            Warned = true;
            Announce(coast, Acore::StringFormat("Tidewrath stirs off {}. It rises in 5 minutes: bring a fishing pole!",
                coast.name));
        }
        if (now < NextRise)
            return;
        NextRise = now + IntervalMs();
        Warned = false;
        if (Risen.load(std::memory_order_relaxed))
            return;
        RisenCoast = NextCoast;
        NextCoast = (NextCoast + 1) % 2;
        RisenAt = now;
        Rise(coast);
    }

    bool FindShore(Map* map, uint32 phase, Position const& pool, Position& spot)
    {
        for (float distance = 4.0f; distance <= 20.0f; distance += 2.0f)
            for (int32 turn = 0; turn < 16; ++turn)
            {
                float const angle = float(M_PI) / 8.0f * float(turn);
                float const x = pool.GetPositionX() + distance * std::cos(angle);
                float const y = pool.GetPositionY() + distance * std::sin(angle);
                float const ground = map->GetHeight(phase, x, y, pool.GetPositionZ() + 20.0f);
                if (ground == INVALID_HEIGHT || ground < pool.GetPositionZ() + 0.3f ||
                    ground > pool.GetPositionZ() + 15.0f)
                    continue;
                LiquidData const water = map->GetLiquidData(phase, x, y, ground, 2.0f, MAP_ALL_LIQUIDS);
                if (water.Status != LIQUID_MAP_NO_WATER && water.Status != LIQUID_MAP_ABOVE_WATER)
                    continue;
                spot.Relocate(x, y, ground, std::atan2(pool.GetPositionY() - y, pool.GetPositionX() - x));
                return true;
            }
        return false;
    }
}

class wcme_tidewrath : public CreatureScript
{
public:
    wcme_tidewrath() : CreatureScript("wcme_tidewrath") { }

    struct wcme_tidewrathAI : public ScriptedAI
    {
        wcme_tidewrathAI(Creature* creature) : ScriptedAI(creature) { }

        bool started = false;
        bool spent = false;
        bool finished = false;
        bool waveWarned = false;
        uint32 elapsed = 0;
        uint32 waveIn = WcmeTide::WaveMs;
        uint32 stunLeft = 0;
        uint32 fury = 0;
        uint32 furyMax = 0;
        uint32 announced = 100;
        uint32 durationMs = 0;
        std::vector<Position> totems;
        std::unordered_map<ObjectGuid, uint32> points;

        void Reset() override
        {
            me->SetReactState(REACT_PASSIVE);
            me->SetRegeneratingHealth(false);
            me->SetDisableGravity(true);
        }

        void AttackStart(Unit* /*who*/) override { }

        void Start()
        {
            started = true;
            durationMs = WcmeTide::DurationMs();
            WcmeTide::Risen.store(true, std::memory_order_relaxed);
            WcmeTide::Coast const& coast = WcmeTide::Coasts[WcmeTide::RisenCoast];
            Map* map = me->GetMap();
            for (Position const& pool : coast.pools)
            {
                me->SummonGameObject(WcmeTide::StormPool, pool.GetPositionX(), pool.GetPositionY(),
                    pool.GetPositionZ(), 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0, false);
                Position shore;
                if (!WcmeTide::FindShore(map, me->GetPhaseMask(), pool, shore))
                    continue;
                me->SummonGameObject(WcmeTide::TetherTotem, shore.GetPositionX(), shore.GetPositionY(),
                    shore.GetPositionZ(), shore.GetOrientation(), 0.0f, 0.0f, 0.0f, 0.0f, 0, false);
                totems.push_back(shore);
            }
            uint32 humans = 0;
            uint32 called = 0;
            uint8 level = 1;
            uint32 const wanted = WcmeTide::Bots();
            WcmeTide::Clear();
            WcmeTide::Zone.store(coast.zone, std::memory_order_relaxed);
            for (auto const& reference : map->GetPlayers())
            {
                Player* player = reference.GetSource();
                if (!player || !player->IsAlive() || !player->GetSession() || player->IsGameMaster())
                    continue;
                if (!player->GetSession()->IsBot())
                {
                    if (player->IsWithinDist(me, WcmeTide::CrowdReach))
                    {
                        ++humans;
                        level = std::max(level, player->GetLevel());
                    }
                    continue;
                }
                if (totems.empty() || called >= wanted || player->GetZoneId() != coast.zone ||
                    !player->IsWithinDist(me, WcmeTide::CallReach) || player->IsInCombat() || player->GetGroup() ||
                    !player->HasSkill(SKILL_FISHING))
                    continue;
                Position spot = totems[called % totems.size()];
                spot.RelocateOffset({ 1.5f * std::cos(float(called)), 1.5f * std::sin(float(called)), 0.0f, 0.0f });
                WcmeTide::Summon(player->GetGUID().GetRawValue(), map->GetId(), spot);
                ++called;
            }
            humans = std::max(1u, humans);
            furyMax = WcmeTide::FishPerPerson * (humans + called);
            fury = furyMax;
            me->SetLevel(level);
            me->SetMaxHealth(WcmeTide::KillHealthPerPerson * humans);
            me->SetFullHealth();
            me->Yell(Acore::StringFormat("The sea is mine! ({} fish break my Fury)", furyMax), LANG_UNIVERSAL);
        }

        void Catch(Player* player)
        {
            if (spent || finished)
                return;
            uint32 const fish = std::min(fury, WcmeTide::FishPerCast(player));
            fury -= fish;
            if (!player->GetSession()->IsBot())
                points[player->GetGUID()] += fish;
            if (!fury)
            {
                Spend();
                return;
            }
            me->SetHealth(std::max<uint32>(1, uint32(uint64(me->GetMaxHealth()) * fury / furyMax)));
            uint32 const left = fury * 100 / furyMax;
            if (announced >= 25 && left <= announced - 25)
            {
                announced = left / 25 * 25;
                me->Yell(Acore::StringFormat("My Fury ebbs... ({} fish left)", fury), LANG_UNIVERSAL);
            }
        }

        void Spend()
        {
            spent = true;
            stunLeft = WcmeTide::StunMs;
            me->RemoveUnitFlag(UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC);
            me->SetFullHealth();
            me->SetControlled(true, UNIT_STATE_STUNNED);
            me->Talk("Tidewrath's Fury is spent! It is stunned: attack it now!", CHAT_MSG_RAID_BOSS_EMOTE,
                LANG_UNIVERSAL, WcmeTide::CallReach, nullptr);
        }

        void Wave()
        {
            for (auto const& reference : me->GetMap()->GetPlayers())
            {
                Player* player = reference.GetSource();
                if (!player || !player->IsAlive() || player->IsGameMaster() || player->GetTransport() ||
                    player->IsInFlight() || player->GetVehicle() || !player->IsWithinDist(me, WcmeTide::WaveReach))
                    continue;
                bool const sheltered = std::any_of(totems.begin(), totems.end(), [player](Position const& totem)
                    { return player->GetExactDist2d(totem) <= WcmeTide::TotemReach; });
                if (sheltered)
                {
                    if (!player->GetSession()->IsBot())
                        points[player->GetGUID()] += WcmeTide::WavePoints;
                    continue;
                }
                player->KnockbackFrom(2.0f * player->GetPositionX() - me->GetPositionX(),
                    2.0f * player->GetPositionY() - me->GetPositionY(), 20.0f, 8.0f);
            }
        }

        void Finish(bool won)
        {
            if (finished)
                return;
            finished = true;
            WcmeTide::ReleaseAll();
            WcmeTide::Risen.store(false, std::memory_order_relaxed);
            for (auto const& [guid, score] : points)
            {
                Player* player = ObjectAccessor::GetPlayer(*me, guid);
                if (!player || score < WcmeTide::QualifyingPoints)
                    continue;
                int32 const reputation = 300 + int32(300 * (std::min(score, 300u) - WcmeTide::QualifyingPoints) / 250);
                WcmeAnglers::Reward(player, reputation);
                std::string line = Acore::StringFormat("|cff66ccffLeviathan Tide:|r {} points, {} Anglers reputation.",
                    score, reputation);
                if (won && !player->HasItemCount(WcmeTide::StormcallerLure, 1, true) &&
                    roll_chance_i(WcmeTide::LureChance))
                {
                    if (player->AddItem(WcmeTide::StormcallerLure, 1))
                        line += " Tidewrath Spoils: Stormcaller's Lure!";
                    else
                        line += " Tidewrath Spoils: Stormcaller's Lure, but your bags are full.";
                }
                ChatHandler(player->GetSession()).SendSysMessage(line);
            }
            me->RemoveAllGameObjects();
        }

        void JustDied(Unit* /*killer*/) override
        {
            me->Yell("The tide... turns...", LANG_UNIVERSAL);
            Finish(true);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!started)
                Start();
            if (finished)
                return;
            elapsed += diff;
            if (elapsed >= durationMs)
            {
                me->Yell("You are too slow. The sea keeps its own.", LANG_UNIVERSAL);
                Finish(false);
                me->DespawnOrUnsummon(1s);
                return;
            }
            if (spent)
            {
                if (stunLeft && stunLeft <= diff)
                    me->SetControlled(false, UNIT_STATE_STUNNED);
                stunLeft = stunLeft > diff ? stunLeft - diff : 0;
                return;
            }
            if (!waveWarned && waveIn <= WcmeTide::WaveWarningMs)
            {
                waveWarned = true;
                me->Talk("Tidewrath rears up! Get to a tether totem!", CHAT_MSG_RAID_BOSS_EMOTE, LANG_UNIVERSAL,
                    WcmeTide::CallReach, nullptr);
            }
            if (waveIn > diff)
            {
                waveIn -= diff;
                return;
            }
            waveIn = WcmeTide::WaveMs;
            waveWarned = false;
            Wave();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new wcme_tidewrathAI(creature);
    }
};

void WcmeTide::Catch(Player* player, uint16 lootMode)
{
    if (!Enabled() || (lootMode & LOOT_MODE_JUNK_FISH) || !player->GetSession())
        return;
    Creature* tide = player->FindNearestCreature(Tidewrath, CrowdReach);
    if (!tide || !player->FindNearestGameObject(StormPool, PoolReach))
        return;
    if (auto* ai = dynamic_cast<wcme_tidewrath::wcme_tidewrathAI*>(tide->AI()))
        ai->Catch(player);
}

class wcme_tide_world : public WorldScript
{
public:
    wcme_tide_world() : WorldScript("wcme_tide_world", {WORLDHOOK_ON_UPDATE}) { }

    void OnUpdate(uint32 /*diff*/) override
    {
        WcmeTide::Tick();
    }
};

'@
Edit-Core $cache "class wcme_mastery_player : public PlayerScript`n" ($tide + "class wcme_mastery_player : public PlayerScript`n") 'the wcme_mastery_player class (patch 51)'
Edit-Core $cache "    new wcme_angler_tackle_world();`n" "    new wcme_angler_tackle_world();`n    new wcme_tidewrath();`n    new wcme_tide_world();`n" 'the angler tackle script registration (E7)'

$live = 'core/modules/mod-playerbots/src/Ai/Coa/Social/CoaLive.cpp'
Edit-Core $live "#include `"CoaLive.h`"`n" "#include `"CoaLive.h`"`n#include `"WcmeTide.h`"`n" 'the CoaLive.h include'
$answer = @'
bool AnswerTide(Player* bot, PlayerbotAI* botAI)
{
    Position spot;
    uint32 map = 0;
    switch (WcmeTide::Next(bot->GetGUID().GetRawValue(), spot, map))
    {
        case WcmeTide::Order::Go:
            if (bot->GetMapId() != map || bot->IsInCombat() || !bot->IsAlive() || !IsRandom(bot) ||
                botAI->HasGameClientMaster())
            {
                WcmeTide::Answered(bot->GetGUID().GetRawValue(), false);
                return false;
            }
            bot->NearTeleportTo(spot.GetPositionX(), spot.GetPositionY(), spot.GetPositionZ(), spot.GetOrientation());
            botAI->rpgInfo.ChangeToRest();
            botAI->ChangeStrategy("+master fishing", BOT_STATE_NON_COMBAT);
            WcmeTide::Answered(bot->GetGUID().GetRawValue(), true);
            return true;
        case WcmeTide::Order::Stay:
            if (!bot->IsAlive() || bot->GetMapId() != map)
            {
                WcmeTide::Answered(bot->GetGUID().GetRawValue(), false);
                botAI->ChangeStrategy("-master fishing", BOT_STATE_NON_COMBAT);
                botAI->rpgInfo.ChangeToIdle();
                return false;
            }
            if (!bot->IsInCombat() && !bot->IsBeingTeleported() && bot->GetExactDist2d(spot) > 12.0f &&
                urand(0, 19) == 0)
                bot->NearTeleportTo(spot.GetPositionX(), spot.GetPositionY(), spot.GetPositionZ(),
                    spot.GetOrientation());
            botAI->rpgInfo.ChangeToRest();
            return true;
        case WcmeTide::Order::Leave:
            botAI->ChangeStrategy("-master fishing", BOT_STATE_NON_COMBAT);
            botAI->rpgInfo.ChangeToIdle();
            return true;
        default:
            return false;
    }
}

void OnBotUpdate(Player* bot, PlayerbotAI* botAI, uint32 diff)
{
'@
Edit-Core $live "void OnBotUpdate(Player* bot, PlayerbotAI* botAI, uint32 diff)`n{`n" ($answer + "`n") 'OnBotUpdate in CoaLive'
$sheath = @'
            bot->SetSheath(SheathState(wanted));
    }
'@
Edit-Core $live $sheath ($sheath + "`n    if (WcmeTide::Concerns(bot->GetZoneId()) && AnswerTide(bot, botAI))`n        return;`n") 'the sheath step of OnBotUpdate in CoaLive'
