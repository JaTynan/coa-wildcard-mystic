# A Wildcard tank bot never went into Defensive Stance and never used Shield Block (issue #249, James, 23 Nov 2026).
# SQUID's CoA bot code picks a tank's stance by asking whether the stance raises threat (RaisesThreat in
# CoaAiObjectContext.cpp: a threat aura on the spell or on a spell it triggers). In CoA's spell data the stock tank
# stances carry no threat aura at all (see patches/17-stock-tank-stance-threat.ps1), so a tank Hero counted as one
# "without a threat stance": it took only stances its rotation asks for (a Hero has none) and took off any it wore,
# Defensive Stance included, and Shield Block, which needs Defensive Stance, could never be cast. Here Defensive Stance,
# Bear and Dire Bear Form, Frost Presence, Righteous Fury and Mana-forged Barrier (and CoA's copies of the first three)
# count as threat stances, as patch 17 treats them. Damage and healer bots, which already take threat stances off, now
# also leave these. A tank with a shield that knows Defensive Stance takes it over any other tank stance. Bots of an original class are left to their own class logic (CoaTankOnlySpell). Always on. Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bot tanks take the stock tank stances (Defensive Stance, Bear Form and others)"
$file = 'core/modules/mod-playerbots/src/Ai/Class/Coa/CoaAiObjectContext.cpp'

$anchor = "bool RaisesThreat(SpellInfo const* info, uint8 depth = 0)`n{`n"
$add = @'
    // Wildcard (patch 18): the stock tank stances, whose threat bonus CoA's data dropped (core patch 17 adds it back).
    if (WcmeStockTankStance(info->Id))
        return true;
'@
$helper = @'
// Wildcard (patch 18): the stock tank stances (and CoA's copies) and Mana-forged Barrier.
static bool WcmeStockTankStance(uint32 id)
{
    switch (id)
    {
        case 71: case 1100071:      // Defensive Stance
        case 5487: case 1105487:    // Bear Form
        case 9634: case 1109634:    // Dire Bear Form
        case 48263:                 // Frost Presence
        case 25780:                 // Righteous Fury
        case 701463:                // Mana-forged Barrier
            return true;
        default:
            return false;
    }
}

'@
Edit-Core $file $anchor ($helper + $anchor + $add) 'RaisesThreat in CoaAiObjectContext.cpp'

# A bot of an original class (not a Wildcard Hero) is never a tank to GetCoaRole, and CoaTankOnlySpell keeps a
# non-tank from casting any spell RaisesThreat accepts: leave the stock stances to such bots' own class logic.
$guardAnchor = "    // A spell of the bot's own raising its threat (a tank stance, Righteous Fury), kit or not.`n"
$guard = @'
    // Wildcard (patch 18): a bot of an original class keeps casting the stock tank stances its own class logic picks.
    if (!IsWildcardHeroBot(bot) && WcmeStockTankStance(info->Id))
        return taunt;
'@
Edit-Core $file $guardAnchor ($guard + $guardAnchor) 'the threat check in CoaTankOnlySpell'

# A tank Hero can know several of these stances; the buff action takes the first one in its kit (its roll order) and
# never another. A tank with a shield that knows Defensive Stance takes Defensive Stance, in place of any other worn,
# so its shield abilities (Shield Block, Shield Slam) are usable (patch review of PR #359).
$stanceAnchor = "        bool const inTankStance = WearsThreatStance(bot);`n"
$stance = @'
        // Wildcard (patch 18): a tank with a shield prefers Defensive Stance when it knows it.
        uint32 shieldStance = 0;
        if (tank && bot->GetShield(true))
            for (Usable const& spell : spells)
                if ((spell.kind & KIND_STANCE) && (spell.info->Id == 71 || spell.info->Id == 1100071))
                    shieldStance = spell.info->Id;
        bool const inTankStance = shieldStance ? bot->HasAura(shieldStance, bot->GetGUID()) : WearsThreatStance(bot);
'@
Edit-Core $file $stanceAnchor $stance 'the tank stance check in the coa buff action'

$pickAnchor = "                    if (knowsTankStance ? (!threat || inTankStance) : inStance)`n                        continue;`n"
$pick = @'
                    if (knowsTankStance ? (!threat || inTankStance) : inStance)
                        continue;
                    if (shieldStance && spell.info->Id != shieldStance) // Wildcard (patch 18)
                        continue;
'@
Edit-Core $file $pickAnchor $pick 'the stance choice in the coa buff action'

