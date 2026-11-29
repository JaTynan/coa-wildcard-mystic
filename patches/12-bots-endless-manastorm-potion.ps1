# Bots never used their Endless Manastorm Potion (James, 30 November: "Bots are not using their Endless Manastorm
# Potions, that should keep them topped off for resources"). The potion is a learned spell (254440: 25% of maximum
# health and 20% of mana, with the core's charges), not an item, and SQUID's potion actions only look for items: with
# no potion in its bags a bot's "mana potion" and "healing potion" were never even possible. Now both actions cast the
# spell first when the bot knows it, it is off cooldown and the bot is in an instance (Manastorm floors are instances;
# the core still refuses it anywhere else or with no charge left, and the bot then falls back to its potion items).
# The bot uses it when it already would drink a potion: mana at medium in combat, or health critical with no
# healthstone. Run by the build from the workspace root, after the modules are checked out. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bots drink their Endless Manastorm Potion"
$h = 'core/modules/mod-playerbots/src/Ai/Base/Actions/UseItemAction.h'
$cpp = 'core/modules/mod-playerbots/src/Ai/Base/Actions/UseItemAction.cpp'

foreach ($name in @('Healing', 'Mana')) {
    $label = $name.ToLower()
    $ctor = "    Use${name}Potion(PlayerbotAI* botAI) : UseItemAction(botAI, `"$label potion`") {}`n`n    bool isUseful() override;`n"
    Edit-Core $h $ctor ($ctor + "    bool isPossible() override;   // Wildcard (patch 12)`n    bool Execute(Event event) override;`n") "the Use${name}Potion class"
}

Edit-Core $cpp "#include `"UseItemAction.h`"`n" "#include `"UseItemAction.h`"`n#include `"Map.h`"`n" 'the UseItemAction.h include'

$anchor = "bool UseHealingPotion::isUseful() { return AI_VALUE2(bool, `"combat`", `"self target`"); }`n"
$code = @'

// Wildcard (patch 12): the Endless Manastorm Potion is a learned spell with charges, not an item. Ready means worth
// trying: known, off cooldown, in an instance (the core refuses it outside Manastorm or with no charge left).
static constexpr uint32 WcmeEndlessPotion = 254440;

static bool WcmeEndlessPotionReady(Player* bot)
{
    Map const* map = bot->FindMap();
    return map && map->IsDungeon() && bot->HasSpell(WcmeEndlessPotion) && !bot->HasSpellCooldown(WcmeEndlessPotion);
}

static bool WcmeDrinkEndlessPotion(Player* bot)
{
    return WcmeEndlessPotionReady(bot) && bot->CastSpell(bot, WcmeEndlessPotion, false) == SPELL_CAST_OK;
}

bool UseHealingPotion::isPossible() { return UseItemAction::isPossible() || WcmeEndlessPotionReady(bot); }

bool UseHealingPotion::Execute(Event event) { return WcmeDrinkEndlessPotion(bot) || UseItemAction::Execute(event); }

bool UseManaPotion::isPossible() { return UseItemAction::isPossible() || WcmeEndlessPotionReady(bot); }

bool UseManaPotion::Execute(Event event) { return WcmeDrinkEndlessPotion(bot) || UseItemAction::Execute(event); }
'@
Edit-Core $cpp $anchor ($anchor + $code) 'UseHealingPotion::isUseful'
