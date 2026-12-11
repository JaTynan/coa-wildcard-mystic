# Hero Death Knight abilities gave no rage for the runes they spend (James, 11 Dec 2026, bug fix). On a stock Death
# Knight each rune ability that lands (not dodged, parried, missed or resisted) gives a fixed amount of runic power,
# set per ability in SpellRuneCost.dbc (Icy Touch, Plague Strike, Blood Strike, Pestilence 10; Scourge Strike, Death
# and Decay, Death Strike, Obliterate 15). A Hero counts as a Death Knight for abilities, so Spell::TakeRunePower spends
# the runes and adds that runic power, but a Hero's active powers are rage and energy only: the runic power went into a
# hidden pool and was never seen. The Death Knight spenders cost rage in our client data (Death Coil, Frost Strike,
# Rune Strike), so a Hero's rage came only from swings and damage taken.
# Now a player whose active power is rage and not runic power also gains the same amount as rage, times
# Wildcard.HeroRuneRage (default 1, so 1 runic power = 1 rage, like Wrath's runic power). 0 or less turns it off. Same
# rules as runic power: per cast, only when it lands, not for triggered or item casts, and Rate.RunicPower.Income applies.
# The setting is read once, at the first rune spend. Run by the build from the workspace root. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Hero rune abilities give rage (Wildcard.HeroRuneRage)"
$file = 'core/src/server/game/Spells/Spell.cpp'

Edit-Core $file "#include `"World.h`"`n" "#include `"World.h`"`n#include `"Config.h`"`n" 'the World.h include'

$anchor = "void Spell::TakeRunePower(bool didHit)`n{`n"
$helper = @'
// Wildcard (patch B7): a Hero spends runes like a Death Knight but its active power is rage, so the rune gain is rage too.
static float WcmeHeroRuneRage()
{
    static float const value = sConfigMgr->GetOption<float>("Wildcard.HeroRuneRage", 1.0f);
    return value;
}

'@
Edit-Core $file $anchor ($helper + $anchor) 'Spell::TakeRunePower'

$old = @'
    if (didHit)
        if (int32 rp = int32(runeCostData->runePowerGain * sWorld->getRate(RATE_POWER_RUNICPOWER_INCOME)))
            player->ModifyPower(POWER_RUNIC_POWER, int32(rp));
'@
$new = @'
    if (didHit)
        if (int32 rp = int32(runeCostData->runePowerGain * sWorld->getRate(RATE_POWER_RUNICPOWER_INCOME)))
        {
            player->ModifyPower(POWER_RUNIC_POWER, int32(rp));
            if (WcmeHeroRuneRage() > 0.0f && player->HasActivePowerType(POWER_RAGE) && !player->HasActivePowerType(POWER_RUNIC_POWER)) // Wildcard (patch B7)
                if (int32 rage = int32(rp * WcmeHeroRuneRage()))
                    player->ModifyPower(POWER_RAGE, rage);
        }
'@
Edit-Core $file $old $new 'the runic power gain in TakeRunePower'
