# Party bots react faster (James, 11 Dec 2026: "bots in a player party ... seem a bit delayed in following me or
# taking actions"; not for raids or battlegrounds). Bots in a real player's party (a group that is not a raid, outside
# battlegrounds and arenas, whose master is that player or a self-bot) now:
#   1. skip the per-bot stagger of up to 0.2 s that SQUID adds after every AI step to spread the load of hundreds of
#      bots (PlayerbotAIBase::YieldThread), so a step took 0.1 to 0.3 s;
#   2. take a step every AiPlayerbot.WildcardPartyReactDelay ms (50) instead of AiPlayerbot.ReactDelay (100);
#   3. follow on land out of combat with the game's continuous follow (MoveFollow), as "formation melee" does,
#      instead of the default formation's run to a spot next to where the player was, which waits until the bot gets
#      there before it picks a new spot (MovementAction::IsWaitingForLastMove), so a running player was trailed in
#      stop-start hops.
#      The follow stops when the bot fights, sits to eat or drink, or casts; in water or in the air it moves as before.
# About 4 bots per player, so the extra AI steps cost the world tick next to nothing; every other bot keeps its pace.
# Setting AiPlayerbot.WildcardPartyPace (1 on, 0 = as before) and AiPlayerbot.WildcardPartyReactDelay (ms, 20 to
# ReactDelay), read at server start. Run by the build from the workspace root. Throws if an anchor is gone. Listed in
# CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots in a real player's party react faster and follow smoothly"
$src = 'core/modules/mod-playerbots/src'

$anchor = '    bool fastReactInBG;'
Edit-Core "$src/PlayerbotAIConfig.h" $anchor ($anchor + @'

    // Wildcard (patch A4): bots in a real player's party (no raid, no battleground) react faster.
    bool wildcardPartyPace;
    uint32 wildcardPartyReactDelay;
'@) 'the fastReactInBG member'

$anchor = '        pvpProhibitedAreaIds);'
Edit-Core "$src/PlayerbotAIConfig.cpp" $anchor ($anchor + @'

    wildcardPartyPace = sConfigMgr->GetOption<bool>("AiPlayerbot.WildcardPartyPace", true);
    wildcardPartyReactDelay = std::clamp<uint32>(
        sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardPartyReactDelay", 50), 20, std::max<uint32>(20, reactDelay));
'@) 'the end of the pvpProhibitedAreaIds read'

$anchor = '    bool IsBotAI() const;'
Edit-Core "$src/Bot/Engine/PlayerbotAIBase.h" $anchor ($anchor + @'

    // Wildcard (patch A4): in a real player's party this AI step; no load-spreading stagger then.
    bool coaPartyPace = false;
'@) 'the IsBotAI declaration'

$anchor = '        uint32 offset = bot ? (bot->GetGUID().GetCounter() % 201) : 0;'
Edit-Core "$src/Bot/Engine/PlayerbotAIBase.cpp" $anchor @'
        uint32 offset = (bot && !coaPartyPace) ? (bot->GetGUID().GetCounter() % 201) : 0;
'@.TrimEnd("`n") 'the YieldThread stagger'

$anchor = '    uint32 GetReactDelay();'
Edit-Core "$src/Bot/PlayerbotAI.h" $anchor ($anchor + @'

    bool InRealPlayerParty();
'@) 'the GetReactDelay declaration'

$anchor = @'
    if (!CanUpdateAI())
        return;

    // Under a mind control the charmer's AI drives the bot: its own engine kept casting and moving against it.
'@
Edit-Core "$src/Bot/PlayerbotAI.cpp" $anchor @'
    if (!CanUpdateAI())
        return;

    // Wildcard (patch A4): a bot in a real player's party reacts faster and follows smoothly. The continuous follow
    // ends when it fights, sits (eating, drinking) or casts, so moving away never drags it off a spell or a drink.
    coaPartyPace = InRealPlayerParty();
    if (coaPartyPace && bot->GetMotionMaster()->GetCurrentMovementGeneratorType() == FOLLOW_MOTION_TYPE &&
        (bot->IsInCombat() || currentState == BOT_STATE_COMBAT || bot->IsSitState() || bot->IsNonMeleeSpellCast(false)))
        bot->GetMotionMaster()->Clear();

    // Under a mind control the charmer's AI drives the bot: its own engine kept casting and moving against it.
'@ 'the CanUpdateAI check in PlayerbotAI::UpdateAI'

$anchor = @'
uint32 PlayerbotAI::GetReactDelay()
{
    uint32 base = sPlayerbotAIConfig.reactDelay;  // Default 100(ms)
'@
Edit-Core "$src/Bot/PlayerbotAI.cpp" $anchor @'
bool PlayerbotAI::InRealPlayerParty()
{
    if (!sPlayerbotAIConfig.wildcardPartyPace || !master || !HasGameClientMaster())
        return false;

    if (bot->InBattleground() || bot->InArena())
        return false;

    Group* group = bot->GetGroup();
    return group && !group->isRaidGroup() && group->IsMember(master->GetGUID());
}

uint32 PlayerbotAI::GetReactDelay()
{
    if (coaPartyPace)
        return sPlayerbotAIConfig.wildcardPartyReactDelay;

    uint32 base = sPlayerbotAIConfig.reactDelay;  // Default 100(ms)
'@ 'the start of PlayerbotAI::GetReactDelay'

$anchor = '#include "Transport.h"'
Edit-Core "$src/Ai/Base/Actions/FollowActions.cpp" $anchor ($anchor + "`n#include `"TargetedMovementGenerator.h`"") 'the Transport include in FollowActions.cpp'

$anchor = @'
        MovementPriority priority = botAI->GetState() == BOT_STATE_COMBAT ? MovementPriority::MOVEMENT_COMBAT : MovementPriority::MOVEMENT_NORMAL;
        moved = MoveTo(loc.GetMapId(), loc.GetPositionX(), loc.GetPositionY(), loc.GetPositionZ(), false, false, false,
                       true, priority, true);
'@
Edit-Core "$src/Ai/Base/Actions/FollowActions.cpp" $anchor @'
        // Wildcard (patch A4): out of combat, on land, a bot in a real player's party keeps up with the game's
        // continuous follow; a follow already running is left alone.
        if (botAI->coaPartyPace && leader && !bot->IsInCombat() && botAI->GetState() != BOT_STATE_COMBAT &&
            !bot->IsInWater() && !leader->IsInWater() && !bot->IsFlying() && !leader->IsFlying())
        {
            MotionMaster* const motion = bot->GetMotionMaster();
            Unit* const following = motion->GetCurrentMovementGeneratorType() == FOLLOW_MOTION_TYPE
                                        ? static_cast<FollowMovementGenerator<Player> const*>(motion->top())->GetTarget()
                                        : nullptr;
            moved = following != leader && Follow(leader);
        }
        else
        {
            MovementPriority priority = botAI->GetState() == BOT_STATE_COMBAT ? MovementPriority::MOVEMENT_COMBAT
                                                                               : MovementPriority::MOVEMENT_NORMAL;
            moved = MoveTo(loc.GetMapId(), loc.GetPositionX(), loc.GetPositionY(), loc.GetPositionZ(), false, false,
                           false, true, priority, true);
        }
'@ 'the formation move in FollowAction::Execute'
