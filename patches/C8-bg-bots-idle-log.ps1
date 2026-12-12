# Battleground bots that do nothing when hit are logged (James, 12 Dec 2026: in Warsong Gulch "bots did not fight
# back at all" while he killed them; the cause is not visible in the code or the logs). A diagnostic, no behaviour
# change: when a real player has been hitting a bot in a battleground for 8 s (gaps under 15 s), one Server.log line
# under wcme.bg records what the bot was doing: hits taken, how long since damage or healing was last credited to it,
# alive, in combat, its AI state, whether its AI may act, how long since its AI last ran and since its last action,
# that action's name, its target, unit state flags, movement, whether it can move or is casting or mounted, and where
# it stands. At most one line per bot a minute. It does not skip bots that dealt damage: damage shields, ticking
# effects and procs are credited to the bot too, so bots that fight show as lines with a recent last damage.
# Bookkeeping only for bots a real player hit in the last 15 s; the AI tick and last-action times are two integer
# stores per bot step.
# Setting AiPlayerbot.WildcardBgIdleLog (1 on, 0 off), read at server start; Logger.wcme.bg routes it to Server.log.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: battleground bots that do nothing when hit are logged"
$src = 'core/modules/mod-playerbots/src'

$anchor = '    bool fastReactInBG;'
Edit-Core "$src/PlayerbotAIConfig.h" $anchor ($anchor + @'

    // Wildcard (patch C8): log battleground bots that a real player hits and that do nothing back.
    bool wildcardBgIdleLog;
'@) 'the fastReactInBG member'

$anchor = '        pvpProhibitedAreaIds);'
Edit-Core "$src/PlayerbotAIConfig.cpp" $anchor ($anchor + @'

    wildcardBgIdleLog = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardBgIdleLog", true);
'@) 'the end of the pvpProhibitedAreaIds read'

$anchor = '    std::string const& GetLastExecutedAction() const { return lastExecutedAction; }'
Edit-Core "$src/Bot/Engine/Engine.h" $anchor ($anchor + @'

    // Wildcard (patch C8): when this engine last ran a step and last carried out an action, and which one.
    uint32 coaLastTickAt = 0;
    uint32 coaLastOkActionAt = 0;
    Action* coaLastOkAction = nullptr;
'@) 'the GetLastExecutedAction accessor'

$anchor = '    LogAction("--- AI Tick ---");'
Edit-Core "$src/Bot/Engine/Engine.cpp" $anchor ("    coaLastTickAt = getMSTime();`n" + $anchor) 'the AI tick log line'

$anchor = '                    LogAction("A:%s - OK", action->getName().c_str());'
Edit-Core "$src/Bot/Engine/Engine.cpp" $anchor ($anchor + @'

                    coaLastOkAction = action;
                    coaLastOkActionAt = getMSTime();
'@) 'the executed-action log line'

$anchor = '#include <algorithm>'
Edit-Core "$src/Script/Playerbots.cpp" $anchor ($anchor + "`n#include `"Engine.h`"`n#include <mutex>`n#include <unordered_map>") 'the algorithm include'

$anchor = 'void AddPlayerbotsScripts()'
Edit-Core "$src/Script/Playerbots.cpp" $anchor (@'
// Wildcard (patch C8): what a battleground bot is doing after a real player has been hitting it for 8 s.
namespace
{
struct WildcardBgIdleWatch
{
    uint32 firstHitAt = 0;
    uint32 lastHitAt = 0;
    uint32 lastActedAt = 0;
    uint32 loggedAt = 0;
    uint32 hits = 0;
};

std::unordered_map<ObjectGuid, WildcardBgIdleWatch> WildcardBgIdleWatches;
std::mutex WildcardBgIdleLock;

Player* WildcardBgBot(Unit* unit)
{
    Player* player = unit ? unit->ToPlayer() : nullptr;
    if (!player || !player->InBattleground() || !GET_PLAYERBOT_AI(player))
        return nullptr;
    return player;
}

bool WildcardIsRealPlayerHit(Unit* attacker)
{
    Player* player = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
    return player && !GET_PLAYERBOT_AI(player);
}

void WildcardNoteBotActed(Unit* actor)
{
    Player* bot = WildcardBgBot(actor);
    if (!bot)
        return;
    std::lock_guard<std::mutex> guard(WildcardBgIdleLock);
    auto it = WildcardBgIdleWatches.find(bot->GetGUID());
    if (it != WildcardBgIdleWatches.end())
        it->second.lastActedAt = getMSTime();
}

void WildcardLogIdleBot(Player* bot, Unit* attacker, uint32 hitForMs, uint32 hits, int64 actedAgo)
{
    PlayerbotAI* botAI = GET_PLAYERBOT_AI(bot);
    if (!botAI)
        return;

    uint32 const now = getMSTime();
    Engine* engine = botAI->GetEngine(botAI->GetState());
    std::string const lastAction =
        engine && engine->coaLastOkAction ? engine->coaLastOkAction->getName() : std::string("none");
    int64 const tickAgo = engine && engine->coaLastTickAt ? int64(getMSTimeDiff(engine->coaLastTickAt, now)) : -1;
    int64 const actionAgo =
        engine && engine->coaLastOkActionAt ? int64(getMSTimeDiff(engine->coaLastOkActionAt, now)) : -1;
    Unit* target = botAI->GetAiObjectContext()->GetValue<Unit*>("current target")->Get();
    char const* const states[] = {"combat", "non-combat", "dead"};
    char const* const state = botAI->GetState() < BOT_STATE_MAX ? states[botAI->GetState()] : "unknown";

    LOG_INFO("wcme.bg",
             "Battleground idle bot: {} (class {}, level {}, {:.0f}% health) hit {} times by {} over {} s, last damage "
             "or heal by it {} ms ago: alive {}, in combat {}, AI state {}, AI may act {}, AI step {} ms ago, "
             "last action {} {} ms ago, target {}, "
             "unit state 0x{:X}, movement {}, can move {}, casting {}, mounted {}, {:.0f} yd from the attacker, "
             "map {} at ({:.1f}, {:.1f}, {:.1f})",
             bot->GetName(), uint32(bot->getClass()), uint32(bot->GetLevel()), bot->GetHealthPct(), hits,
             attacker->GetName(), hitForMs / IN_MILLISECONDS, actedAgo, bot->IsAlive(), bot->IsInCombat(), state,
             botAI->AllowActivity(), tickAgo, lastAction, actionAgo,
             target ? target->GetName() : std::string("none"), bot->GetUnitState(),
             uint32(bot->GetMotionMaster()->GetCurrentMovementGeneratorType()), botAI->CanMove(),
             bot->IsNonMeleeSpellCast(false), bot->IsMounted(), bot->GetDistance(attacker), bot->GetMapId(),
             bot->GetPositionX(), bot->GetPositionY(), bot->GetPositionZ());
}

class WildcardBgIdleLogScript : public UnitScript
{
public:
    WildcardBgIdleLogScript() : UnitScript("WildcardBgIdleLogScript", true, {UNITHOOK_ON_DAMAGE, UNITHOOK_ON_HEAL}) {}

    void OnHeal(Unit* healer, Unit* /*receiver*/, uint32& gain) override
    {
        if (gain && sPlayerbotAIConfig.wildcardBgIdleLog)
            WildcardNoteBotActed(healer);
    }

    void OnDamage(Unit* attacker, Unit* victim, uint32& damage) override
    {
        if (!damage || !attacker || !victim || !sPlayerbotAIConfig.wildcardBgIdleLog)
            return;

        WildcardNoteBotActed(attacker);

        Player* bot = WildcardBgBot(victim);
        if (!bot || !WildcardIsRealPlayerHit(attacker))
            return;

        uint32 const now = getMSTime();
        uint32 hitFor = 0;
        uint32 hits = 0;
        int64 actedAgo = -1;
        {
            std::lock_guard<std::mutex> guard(WildcardBgIdleLock);
            WildcardBgIdleWatch& watch = WildcardBgIdleWatches[bot->GetGUID()];
            if (!watch.firstHitAt || getMSTimeDiff(watch.lastHitAt, now) > 15 * IN_MILLISECONDS)
            {
                watch.firstHitAt = now;
                watch.lastActedAt = 0;
                watch.hits = 0;
            }
            watch.lastHitAt = now;
            ++watch.hits;

            bool const recentlyLogged = watch.loggedAt && getMSTimeDiff(watch.loggedAt, now) < 60 * IN_MILLISECONDS;
            hitFor = getMSTimeDiff(watch.firstHitAt, now);
            if (recentlyLogged || hitFor < 8 * IN_MILLISECONDS)
                return;
            watch.loggedAt = now;
            hits = watch.hits;
            if (watch.lastActedAt)
                actedAgo = int64(getMSTimeDiff(watch.lastActedAt, now));

            if (WildcardBgIdleWatches.size() > 2000)
            {
                for (auto it = WildcardBgIdleWatches.begin(); it != WildcardBgIdleWatches.end();)
                {
                    if (getMSTimeDiff(it->second.lastHitAt, now) > 60 * IN_MILLISECONDS)
                        it = WildcardBgIdleWatches.erase(it);
                    else
                        ++it;
                }
            }
        }

        WildcardLogIdleBot(bot, attacker, hitFor, hits, actedAgo);
    }
};
}

'@ + $anchor) 'the AddPlayerbotsScripts definition'

$anchor = '    AddSC_coa_gardes_menace();'
Edit-Core "$src/Script/Playerbots.cpp" $anchor ($anchor + "`n    new WildcardBgIdleLogScript();") 'the gardes menace registration'
