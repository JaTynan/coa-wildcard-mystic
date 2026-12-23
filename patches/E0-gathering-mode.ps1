# Gathering mode (James, 23 Dec 2026: with enemy scaling on, a high-level character is attacked by everything between
# two herbs in a low zone). While a character tracks herbs, minerals, fish or trees, open-world enemies stand at their
# usual level for them: small aggro range, usual health, damage and experience. Turning the tracking off brings their
# scaled versions back. Built on CoA's own per-character view (mod-destiny-weaver), so nobody else sees a change.
# - A party follows its leader's tracking, as it follows the leader's Destiny Weaver switch, so party bots come along
#   and nobody earns scaled experience from enemies a gathering friend kills in one hit. A bot's own tracking never counts.
# - The change waits until the character and their pets and guardians are out of combat, and so is every party member on
#   the map who has not changed yet: a fight is finished at the level it started at.
# - Gear from the open world is not lifted to the character's level for 5 minutes after a kill in gathering mode (the
#   longest a normal or elite corpse stays), so easy kills cannot be looted at full level by switching tracking off.
#   Gear from an open-world chest or fishing in those minutes is not lifted either.
# - Not changed: anything in an instance (loot too), quest levels and rewards, training dummies, and characters with
#   scaling already off.
# - A line on screen and in chat says when it goes on or off (also after logging in with tracking on), only when scaling
#   would apply to the character. Party bots get none.
# Setting Wildcard.GatheringMode (1 on, 0 off), read with the other scaling settings at start and on .reload config.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md. Needs
# 54-racial-plainsrunning.ps1 (the Player.h member it anchors on).
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: tracking herbs, minerals, fish or trees turns open-world enemy scaling off (Wildcard.GatheringMode)"

$player = 'core/src/server/game/Entities/Player/Player.h'
Edit-Core $player "#include <set>`n" "#include <atomic>`n#include <set>`n" 'the standard includes'
$anchor = "    float WcmeHerdBonus = 0.0f;`n"
Edit-Core $player $anchor (@'
    // Wildcard (patch E0): gathering mode, kept by mod-destiny-weaver. Atomic: a party member on another map reads the
    // leader's.
    std::atomic<bool> WcmeTracksGathering{false};   // this real player tracks herbs, minerals, fish or trees
    std::atomic<bool> WcmeGatheringMode{false};     // open-world enemies stand at their usual level for this character
    time_t WcmeGatheringLootUntil = 0;              // open-world gear is not lifted to this character's level until then

'@ + $anchor) 'the WcmeHerdBonus member (or 54-racial-plainsrunning.ps1 did not run)'

$weaver = 'core/modules/mod-destiny-weaver/src/destiny_weaver_scaling.cpp'
Edit-Core $weaver "#include `"Config.h`"`n" "#include `"Chat.h`"`n#include `"Config.h`"`n" 'the Config include'
Edit-Core $weaver "#include `"DBCStores.h`"`n" "#include `"DBCStores.h`"`n#include `"GameTime.h`"`n" 'the DBCStores include'
Edit-Core $weaver "#include `"ObjectMgr.h`"`n" "#include `"ObjectAccessor.h`"`n#include `"ObjectMgr.h`"`n" 'the ObjectMgr include'
Edit-Core $weaver "#include `"ScriptMgr.h`"`n" "#include `"ScriptMgr.h`"`n#include `"SpellAuraEffects.h`"`n" 'the ScriptMgr include'

$anchor = "    std::atomic<bool> g_scalingAvailable{false};`n"
Edit-Core $weaver $anchor ($anchor + "    std::atomic<bool> g_gatheringMode{false};   // Wildcard (patch E0)`n") 'the scaling switch'

$anchor = @'
        if (!personalInstance && (map->IsDungeon() ?
            !FinderScaledDungeon(viewer, map) : !LocalLevelScaling::ScalingChoiceEnabled(viewer)))
            return false;

'@
Edit-Core $weaver $anchor ($anchor + @'
        // Wildcard (patch E0): in gathering mode the open world stands at its usual level.
        if (!personalInstance && !map->IsDungeon() && viewer->WcmeGatheringMode.load(std::memory_order_relaxed) &&
            !IsTrainingDummy(creature))
            return false;

'@) 'the scaling choice in ViewFor'

$anchor = @'
/// The client half: the quest log, which may only be written to from the character's own thread, and
'@
Edit-Core $weaver $anchor (@'
namespace
{
    // Wildcard (patch E0): gathering mode.
    constexpr time_t GATHERING_LOOT_SECONDS = 5 * MINUTE;

    bool TracksGathering(Player const* player)
    {
        for (AuraEffect const* effect : player->GetAuraEffectsByType(SPELL_AURA_TRACK_RESOURCES))
            switch (effect->GetId())
            {
                case 2383:      // Find Herbs
                case 8387:      // Find Herbs
                case 2580:      // Find Minerals
                case 8388:      // Find Minerals
                case 43308:     // Find Fish
                case 109498:    // Find Trees
                    return true;
                default:
                    break;
            }
        return false;
    }

    /// In combat, or a pet or guardian is: it can hold a wounded enemy while its owner slips out of the fight.
    bool Fights(Player const* player)
    {
        return player->IsInCombat() || std::any_of(player->m_Controlled.begin(), player->m_Controlled.end(),
            [](Unit const* controlled) { return controlled && controlled->IsInCombat(); });
    }

    /// Whether a party member on this map is still fighting on the other side of the change.
    bool PartyStillFights(Player* player, bool wanted)
    {
        Group* group = player->GetGroup();
        if (!group)
            return false;
        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
            if (Player* member = itr->GetSource())
                if (member != player && member->IsInWorld() && member->IsInMap(player) && Fights(member) &&
                    member->WcmeGatheringMode.load(std::memory_order_relaxed) != wanted)
                    return true;
        return false;
    }

    void AnnounceGatheringMode(Player* player, bool gathering)
    {
        if (!ScalingAvailable() || !LocalLevelScaling::ScalingChoiceEnabled(player) ||
            (LocalLevelScaling::ScalingBlocksFor(player) & LocalLevelScaling::ChallengeBlocksCreatureScaling))
            return;

        std::string const line = gathering
            ? "|cffffff00Gathering mode |cff00ff00on|r|cffffff00: open-world enemies are at their usual level.|r"
            : "|cffffff00Gathering mode |cffff0000off|r|cffffff00: open-world enemies scale to you again.|r";
        ChatHandler handler(player->GetSession());
        handler.SendNotification(line);
        handler.SendSysMessage(line);
        if (gathering)
            handler.SendSysMessage("|cffffff00Low-level enemies give little or no experience until you stop tracking.|r");
    }

    void UpdateGatheringMode(Player* player)
    {
        bool const bot = player->GetSession()->IsBot();
        bool const tracks = !bot && g_gatheringMode.load(std::memory_order_relaxed) && TracksGathering(player);
        player->WcmeTracksGathering.store(tracks, std::memory_order_relaxed);

        // A party follows its leader while the leader is online, as it does for the Weaver's switch.
        bool wanted = tracks;
        if (Group* group = player->GetGroup())
            if (group->GetLeaderGUID() != player->GetGUID())
                if (Player* leader = ObjectAccessor::FindConnectedPlayer(group->GetLeaderGUID()))
                    wanted = leader->WcmeTracksGathering.load(std::memory_order_relaxed);

        if (wanted == player->WcmeGatheringMode.load(std::memory_order_relaxed) || !player->IsInWorld() ||
            Fights(player) || PartyStillFights(player, wanted))
            return;

        player->WcmeGatheringMode.store(wanted, std::memory_order_relaxed);
        if (bot)
            return;

        DestinyWeaver::RefreshClient(player);
        AnnounceGatheringMode(player, wanted);
    }
}

'@ + $anchor) 'the client script of the scaling view'

$anchor = @'
                         PLAYERHOOK_ON_LEVEL_CHANGED }) { }

    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
'@
Edit-Core $weaver $anchor (@'
                         PLAYERHOOK_ON_LEVEL_CHANGED, PLAYERHOOK_ON_REWARD_KILL_REWARDER }) { }

    // Wildcard (patch E0): what an easy kill in gathering mode drops stays at its usual level.
    void OnPlayerRewardKillRewarder(Player* player, KillRewarder* /*rewarder*/, bool /*isDungeon*/, float& /*rate*/) override
    {
        Map const* map = player->FindMap();
        if (map && !map->Instanceable() && player->WcmeGatheringMode.load(std::memory_order_relaxed))
            player->WcmeGatheringLootUntil = GameTime::GetGameTime().count() + GATHERING_LOOT_SECONDS;
    }

    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
'@) 'the hook list of the client script'

$anchor = "        if (ConsumeQuestRefresh(player))`n"
Edit-Core $weaver $anchor ("        UpdateGatheringMode(player);   // Wildcard (patch E0)`n`n" + $anchor) 'the client script update'

$anchor = "        g_scalingAvailable.store(available, std::memory_order_relaxed);`n"
Edit-Core $weaver $anchor ($anchor + @'
        g_gatheringMode.store(available && sConfigMgr->GetOption<bool>("Wildcard.GatheringMode", true),
                              std::memory_order_relaxed);   // Wildcard (patch E0)

'@) 'the scaling switch in ApplyTuning'

$items = 'core/src/server/coa/AscensionNativeItemScaling.cpp'
Edit-Core $items "#include `"DatabaseEnv.h`"`n" "#include `"DatabaseEnv.h`"`n#include `"GameTime.h`"`n" 'the DatabaseEnv include'
Edit-Core $items "#include `"Mail.h`"`n" "#include `"Mail.h`"`n#include `"Map.h`"`n" 'the Mail include'
$anchor = "    return LocalLevelScaling::DungeonScalingFor(player) != LocalLevelScaling::DungeonScaling::WalkedIn &&`n"
Edit-Core $items $anchor (@'
    // Wildcard (patch E0): not for what was killed in gathering mode.
    if (player && player->WcmeGatheringLootUntil > GameTime::GetGameTime().count())
        if (Map const* map = player->FindMap(); map && !map->Instanceable())
            return false;

'@ + $anchor) 'the open-world loot rule'
