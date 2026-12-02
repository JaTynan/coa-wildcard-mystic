# Companion talents work, on every permanent pet (James, 2 Dec 2026: "all pets benefit from all pet talents and abilities
# where possible", temporary pets excluded; pet audit of 2 Dec, fix group 5). Mystic, Smoldering, Glacial, Voltaic and
# Adumbral Companion turn your pet's auto attacks into arcane, fire, frost, nature or shadow damage. The script that does
# it (spell_wcme_companion) was bound only to the Mystic Enchant versions; sql/enchants/192-companion-talents.sql binds
# it to the Wildcard talents too. This patch lets the script work on any permanent pet, not only a tamed one (warlock
# demons, the Master of Ghouls ghoul, the Eternal Water elemental), and puts a pet's own attack school back when the
# talent goes (physical for a tamed pet, as the core does on summon; before, always physical). The enchants' 10% damage
# cost is unchanged (it no longer counts twice on tamed beasts); the talents have none.
# It also fixes the damage of a pet whose auto attack is not physical (any Companion, enchant or talent): the core then
# worked the hit out with the plain creature formula (weapon damage counted twice, the creature's template damage
# multiplier, no happiness bonus), so a converted pet hit 1.1 to 1.6 times harder and an elite tame up to about 18 times.
# Such a hit now starts from the pet's normal damage, without the physical-only percentage bonuses (the school's own
# bonuses are added afterwards as for any non-physical hit), so each bonus counts once.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Companion talents change the attack school of every permanent pet; non-physical pet hits use the pets own damage"

$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $enchants "        return pet && pet->IsAlive() && pet->getPetType() == HUNTER_PET ? pet : nullptr;`n" `
    "        return pet && pet->IsAlive() && !pet->isTemporarySummoned() ? pet : nullptr; // Wildcard (patch 24): any permanent pet`n" `
    'the pet check in the Companions script (spell_wcme_companion::HunterPet)'
Edit-Core $enchants "            pet->SetMeleeDamageSchool(SPELL_SCHOOL_NORMAL);`n" `
    "            pet->SetMeleeDamageSchool(pet->ToPet() && pet->ToPet()->getPetType() == HUNTER_PET ? SPELL_SCHOOL_NORMAL :`n                SpellSchools(pet->GetCreatureTemplate()->dmgschool)); // Wildcard (patch 24): as Pet::InitStatsForLevel`n" `
    'the school reset in the Companions script (spell_wcme_companion::Remove)'

Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' "        damage += CalculateDamage(damageInfo->attackType, false, addPctMods, itemDamagesMask, damageInfo->target);`n" @'
        // Wildcard (patch 24): a pet's non-physical auto attack (a Companion) starts from the pet's own damage, without the
        // physical-only percentage bonuses, instead of the plain creature formula (weapon damage twice, template multiplier).
        if (!addPctMods && IsPet() && damageInfo->attackType == BASE_ATTACK)
            damage += uint32(CalculateDamage(BASE_ATTACK, false, true, 0, damageInfo->target) /
                std::max(0.01f, GetPctModifierValue(UNIT_MOD_DAMAGE_MAINHAND, TOTAL_PCT)));
        else
            damage += CalculateDamage(damageInfo->attackType, false, addPctMods, itemDamagesMask, damageInfo->target);

'@ 'the melee damage roll in Unit::CalculateMeleeDamage'

# The Companion enchants' 10% cost counted twice on tamed beasts: once through the enchant's own modifier on the beast
# damage passive (8875 / 1108875) and once in this hook (0.9 x 0.9). The hook now skips pets that carry that passive.
Edit-Core $enchants "                if (WcmeHasAnyAura(owner, { 81418, 81419, 81420, 81421, 81422 }))`n" @'
                if (WcmeHasAnyAura(owner, { 81418, 81419, 81420, 81421, 81422 }) &&
                    !attacker->HasAura(8875) && !attacker->HasAura(1108875)) // Wildcard (patch 24): not twice

'@ 'the Companions'' 10% cost in the melee damage hook'
