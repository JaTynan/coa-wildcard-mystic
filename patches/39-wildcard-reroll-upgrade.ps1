# Every 10th talent reroll also raises a kept talent by one rank (James, 2-3 Dec 2026). Ascension's Wildcard had this
# answer to talents arriving at low rank: about every tenth reroll upgraded an existing talent instead, so players
# trended towards full rank on the talents they kept. James chose a bonus on top of the normal reroll rather than a
# replacement, given the size of the talent pool.
# A reroll is what the server already counts per spec (AddRerolls): a talent unlearned with a Scroll of Fortune, or a
# talent skipped during a rapid roll. Each time that count passes a multiple of Wildcard.TalentRerollUpgradeEvery, one
# of the active spec's talents below full rank, picked at random, goes up one rank: the old rank's spell is removed,
# the new one learned, action buttons moved to it, the slot saved, the talent list re-sent and a chat line names the
# talent and its new rank.
# Nothing happens if every kept talent is at full rank. 0 = off. Read at each reroll (a player action); bots that
# reroll would get it too (none do today). Abilities are unchanged.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: every Wildcard.TalentRerollUpgradeEvery talent rerolls raise a kept talent by one rank"
$file = 'core/src/server/coa/AscensionWildcard.cpp'

Edit-Core $file "char const* RapidRollAbilities(Player* player, Request const& request)`n{`n" @'
// Wildcard (patch 39): after `added` talent rerolls, raise one random kept talent below full rank by one rank for each
// multiple of Wildcard.TalentRerollUpgradeEvery the spec's talent reroll count has passed.
void WcmeRerollUpgrade(Player* player, uint32 added)
{
    uint32 const every = sConfigMgr->GetOption<uint32>("Wildcard.TalentRerollUpgradeEvery", 10);
    if (!every || !added || !player)
        return;
    uint32 const after = RerollCounts(player, ActiveSpec(player))[1];
    uint32 const before = after >= added ? after - added : 0;
    uint32 upgrades = after / every - before / every;
    if (!upgrades)
        return;

    std::vector<Slot> slots = Slots(player);
    bool changed = false;
    for (; upgrades; --upgrades)
    {
        std::vector<std::size_t> below;
        for (std::size_t index = 0; index < slots.size(); ++index)
            if (slots[index].EntryId && slots[index].Talent &&
                slots[index].Rank < RankSpellsOf(slots[index].EntryId).size())
                below.push_back(index);
        if (below.empty())
            break;
        Slot& slot = slots[below[urand(0, uint32(below.size() - 1))]];
        std::vector<std::uint32_t> const spells = RankSpellsOf(slot.EntryId);
        player->removeSpell(spells[slot.Rank - 1], SPEC_MASK_ALL, false);
        ++slot.Rank;
        player->learnSpell(spells[slot.Rank - 1]); // no reveal packet: that is a roll result to the client
        bool rebound = false; // an active talent's action buttons follow it to the new rank
        for (uint8 button = 0; button < MAX_ACTION_BUTTONS; ++button)
            if (ActionButton const* action = player->GetActionButton(button))
                if (action->GetType() == ACTION_BUTTON_SPELL && action->GetAction() == spells[slot.Rank - 2])
                {
                    player->addActionButton(button, spells[slot.Rank - 1], ACTION_BUTTON_SPELL);
                    rebound = true;
                }
        if (rebound)
            player->SendActionButtons(1);
        changed = true;
        SpellInfo const* info = sSpellMgr->GetSpellInfo(spells[slot.Rank - 1]);
        ChatHandler(player->GetSession()).PSendSysMessage("Talent reroll {}: {} rose to rank {} of {}.", after,
            info ? info->SpellName[player->GetSession()->GetSessionDbcLocale()] : "a talent", slot.Rank,
            uint32(spells.size()));
        LOG_INFO("coa", "Wildcard reroll upgrade of {}: talent {} to rank {} at {} talent rerolls", player->GetName(),
            slot.EntryId, slot.Rank, after);
    }
    if (changed)
    {
        Save(player, slots);
        SendKnownEntries(player, slots);
    }
}

char const* RapidRollAbilities(Player* player, Request const& request)
{

'@ 'the start of RapidRollAbilities'

Edit-Core $file "        SendKnownEntries(player, slots);`n    return result;`n}`n" @'
        SendKnownEntries(player, slots);
    if (talent)
        WcmeRerollUpgrade(player, 1); // Wildcard (patch 39): after the caller's own list send, so the new rank shows
    return result;
}

'@ 'the end of UnlearnWithScroll'

Edit-Core $file "    sScriptMgr->OnPlayerCoAProgress(player, CoAProgressEvent::WildcardRapidRolled, rapid.Rolled->EntryId);`n" @'
    if (talent)
        WcmeRerollUpgrade(player, uint32(rapid.Spent.size())); // Wildcard (patch 39)
    sScriptMgr->OnPlayerCoAProgress(player, CoAProgressEvent::WildcardRapidRolled, rapid.Rolled->EntryId);

'@ 'the rapid roll progress event in RapidRollAbilities'
