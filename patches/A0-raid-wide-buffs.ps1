# Raid-wide, longer class buffs (James, 10 Dec 2026: WoW Forever style quality of life). The single-target buffs a
# Wildcard character learns first (Mark of the Wild, Power Word: Fortitude, Arcane Intellect, Divine Spirit, Shadow
# Protection, Blessing of Might, Wisdom, Kings and Sanctuary, every rank in their spell chains) reached the target and
# the caster's party within 50 yards for 30 min. Now they all last 60 min, and all but the Blessings reach the target
# and the caster's whole raid within 50 yards. The Blessings keep party reach: one paladin's Blessings replace each
# other (spell group 1010), so a raid-wide single Blessing would wipe the caster's Greater Blessings on everyone near
# and set bot paladins recasting. The group versions later in the same chains (Gift of the Wild, the Prayers, Arcane
# Brilliance, the Greater Blessings) were already raid-wide and 60 min, and shouts, auras, totems, Leader of the Pack,
# Moonkin and Trueshot Aura were already raid-wide, so they are untouched. Nothing new stacks: each buff only reaches
# further and lasts longer. Setting Wildcard.RaidWideBuffs (1 on, 0 = as before), read once at server start with the
# spell data. The client patch shows 60 min in the tooltips (client-patch/racials.py, BUFF_DURATIONS). First script
# after 99 (James, 10 Dec: A0, A1 ... sort after 99). Run by the build from the workspace root. Throws if the anchor
# is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: single-target class buffs reach the caster's raid and last 60 min"
$anchor = '    LOG_INFO("server.loading", ">> Loading spell dbc data corrections  in {} ms", GetMSTimeDiffToNow(oldMSTime));'
Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' $anchor (@'
    // Wildcard (patch A0): single-target class buffs last 60 min; all but the Blessings reach the caster's raid, not
    // only the party (one paladin's Blessings replace each other, so a raid-wide single Blessing would wipe the rest).
    if (sConfigMgr->GetOption<bool>("Wildcard.RaidWideBuffs", true))
    {
        if (sSpellDurationStore.LookupEntry(42)) // 60 min
            ApplySpellFix({
                1126, 5232, 6756, 5234, 8907, 9884, 9885, 26990, 48469,              // Mark of the Wild
                1243, 1244, 1245, 2791, 10937, 10938, 25389, 48161,                  // Power Word: Fortitude
                1459, 1460, 1461, 10156, 10157, 27126, 42995,                        // Arcane Intellect
                14752, 14818, 14819, 27841, 25312, 48073,                            // Divine Spirit
                976, 10957, 10958, 25433, 48169,                                     // Shadow Protection
                19740, 19834, 19835, 19836, 19837, 19838, 25291, 27140, 48931, 48932, // Blessing of Might
                19742, 19850, 19852, 19853, 19854, 25290, 27142, 48935, 48936,       // Blessing of Wisdom
                20217,                                                               // Blessing of Kings
                20911                                                                // Blessing of Sanctuary
            }, [](SpellInfo* spellInfo)
            {
                spellInfo->DurationEntry = sSpellDurationStore.LookupEntry(42);
            });
        ApplySpellFix({
            1126, 5232, 6756, 5234, 8907, 9884, 9885, 26990, 48469,
            1243, 1244, 1245, 2791, 10937, 10938, 25389, 48161,
            1459, 1460, 1461, 10156, 10157, 27126, 42995,
            14752, 14818, 14819, 27841, 25312, 48073,
            976, 10957, 10958, 25433, 48169
        }, [](SpellInfo* spellInfo)
        {
            for (SpellEffectInfo& effect : spellInfo->Effects)
                if (effect.TargetA.GetTarget() == TARGET_UNIT_TARGET_ALLY &&
                    effect.TargetB.GetTarget() == TARGET_UNIT_SRC_AREA_PARTY)
                    effect.TargetB = SpellImplicitTargetInfo(TARGET_UNIT_CASTER_AREA_RAID);
        });
    }

'@ + $anchor) 'the end of SpellMgr::LoadSpellInfoCorrections'
