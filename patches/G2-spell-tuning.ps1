# Balance numbers (26 Dec 2026, from the combat sim; James approved the list). Three parts:
# - `wcme_spell_tuning` (sql/enchants, one row per spell effect) sets the numbers of a spell effect at server start: its
#   points as the tooltip shows them, its random roll and its growth per level. NULL keeps the spell's own. It is read
#   after every other correction, so the row has the last word. client-patch/tuning.py gives the client the same rows.
# - The worldforged Rare "Power" buffs (patch 78) are twice as strong.
# - Arcane Crusade (277880) adds 50% to Arcane Barrage and 75% to Arcane Missiles, half of what it did. Against players
#   it stays at 30%.
# No setting: an empty table changes nothing. Run by the build from the workspace root, after G1. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: balance numbers from wcme_spell_tuning"

Edit-Core 'core/src/server/game/Spells/SpellMgr.cpp' @'
    LOG_INFO("server.loading", ">> Loaded SpellInfo Custom Attributes in {} ms", GetMSTimeDiffToNow(oldMSTime));
'@ @'
    // Wildcard: balance numbers, one row per spell effect. Read last, so nothing above changes them again.
    if (WorldDatabase.Query("SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() "
        "AND TABLE_NAME = 'wcme_spell_tuning'"))
    {
        uint32 tuned = 0;
        if (QueryResult result = WorldDatabase.Query(
            "SELECT spell, effect, points, roll, per_level FROM wcme_spell_tuning"))
        {
            do
            {
                Field* fields = result->Fetch();
                uint32 const spell = fields[0].Get<uint32>();
                uint8 const index = fields[1].Get<uint8>();
                SpellInfo* info = spell < mSpellInfoMap.size() ? mSpellInfoMap[spell] : nullptr;
                if (!info || index >= MAX_SPELL_EFFECTS || !info->Effects[index].IsEffect())
                {
                    LOG_ERROR("sql.sql", "wcme_spell_tuning: spell {} has no effect {}", spell, index);
                    continue;
                }
                SpellEffectInfo& effect = info->Effects[index];
                int32 const roll = fields[3].IsNull() ? effect.DieSides : fields[3].Get<int32>();
                if (!fields[2].IsNull())
                    effect.BasePoints = fields[2].Get<int32>() - (roll > 0 ? 1 : 0); // a roll starts at 1
                effect.DieSides = roll;
                if (!fields[4].IsNull())
                    effect.RealPointsPerLevel = fields[4].Get<float>();
                ++tuned;
            } while (result->NextRow());
        }
        LOG_INFO("server.loading", ">> Loaded {} spell effect numbers from wcme_spell_tuning", tuned);
    }

    LOG_INFO("server.loading", ">> Loaded SpellInfo Custom Attributes in {} ms", GetMSTimeDiffToNow(oldMSTime));
'@ 'the end of the custom spell attributes'

Edit-Core 'core/src/server/coa/AscensionMysticEnchant.cpp' @'
    int32 const n = int32(count);
    int32 const level = int32(player->GetLevel());
'@ @'
    int32 const n = int32(count) * 2; // every amount below counts double (balance pass, 26 Dec 2026)
    int32 const level = int32(player->GetLevel());
'@ 'the number of worldforged enchants'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        SetHitDamage(int32(GetHitDamage() * (WcmeArcaneCards::AgainstPlayer(GetHitUnit()) ? 1.3f : 2.5f)));
'@ @'
        SetHitDamage(int32(GetHitDamage() * (WcmeArcaneCards::AgainstPlayer(GetHitUnit()) ? 1.3f : 1.75f)));
'@ 'the Arcane Crusade missiles'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        SetHitDamage(int32(GetHitDamage() * (WcmeArcaneCards::AgainstPlayer(GetHitUnit()) ? 1.3f : 2.0f)));
'@ @'
        SetHitDamage(int32(GetHitDamage() * (WcmeArcaneCards::AgainstPlayer(GetHitUnit()) ? 1.3f : 1.5f)));
'@ 'the Arcane Crusade barrage'
