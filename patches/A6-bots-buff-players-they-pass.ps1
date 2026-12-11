# Bots buff the real players they pass (James, 11 Dec 2026: "like a digital high five"). Real players hand out
# Fortitude, Mark of the Wild or Arcane Intellect to strangers, and bots that walked past were felt to ignore you. SQUID
# has this inside CoA Live's social bots, but CoA Live is off as a whole for the lag work, and there it shares one fixed
# chance and cooldown for every place. Now, on its own switch, a free random bot that passes a real player of its
# faction (30 yd, out of combat and not duelling, not in a dungeon, battleground or arena) decides once per player whether to buff
# them: almost always out in the world, now and then in a city, town, inn or sanctuary. It casts one long buff it
# knows (5 min or more, not a tank-only or one-target buff, none the player already wears in any rank or category),
# and then no bot buffs that player again for a few minutes. Only bots in a zone with a real player look, about every
# 5 s each, so the rest of the realm pays nothing. While on, CoA Live's own social buff stands aside.
# Settings: AiPlayerbot.WildcardBuffStrangers (0 off), .WorldChancePct, .TownChancePct, .WorldCooldownMinutes,
# .TownCooldownMinutes. Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID's bots changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots buff the real players they pass (AiPlayerbot.WildcardBuffStrangers)"
$src = 'core/modules/mod-playerbots/src'

$file = "$src/PlayerbotAIConfig.h"
$anchor = "    // ---- end of CoA Live ----`n"
Edit-Core $file $anchor (@'
    // Wildcard (patch A6): bots buff the real players they pass.
    bool wildcardBuffStrangers;
    uint32 wildcardBuffStrangersWorldChancePct;
    uint32 wildcardBuffStrangersTownChancePct;
    uint32 wildcardBuffStrangersWorldCooldownMinutes;
    uint32 wildcardBuffStrangersTownCooldownMinutes;
'@ + "`n" + $anchor) 'the end of the CoA Live settings'

$file = "$src/Ai/Coa/Social/CoaLiveConfig.cpp"
$anchor = "        std::max<uint32>(1, sConfigMgr->GetOption<uint32>(`"AiPlayerbot.CoaLive.Social.InviteCooldownMinutes`", 60));`n"
Edit-Core $file $anchor ($anchor + @'
    wildcardBuffStrangers = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardBuffStrangers", false);
    wildcardBuffStrangersWorldChancePct =
        std::min<uint32>(100, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardBuffStrangers.WorldChancePct", 90));
    wildcardBuffStrangersTownChancePct =
        std::min<uint32>(100, sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardBuffStrangers.TownChancePct", 15));
    wildcardBuffStrangersWorldCooldownMinutes =
        sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardBuffStrangers.WorldCooldownMinutes", 3);
    wildcardBuffStrangersTownCooldownMinutes =
        sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardBuffStrangers.TownCooldownMinutes", 15);

'@) 'the social invite cooldown setting'

# A stranger gets a long buff only: no fight cooldown, nothing for tanks only, no one-target buff another player keeps
# on their own group (Earth Shield), nothing they already wear in another rank, form or category.
$file = "$src/Ai/Class/Coa/CoaAiObjectContext.cpp"
$anchor = "        if (what == CoaAllyCast::Buff && (target->HasAura(spell.info->Id) || WearsRivalBuffFrom(target, bot, spell.info)))`n            continue;`n"
Edit-Core $file $anchor ($anchor + @'
        if (what == CoaAllyCast::Buff &&
            (spell.info->GetMaxDuration() < int32(5 * MINUTE * IN_MILLISECONDS) || spell.info->IsSingleTarget() ||
             RaisesThreat(spell.info) || HasBuffOfCategory(target, spell.info->GetCategory(), spell.info->Id) ||
             WearsBuffNamed(target, spell.info)))
            continue;
'@) 'the buff check in CoaCastOnAlly'

$file = "$src/Ai/Coa/Social/CoaLive.cpp"

$anchor = "        if (act == Act::None || !SocialDue(act, p, nowS) || !rng.Roll(ChancePct(act)))`n            continue;`n"
Edit-Core $file $anchor ("        if (act == Act::Buff && sPlayerbotAIConfig.wildcardBuffStrangers)`n            continue;`n" + $anchor) 'the social act roll'

$anchor = "// ---------------------------------------------------------------- Immersion (L2): fishing on the shore`n"
Edit-Core $file $anchor (@'
// ---------------------------------------------------------------- Wildcard (patch A6): buffing passers-by

std::unordered_map<uint64, uint64> strangerBuffedUntil;  // player -> no bot buffs them before (under liveLock)
std::unordered_map<uint64, uint64> strangerDecidedUntil; // bot<<32 | player -> the bot's roll holds until

uint64 StrangerPairKey(Player* bot, Player* p)
{
    return (uint64(bot->GetGUID().GetCounter()) << 32) | p->GetGUID().GetCounter();
}

bool InTown(Player* p)
{
    AreaTableEntry const* zone = sAreaTableStore.LookupEntry(p->GetZoneId());
    AreaTableEntry const* area = sAreaTableStore.LookupEntry(p->GetAreaId());
    return CoaSocial::IsSettlement(zone ? zone->flags : 0, area ? area->flags : 0,
                                   p->HasPlayerFlag(PLAYER_FLAGS_RESTING));
}

bool BuffsThisStranger(Player* bot, Player* p, bool town, uint64 nowS)
{
    constexpr uint64 RollHoldsS = 10 * MINUTE;
    std::lock_guard<std::mutex> guard(liveLock);
    if (auto const buffed = strangerBuffedUntil.find(p->GetGUID().GetCounter());
        buffed != strangerBuffedUntil.end() && nowS < buffed->second)
        return false;
    uint64 const key = StrangerPairKey(bot, p);
    if (auto const decided = strangerDecidedUntil.find(key); decided != strangerDecidedUntil.end() && nowS < decided->second)
        return false;
    if (strangerDecidedUntil.size() > 20000)
        strangerDecidedUntil.clear();
    strangerDecidedUntil[key] = nowS + RollHoldsS;
    uint32 const chance = town ? sPlayerbotAIConfig.wildcardBuffStrangersTownChancePct
                               : sPlayerbotAIConfig.wildcardBuffStrangersWorldChancePct;
    return urand(1, 100) <= chance;
}

void StrangerBuffed(Player* p, bool town, uint64 nowS)
{
    uint32 const minutes = town ? sPlayerbotAIConfig.wildcardBuffStrangersTownCooldownMinutes
                                : sPlayerbotAIConfig.wildcardBuffStrangersWorldCooldownMinutes;
    std::lock_guard<std::mutex> guard(liveLock);
    if (strangerBuffedUntil.size() > 20000)
        strangerBuffedUntil.clear();
    strangerBuffedUntil[p->GetGUID().GetCounter()] = nowS + uint64(minutes) * MINUTE;
}

void BuffStrangers(Player* bot, PlayerbotAI* botAI)
{
    if (!sPlayerbotAIConfig.wildcardBuffStrangers || !ZonePeopled(bot->GetZoneId()) || !IsRandom(bot) ||
        !bot->IsAlive() || bot->IsInCombat() || bot->IsMounted() || bot->IsInFlight() || bot->GetMap()->Instanceable() ||
        botAI->HasGameClientMaster())
        return;

    uint64 const nowS = GameTime::GetGameTime().count();
    for (Player* p : RealPlayersNear(bot, HEAR_RANGE))
    {
        if (p->GetTeamId() != bot->GetTeamId() || !p->IsAlive() || p->IsInCombat() || p->duel)
            continue;
        bool const town = InTown(p);
        if (!BuffsThisStranger(bot, p, town, nowS))
            continue;
        if (CoaCastOnAlly(botAI, p, CoaAllyCast::Buff))
        {
            StrangerBuffed(p, town, nowS);
            return;
        }
    }
}

'@ + $anchor) 'the Immersion section marker'

$anchor = "        CoaSoul::Flush(GameTime::GetGameTimeMS().count());       // new souls into their table`n"
Edit-Core $file $anchor ($anchor + "        if (!Enabled() && sPlayerbotAIConfig.wildcardBuffStrangers)`n            RefreshPeopledZones(GameTime::GetGameTimeMS().count());`n") 'the CoA Live world update'

$anchor = "    if (!Enabled() && !ImmersionEnabled() && !sPlayerbotAIConfig.coaLiveCleanWorldEnable)`n"
Edit-Core $file $anchor "    if (!Enabled() && !ImmersionEnabled() && !sPlayerbotAIConfig.coaLiveCleanWorldEnable &&`n        !sPlayerbotAIConfig.wildcardBuffStrangers)`n" 'the CoA Live bot update gate'

$anchor = "        LookAround(bot, botAI);`n}`n"
Edit-Core $file $anchor "        LookAround(bot, botAI);`n    BuffStrangers(bot, botAI);`n}`n" 'the look around call in OnBotUpdate'
