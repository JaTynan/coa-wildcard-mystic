# Heroes got no rage from Death Knight runic power (James, 11 Dec 2026, bug fix; full pass asked the same day).
# A Hero counts as a Death Knight for abilities, but its active powers are rage and energy only, so all runic power it
# gained went into a hidden pool it cannot see, and the Death Knight spenders in our client data (Death Coil, Frost
# Strike, Rune Strike) cost rage. Two ways in: (1) runes: each rune ability that lands gives a fixed amount set per ability
# in SpellRuneCost.dbc (Icy Touch, Plague Strike, Blood Strike, Pestilence 10; Scourge Strike, Death and Decay, Death
# Strike, Obliterate 15), into the hidden pool; (2) energize effects (Horn of Winter, Butchery, Chill of the Grave, Dirge,
# Scent of Blood, Blood Tap, glyphs, items, enchants, other classes' runic power gains) were refused outright for a Hero,
# because the target "cannot receive" runic power.
# Now, for a player whose active power is rage and not runic power: every runic power gain (Unit::ModifyPower) also gives
# the same amount as rage, times Wildcard.HeroRuneRage (default 1, so 1 runic power = 1 rage, Wrath's rate; 0 or less
# turns all of this off, back to stock). Runic power energize effects are let through to such a player, and a permanent
# runic power aura (Butchery) keeps ticking when the hidden pool is full. The hidden pool still fills as before, so any
# ability that costs runic power keeps working. Same gain rules as stock: runes only when the ability lands, no gain from
# triggered or item rune casts, Rate.RunicPower.Income applies. Losses and spending never touch rage.
# The setting is read once, at the first runic power gain. Run by the build from the workspace root. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: runic power gains give Heroes rage (Wildcard.HeroRuneRage)"
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'

Edit-Core $file "#include `"World.h`"`n" "#include `"World.h`"`n#include `"Config.h`"`n" 'the World.h include'

$anchor = "// returns negative amount on power reduction`nint32 Unit::ModifyPower(Powers power, int32 dVal, bool withPowerUpdate /*= true*/)`n{`n    if (dVal == 0)`n        return 0;`n"
$helpers = @'
// Wildcard (patch B7): a Hero gains runic power into a hidden pool, as its active power is rage; give it rage as well.
static float WcmeHeroRuneRage()
{
    static float const value = sConfigMgr->GetOption<float>("Wildcard.HeroRuneRage", 1.0f);
    return value;
}

static bool WcmeRunicPowerGivesRage(Unit* unit, Powers power)
{
    return power == POWER_RUNIC_POWER && unit->IsPlayer() && WcmeHeroRuneRage() > 0.0f &&
        unit->HasActivePowerType(POWER_RAGE) && !unit->HasActivePowerType(POWER_RUNIC_POWER);
}


'@
$rage = @'

    if (dVal > 0 && WcmeRunicPowerGivesRage(this, power)) // Wildcard (patch B7)
        if (int32 rage = int32(dVal * WcmeHeroRuneRage()))
            ModifyPower(POWER_RAGE, rage);

'@
Edit-Core $file $anchor ($helpers + $anchor + $rage) 'the start of Unit::ModifyPower'

Edit-Core $file "    return HasActivePowerType(power) || HasNecromancerManaPool(power) || (IsPlayer() &&`n" "    return HasActivePowerType(power) || HasNecromancerManaPool(power) || WcmeRunicPowerGivesRage(this, power) || (IsPlayer() &&`n" 'the return of Unit::CanReceivePowerFromSpell'

$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$full = "    if (GetBase()->IsPermanent() && target->GetPower(PowerType) == target->GetMaxPower(PowerType))`n        return;`n`n    // ignore negative values (can be result apply spellmods to aura damage`n"
$hidden = "    if (GetBase()->IsPermanent() && target->GetPower(PowerType) == target->GetMaxPower(PowerType)`n        && !(PowerType == POWER_RUNIC_POWER && !target->HasActivePowerType(POWER_RUNIC_POWER))) // Wildcard (patch B7)`n        return;`n`n    // ignore negative values (can be result apply spellmods to aura damage`n"
Edit-Core $file ($full + "    uint32 amount") ($hidden + "    uint32 amount") 'the full-power check in HandleObsModPowerAuraTick'
Edit-Core $file ($full + "    int32 amount") ($hidden + "    int32 amount") 'the full-power check in HandlePeriodicEnergizeAuraTick'
