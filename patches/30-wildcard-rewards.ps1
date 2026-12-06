# Wildcard progression: class training, skill card drops, Scrolls of Fortune.
# Run by the build (step "Apply our patch scripts") from the workspace root, after the modules are checked out.
# Each part edits the source by exact anchor and throws if the anchor is gone, so a CoA or SQUID change that
# breaks a patch stops the build with the part's name instead of building something wrong. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

# ---- Free class training on Wildcard (Wildcard.FreeClassTraining, off at 0)
Write-Host "Patch: Free class training on Wildcard (Wildcard.FreeClassTraining, off at 0)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$head = "uint32 TrainerPrice(uint32 spellId, uint32 level)`n{`n"
if (-not $text.Contains($head)) { throw 'CoA changed: TrainerPrice in AscensionWildcard.cpp was not found' }
$free = $head + "    if (sConfigMgr->GetOption<bool>(`"Wildcard.FreeClassTraining`", false))`n        return 0;`n"
Set-Content $file $text.Replace($head, $free) -NoNewline
}

# ---- Wildcard skill card drops weighted by quality (Wildcard.CardDropQualityWeights, off when empty)
Write-Host "Patch: Wildcard skill card drops weighted by quality (Wildcard.CardDropQualityWeights, off when empty)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$old = @'
std::optional<std::uint32_t> RollCardDrop(Tables const& tables, RandomBelow const& random)
{
    if (tables.DropItems.empty() || random(1000) >= CARD_DROP_CHANCE_PER_MILLE)
        return std::nullopt;
    return tables.DropItems[random(std::uint32_t(tables.DropItems.size()))];
}
'@
$new = @'
std::optional<std::uint32_t> RollCardDrop(Tables const& tables, RandomBelow const& random)
{
    std::uint32_t const chance = sConfigMgr->GetOption<std::uint32_t>("Wildcard.CardDropChancePerMille", CARD_DROP_CHANCE_PER_MILLE);
    if (tables.DropItems.empty() || random(1000) >= chance)
        return std::nullopt;
    std::string const weightText = sConfigMgr->GetOption<std::string>("Wildcard.CardDropQualityWeights", "");
    std::array<std::uint32_t, SKILL_CARD_QUALITY_COUNT> weights{};
    std::size_t parsed = 0;
    for (std::string_view part : Acore::Tokenize(weightText, ',', false))
    {
        if (parsed >= weights.size())
            break;
        weights[parsed++] = Acore::StringTo<std::uint32_t>(part).value_or(0);
    }
    if (parsed != weights.size())
        return tables.DropItems[random(std::uint32_t(tables.DropItems.size()))];
    std::array<std::vector<std::uint32_t>, SKILL_CARD_QUALITY_COUNT> byQuality;
    for (std::uint32_t item : tables.DropItems)
        if (auto const card = tables.CardItems.find(item); card != tables.CardItems.end())
            if (auto const info = tables.Cards.find(card->second); info != tables.Cards.end())
                byQuality[info->second.Quality].push_back(item);
    std::uint32_t total = 0;
    for (std::size_t quality = 0; quality < byQuality.size(); ++quality)
        if (!byQuality[quality].empty())
            total += weights[quality];
    if (!total)
        return tables.DropItems[random(std::uint32_t(tables.DropItems.size()))];
    std::uint32_t pick = random(total);
    for (std::size_t quality = 0; quality < byQuality.size(); ++quality)
    {
        if (byQuality[quality].empty())
            continue;
        if (pick < weights[quality])
            return byQuality[quality][random(std::uint32_t(byQuality[quality].size()))];
        pick -= weights[quality];
    }
    return tables.DropItems[random(std::uint32_t(tables.DropItems.size()))];
}
'@
$old = $old.Replace("`r`n", "`n")
if (-not $text.Contains($old)) { throw 'CoA changed: RollCardDrop in AscensionWildcard.cpp was not found' }
if (-not $text.Contains('#include "StringConvert.h"')) { $text = $text.Replace('#include "StringFormat.h"', "#include `"StringConvert.h`"`n#include `"StringFormat.h`"") }
Set-Content $file $text.Replace($old, $new.Replace("`r`n", "`n")) -NoNewline
}

# ---- Scrolls of Fortune go straight to the scroll count (Wildcard.ScrollsStraightToCurrency, off when unset)
Write-Host "Patch: Scrolls of Fortune go straight to the scroll count (Wildcard.ScrollsStraightToCurrency, off when unset)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$before = 'class AscensionWildcardSpecializationCache final : public ItemScript'
$register = '    new AscensionWildcard::AscensionWildcardItems();'
foreach ($anchor in $before, $register, 'std::optional<ScrollToken> RedeemToken(SpellInfo const* spellInfo)') {
    if (-not $text.Contains($anchor)) { throw "CoA changed: '$anchor' was not found in AscensionWildcard.cpp" }
}
# Caches and claims hand out Scroll of Fortune items that each have to be right-clicked to count (the redeem
# spell). Do that for the player: any scroll item that lands in their bags is turned into its count a moment
# later (next update, so the code that stored it is finished with the item).
$class = @'
class AscensionWildcardScrollsToCurrency final : public PlayerScript
{
public:
    AscensionWildcardScrollsToCurrency() : PlayerScript("AscensionWildcardScrollsToCurrency",
        { PLAYERHOOK_ON_STORE_NEW_ITEM }) { }

    void OnPlayerStoreNewItem(Player* player, Item* item, uint32) override
    {
        if (!player || !item || !RedeemToken(sSpellMgr->GetSpellInfo(uint32(item->GetTemplate()->Spells[0].SpellId))))
            return;
        if (!sConfigMgr->GetOption<bool>("Wildcard.ScrollsStraightToCurrency", false))
            return;
        ObjectGuid const itemGuid = item->GetGUID();
        player->m_Events.AddEventAtOffset([player, itemGuid]()
        {
            Item* held = player->GetItemByGuid(itemGuid);
            if (!held)
                return;
            SpellInfo const* redeem = sSpellMgr->GetSpellInfo(uint32(held->GetTemplate()->Spells[0].SpellId));
            std::optional<ScrollToken> const token = RedeemToken(redeem);
            if (!token)
                return;
            uint32 count = held->GetCount();
            uint32 const redeemed = count;
            player->DestroyItemCount(held, count, true);
            SetScrolls(player, *token, ScrollCounts(player, token->Spec)[token->Kind] + RedeemAmount(redeem) * redeemed);
        }, Milliseconds(1));
    }
};

'@
$text = $text.Replace($before, $class.Replace("`r`n", "`n") + $before)
$text = $text.Replace($register, $register + "`n    new AscensionWildcard::AscensionWildcardScrollsToCurrency();")
Set-Content $file $text -NoNewline
}

# ---- The free-pack bar refreshes when a duplicate card is revealed (it only updated at login)
Write-Host "Patch: The free-pack bar refreshes when a duplicate card is revealed"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$old = @'
    for (uint32 pack : bonusPacks)
        player->AddItem(pack, 1);
    LOG_INFO("coa", "Wildcard skill card item {} revealed card {} for {}", item, card, player->GetName());
'@
$old = $old.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($old))).Count -ne 1) { throw 'CoA changed: RevealCardItem in AscensionWildcard.cpp was not found' }
# Revealing a card sends only SMSG_SKILL_CARD_COLLECTED (card and rank); the bonus-pack progress (and each card's own
# progress) is in the full collection list, which was only sent at login, so the bar looked stuck. Send the list
# again from the collection already held under the lock (SendSkillCardCollection would take the lock again).
$new = $old + "    SendPayload(player, SMSG_SKILL_CARD_COLLECTION_LIST, SkillCardCollectionPayload(Loaded, collection));`n"
Set-Content $file $text.Replace($old, $new) -NoNewline
}

# ---- Every duplicate card fills the free-pack bar (Wildcard.AllDuplicatesFillPackBar, off when unset)
Write-Host "Patch: Every duplicate card fills the free-pack bar (Wildcard.AllDuplicatesFillPackBar)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$old = @'
    if (!atMaxRank)
    {
        collection.Progress[card] += progress;
        return bonusPacks;
    }
    collection.BonusProgress += progress;
'@
$old = $old.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($old))).Count -ne 1) { throw 'CoA changed: the duplicate progress in CollectCard was not found' }
# Only duplicates of rank 1 cards filled the free-pack bar; others went to the card's own progress only, so the bar
# could sit at 99 for a long time. With the setting on, every duplicate also fills the bar (the card's own progress is
# kept as before).
$new = @'
    if (!atMaxRank)
    {
        collection.Progress[card] += progress;
        if (!sConfigMgr->GetOption<bool>("Wildcard.AllDuplicatesFillPackBar", false))
            return bonusPacks;
    }
    collection.BonusProgress += progress;
'@
Set-Content $file $text.Replace($old, $new.Replace("`r`n", "`n")) -NoNewline
}

# ---- A Case of Fortune is used up once opened (Wildcard.CasesOfFortuneConsumed, off when unset)
Write-Host "Patch: A Case of Fortune is used up once opened (Wildcard.CasesOfFortuneConsumed)"
& {
$file = 'core/src/server/game/Handlers/LootHandler.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$include = "#include `"LootItemStorage.h`"`n"
$old = @'
        else if (pItem->loot.isLooted() || !proto->HasFlag(ITEM_FLAG_HAS_LOOT))
        {
'@
$old = $old.Replace("`r`n", "`n")
if (-not $text.Contains($include)) { throw 'Core changed: LootHandler.cpp no longer includes LootItemStorage.h' }
if (([regex]::Matches($text, [regex]::Escape($old))).Count -ne 1) { throw 'Core changed: the opened-container clean-up in DoLootRelease was not found' }
# A Case of Fortune is a loot container: the core only removes it once every scroll has been taken from the
# window, and otherwise keeps the case with the rest of its loot saved, so used cases piled up in the stack.
# Now, when the loot window of a case closes, one case is always removed; any scroll not taken goes to the bags, or
# to the mailbox when it does not fit. A case holds 20 scrolls but the client's loot window shows only 18, so the last
# two were always left behind and, before the bags were tried, always mailed (James, 6 December).
$new = @'
        else if ((pItem->GetEntry() == 1278048 || pItem->GetEntry() == 1278049 || pItem->GetEntry() == 98453 ||
            pItem->GetEntry() == 98454 || pItem->GetEntry() == 98465 || pItem->GetEntry() == 98466) &&
            proto->HasFlag(ITEM_FLAG_HAS_LOOT) && sConfigMgr->GetOption<bool>("Wildcard.CasesOfFortuneConsumed", false))
        {
            for (LootItem const& left : pItem->loot.items)
            {
                if (left.is_looted || !left.itemid || !left.count)
                    continue;
                ItemPosCountVec dest;
                Item* stored = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, left.itemid, left.count) == EQUIP_ERR_OK ?
                    player->StoreNewItem(dest, left.itemid, true) : nullptr;
                if (stored)
                    player->SendNewItem(stored, left.count, true, false);
                else
                    player->SendItemRetrievalMail(left.itemid, left.count);
            }
            sLootItemStorage->RemoveStoredLoot(pItem->GetGUID());
            pItem->m_lootGenerated = false;
            pItem->loot.clear();
            uint32 one = 1;
            player->DestroyItemCount(pItem, one, true);
            return;
        }
'@
$text = $text.Replace($include, $include + "#include `"Config.h`"`n")
Set-Content $file $text.Replace($old, $new.Replace("`r`n", "`n") + $old) -NoNewline
}

# ---- A full free-pack bar gives one of each sealed card pack (Wildcard.FreePackBarGivesAllPacks, off when unset);
# its length and the tickets a duplicate gives are settings (Wildcard.FreePackBarSize, Wildcard.DuplicateTickets)
Write-Host "Patch: Free-pack bar packs, length and duplicate tickets (Wildcard.FreePackBarGivesAllPacks, FreePackBarSize, DuplicateTickets)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$old = @'
    for (; collection.BonusProgress >= BONUS_PACK_PROGRESS; collection.BonusProgress -= BONUS_PACK_PROGRESS)
        bonusPacks.push_back(CARD_PACKS[random(std::uint32_t(CARD_PACKS.size()))].Item);
'@
$old = $old.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($old))).Count -ne 1) { throw 'CoA changed: the free-pack reward in CollectCard was not found' }
# Each full bar gave one sealed card pack picked at random. As on live, it now gives one of each: Ability, Talent,
# Golden Ability and Golden Talent. Four packs for every 100 points gave back about 75 packs for every 100 opened
# (James, 6 December), so the bar's length is a setting too (Wildcard.FreePackBarSize, 100 when unset).
$new = @'
    bool const allPacks = sConfigMgr->GetOption<bool>("Wildcard.FreePackBarGivesAllPacks", false);
    std::uint32_t const bar = FreePackBarSize();
    for (; collection.BonusProgress >= bar; collection.BonusProgress -= bar)
    {
        if (allPacks)
            for (CardPack const& pack : CARD_PACKS)
                bonusPacks.push_back(pack.Item);
        else
            bonusPacks.push_back(CARD_PACKS[random(std::uint32_t(CARD_PACKS.size()))].Item);
    }
'@
$helpers = @'
std::uint32_t FreePackBarSize()
{
    return std::max<std::uint32_t>(1, sConfigMgr->GetOption<uint32>("Wildcard.FreePackBarSize", BONUS_PACK_PROGRESS));
}

std::uint32_t DuplicateTickets()
{
    return std::clamp<std::uint32_t>(sConfigMgr->GetOption<uint32>("Wildcard.DuplicateTickets", 1), 1, 10);
}

'@
$sealed = "char const* PurchaseSealedCards(Player* player, Request const& request)`n"
$ticket = "        ++(golden ? claim.GoldenTickets : claim.Tickets);`n"
$payload = "    AppendUInt32(payload, collection.BonusProgress);`n"
foreach ($anchor in @($sealed, $ticket, $payload)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor)).Count) -ne 1) { throw "CoA changed: AscensionWildcard.cpp has no single: $($anchor.Split("`n")[0])" }
}
# A duplicate gives Wildcard.DuplicateTickets Darkmoon Tickets (1 when unset, at most 10); a new card still gives one.
# The client shows the bar as a share of 100 points, so it is sent scaled to the bar's length, below full (a bar
# saved above a shortened length empties at the next duplicate).
$text = $text.Replace($sealed, $helpers.Replace("`r`n", "`n") + $sealed)
$text = $text.Replace($ticket, "        (golden ? claim.GoldenTickets : claim.Tickets) +=`n            collection.Collected.contains(claimed.Card) ? DuplicateTickets() : 1;`n")
$text = $text.Replace($payload, "    AppendUInt32(payload, std::uint32_t(std::min<std::uint64_t>(BONUS_PACK_PROGRESS - 1,`n        std::uint64_t(collection.BonusProgress) * BONUS_PACK_PROGRESS / FreePackBarSize())));`n")
Set-Content $file $text.Replace($old, $new.Replace("`r`n", "`n")) -NoNewline
}

# ---- Open all card packs: every sealed card pack, and every free pack its duplicates give, in one go (always on)
Write-Host "Patch: Open all card packs (the WildcardCards button, or .openpacks)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$include = "#include `"Chat.h`"`n"
$purchase = @'
char const* PurchaseSealedCards(Player* player, Request const& request)
{
    if (!IsWildcardHero(player))
        return "PURCHASE_SEALED_CARD_RANDOM_MODE_NOT_ENABLED";

'@
$items = "class AscensionWildcardItems final : public AllItemScript`n"
$register = "    new AscensionWildcard::AscensionWildcardItems();`n"
foreach ($anchor in @($include, $purchase, $items, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor.Replace("`r`n", "`n")))).Count -ne 1) { throw "CoA changed: AscensionWildcard.cpp has no single: $($anchor.Split("`n")[0])" }
}
# After a prestige James had about 70 packs; their duplicates gave 30 more, those gave 15, and so on, each round
# opened and revealed by hand: an hour of clicking (6 December). One request now opens every pack in the bags and
# every free pack the duplicates give, until none are left. Duplicates of collected cards are collected at once
# (tickets, card progress, the free-pack bar); every copy of a card new to the collection is left pending, so the
# client's own mass reveal screen shows it, and free packs from those copies arrive in the bags when revealed.
# Tickets and leftover packs that do not fit go to the mailbox. The client's PURCHASE_SEALED_CARD_OK answer starts that screen, after the WildcardCards
# addon has told it how many packs were opened (from the summary line). Capped at 5000 packs a request.
$open = @'
constexpr char OPEN_ALL_CARD_PACKS[] = "WILDCARD_OPEN_ALL_CARD_PACKS";
constexpr uint32 OPEN_ALL_CARD_PACKS_LIMIT = 5000;

bool IsGoldenCard(uint32 card)
{
    auto const info = Loaded.Cards.find(card);
    return info != Loaded.Cards.end() &&
        (info->second.Type == SKILL_CARD_DEFAULT_GOLDEN || info->second.Type == SKILL_CARD_TALENT_GOLDEN);
}

void GiveOrMail(Player* player, uint32 item, uint32 count)
{
    uint32 missing = 0;
    ItemPosCountVec destination;
    player->CanStoreNewItem(NULL_BAG, NULL_SLOT, destination, item, count, &missing);
    Item* stored = missing < count && !destination.empty() ? player->StoreNewItem(destination, item, true) : nullptr;
    if (stored)
        player->SendNewItem(stored, count - missing, true, false);
    else
        missing = count;
    if (missing)
        player->SendItemRetrievalMail(item, missing);
}

char const* OpenAllCardPacks(Player* player, std::array<uint32, CARD_PACKS.size()>& opened)
{
    uint32 const account = player->GetSession()->GetAccountId();
    std::lock_guard<std::mutex> lock(CollectionLock);
    CardCollection& collection = CachedCollection(account);
    if (!collection.Pending.empty())
        return "PURCHASE_SEALED_CARD_UNCLAIMED_CARDS";

    std::array<uint32, CARD_PACKS.size()> owned{};
    std::array<uint32, CARD_PACKS.size()> waiting{};
    std::array<uint32, CARD_PACKS.size()> bonus{};
    for (std::size_t type = 0; type < CARD_PACKS.size(); ++type)
        owned[type] = waiting[type] = player->GetItemCount(CARD_PACKS[type].Item);

    uint32 total = 0;
    uint32 tickets = 0;
    uint32 goldenTickets = 0;
    uint32 duplicates = 0;
    std::vector<uint32> fresh;
    std::set<uint32> touched;
    for (bool any = true; any && total < OPEN_ALL_CARD_PACKS_LIMIT;)
    {
        any = false;
        for (std::size_t type = 0; type < CARD_PACKS.size(); ++type)
            for (; waiting[type] && total < OPEN_ALL_CARD_PACKS_LIMIT; --waiting[type], ++opened[type], ++total)
            {
                any = true;
                for (uint32 card : OpenCardPack(Loaded, CARD_PACKS[type].Cards, RandomBelowBound))
                {
                    if (!collection.Collected.contains(card))
                    {
                        fresh.push_back(card);
                        continue;
                    }
                    (IsGoldenCard(card) ? goldenTickets : tickets) += DuplicateTickets();
                    ++duplicates;
                    touched.insert(card);
                    for (uint32 pack : CollectCard(Loaded, collection, card, RandomBelowBound))
                        for (std::size_t given = 0; given < CARD_PACKS.size(); ++given)
                            if (CARD_PACKS[given].Item == pack)
                            {
                                ++waiting[given];
                                ++bonus[given];
                            }
                }
            }
    }
    if (!total)
        return "PURCHASE_SEALED_CARD_NO_TOKEN";

    for (std::size_t type = 0; type < CARD_PACKS.size(); ++type)
    {
        uint32 const fromBags = std::min(owned[type], opened[type]);
        if (fromBags)
            player->DestroyItemCount(CARD_PACKS[type].Item, fromBags, true);
        if (uint32 const left = owned[type] + bonus[type] - opened[type] - (owned[type] - fromBags))
            GiveOrMail(player, CARD_PACKS[type].Item, left);
    }
    if (!touched.empty())
    {
        CharacterDatabaseTransaction transaction = CharacterDatabase.BeginTransaction();
        AppendCollected(transaction, account, collection, std::vector<uint32>(touched.begin(), touched.end()));
        CharacterDatabase.CommitTransaction(transaction);
    }
    if (tickets)
        GiveOrMail(player, DARKMOON_TICKET_ITEM, tickets);
    if (goldenTickets)
        GiveOrMail(player, GOLDEN_DARKMOON_TICKET_ITEM, goldenTickets);

    std::set<uint32> const newCards(fresh.begin(), fresh.end());
    ChatHandler(player->GetSession()).PSendSysMessage("Opened {} card packs: {} new cards to reveal, {} duplicates "
        "collected ({} Darkmoon Tickets, {} Golden Darkmoon Tickets).", total, newCards.size(), duplicates, tickets,
        goldenTickets);
    if (!fresh.empty())
        QueuePendingCards(player, collection, fresh);
    LOG_INFO("coa", "Wildcard open all card packs by {}: {} packs, {} cards pending, {} duplicates", player->GetName(),
        total, fresh.size(), duplicates);
    return PURCHASE_SEALED_CARD_OK.data();
}


'@
$dispatch = @'
    if (request.CardType == OPEN_ALL_CARD_PACKS)
    {
        std::array<uint32, CARD_PACKS.size()> opened{};
        char const* result = OpenAllCardPacks(player, opened);
        if (std::string_view(result) == PURCHASE_SEALED_CARD_OK)
            for (std::size_t type = 0; type < CARD_PACKS.size(); ++type)
                if (opened[type])
                    sScriptMgr->OnPlayerCoAProgress(player, CoAProgressEvent::WildcardCardPackOpened,
                        CARD_PACKS[type].Item);
        return result;
    }

'@
$command = @'
class AscensionWildcardOpenAllCardPacks final : public CommandScript
{
public:
    AscensionWildcardOpenAllCardPacks() : CommandScript("AscensionWildcardOpenAllCardPacks") { }

    Acore::ChatCommands::ChatCommandTable GetCommands() const override
    {
        using namespace Acore::ChatCommands;
        static ChatCommandTable commands = { { "openpacks", HandleOpenPacks, SEC_PLAYER, Console::No } };
        return commands;
    }

private:
    static bool HandleOpenPacks(ChatHandler* handler)
    {
        Player* player = handler->GetPlayer();
        if (!player)
            return false;
        Request open{ CMSG_PURCHASE_SEALED_CARD };
        open.CardType = OPEN_ALL_CARD_PACKS;
        Enqueue(player, open);
        return true;
    }
};


'@
$text = $text.Replace($include, $include + "#include `"CommandScript.h`"`n")
$text = $text.Replace($purchase, $open + $purchase + $dispatch)
$text = $text.Replace($items, $command + $items)
$text = $text.Replace($register, $register + "    new AscensionWildcard::AscensionWildcardOpenAllCardPacks();`n")
Set-Content $file $text -NoNewline
}
