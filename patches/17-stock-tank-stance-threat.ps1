# Tank bots and Wildcard tanks could not hold threat (player report #347, 2 Dec 2026). In CoA's spell data the stock tank
# stances give no threat bonus at all: Defensive Stance's passive (7376) and Frost Presence (48263) have their threat
# effect turned into an inert placeholder, Bear Form's passive (21178) has +0%, and Righteous Fury (25780) has none.
# Stock 3.3.5 gave +45% (+80% Holy for Righteous Fury); Ascension's Area 52 data gave Bear Form +107% and Frost Presence
# +400%. CoA's own class tank stances (807725-807736) give +120% to +360% and are doubled again by Rate.Threat.TankStance
# (ThreatManager::CalculateModifiedThreat), which only recognises those 12 spells. Here a player in Defensive Stance,
# Bear or Dire Bear Form, Frost Presence or Righteous Fury (and not in a CoA tank stance) gets
# Wildcard.StockTankStanceThreat (default 2.07, Ascension's Bear Form +107%) times Rate.Threat.TankStance (2), about 4x,
# the low end of CoA's own tanks. 0 or less turns it off. The form check is one field read; Frost Presence and Righteous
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
        case FORM_DEFENSIVESTANCE:
        case FORM_BEAR:
        case FORM_DIREBEAR:
            return true;
        case 11: // CoA's form for Frost Presence
            return unit->HasAura(48263);
        case 24: // CoA's form for Righteous Fury
            return unit->HasAura(25780);
        default:
            return false;
    }
}

static float WcmeStockTankStanceThreat()
{
    static float const value = sConfigMgr->GetOption<float>("Wildcard.StockTankStanceThreat", 2.07f);
    return value;
}

'@
Edit-Core $file $anchor ($helpers + $anchor) 'ThreatManager::CalculateModifiedThreat'

$old = "    if (victimMgr._inTankStance)`n        threat *= sWorld->getRate(RATE_THREAT_TANK_STANCE);`n"
$new = @'
    if (victimMgr._inTankStance)
        threat *= sWorld->getRate(RATE_THREAT_TANK_STANCE);
    else if (victim->IsPlayer() && WcmeStockTankStanceThreat() > 0.0f && WcmeInStockTankStance(victim)) // Wildcard (patch 17)
        threat *= WcmeStockTankStanceThreat() * sWorld->getRate(RATE_THREAT_TANK_STANCE);

'@
Edit-Core $file $old $new 'the tank stance threat rate in CalculateModifiedThreat'
