# Shorter rests between trash pulls (James, 11 Dec 2026: "why do the bot parties wait so long between pulls ... For
# boss fights this makes sense but normal fights are ok to keep going at 60% mana"). Dungeon Clear's Smart Rest stops
# the whole party when anyone, the player included, drops under a trigger (DungeonClear.SmartRestHealthPct,
# SmartRestDpsManaPct, SmartRestHealerManaPct), then holds it until everyone has full health and 90% mana: a fixed bar
# in DcSmartRestDecision. Now the mana bar for a trash rest is DungeonClear.SmartRestManaReleasePct (default 90 = as
# before; Wildcard sets 60). Before a boss pull the party still tops mana up to 90%, and raids keep 90% everywhere
# (checked on the leader's map). Health still rests to full. The bar never goes under the highest mana trigger + 5,
# so a release can't re-trigger at once. Read with the other Dungeon Clear settings. Run by the build from the workspace
# root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Dungeon Clear changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Dungeon Clear rests to a lower mana bar between trash pulls"
$dc = 'core/modules/mod-dungeon-clear/src/Ai/Dungeon/DungeonClear'

$anchor = '    { "SmartRestHealerManaPct", DcType::UInt,  40,   0, 100,  true  },'
Edit-Core "$dc/Settings/DcSettingsRegistry.h" $anchor ($anchor + @'

    // Wildcard (patch A4): the mana a trash rest waits for; boss pulls and raids keep 90.
    { "SmartRestManaReleasePct", DcType::UInt, 90,   0, 100,  false },
'@) 'the SmartRestHealerManaPct row'

$anchor = '        std::uint32_t maxRestMs = 0;       // timeout failsafe; 0 = never time out'
Edit-Core "$dc/Util/DcSmartRestDecision.h" $anchor ($anchor + @'

        float         manaReleasePct = kManaReleasePct;  // Wildcard (patch A4): trash-rest mana bar
'@) 'the maxRestMs input'

$anchor = @'
    float ManaReleaseBar(Member const& m, Inputs const&)
    {
        return m.isManaUser ? kManaReleasePct : 0.0f;
    }
'@
Edit-Core "$dc/Util/DcSmartRestDecision.cpp" $anchor @'
    float ManaReleaseBar(Member const& m, Inputs const& in)
    {
        if (!m.isManaUser)
            return 0.0f;
        return in.bossPull ? kManaReleasePct : in.manaReleasePct;
    }
'@ 'ManaReleaseBar'

$anchor = '        in.maxRestMs = DC_SMART_REST_MAX_MS;'
Edit-Core "$dc/Util/DcSmartRest.cpp" $anchor ($anchor + @'

        // Wildcard (patch A4): trash rests end at this mana; kept above every mana trigger.
        float release = static_cast<float>(DcSettings::GetUInt(leader, "SmartRestManaReleasePct"));
        float const highestTrigger =
            in.dpsManaTriggerPct > in.healerManaTriggerPct ? in.dpsManaTriggerPct : in.healerManaTriggerPct;
        if (release < highestTrigger + 5.0f)
            release = highestTrigger + 5.0f;
        if (release > DcSmartRestDecision::kManaReleasePct || (leader->GetMap() && leader->GetMap()->IsRaid()))
            release = DcSmartRestDecision::kManaReleasePct;
        in.manaReleasePct = release;
'@) 'the maxRestMs line in BuildInputs'
