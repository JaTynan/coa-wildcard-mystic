# Party bots catch up (James, 20 Dec 2026: party bots "sometimes get a bit left behind ... a sneaky invisible buff to
# make the bots out of combat walk/ride a little bit faster than the player to keep up, like a mario kart catchup
# mechanic"). A bot in a real player's party (patch A4's test: not a raid, not a battleground or arena) that is out of
# combat and more than AiPlayerbot.WildcardPartyCatchUpDistance yards (10) from the player runs, rides and swims
# AiPlayerbot.WildcardPartyCatchUpPct percent faster (15) until it is back within half that distance.
# No aura: a rate on the player object that Unit::UpdateSpeed multiplies in last, so it shows no buff, stacks with
# mounts and speed buffs, and every later speed update keeps it. Other bots and real players keep 1.0.
# Needs 54-racial-plainsrunning.ps1 (the WcmeHerdBonus member it anchors on) and A4-party-bots-react-faster.ps1
# (InRealPlayerParty and coaPartyPace). Setting AiPlayerbot.WildcardPartyCatchUpPct (0 = off, 0 to 50) and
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
    SetSpeed(mtype, speed, forced);
}

float Unit::GetSpeed(UnitMoveType mtype) const
'@
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $anchor @'
    // Wildcard (patch D7): a party bot that fell behind its player catches up, on foot, mounted or swimming.
    if (mtype == MOVE_RUN || mtype == MOVE_SWIM)
        if (Player const* catchingUp = ToPlayer())
            speed *= catchingUp->WildcardCatchUpRate;

    SetSpeed(mtype, speed, forced);
}

float Unit::GetSpeed(UnitMoveType mtype) const
'@ 'the end of Unit::UpdateSpeed'

$anchor = '    uint32 wildcardPartyReactDelay;'
Edit-Core "$src/PlayerbotAIConfig.h" $anchor ($anchor + @'

    // Wildcard (patch D7): a party bot that falls behind out of combat runs this much faster until it catches up.
    uint32 wildcardPartyCatchUpPct;
    float wildcardPartyCatchUpDistance;
'@) 'the wildcardPartyReactDelay member (or A4-party-bots-react-faster.ps1 did not run)'

$anchor = '        pvpProhibitedAreaIds);'
Edit-Core "$src/PlayerbotAIConfig.cpp" $anchor ($anchor + @'

    wildcardPartyCatchUpPct = std::min<uint32>(sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardPartyCatchUpPct", 0), 50);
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
        currentState != BOT_STATE_COMBAT && master->IsInMap(bot))
    {
        float const start = sPlayerbotAIConfig.wildcardPartyCatchUpDistance;
        float const stop = start / 2.0f;
        float const behind = bot->GetExactDist2d(master);
        if (behind > (bot->WildcardCatchUpRate > 1.0f ? stop : start))
            rate = 1.0f + sPlayerbotAIConfig.wildcardPartyCatchUpPct / 100.0f;
    }

    if (rate == bot->WildcardCatchUpRate)
        return;

    bot->WildcardCatchUpRate = rate;
    bot->UpdateSpeed(MOVE_RUN, true);
    bot->UpdateSpeed(MOVE_SWIM, true);
}

'@ + $anchor) 'the InRealPlayerParty definition (or A4-party-bots-react-faster.ps1 did not run)'
