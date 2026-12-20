# Party bots catch up (James, 20 Dec 2026: party bots "sometimes get a bit left behind ... a sneaky invisible buff to
# make the bots out of combat walk/ride a little bit faster than the player to keep up, like a mario kart catchup
# mechanic"). A bot in a real player's party (patch A4's test: not a raid, not a battleground or arena) that is out of
# combat, behind the player (outside the player's front half, so a tank bot leading the way is usually left alone) and
# more than AiPlayerbot.WildcardPartyCatchUpDistance yards (10) away runs, rides, flies and swims
# AiPlayerbot.WildcardPartyCatchUpPct percent faster (15), twice that from twice the distance and three times that from
# three times the distance (never more than 50%), until it is back within half the distance. Bands, not a smooth curve,
# so the speed changes rarely.
# No aura: a rate on the player object that Unit::UpdateSpeed multiplies in before slows and caps, so it shows no
# buff, stacks with mounts and speed buffs, keeps speed caps such as Crusader's Brand, and every later speed update
# keeps it. Other bots and real players keep 1.0.
# Needs 54-racial-plainsrunning.ps1 (the WcmeHerdBonus member it anchors on) and A4-party-bots-react-faster.ps1
# (InRealPlayerParty and coaPartyPace). Setting AiPlayerbot.WildcardPartyCatchUpPct (0 = off, 0 to 25) and
# AiPlayerbot.WildcardPartyCatchUpDistance (yards, 3 to 40), read at server start. Run by the build from the workspace
# root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots in a real player's party run a little faster out of combat when they fall behind"
$src = 'core/modules/mod-playerbots/src'

$anchor = '    float WcmeHerdBonus = 0.0f;'
Edit-Core 'core/src/server/game/Entities/Player/Player.h' $anchor ($anchor + @'

    float WildcardCatchUpRate = 1.0f; // a party bot behind its player runs faster (patch D7)
'@) 'the WcmeHerdBonus member (or 54-racial-plainsrunning.ps1 did not run)'

$anchor = @'
    // Apply strongest slow aura mod to speed
'@
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $anchor (@'
    // Wildcard (patch D7): a party bot that fell behind its player catches up, on foot, mounted, flying or swimming.
    if (mtype == MOVE_RUN || mtype == MOVE_SWIM || mtype == MOVE_FLIGHT)
        if (Player const* catchingUp = ToPlayer())
            speed *= catchingUp->WildcardCatchUpRate;

'@ + $anchor) 'the slow aura step in Unit::UpdateSpeed'

$anchor = '    uint32 wildcardPartyReactDelay;'
Edit-Core "$src/PlayerbotAIConfig.h" $anchor ($anchor + @'

    // Wildcard (patch D7): a party bot that falls behind out of combat runs this much faster until it catches up.
    uint32 wildcardPartyCatchUpPct;
    float wildcardPartyCatchUpDistance;
'@) 'the wildcardPartyReactDelay member (or A4-party-bots-react-faster.ps1 did not run)'

$anchor = '        pvpProhibitedAreaIds);'
Edit-Core "$src/PlayerbotAIConfig.cpp" $anchor ($anchor + @'

    wildcardPartyCatchUpPct = std::min<uint32>(sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardPartyCatchUpPct", 0), 25);
    wildcardPartyCatchUpDistance =
        std::clamp(sConfigMgr->GetOption<float>("AiPlayerbot.WildcardPartyCatchUpDistance", 10.0f), 3.0f, 40.0f);
'@) 'the end of the pvpProhibitedAreaIds read'

$anchor = '    bool InRealPlayerParty();'
Edit-Core "$src/Bot/PlayerbotAI.h" $anchor ($anchor + @'

    void UpdatePartyCatchUp();
'@) 'the InRealPlayerParty declaration (or A4-party-bots-react-faster.ps1 did not run)'

$anchor = @'
    coaPartyPace = InRealPlayerParty();

'@
Edit-Core "$src/Bot/PlayerbotAI.cpp" $anchor @'
    coaPartyPace = InRealPlayerParty();
    UpdatePartyCatchUp();

'@ 'the party pace check in PlayerbotAI::UpdateAI (or A4-party-bots-react-faster.ps1 did not run)'

$anchor = 'bool PlayerbotAI::InRealPlayerParty()'
Edit-Core "$src/Bot/PlayerbotAI.cpp" $anchor (@'
void PlayerbotAI::UpdatePartyCatchUp()
{
    float rate = 1.0f;
    if (coaPartyPace && sPlayerbotAIConfig.wildcardPartyCatchUpPct && bot->IsAlive() && !bot->IsInCombat() &&
        currentState != BOT_STATE_COMBAT && master->IsInMap(bot) && !master->HasInArc(float(M_PI), bot))
    {
        float const start = sPlayerbotAIConfig.wildcardPartyCatchUpDistance;
        float const behind = bot->GetExactDist2d(master);
        if (behind > (bot->WildcardCatchUpRate > 1.0f ? start / 2.0f : start))
        {
            float const band = std::clamp(std::floor(behind / start), 1.0f, 3.0f);
            rate = 1.0f + std::min(sPlayerbotAIConfig.wildcardPartyCatchUpPct / 100.0f * band, 0.5f);
        }
    }

    if (rate == bot->WildcardCatchUpRate)
        return;

    bot->WildcardCatchUpRate = rate;
    bot->UpdateSpeed(MOVE_RUN, true);
    bot->UpdateSpeed(MOVE_SWIM, true);
    bot->UpdateSpeed(MOVE_FLIGHT, true);
}

'@ + $anchor) 'the InRealPlayerParty definition (or A4-party-bots-react-faster.ps1 did not run)'
