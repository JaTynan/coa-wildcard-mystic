# Fits the pinned mod-aoe-loot module (area loot, 17 Dec 2026, James) to the CoA core and its loot rules.
# Run by the build (step "Apply our patch scripts") from the workspace root, after the modules are checked out.
# Each part edits the module source by exact anchor and throws if the anchor is gone. Listed in CHANGES.md.
# - The module takes over the loot window for any lootable corpse. It only asked Player::isAllowedToLoot, which on
#   this core also says yes to a shared quest participant on a corpse someone else tagged (quest items only). Area loot
#   then pulled that corpse's gold and items into your window, or moved your own corpses' loot onto a corpse you could
#   only take quest items from. Area loot now needs the corpse you open, and every corpse it merges, to be tagged by you
#   or your party; anything else goes to the core's own loot handler.
# - It skipped the core handler's checks: dead players, the no-play-time flag, and interrupting a cast. Restored.
# - Minimalist challengers (CANNOT_LOOT_ITEMS) get no area loot: its quest-item pickup went straight to the bags,
#   past the challenge's packet block.
# - Bots get no area loot. Their loot packets reach this hook too (PlayerbotMgr::HandleBotPackets), from map threads,
#   and a party bot would sweep every corpse the party tagged into one window.
$ErrorActionPreference = 'Stop'

Write-Host "Patch: Fit mod-aoe-loot to CoA loot rights, the core loot checks and the Minimalist challenge"
& {
$file = 'core/modules/mod-aoe-loot/src/aoe_loot.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"

$include = "#include `"aoe_loot.h`"`n"
if (-not $text.Contains($include)) { throw 'mod-aoe-loot changed: aoe_loot.h include not found' }
$text = $text.Replace($include, $include + @'
// Wildcard: (patch D4) the Minimalist challenge rule, from mod-coa-challenges.
namespace CoAChallenges
{
    bool PlayerHasRule(Player* player, char const* rule);
}

'@)

$main = @'
    if (HasPendingRoll(mainCreature->loot))
        return true;

'@
if (([regex]::Matches($text, [regex]::Escape($main))).Count -ne 1) {
    throw 'mod-aoe-loot changed: main corpse roll check not found once'
}
$text = $text.Replace($main, $main + @'
    // Wildcard: (patch D4) the core handler's checks, and only corpses tagged by you or your party.
    if (!player->IsAlive() || player->HasPlayerFlag(PLAYER_FLAGS_NO_PLAY_TIME) ||
        !mainCreature->isTappedBy(player) || !player->isAllowedToLoot(mainCreature) ||
        CoAChallenges::PlayerHasRule(player, "CHALLENGE_RULES_TYPE_CANNOT_LOOT_ITEMS"))
        return true;

    if (player->IsNonMeleeSpellCast(false))
        player->InterruptNonMeleeSpells(false);

'@)

$session = @'
    Player* player = session->GetPlayer();
    if (!player)
        return true;

'@
if (([regex]::Matches($text, [regex]::Escape($session))).Count -ne 1) {
    throw 'mod-aoe-loot changed: player lookup in CanPacketReceive not found once'
}
$text = $text.Replace($session, $session + @'
    // Wildcard: (patch D4) bots loot one corpse at a time, as before.
    if (session->IsBot())
        return true;

'@)

$filter = @'
                HasPendingRoll(c->loot) ||
                !player->isAllowedToLoot(c);
'@
if (-not $text.Contains($filter)) { throw 'mod-aoe-loot changed: nearby corpse filter not found' }
$text = $text.Replace($filter, @'
                HasPendingRoll(c->loot) ||
                !c->isTappedBy(player) || // Wildcard: (patch D4)
                !player->isAllowedToLoot(c);
'@)

Set-Content $file $text -NoNewline
}
