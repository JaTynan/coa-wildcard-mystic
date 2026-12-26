# Big Game Shot (284517 and its ranks) adds 15% of attack power and 15% of spell power to its weapon damage, as its
# tooltip says. spell_bonus_data does not reach weapon attacks, so the share is added where the Big Game Shot of
# Nesingwary's enchant gets its own (patch H0).
# Phoenix Egg: the phoenix casts its own heal (280584), so the healing power of its text never counted. Now it
# heals with its summoner's healing power and healing bonuses, as a totem does. The share is in sql/enchants/533-missing-power-shares.sql.
# No setting. Run by the build from the workspace root, after H0.
# Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: missing power shares"

Edit-Core 'core/src/server/game/Spells/SpellEffects.cpp' @'
    if (m_spellInfo->GetFirstRankSpell()->Id == 982377)
        spell_bonus += int32(m_caster->GetTotalAttackPowerValue(RANGED_ATTACK) * 0.2f);

'@ @'
    if (m_spellInfo->GetFirstRankSpell()->Id == 982377)
        spell_bonus += int32(m_caster->GetTotalAttackPowerValue(RANGED_ATTACK) * 0.2f);
    // Wildcard (patch J3): the Big Game Shot any hero can roll (284517 and ranks) adds 15% of attack and spell power.
    if (m_spellInfo->GetFirstRankSpell()->Id == 284517)
        spell_bonus += int32((m_caster->GetTotalAttackPowerValue(BASE_ATTACK) +
            std::max(0, m_caster->SpellBaseDamageBonusDone(m_spellInfo->GetSchoolMask()))) * 0.15f);

'@ 'Big Game Shot: 15% of attack and spell power'

Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' @'
    if (IsCreature() && IsTotem())
        if (Unit* owner = GetOwner())
            return owner->SpellHealingBonusDone(victim, spellProto, healamount, damagetype, effIndex, TotalMod, stack);
'@ @'
    // Wildcard (patch J3): so does the phoenix of Phoenix Egg (280584)
    if (IsCreature() && (IsTotem() || spellProto->Id == 280584))
        if (Unit* owner = GetOwner())
            return owner->SpellHealingBonusDone(victim, spellProto, healamount, damagetype, effIndex, TotalMod, stack);
'@ 'the phoenix heals with its owner''s healing power'
