# Wildcard skill cards: plain-English messages for card refusals the client only shows as a raw code.
# Run by the build (step "Apply our patch scripts") from the workspace root, after the modules are checked out.
# Each part edits the source by exact anchor and throws if the anchor is gone, so a CoA change that breaks a patch
# stops the build with the part's name instead of building something wrong. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

# ---- Ability and talent cards before the four starting abilities are learned
Write-Host "Patch: Ability and talent cards explain they need the four starting abilities"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "    char const* result = CheckSetRollCard(Loaded, Slots(player), cards, Collection(player), position, request.Card);`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw 'CoA changed: SetRollCard in AscensionWildcard.cpp was not found' }
# CheckSetRollCard answers SET_SKILL_CARD_UNKNOWN while fewer than the four starting abilities are learned (straight
# after a prestige, say), and the client shows only that code. The answer to the client is unchanged; the player
# also gets the reason on screen and in chat.
$add = @'
    std::vector<Slot> const learned = Slots(player);
    if (std::string_view(result) == "SET_SKILL_CARD_UNKNOWN" && std::size_t(std::count_if(learned.begin(), learned.end(),
            [](Slot const& slot) { return slot.EntryId != 0; })) < STARTING_ABILITY_COUNT)
    {
        std::string_view const message = "Please roll your four starting abilities first, then set your ability and talent cards.";
        ChatHandler handler(player->GetSession());
        handler.SendNotification(message);
        handler.SendSysMessage(message);
    }
'@
Set-Content $file $text.Replace($anchor, $anchor + $add.Replace("`r`n", "`n")) -NoNewline
}

# ---- Opening a sealed card pack shows no false "Not enough currency" message
Write-Host "Patch: Opening a sealed card pack does not show a currency refusal"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$field = "    bool RollAbility = false;`n"
$open = "            open.Count = 1;`n            Enqueue(player, open);`n"
$reply = "    if (!result)`n        return;`n    response << result;`n"
foreach ($anchor in @($field, $open, $reply)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw 'CoA changed: the sealed card pack open request in AscensionWildcard.cpp was not found' }
}
# Using a pack from the bags opens it twice: the client sends its own open request (CMSG 0x66A with the pack's
# type), and the server's spell hook queues a second one. The client's request opens the pack; the server's then
# finds no pack left and answers PURCHASE_SEALED_CARD_NO_TOKEN, which the client shows as "Not enough currency for
# purchasing Skill Cards" (James, 6 December; Server.log shows an OK then a NO_TOKEN for every pack). The server's
# own request still opens the pack when the client sends none, but a refusal of it is no longer sent to the client.
$text = $text.Replace($field, $field + "    bool OpenedFromBag = false;`n")
$text = $text.Replace($open, "            open.Count = 1;`n            open.OpenedFromBag = true;`n            Enqueue(player, open);`n")
$quiet = @'
    if (!result)
        return;
    if (request.OpenedFromBag && result != PURCHASE_SEALED_CARD_OK)
    {
        LOG_INFO("coa", "Wildcard pack use by {} already opened by the client: {} not sent", player->GetName(),
            result);
        return;
    }
    response << result;

'@
$text = $text.Replace($reply, $quiet.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}
