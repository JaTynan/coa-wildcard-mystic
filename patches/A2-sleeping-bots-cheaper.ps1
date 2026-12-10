# Cheaper sleeping bots (James, 10 Dec 2026, after the sleeping-bot cost tests: about 0.045 ms of world tick per
# online bot, awake or asleep). Three parts, each with its own setting in playerbots.conf, all off by default:
#  1. AiPlayerbot.CoaWorld.SleepingBotsWakeNothing (0/1): a random bot that is asleep (not kept awake by a real player
#     near it, its group, a queue, an instance or combat) in the open world no longer keeps the creatures and objects
#     around it updating: it marks no cells and does not count as a viewer. When it wakes, it refreshes what it sees,
#     so the creatures near it start updating again at once.
#  2. AiPlayerbot.CoaWorld.SleepingBotPaceMs (0 = off, up to 5000): such a bot, standing still out of combat (not
#     moving, casting, flying or teleporting, and alive), runs its whole update once every so many milliseconds with
#     the time it waited, instead of every tick. Combat or movement brings it back to every tick at once.
#  3. AiPlayerbot.CoaWorld.BotWakeRange (yards, 0 = the map's visibility range as before): an awake bot keeps
#     creatures and objects updating only within this range, instead of everything it can see.
# Real players and self-bots are never touched. Run by the build from the workspace root. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: sleeping bots wake no creatures and update at a slower pace; awake bots wake a smaller area"

# Per-player state, set by the bot module each update; stock values for every real player.
$file = 'core/src/server/game/Entities/Player/Player.h'
$ctor = "    explicit Player(WorldSession* session);`n"
Edit-Core $file $ctor ($ctor + @'
    // Wildcard (patch A2): bot wake area and pace, set by mod-playerbots for random bots only.
    bool WcmeBotWakesNothing = false;
    float WcmeBotWakeRange = 0.0f;
    uint32 WcmeBotPaceMs = 0;
    uint32 WcmeBotPaceWaitMs = 0;
    bool WcmeWakes(WorldObject const* obj) const
    {
        if (WcmeBotWakesNothing)
            return false;
        if (WcmeBotWakeRange <= 0.0f)
            return true;
        return GetExactDist2dSq(obj) <= WcmeBotWakeRange * WcmeBotWakeRange;
    }

'@) 'the Player constructor declaration'

# Map: paced update for sleeping bots, and no cell marking for them.
$file = 'core/src/server/game/Maps/Map.cpp'
$loop = @'
        player->Update(s_diff);

        if (_updatableObjectListRecheckTimer.Passed())
        {
            MarkNearbyCellsOf(player);

'@
Edit-Core $file $loop @'
        // Wildcard (patch A2): a sleeping bot standing idle in the open world updates every WcmeBotPaceMs.
        if (player->WcmeBotPaceMs && !player->IsInCombat() && !player->isMoving() && player->movespline->Finalized() &&
            !player->IsBeingTeleported() && !player->IsInFlight() &&
            !player->HasUnitState(UNIT_STATE_CASTING) && player->IsAlive())
        {
            player->WcmeBotPaceWaitMs += s_diff;
            if (player->WcmeBotPaceWaitMs >= player->WcmeBotPaceMs)
            {
                uint32 const waited = player->WcmeBotPaceWaitMs;
                player->WcmeBotPaceWaitMs = 0;
                player->Update(waited);
            }
        }
        else
        {
            uint32 const waited = player->WcmeBotPaceWaitMs;
            player->WcmeBotPaceWaitMs = 0;
            player->Update(s_diff + waited);
        }

        if (_updatableObjectListRecheckTimer.Passed())
        {
            // Wildcard (patch A2): a sleeping bot keeps no cells awake.
            if (!player->WcmeBotWakesNothing)
                MarkNearbyCellsOf(player);

'@ 'the player update loop in Map::Update'

$area = "    CellArea area = Cell::CalculateCellArea(obj->GetPositionX(), obj->GetPositionY(), obj->GetGridActivationRange());`n"
Edit-Core $file $area @'
    // Wildcard (patch A2): a bot with a wake range keeps only the cells within it awake.
    float wakeRange = obj->GetGridActivationRange();
    if (Player const* player = obj->ToPlayer())
        if (player->WcmeBotWakeRange > 0.0f && player->WcmeBotWakeRange < wakeRange)
            wakeRange = player->WcmeBotWakeRange;
    CellArea area = Cell::CalculateCellArea(obj->GetPositionX(), obj->GetPositionY(), wakeRange);

'@ 'the cell area in Map::MarkNearbyCellsOf'

# Creatures and game objects seen only by sleeping bots (or by awake bots beyond their range) stop updating.
$viewers = @'
    // Wildcard (patch A2): sleeping bots keep nothing awake; awake bots only within their wake range.
    for (auto const& viewer : GetObjectVisibilityContainer().GetVisiblePlayersMap())
        if (viewer.second && viewer.second->WcmeWakes(this))
            return true;

'@
$file = 'core/src/server/game/Entities/Creature/Creature.cpp'
$seen = @'
    if (IsInCombat())
        return true;

    if (!GetObjectVisibilityContainer().GetVisiblePlayersMap().empty())
        return true;

'@
Edit-Core $file $seen (@'
    if (IsInCombat())
        return true;

'@ + $viewers) 'the visible players check in Creature::IsUpdateNeeded'

$file = 'core/src/server/game/Entities/GameObject/GameObject.cpp'
$seen = @'
    if (!GetObjectVisibilityContainer().GetVisiblePlayersMap().empty())
        return true;

    if (IsTransport())
'@
Edit-Core $file $seen ($viewers + @'
    if (IsTransport())
'@) 'the visible players check in GameObject::IsUpdateNeeded'

$file = 'core/src/server/game/Entities/Player/PlayerUpdates.cpp'
$add = "    GetMap()->AddObjectToPendingUpdateList(target);`n"
Edit-Core $file $add @'
    // Wildcard (patch A2): what a sleeping bot sees does not start updating.
    if (!WcmeBotWakesNothing)
        GetMap()->AddObjectToPendingUpdateList(target);

'@ 'the update list add in Player::UpdateVisibilityOf'

# mod-playerbots: the three settings, read with the rest of the bot config.
$file = 'core/modules/mod-playerbots/src/PlayerbotAIConfig.h'
$member = "    uint32 botActiveAloneSmartScaleWhenMaxLevel;`n"
Edit-Core $file $member ($member + @'
    // Wildcard (patch A2)
    bool coaSleepingBotsWakeNothing = false;
    uint32 coaSleepingBotPaceMs = 0;
    float coaBotWakeRange = 0.0f;

'@) 'SQUID changed: the smart scale max level member in PlayerbotAIConfig.h'

$file = 'core/modules/mod-playerbots/src/PlayerbotAIConfig.cpp'
$read = "    botActiveAloneSmartScaleWhenMaxLevel = sConfigMgr->GetOption<uint32>(`"AiPlayerbot.botActiveAloneSmartScaleWhenMaxLevel`", 80);`n"
Edit-Core $file $read ($read + @'
    // Wildcard (patch A2)
    coaSleepingBotsWakeNothing = sConfigMgr->GetOption<bool>("AiPlayerbot.CoaWorld.SleepingBotsWakeNothing", false);
    coaSleepingBotPaceMs = sConfigMgr->GetOption<uint32>("AiPlayerbot.CoaWorld.SleepingBotPaceMs", 0);
    if (coaSleepingBotPaceMs > 5000)
        coaSleepingBotPaceMs = 5000;
    coaBotWakeRange = sConfigMgr->GetOption<float>("AiPlayerbot.CoaWorld.BotWakeRange", 0.0f);
    if (coaBotWakeRange < 0.0f)
        coaBotWakeRange = 0.0f;

'@) 'SQUID changed: the smart scale max level read in PlayerbotAIConfig.cpp'

# mod-playerbots: after each bot update, mark whether it sleeps and pass on the settings.
$file = 'core/modules/mod-playerbots/src/Script/Playerbots.cpp'
$after = @'
        if (PlayerbotMgr* playerbotMgr = GET_PLAYERBOT_MGR(player))
        {
            playerbotMgr->UpdateAI(diff);
        }

        if (botAI == nullptr)
            CoaLeaveInstance::OnUpdate(player);
'@
Edit-Core $file $after (@'
        // Wildcard (patch A2): a random bot asleep in the open world wakes nothing and runs at the sleeping pace.
        if (botAI != nullptr && botAI->GetMaster() != player)
        {
            Map* const map = player->GetMap();
            bool const sleeping = !botAI->IsActivityAllowedCached() && !botAI->coaForcedActive &&
                                  !player->IsInCombat() && !player->IsBeingTeleported() && map && !map->Instanceable();
            bool const wakesNothing = sleeping && sPlayerbotAIConfig.coaSleepingBotsWakeNothing;
            bool const wokeUp = player->WcmeBotWakesNothing && !wakesNothing;
            player->WcmeBotWakesNothing = wakesNothing;
            player->WcmeBotPaceMs = sleeping ? sPlayerbotAIConfig.coaSleepingBotPaceMs : 0;
            player->WcmeBotWakeRange = sPlayerbotAIConfig.coaBotWakeRange;
            if (wokeUp)
                player->UpdateObjectVisibility(false);
        }

'@ + $after) 'SQUID changed: the end of OnPlayerAfterUpdate in Playerbots.cpp'
