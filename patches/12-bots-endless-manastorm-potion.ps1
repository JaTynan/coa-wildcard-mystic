# Bots never drank their Manastorm potion (James, 30 November: "Bots are not using their Endless Manastorm Potions,
# that should keep them topped off for resources"). The core puts item 254041 in every party member's bags when a
# Manastorm run starts, bots included (AscensionManastorm.cpp, GiveStarterItems), and takes it away when the run ends.
# Its spell, 254440, restores a percentage of maximum health and of mana ("heal percent" and "energize percent"
# effects). SQUID's potion search (FindPotionVisitor) only accepts the plain heal and energize effects, so a bot's
# "healing potion" and "mana potion" actions never found it. Now both pick item 254041 by its id first, whenever it
# is ready (no cooldown, a charge left), and the ordinary potions otherwise (bots are stocked with them, so a fallback
# only when nothing else was found would almost never run: patch-reviewer). The bot drinks it when it already would drink a potion (mana at medium in combat, or health
# critical with no healthstone), through the normal item use, so the core's own Manastorm, charge and cooldown checks
# apply as for a player. The search itself is left alone: it also decides which potions bots are stocked with.
# Run by the build from the workspace root, after the modules are checked out. Throws if the anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots drink the Manastorm potion"
$anchor = @'
    if (text == "healing potion")
    {
        FindPotionVisitor visitor(bot, SPELL_EFFECT_HEAL);
        IterateItems(&visitor, ITERATE_ITEMS_IN_BAGS);
        found.insert(visitor.GetResult().begin(), visitor.GetResult().end());
    }

'@
$replacement = $anchor + @'
    // Wildcard (patch 12): the Manastorm potion (item 254041, only in bags during a run) restores a percentage of
    // health and mana, which the potion search above doesn't recognise. First choice while it is ready (no cooldown
    // and a charge left: HasSpellCooldown counts charges); otherwise the ordinary potions found above.
    if (text == "healing potion" || text == "mana potion")
        if (Item* potion = bot->GetItemByEntry(254041); potion && (found.empty() || !bot->HasSpellCooldown(254440)))
        {
            found.clear();
            found.insert(potion);
        }

'@
Edit-Core 'core/modules/mod-playerbots/src/Ai/Base/Actions/InventoryAction.cpp' $anchor $replacement 'the healing potion lookup in InventoryAction::parseItems'
