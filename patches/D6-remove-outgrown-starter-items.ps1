# Starter items that clog bags (James, 20 Dec 2026: "they just clog up bags"). The Travel Permit only works up to
# level 8 and the Dice of Destiny is a levelling-start item, yet both stay in bags for good, and the dice even comes
# back at every login. With Wildcard.RemoveOutgrownStarterItems = 1:
# - the Travel Permit is taken out of a character's bags on reaching level 9 (the first level it refuses to work),
#   and at login for a character already at 9 or above;
# - the Dice of Destiny is taken out of bags on reaching level 10, and at login for a character already at 10 or
#   above, and is no longer handed out again at login from level 10.
#   A Hero whose active build has no rolled entry yet keeps it at any level: the core still allows that build's
#   first starting roll at any level, and the dice is how the client starts it.
# A prestige drops the character to level 1 and hands both out again at once (before D6, only at the next login).
# Switching to a build that has not rolled hands the dice out again. A dice bought from a vendor at 10+ on a rolled
# build is removed too. Bank copies are left alone. 0 = nothing is removed and the dice is handed out at every
# login as before; the prestige and build-switch hand-outs stay on. Read at each login and level change.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Travel Permit leaves bags at level 9 and the Dice of Destiny at level 10"

$file = 'core/src/server/coa/AscensionTravelPermit.cpp'
Edit-Core $file "#include `"DBCStores.h`"`n" "#include `"Config.h`"`n#include `"DBCStores.h`"`n" 'the DBCStores.h include'

$grant = @'
class travel_permit_grant : public PlayerScript
{
public:
    travel_permit_grant() : PlayerScript("travel_permit_grant", {PLAYERHOOK_ON_LOGIN}) { }

    void OnPlayerLogin(Player* player) override
    {
        if (!player || player->GetLevel() > MaxTravelLevel || player->HasItemCount(ItemTravelPermit, 1, true))
            return;
'@
$grantWithRemoval = @'
// Wildcard (patch D6): a permit the character has outgrown leaves its bags.
void WcmeRemoveOutgrownTravelPermit(Player* player)
{
    if (player->GetLevel() <= MaxTravelLevel ||
        !sConfigMgr->GetOption<bool>("Wildcard.RemoveOutgrownStarterItems", true))
        return;
    if (uint32 const held = player->GetItemCount(ItemTravelPermit))
        player->DestroyItemCount(ItemTravelPermit, held, true);
}

class travel_permit_grant : public PlayerScript
{
public:
    travel_permit_grant() : PlayerScript("travel_permit_grant", {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LEVEL_CHANGED}) { }

    void OnPlayerLevelChanged(Player* player, uint8 oldLevel) override
    {
        if (!player)
            return;
        if (player->GetLevel() < oldLevel && player->GetLevel() <= MaxTravelLevel &&
            !player->HasItemCount(ItemTravelPermit, 1, true))
        {
            ItemPosCountVec destinations;
            if (player->CanStoreNewItem(NULL_BAG, NULL_SLOT, destinations, ItemTravelPermit, 1) == EQUIP_ERR_OK)
                player->StoreNewItem(destinations, ItemTravelPermit, true);
            return;
        }
        WcmeRemoveOutgrownTravelPermit(player);
    }

    void OnPlayerLogin(Player* player) override
    {
        if (player)
            WcmeRemoveOutgrownTravelPermit(player);
        if (!player || player->GetLevel() > MaxTravelLevel || player->HasItemCount(ItemTravelPermit, 1, true))
            return;
'@
Edit-Core $file $grant $grantWithRemoval 'the travel_permit_grant login script'

$file = 'core/src/server/coa/AscensionWildcard.cpp'
$dice = @'
void GiveDiceOfDestiny(Player* player)
{
    if (IsWildcardHero(player) && !player->HasItemCount(DICE_OF_DESTINY_ITEM, 1, true))
        player->AddItem(DICE_OF_DESTINY_ITEM, 1);
}
'@
$diceWithRemoval = @'
// Wildcard (patch D6): from level 10 the dice leaves bags and is not handed out again, unless the Hero's active
// build has not rolled yet (a fresh build may still make its first starting roll at any level).
constexpr uint8 WCME_DICE_OF_DESTINY_LAST_LEVEL = 9;

bool RemoveOutgrownDiceOfDestiny(Player* player)
{
    if (player->GetLevel() <= WCME_DICE_OF_DESTINY_LAST_LEVEL ||
        !sConfigMgr->GetOption<bool>("Wildcard.RemoveOutgrownStarterItems", true))
        return false;
    if (IsWildcardHero(player))
    {
        std::vector<Slot> const slots = Slots(player);
        if (std::none_of(slots.begin(), slots.end(), [](Slot const& slot) { return slot.EntryId; }))
            return false;
    }
    if (uint32 const held = player->GetItemCount(DICE_OF_DESTINY_ITEM))
        player->DestroyItemCount(DICE_OF_DESTINY_ITEM, held, true);
    return true;
}

void GiveDiceOfDestiny(Player* player)
{
    if (RemoveOutgrownDiceOfDestiny(player))
        return;
    if (IsWildcardHero(player) && !player->HasItemCount(DICE_OF_DESTINY_ITEM, 1, true))
        player->AddItem(DICE_OF_DESTINY_ITEM, 1);
}
'@
Edit-Core $file $dice $diceWithRemoval 'GiveDiceOfDestiny'

$levelChanged = @'
    void OnPlayerLevelChanged(Player* player, uint8) override
    {
        if (!IsRealmHero(player) && !IsWildcardHero(player))
            return;
        for (auto const& [firstSpellId, ladder] : Loaded.RankLadders)
'@
$levelChangedWithDice = @'
    void OnPlayerLevelChanged(Player* player, uint8 oldLevel) override
    {
        if (player->GetLevel() < oldLevel)
            GiveDiceOfDestiny(player);
        else
            RemoveOutgrownDiceOfDestiny(player);
        if (!IsRealmHero(player) && !IsWildcardHero(player))
            return;
        for (auto const& [firstSpellId, ladder] : Loaded.RankLadders)
'@
Edit-Core $file $levelChanged $levelChangedWithDice 'the Wildcard OnPlayerLevelChanged hook'

$switch = "bool SwitchSpecialization(Player* player, uint32 spec)`n{`n"
Edit-Core $file $switch ("void GiveDiceOfDestiny(Player* player);`n`n" + $switch) 'the SwitchSpecialization definition'
Edit-Core $file "    SendRerollCounts(player, SMSG_WILDCARD_REROLL_COUNT);`n    SignalRollReady(player);`n" `
    "    SendRerollCounts(player, SMSG_WILDCARD_REROLL_COUNT);`n    GiveDiceOfDestiny(player);`n    SignalRollReady(player);`n" `
    'the roll-ready signal in SwitchSpecialization'
