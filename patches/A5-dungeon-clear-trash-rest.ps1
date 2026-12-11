# Shorter rests between trash pulls in normal dungeons (James, 11 Dec 2026: "normal fights are ok to keep going at 60%
# mana"; "80% health is also ok for normal dungeon pulls. Heroics, mythics, raids and bosses we should wait to the
# 90%"). Dungeon Clear's Smart Rest stops the whole party when anyone, the player included, drops under a trigger
# (DungeonClear.SmartRestHealthPct, SmartRestDpsManaPct, SmartRestHealerManaPct), then holds it until everyone has
# full health and 90% mana: fixed bars in DcSmartRestDecision. Now, in a normal-difficulty dungeon, a trash rest ends
# at DungeonClear.SmartRestHealthReleasePct health and DungeonClear.SmartRestManaReleasePct mana (defaults 100 and 90
# = as before; Wildcard sets 80 and 60). Heroic and mythic dungeons, raids and boss pulls keep full health and 90%
# mana. Each bar stays at least 5 above its highest trigger, so a release can't re-trigger at once. Read with the
# other Dungeon Clear settings. Run by the build from the workspace root. Throws if an anchor is gone. Listed in
# CHANGES.md.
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

    // Wildcard (patch A5): the health and mana a normal dungeon's trash rest waits for.
    { "SmartRestHealthReleasePct", DcType::UInt, 100, 0, 100, false },
    { "SmartRestManaReleasePct",   DcType::UInt,  90, 0, 100, false },
'@) 'the SmartRestHealerManaPct row'

$anchor = '        std::uint32_t maxRestMs = 0;       // timeout failsafe; 0 = never time out'
Edit-Core "$dc/Util/DcSmartRestDecision.h" $anchor ($anchor + @'

        float         hpReleasePct = kReleasePct;        // Wildcard (patch A5): trash-rest health bar
        float         manaReleasePct = kManaReleasePct;  // Wildcard (patch A5): trash-rest mana bar
'@) 'the maxRestMs input'

$anchor = @'
    float HpReleaseBar(Member const&, Inputs const&)
    {
        return kReleasePct;
    }
'@
Edit-Core "$dc/Util/DcSmartRestDecision.cpp" $anchor @'
    float HpReleaseBar(Member const&, Inputs const& in)
    {
        return in.bossPull ? kReleasePct : in.hpReleasePct;
    }
'@ 'HpReleaseBar'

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

        // Wildcard (patch A5): in a normal dungeon, trash rests end at these bars, kept 5 above their triggers.
        // Heroic and mythic dungeons, raids and boss pulls keep full health and 90% mana.
        Map* const map = leader->GetMap();
        if (map && !map->IsRaid() && map->GetDifficulty() == DUNGEON_DIFFICULTY_NORMAL)
        {
            float hp = static_cast<float>(DcSettings::GetUInt(leader, "SmartRestHealthReleasePct"));
            if (hp < in.hpTriggerPct + 5.0f)
                hp = in.hpTriggerPct + 5.0f;
            if (hp > DcSmartRestDecision::kReleasePct)
                hp = DcSmartRestDecision::kReleasePct;
            in.hpReleasePct = hp;

            float mana = static_cast<float>(DcSettings::GetUInt(leader, "SmartRestManaReleasePct"));
            float const highestTrigger =
                in.dpsManaTriggerPct > in.healerManaTriggerPct ? in.dpsManaTriggerPct : in.healerManaTriggerPct;
            if (mana < highestTrigger + 5.0f)
                mana = highestTrigger + 5.0f;
            if (mana > DcSmartRestDecision::kManaReleasePct)
                mana = DcSmartRestDecision::kManaReleasePct;
            in.manaReleasePct = mana;
        }
'@) 'the maxRestMs line in BuildInputs'
