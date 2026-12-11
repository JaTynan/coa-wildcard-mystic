# Heroes got no rage from Death Knight runic power (James, 11 Dec 2026, bug fix; full pass asked the same day).
# A Hero counts as a Death Knight for abilities, but its active powers are rage and energy only, so the runic power it
# gained went into a hidden pool it cannot see, while the Death Knight spenders in our client data (Death Coil, Frost
# Strike, Rune Strike) cost rage. Ways in: (1) runes: each rune ability that lands gives a fixed amount set per ability
# in SpellRuneCost.dbc (Icy Touch, Plague Strike, Blood Strike, Pestilence 10; Scourge Strike, Death and Decay, Death
# Strike, Obliterate 15), into the hidden pool; (2) runic power energize effects (CoA copies of Butchery, Chill of the
# Grave, Dirge, Scent of Blood, Blood Tap and others, items, enchants, class scripts) were refused outright for a Hero,
# because the target "cannot receive" runic power; (3) runic power regeneration auras (CoA's Butchery copies) only fed
# the hidden pool. The stock Horn of Winter and Butchery in our data already give rage and are unchanged.
# Now, for a Hero (class 10) without runic power as an active power: every runic power gain (Unit::ModifyPower) also
# gives the same amount as rage, times Wildcard.HeroRuneRage (default 1, so 1 runic power = 1 rage, Wrath's rate; 0 or
# less turns all of this off, back to stock). Runic power energize effects are let through to a Hero, a permanent runic
# power aura keeps ticking when the hidden pool is full, and runic power regeneration auras regenerate rage in combat.
# The racials and Tinker fields that restore every resource in turn skip runic power for a Hero, so they do not give
# rage twice. The hidden pool still fills as before, so any ability that costs runic power keeps working. Other classes
# (warriors, bears, Witch Hunters, Wildwalkers, Death Knights, Reapers) are unchanged. Same gain rules as stock: runes only
# when the ability lands, no gain from triggered or item rune casts, Rate.RunicPower.Income applies. Losses never touch rage.
# The setting is read once, at the first runic power gain. Run by the build from the workspace root, after patches 72, 74
# and 75 (whose racial loops it edits). Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: runic power gains give Heroes rage (Wildcard.HeroRuneRage)"

Edit-Core 'core/src/server/game/Entities/Unit/Unit.h' "    [[nodiscard]] bool CanReceivePowerFromSpell(Powers power);`n" "    [[nodiscard]] bool CanReceivePowerFromSpell(Powers power);`n    [[nodiscard]] bool WcmeRunicPowerGivesRage(Powers power); // Wildcard (patch B7)`n    [[nodiscard]] static float WcmeHeroRuneRage();`n" 'the CanReceivePowerFromSpell declaration'

$file = 'core/src/server/game/Entities/Unit/Unit.cpp'

Edit-Core $file "#include `"World.h`"`n" "#include `"World.h`"`n#include `"Config.h`"`n" 'the World.h include'

$anchor = "// returns negative amount on power reduction`nint32 Unit::ModifyPower(Powers power, int32 dVal, bool withPowerUpdate /*= true*/)`n{`n    if (dVal == 0)`n        return 0;`n"
$helpers = @'
// Wildcard (patch B7): a Hero gains runic power into a hidden pool, as its active power is rage; give it rage as well.
float Unit::WcmeHeroRuneRage()
{
    static float const value = sConfigMgr->GetOption<float>("Wildcard.HeroRuneRage", 1.0f);
    return value;
}

bool Unit::WcmeRunicPowerGivesRage(Powers power)
{
    return power == POWER_RUNIC_POWER && IsPlayer() && getClass() == CLASS_HERO && WcmeHeroRuneRage() > 0.0f &&
        HasActivePowerType(POWER_RAGE) && !HasActivePowerType(POWER_RUNIC_POWER);
}


'@
$rage = @'

    if (dVal > 0 && WcmeRunicPowerGivesRage(power)) // Wildcard (patch B7)
        if (int32 rage = int32(dVal * WcmeHeroRuneRage()))
            ModifyPower(POWER_RAGE, rage);

'@
Edit-Core $file $anchor ($helpers + $anchor + $rage) 'the start of Unit::ModifyPower'

Edit-Core $file "    return HasActivePowerType(power) || HasNecromancerManaPool(power) || (IsPlayer() &&`n" "    return HasActivePowerType(power) || HasNecromancerManaPool(power) || WcmeRunicPowerGivesRage(power) || (IsPlayer() &&`n" 'the return of Unit::CanReceivePowerFromSpell'

$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$full = "    if (GetBase()->IsPermanent() && target->GetPower(PowerType) == target->GetMaxPower(PowerType))`n        return;`n`n    // ignore negative values (can be result apply spellmods to aura damage`n"
$hidden = "    if (GetBase()->IsPermanent() && target->GetPower(PowerType) == target->GetMaxPower(PowerType)`n        && !target->WcmeRunicPowerGivesRage(PowerType)) // Wildcard (patch B7)`n        return;`n`n    // ignore negative values (can be result apply spellmods to aura damage`n"
Edit-Core $file ($full + "    uint32 amount") ($hidden + "    uint32 amount") 'the full-power check in HandleObsModPowerAuraTick'
Edit-Core $file ($full + "    int32 amount") ($hidden + "    int32 amount") 'the full-power check in HandlePeriodicEnergizeAuraTick'

$old = @'
        // Butchery requires combat for this effect
        if (power != POWER_RUNIC_POWER || IsInCombat())
            addvalue += float(GetTotalAuraModifierByMiscValue(SPELL_AURA_MOD_POWER_REGEN, power) *
                (power == POWER_FOCUS ? m_regenTimer : m_regenTimerCount)) / (5.0f * IN_MILLISECONDS);

'@
$new = @'
        // Butchery requires combat for this effect
        if (power != POWER_RUNIC_POWER || IsInCombat())
            addvalue += float(GetTotalAuraModifierByMiscValue(SPELL_AURA_MOD_POWER_REGEN, power) *
                (power == POWER_FOCUS ? m_regenTimer : m_regenTimerCount)) / (5.0f * IN_MILLISECONDS);
        if (power == POWER_RAGE && IsInCombat() && WcmeRunicPowerGivesRage(POWER_RUNIC_POWER)) // Wildcard (patch B7)
            addvalue += float(GetTotalAuraModifierByMiscValue(SPELL_AURA_MOD_POWER_REGEN, POWER_RUNIC_POWER) * m_regenTimerCount) /
                (5.0f * IN_MILLISECONDS) * WcmeHeroRuneRage();

'@
Edit-Core 'core/src/server/game/Entities/Player/Player.cpp' $old $new 'the power regeneration aura sum in Player::Regenerate'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$max = "            if (uint32 const max = player->GetMaxPower(power))`n                if (uint32 const amount = CalculatePct(max, "
$skip = "            if (uint32 const max = player->WcmeRunicPowerGivesRage(power) ? 0 : player->GetMaxPower(power)) // Wildcard (patch B7)`n                if (uint32 const amount = CalculatePct(max, "
Edit-Core $file ($max + "2))`n") ($skip + "2))`n") 'the Cannibalize resource loop (patch 72)'
Edit-Core $file ($max + "1))`n") ($skip + "1))`n") 'the Overclock resource loop (patch 74)'
Edit-Core $file ($max + "2 * eaten))`n") ($skip + "2 * eaten))`n") 'the Arcane Hunger resource loop (patch 75)'

$file = 'core/src/server/coa/AscensionTinkerSummons.cpp'
Edit-Core $file "if (ally->GetMaxPower(power))" "if (ally->GetMaxPower(power) && !ally->WcmeRunicPowerGivesRage(power)) // Wildcard (patch B7)" 'the Tinker replenishment field resource loop'
Edit-Core $file "if (player->GetMaxPower(power))" "if (player->GetMaxPower(power) && !player->WcmeRunicPowerGivesRage(power)) // Wildcard (patch B7)" 'the Tinker 506051 resource loop'
