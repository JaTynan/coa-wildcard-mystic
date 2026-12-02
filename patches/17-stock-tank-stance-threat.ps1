# Tank bots and Wildcard tanks could not hold threat (player report #347, 2 Dec 2026). In CoA's spell data the stock tank
# stances give no threat bonus at all: Defensive Stance's passive (7376) and Frost Presence (48263) have their threat
# effect turned into an inert placeholder, Bear Form's passive (21178) has +0%, and Righteous Fury (25780) has none.
# Stock 3.3.5 gave +45% (+80% Holy for Righteous Fury); Ascension's Area 52 data gave Bear Form +107% and Frost Presence
# +400%. CoA's own class tank stances (807725-807736) give +120% to +360% and are doubled again by Rate.Threat.TankStance
# (ThreatManager::CalculateModifiedThreat), which only recognises those 12 spells. Here a player in Defensive Stance,
# Bear or Dire Bear Form, Frost Presence or Righteous Fury (and not in a CoA tank stance) gets
# Wildcard.StockTankStanceThreat (default 2.5, balance review 2 Dec) times Rate.Threat.TankStance (2): 5x, the median of
# CoA's all-school tank stances (Heart of the Mountain). Mana-forged Barrier (patch 60, +160% Magic threat) and Dark
# Apotheosis (990224, Legendary enchant 980056's permanent tank Metamorphosis, +210% non-Physical) keep their own bonus
# and get only the rate (2x); plain Metamorphosis, a damage cooldown in the same form, gets nothing. Defensive Stance is confirmed by aura, because Gladiator Stance (a damage stance
# from a Legendary enchant) uses the same form. 0 or less turns it off. The form check is one field read; Frost Presence and Righteous
# Fury are confirmed by aura only while in their CoA forms (11 and 24). The setting is read once, at the first threat.
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: stock tank stances generate tank threat (Wildcard.StockTankStanceThreat)"
$file = 'core/src/server/game/Combat/ThreatManager.cpp'

Edit-Core $file "#include `"World.h`"`n" "#include `"World.h`"`n#include `"Config.h`"`n" 'the World.h include'

$anchor = "/*static*/ float ThreatManager::CalculateModifiedThreat(float threat, Unit const* victim, SpellInfo const* spell)`n{`n"
$helpers = @'
// Wildcard (patch 17): the stock tank stances, which CoA's spell data left without a threat bonus.
static bool WcmeInStockTankStance(Unit const* unit)
{
    switch (uint32(unit->GetShapeshiftForm()))
    {
        case FORM_DEFENSIVESTANCE: // Gladiator Stance (1180851, a damage stance) shares this form
            return unit->HasAura(71) || unit->HasAura(1100071);
        case FORM_BEAR:
        case FORM_DIREBEAR:
            return true;
        case 11: // CoA's form for Frost Presence
            return unit->HasAura(48263);
        case 24: // CoA's form for Righteous Fury
            return unit->HasAura(25780);
        case 20: // Mana-forged Barrier (patch 60): it has its own +160% Magic threat, so only the rate is added (see below)
            return unit->HasAura(701463);
        case FORM_METAMORPHOSIS: // Dark Apotheosis (990224), the permanent tank Metamorphosis: its own +210% non-Physical
            return unit->HasAura(990224); // threat, so only the rate. Plain Metamorphosis (a damage cooldown) gets nothing.
        default:
            return false;
    }
}

static float WcmeStockTankStanceThreat()
{
    static float const value = sConfigMgr->GetOption<float>("Wildcard.StockTankStanceThreat", 2.5f);
    return value;
}

'@
Edit-Core $file $anchor ($helpers + $anchor) 'ThreatManager::CalculateModifiedThreat'

$old = "    if (victimMgr._inTankStance)`n        threat *= sWorld->getRate(RATE_THREAT_TANK_STANCE);`n"
$new = @'
    if (victimMgr._inTankStance)
        threat *= sWorld->getRate(RATE_THREAT_TANK_STANCE);
    else if (victim->IsPlayer() && WcmeStockTankStanceThreat() > 0.0f && WcmeInStockTankStance(victim)) // Wildcard (patch 17)
        threat *= (victim->GetShapeshiftForm() == 20 || victim->GetShapeshiftForm() == FORM_METAMORPHOSIS ? 1.0f : WcmeStockTankStanceThreat()) *
            sWorld->getRate(RATE_THREAT_TANK_STANCE);

'@
Edit-Core $file $old $new 'the tank stance threat rate in CalculateModifiedThreat'
