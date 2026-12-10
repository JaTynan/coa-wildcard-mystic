# Bot timing log (James, 11 Dec 2026: "add it so the logged is tracked"; lag incident 2026-11-19, 10 Dec section).
# The 9 Dec monitor table showed one "coa buff" run of 2,556 ms among 59,555 that averaged 0.16 ms, but a table keeps
# only the slowest time, not which bot, spell or group it was. Bot logins are the other known spike cause (the first
# 30 minutes after a player arrives). Both now write to the `playerbots.timing` logger (BotTiming.log):
#
# - every bot login: the time to load it into the world (the core's login from the database, on the world thread) and
#   the time of the bot setup that follows (PlayerbotHolder::OnBotLogin, run later from the bot operation queue);
# - every "coa buff" run of 100 ms or more: its total time, the time of the cast it tried, the spell, the target, how
#   many buffs and stances the bot knows and how many group members were near, plus how many casts the run tried in
#   all and their total time, the cast checks (StrictCheck) and their total time, and the time before the group loop.
#
# Logging only: no behaviour changes. Logger.playerbots.timing=0 turns it off (deleting the line would send it to
# Playerbots.log, the parent logger).
# Needs 20-bots.ps1 first (it adds the CoA bot code these anchors are in). Settings in server-settings.txt. Run by the
# build from the workspace root. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "SQUID changed (or 20-bots.ps1 did not run): $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bot logins and slow coa buff runs are timed in BotTiming.log (logger playerbots.timing)"

# 1. Bot logins: load into the world, then the bot setup.
$mgr = 'core/modules/mod-playerbots/src/Bot/PlayerbotMgr.cpp'
Edit-Squid $mgr @'
    botSession->HandlePlayerLoginFromDB(holder);  // will delete lqh
'@ @'
    // Wildcard (patch A3): how long the login from the database holds the world thread.
    uint32 const loginLoadStart = getMSTime();
    botSession->HandlePlayerLoginFromDB(holder);  // will delete lqh
'@ 'the bot login from the database in HandlePlayerBotLoginCallback'

Edit-Squid $mgr @'
    sRandomPlayerbotMgr.OnPlayerLogin(bot);
    auto op = std::make_unique<OnBotLoginOperation>(bot->GetGUID(), masterAccountId);
'@ @'
    LOG_INFO("playerbots.timing", "Bot login {} (level {}, map {}): loaded in {} ms", bot->GetName(),
             bot->GetLevel(), bot->GetMapId(), GetMSTimeDiffToNow(loginLoadStart));
    sRandomPlayerbotMgr.OnPlayerLogin(bot);
    auto op = std::make_unique<OnBotLoginOperation>(bot->GetGUID(), masterAccountId);
'@ 'the queued OnBotLoginOperation in HandlePlayerBotLoginCallback'

Edit-Squid $mgr @'
void PlayerbotHolder::OnBotLogin(Player* const bot)
{
'@ @'
// Wildcard (patch A3): the bot setup after a login, timed whichever way OnBotLogin leaves.
struct BotSetupTimer
{
    Player* bot;
    uint32 start = getMSTime();

    explicit BotSetupTimer(Player* bot) : bot(bot) {}
    ~BotSetupTimer()
    {
        LOG_INFO("playerbots.timing", "Bot login {} (level {}, map {}): set up in {} ms", bot->GetName(),
                 bot->GetLevel(), bot->GetMapId(), GetMSTimeDiffToNow(start));
    }
};

void PlayerbotHolder::OnBotLogin(Player* const bot)
{
'@ 'the start of PlayerbotHolder::OnBotLogin'

Edit-Squid $mgr @'
    PlayerbotsMgr::instance().AddPlayerbotData(bot, true);
    playerBots[bot->GetGUID()] = bot;
'@ @'
    BotSetupTimer const setupTimer(bot);
    PlayerbotsMgr::instance().AddPlayerbotData(bot, true);
    playerBots[bot->GetGUID()] = bot;
'@ 'the bot registration in PlayerbotHolder::OnBotLogin'

# 2. "coa buff": a run of 100 ms or more, with what it cast.
$context = 'core/modules/mod-playerbots/src/Ai/Class/Coa/CoaAiObjectContext.cpp'
Edit-Squid $context @'
class CoaBuffAction : public Action
{
'@ @'
// Wildcard (patch A3): a "coa buff" run of 100 ms or more is logged with the cast it tried.
struct SlowBuffRun
{
    static constexpr uint32 ThresholdMs = 100;

    Player* bot;
    uint32 start = getMSTime();
    size_t buffs = 0;
    size_t members = 0;
    uint32 spellId = 0;
    std::string target = "none";
    uint32 castMs = 0;
    uint32 castCalls = 0;
    uint32 castMsTotal = 0;
    uint32 checkCalls = 0;
    uint32 checkMsTotal = 0;
    uint32 prepMs = 0;

    explicit SlowBuffRun(Player* bot) : bot(bot) {}

    bool TimedCast(PlayerbotAI* botAI, uint32 id, Player* member)
    {
        uint32 const castStart = getMSTime();
        bool const cast = botAI->CastSpell(id, member);
        castMs = GetMSTimeDiffToNow(castStart);
        ++castCalls;
        castMsTotal += castMs;
        spellId = id;
        target = member == bot ? "self" : member->GetName();
        return cast;
    }

    SpellCastResult TimedCheck(Player* caster, SpellInfo const* info, Player* member)
    {
        uint32 const checkStart = getMSTime();
        SpellCastResult const result = StrictCheck(caster, info, member);
        ++checkCalls;
        checkMsTotal += GetMSTimeDiffToNow(checkStart);
        return result;
    }

    ~SlowBuffRun()
    {
        uint32 const totalMs = GetMSTimeDiffToNow(start);
        if (totalMs < ThresholdMs)
            return;
        LOG_INFO("playerbots.timing", "Slow coa buff: {} (level {}, map {}) took {} ms; cast of spell {} on {} "
                 "took {} ms; {} casts tried in {} ms; {} checks in {} ms; {} ms before the group loop; {} buffs and "
                 "stances known, {} group members near", bot->GetName(), bot->GetLevel(), bot->GetMapId(), totalMs,
                 spellId, target, castMs, castCalls, castMsTotal, checkCalls, checkMsTotal, prepMs, buffs, members);
    }
};

class CoaBuffAction : public Action
{
'@ 'the CoaBuffAction class'

Edit-Squid $context @'
    CoaBuffAction(PlayerbotAI* botAI) : Action(botAI, "coa buff") {}

    bool Execute(Event /*event*/) override
    {
'@ @'
    CoaBuffAction(PlayerbotAI* botAI) : Action(botAI, "coa buff") {}

    bool Execute(Event /*event*/) override
    {
        SlowBuffRun slow(bot);
'@ 'the start of CoaBuffAction::Execute'

Edit-Squid $context @'
        std::vector<Player*> const group = NearbyGroup(bot);
'@ @'
        std::vector<Player*> const group = NearbyGroup(bot);
        slow.buffs = spells.size();
        slow.members = group.size();
        slow.prepMs = GetMSTimeDiffToNow(slow.start);
'@ 'the nearby group in CoaBuffAction::Execute'

Edit-Squid $context @'
                if (StrictCheck(bot, spell.info, member) == SPELL_CAST_OK && botAI->CastSpell(spell.info->Id, member))
'@ @'
                if (slow.TimedCheck(bot, spell.info, member) == SPELL_CAST_OK &&
                    slow.TimedCast(botAI, spell.info->Id, member))
'@ 'the buff cast in CoaBuffAction::Execute'
