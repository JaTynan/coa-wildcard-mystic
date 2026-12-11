# Bots notice the real players around them (James, 11 Dec 2026: the world should feel more alive, with bots "a little
# more aware than they are"; he chose these out of the ideas round the same day). SQUID has most of this inside CoA
# Live's social bots and its emote strategy, but CoA Live is off as a whole for the lag work, and AiPlayerbot.
# RandomBotEmote = 0 (7 Nov: bots emoting at bots set each other off) also stopped bots answering a player's /wave.
# Two switches, each on its own:
#   AiPlayerbot.WildcardGoodSamaritan: a free random bot on foot passing a real player of its faction (30 yd, not in a
#   dungeon, battleground or arena) resurrects them when they lie dead and have not released, and helps when they are
#   losing a fight (under half health, or under 80% with two or more enemies on them): a heal under 60% health, else
#   it attacks their enemy if it is no more than 5 levels below them. Out in the wild (never a city, town, inn or sanctuary), a bot on
#   its own may ask a lone player within 3 levels to group (.InviteChancePct, once per bot and player every 10 minutes;
#   at most one ask per player every .InviteCooldownMinutes from all bots). When the player accepts, the bot follows
#   them and hands them the lead. While on, CoA Live's own raise, help and invite stand aside (its buff already does,
#   for patch A6).
#   AiPlayerbot.WildcardEmoteBack: bots answer a real player's emote with a gesture of their own (SQUID's answer table,
#   without its canned lines; never another bot's emote, so no chain). An emote aimed at the bot is left to AI chat
#   when OllamaChat.Enable and OllamaChat.EnableEmoteReactions are on, as that answers those itself. At most 2 bots
#   answer one player's emotes in 10 s, so a /wave in a crowded city gets a couple of answers, not dozens. A bot
#   passing within 10 yd of a real player of its faction may wave, nod, bow, salute or say hello at them while one of
#   them is moving (.WaveChancePct, once per bot and player every 10 minutes; at most
#   one gesture per player a minute from all bots, every 5 minutes in a city, town, inn or sanctuary).
# Needs patch A6 (it builds on A6's pass and anchors on A6's lines). Only bots in a zone with a real player look, about
# every 5 s each, as for A6. Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID's bots changed (or A6-bots-buff-players-they-pass.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots notice players (AiPlayerbot.WildcardGoodSamaritan, AiPlayerbot.WildcardEmoteBack)"
$src = 'core/modules/mod-playerbots/src'

$file = "$src/PlayerbotAIConfig.h"
$anchor = "    // ---- end of CoA Live ----`n"
Edit-Core $file $anchor (@'
    // Wildcard (patch B2): bots notice the real players around them.
    bool wildcardGoodSamaritan;
    uint32 wildcardGoodSamaritanInviteChancePct;
    uint32 wildcardGoodSamaritanInviteCooldownMinutes;
    bool wildcardEmoteBack;
    uint32 wildcardEmoteBackWaveChancePct;
'@ + "`n" + $anchor) 'the end of the CoA Live settings'

$file = "$src/Ai/Coa/Social/CoaLiveConfig.cpp"
$anchor = "        sConfigMgr->GetOption<uint32>(`"AiPlayerbot.WildcardBuffStrangers.TownCooldownMinutes`", 15);`n"
Edit-Core $file $anchor ($anchor + @'
    wildcardGoodSamaritan = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardGoodSamaritan", false);
    wildcardGoodSamaritanInviteChancePct =
        std::min<uint32>(100, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardGoodSamaritan.InviteChancePct", 15));
    wildcardGoodSamaritanInviteCooldownMinutes = std::max<uint32>(
        1, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardGoodSamaritan.InviteCooldownMinutes", 60));
    wildcardEmoteBack = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardEmoteBack", false);
    wildcardEmoteBackWaveChancePct =
        std::min<uint32>(100, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardEmoteBack.WaveChancePct", 25));
'@) "A6's buff cooldown setting"

$file = "$src/Ai/Base/Strategy/EmoteStrategy.cpp"
$anchor = "    if (sPlayerbotAIConfig.randomBotEmote)`n    {`n"
Edit-Core $file $anchor (@'
    if (sPlayerbotAIConfig.wildcardEmoteBack && !sPlayerbotAIConfig.randomBotEmote)
    {
        triggers.push_back(new TriggerNode("receive text emote", { NextAction("emote", 10.0f) }));
        triggers.push_back(new TriggerNode("receive emote", { NextAction("emote", 10.0f) }));
    }

'@ + $anchor) 'the RandomBotEmote triggers in EmoteStrategy::InitTriggers'

$file = "$src/Ai/Base/Actions/EmoteAction.cpp"
$anchor = "#include `"Playerbots.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"Config.h`"`n#include `"GameTime.h`"`n#include <mutex>`n#include <unordered_map>`n") 'the includes of EmoteAction.cpp'

$anchor = "bool EmoteAction::Execute(Event event)`n{`n"
Edit-Core $file $anchor (@'
namespace
{
bool WildcardEmoteBackOnly() { return sPlayerbotAIConfig.wildcardEmoteBack && !sPlayerbotAIConfig.randomBotEmote; }

bool AiChatAnswersAimedEmotes()
{
    return sConfigMgr->GetOption<bool>("OllamaChat.Enable", false, false) &&
           sConfigMgr->GetOption<bool>("OllamaChat.EnableEmoteReactions", true, false);
}

bool WildcardEmoteAnswerAllowed(Player* source)
{
    constexpr uint32 AnswersPerWindow = 2;
    constexpr uint64 WindowMs = 10 * IN_MILLISECONDS;
    if (!source || !WildcardEmoteBackOnly())
        return true;
    static std::mutex answersLock;
    static std::unordered_map<uint64, std::pair<uint64, uint32>> answers;  // player -> window start ms, answers
    uint64 const nowMs = uint64(GameTime::GetGameTimeMS().count());
    std::lock_guard<std::mutex> guard(answersLock);
    if (answers.size() > 5000)
        answers.clear();
    auto& [windowStart, count] = answers[source->GetGUID().GetCounter()];
    if (nowMs - windowStart >= WindowMs)
    {
        windowStart = nowMs;
        count = 0;
    }
    if (count >= AnswersPerWindow)
        return false;
    ++count;
    return true;
}
}  // namespace

'@ + $anchor) 'the start of EmoteAction::Execute'

$anchor = "        if (pSource && (pSource->GetGUID() != bot->GetGUID()) &&`n            ((urand(0, 1) && bot->HasInArc(static_cast<float>(M_PI), pSource, 10.0f)) ||`n"
Edit-Core $file $anchor (@'
        if (pSource && WildcardEmoteBackOnly() && namlen > 1 && strstri(bot->GetName().c_str(), nam.c_str()) &&
            AiChatAnswersAimedEmotes())
            pSource = nullptr;
'@ + "`n" + $anchor) 'the text emote answer test in EmoteAction::Execute'

$anchor = "        if (pSource && pSource != bot && ServerFacade::instance().GetDistance2d(bot, pSource) < sPlayerbotAIConfig.farDistance &&`n"
Edit-Core $file $anchor (@'
        if (pSource && WildcardEmoteBackOnly() && pSource->GetTarget() == bot->GetGUID() && AiChatAnswersAimedEmotes())
            pSource = nullptr;
'@ + "`n" + $anchor) 'the emote answer test in EmoteAction::Execute'

$anchor = "        return ReceiveEmote(pSource, emote, bot->InBattleground() ? false : urand(0, 1));`n"
Edit-Core $file $anchor "        return WildcardEmoteAnswerAllowed(pSource) &&`n               ReceiveEmote(pSource, emote, sPlayerbotAIConfig.randomBotEmote && !bot->InBattleground() && urand(0, 1));`n" 'the emote answer in EmoteAction::Execute'

$file = "$src/Ai/Coa/Social/CoaLive.cpp"

$anchor = "#include `"PlayerbotAIConfig.h`"`n"
Edit-Core $file $anchor ($anchor + "#include `"PlayerbotOperations.h`"`n#include `"PlayerbotWorldThreadProcessor.h`"`n") 'the includes of CoaLive.cpp'

$anchor = "        if (act == Act::Buff && sPlayerbotAIConfig.wildcardBuffStrangers)`n            continue;`n"
Edit-Core $file $anchor ($anchor + "        if (act != Act::Buff && sPlayerbotAIConfig.wildcardGoodSamaritan)`n            continue;`n") "A6's line in the social act roll"

$anchor = "// ---------------------------------------------------------------- Immersion (L2): fishing on the shore`n"
Edit-Core $file $anchor (@'
// ---------------------------------------------------------------- Wildcard (patch B2): bots notice players

constexpr uint64 StrangerRollHoldsS = 10 * MINUTE;
constexpr uint64 InviteAnswerS = 3 * MINUTE;
constexpr uint64 GestureGapS = MINUTE;
constexpr uint64 TownGestureGapS = 5 * MINUTE;
constexpr float GestureRange = 10.0f;

struct StrangerInvite
{
    uint64 dueMs = 0;
    ObjectGuid bot;
    ObjectGuid player;
};

std::vector<StrangerInvite> strangerInvites;                        // asks waiting for the world thread (under liveLock)
std::unordered_map<uint64, std::pair<ObjectGuid, uint64>> askedBy;  // bot -> the player it asked, until (under liveLock)
std::unordered_map<uint64, uint64> askedUntil;                      // player -> no bot asks them before (under liveLock)
std::unordered_map<uint64, uint64> askDecidedUntil;                 // bot<<32 | player -> roll holds until (under liveLock)
std::unordered_map<uint64, uint64> gesturedUntil;                   // player -> no bot gestures before (under liveLock)
std::unordered_map<uint64, uint64> gestureDecidedUntil;             // bot<<32 | player -> roll holds until (under liveLock)

template <typename Map>
void Cap(Map& map)
{
    if (map.size() > 20000)
        map.clear();
}

bool RollOncePerPair(std::unordered_map<uint64, uint64>& decided, Player* bot, Player* p, uint32 chancePct, uint64 nowS)
{
    uint64 const key = StrangerPairKey(bot, p);
    if (auto const it = decided.find(key); it != decided.end() && nowS < it->second)
        return false;
    Cap(decided);
    decided[key] = nowS + StrangerRollHoldsS;
    return urand(1, 100) <= chancePct;
}

bool Until(std::unordered_map<uint64, uint64> const& map, Player* p, uint64 nowS)
{
    auto const it = map.find(p->GetGUID().GetCounter());
    return it != map.end() && nowS < it->second;
}

bool HandLeadToAskedPlayer(Player* bot, uint64 nowS)
{
    ObjectGuid asked;
    {
        std::lock_guard<std::mutex> guard(liveLock);
        auto const it = askedBy.find(bot->GetGUID().GetCounter());
        if (it == askedBy.end())
            return false;
        if (nowS >= it->second.second)
        {
            askedBy.erase(it);
            return false;
        }
        asked = it->second.first;
    }
    Group* group = bot->GetGroup();
    if (!group || !group->IsLeader(bot->GetGUID()) || !group->IsMember(asked))
        return false;
    {
        std::lock_guard<std::mutex> guard(liveLock);
        askedBy.erase(bot->GetGUID().GetCounter());
    }
    PlayerbotWorldThreadProcessor::instance().QueueOperation(
        std::make_unique<GroupSetLeaderOperation>(bot->GetGUID(), asked));
    return true;
}

bool RaiseStranger(Player* bot, PlayerbotAI* botAI, Player* p, uint64 nowS)
{
    using CoaSocial::Act;
    if (p->HasPlayerFlag(PLAYER_FLAGS_GHOST) || p->isResurrectRequested() || !SocialDue(Act::Rez, p, nowS))
        return false;
    if (!CoaCastOnAlly(botAI, p, CoaAllyCast::Resurrect))
        return false;
    SocialDone(Act::Rez, p, nowS);
    return true;
}

Unit* EnemyOf(Player* bot, Player* p)
{
    if (Unit* victim = p->GetVictim(); victim && victim->IsAlive() && bot->IsValidAttackTarget(victim))
        return victim;
    for (Unit* attacker : p->getAttackers())
        if (attacker && attacker->IsAlive() && bot->IsValidAttackTarget(attacker))
            return attacker;
    return nullptr;
}

bool HelpStrangerInTrouble(Player* bot, PlayerbotAI* botAI, Player* p, uint64 nowS)
{
    using CoaSocial::Act;
    uint32 const healthPct = static_cast<uint32>(p->GetHealthPct());
    if (p->duel || !(healthPct < 50 || (healthPct < 80 && p->getAttackers().size() >= 2)) || !SocialDue(Act::Help, p, nowS))
        return false;
    bool done = healthPct < 60 && CoaCastOnAlly(botAI, p, CoaAllyCast::Heal);
    if (!done && bot->GetLevel() + CoaSocial::HELP_LEVEL_GAP >= p->GetLevel())
        if (Unit* enemy = EnemyOf(bot, p))
        {
            botAI->GetAiObjectContext()->GetValue<GuidVector>("prioritized targets")->Set({enemy->GetGUID()});
            CoaSocialHelp attack(botAI);
            done = attack.Help(enemy);
        }
    if (done)
        SocialDone(Act::Help, p, nowS);
    return done;
}

bool AskStrangerToGroup(Player* bot, Player* p, uint64 nowS)
{
    uint32 const chance = sPlayerbotAIConfig.wildcardGoodSamaritanInviteChancePct;
    uint32 const gap = bot->GetLevel() > p->GetLevel() ? bot->GetLevel() - p->GetLevel() : p->GetLevel() - bot->GetLevel();
    if (!chance || p->duel || p->GetGroup() || bot->GetGroup() || p->GetGroupInvite() || bot->GetGroupInvite() ||
        bot->InBattlegroundQueue() || bot->IsUsingLfg() || gap > CoaSocial::INVITE_LEVEL_GAP || InTown(p))
        return false;
    std::lock_guard<std::mutex> guard(liveLock);
    if (auto const asking = askedBy.find(bot->GetGUID().GetCounter());
        asking != askedBy.end() && nowS < asking->second.second)
        return false;
    if (Until(askedUntil, p, nowS) || !RollOncePerPair(askDecidedUntil, bot, p, chance, nowS))
        return false;
    Cap(askedUntil);
    askedUntil[p->GetGUID().GetCounter()] = nowS + uint64(sPlayerbotAIConfig.wildcardGoodSamaritanInviteCooldownMinutes) * MINUTE;
    Cap(askedBy);
    askedBy[bot->GetGUID().GetCounter()] = {p->GetGUID(), nowS + InviteAnswerS};
    if (strangerInvites.size() < QUEUE_MAX)
    {
        StrangerInvite invite;
        invite.dueMs = uint64(GameTime::GetGameTimeMS().count()) + urand(2000, 6000);
        invite.bot = bot->GetGUID();
        invite.player = p->GetGUID();
        strangerInvites.push_back(invite);
    }
    return true;
}

void PlayStrangerInvites(uint64 nowMs)
{
    std::vector<StrangerInvite> due;
    {
        std::lock_guard<std::mutex> guard(liveLock);
        if (strangerInvites.empty())
            return;
        auto const split = std::partition(strangerInvites.begin(), strangerInvites.end(),
                                          [nowMs](StrangerInvite const& i) { return i.dueMs > nowMs; });
        due.assign(split, strangerInvites.end());
        strangerInvites.erase(split, strangerInvites.end());
    }
    for (StrangerInvite const& invite : due)
    {
        Player* bot = ObjectAccessor::FindPlayer(invite.bot);
        Player* player = ObjectAccessor::FindPlayer(invite.player);
        if (!bot || !player || !bot->GetSession() || !bot->IsInWorld() || !player->IsInWorld() || bot->GetGroup() ||
            player->GetGroup() || bot->GetGroupInvite() || player->GetGroupInvite())
            continue;
        WorldPacket packet;
        packet << player->GetName();
        packet << uint32(0);
        bot->GetSession()->HandleGroupInviteOpcode(packet);
    }
}

bool HelpStrangers(Player* bot, PlayerbotAI* botAI)
{
    if (!sPlayerbotAIConfig.wildcardGoodSamaritan)
        return false;
    uint64 const nowS = GameTime::GetGameTime().count();
    if (bot->GetGroup() && HandLeadToAskedPlayer(bot, nowS))
        return true;
    if (!ZonePeopled(bot->GetZoneId()) || !IsRandom(bot) || !bot->IsAlive() || bot->IsInCombat() || bot->IsMounted() ||
        bot->IsInFlight() || bot->duel || bot->GetMap()->Instanceable() || botAI->HasGameClientMaster())
        return false;

    std::list<Player*> const nearby = RealPlayersNear(bot, CoaSocial::ACT_RANGE);
    for (Player* p : nearby)
        if (p->GetTeamId() == bot->GetTeamId() &&
            (p->IsAlive() ? p->IsInCombat() && HelpStrangerInTrouble(bot, botAI, p, nowS)
                          : RaiseStranger(bot, botAI, p, nowS)))
            return true;
    for (Player* p : nearby)
        if (p->GetTeamId() == bot->GetTeamId() && p->IsAlive() && !p->IsInCombat() && AskStrangerToGroup(bot, p, nowS))
            return true;
    return false;
}

void GestureAtStrangers(Player* bot, PlayerbotAI* botAI)
{
    static constexpr uint32 Gestures[] = {TEXT_EMOTE_WAVE, TEXT_EMOTE_HELLO, TEXT_EMOTE_NOD, TEXT_EMOTE_BOW,
                                          TEXT_EMOTE_SALUTE};
    uint32 const chance = sPlayerbotAIConfig.wildcardEmoteBackWaveChancePct;
    if (!sPlayerbotAIConfig.wildcardEmoteBack || !chance || !ZonePeopled(bot->GetZoneId()) || !IsRandom(bot) ||
        !bot->IsAlive() || bot->IsInCombat() || bot->IsInFlight() || bot->GetMap()->Instanceable() ||
        botAI->HasGameClientMaster())
        return;

    uint64 const nowS = GameTime::GetGameTime().count();
    for (Player* p : RealPlayersNear(bot, GestureRange))
    {
        if (p->GetTeamId() != bot->GetTeamId() || !p->IsAlive() || p->IsInCombat() || (!bot->isMoving() && !p->isMoving()))
            continue;
        bool const town = InTown(p);
        {
            std::lock_guard<std::mutex> guard(liveLock);
            if (Until(gesturedUntil, p, nowS) || !RollOncePerPair(gestureDecidedUntil, bot, p, chance, nowS))
                continue;
            Cap(gesturedUntil);
            gesturedUntil[p->GetGUID().GetCounter()] = nowS + (town ? TownGestureGapS : GestureGapS);
        }
        if (!bot->isMoving())
            bot->SetFacingToObject(p);
        PlayEmote(bot, Gestures[urand(0, std::size(Gestures) - 1)], p);
        return;
    }
}

'@ + $anchor) 'the Immersion section marker'

$anchor = "        if (!Enabled() && sPlayerbotAIConfig.wildcardBuffStrangers)`n            RefreshPeopledZones(GameTime::GetGameTimeMS().count());`n"
Edit-Core $file $anchor (@'
        if (!Enabled() && (sPlayerbotAIConfig.wildcardBuffStrangers || sPlayerbotAIConfig.wildcardGoodSamaritan ||
                           sPlayerbotAIConfig.wildcardEmoteBack))
            RefreshPeopledZones(GameTime::GetGameTimeMS().count());
        PlayStrangerInvites(GameTime::GetGameTimeMS().count());

'@) "A6's peopled zones refresh in the CoA Live world update"

$anchor = "        !sPlayerbotAIConfig.wildcardBuffStrangers)`n        return;`n"
Edit-Core $file $anchor "        !sPlayerbotAIConfig.wildcardBuffStrangers && !sPlayerbotAIConfig.wildcardGoodSamaritan &&`n        !sPlayerbotAIConfig.wildcardEmoteBack)`n        return;`n" "A6's bot update gate"

$anchor = "    BuffStrangers(bot, botAI);`n}`n"
Edit-Core $file $anchor "    if (HelpStrangers(bot, botAI))`n        return;`n    BuffStrangers(bot, botAI);`n    GestureAtStrangers(bot, botAI);`n}`n" "A6's buff call in OnBotUpdate"
