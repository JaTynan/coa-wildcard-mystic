# Companion talents work, on every permanent pet (James, 2 Dec 2026: "all pets benefit from all pet talents and abilities
# where possible", temporary pets excluded; pet audit of 2 Dec, fix group 5). Mystic, Smoldering, Glacial, Voltaic and
# Adumbral Companion turn your pet's auto attacks into arcane, fire, frost, nature or shadow damage. The script that does
# it (spell_wcme_companion) was bound only to the Mystic Enchant versions; sql/enchants/192-companion-talents.sql binds
# it to the Wildcard talents too. This patch lets the script work on any permanent pet, not only a tamed one (warlock
# demons, the Master of Ghouls ghoul, the Eternal Water elemental), and puts a pet's own attack school back when the
# talent goes (physical for a tamed pet, as the core does on summon; before, always physical). The enchants' 10% damage
# cost now applies to the talents too and is taken once, on auto attacks, for every pet (James, 2 Dec; it used to count
# twice on tamed beasts). The WildcardEnchants addon adds a tooltip line saying so.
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

# James, 2 Dec: every Companion, talent or enchant, costs the same 10% of the pet's auto-attack damage, and the tooltips
# say so. The enchants also cut the beast damage passive by 10% (their second effect), which counted the cost twice on
# tamed beasts; that effect is removed, so the hook below is the one cost for every pet, and the talents join it.
Edit-Core $enchants "                if (WcmeHasAnyAura(owner, { 81418, 81419, 81420, 81421, 81422 }))`n" @'
                if (WcmeHasAnyAura(owner, { 81418, 81419, 81420, 81421, 81422, // Wildcard (patch 24): the talents too
                    281958, 281963, 281968, 281973, 281978, 1581425, 1581445, 1581465, 1581485, 1581505 }) &&
                    !attacker->ToPet()->isTemporarySummoned()) // a temporary pet gets no school change, so no cost

'@ 'the Companions'' 10% cost in the melee damage hook'

Edit-Core 'core/src/server/game/Spells/SpellInfoCorrections.cpp' "void SpellMgr::LoadSpellInfoCorrections()`n{`n    uint32 oldMSTime = getMSTime();`n" @'
void SpellMgr::LoadSpellInfoCorrections()
{
    uint32 oldMSTime = getMSTime();

    // Wildcard (patch 24): the Companion enchants' own -10% on the beast damage passive is dropped; their 10% cost is
    // taken once, on auto attacks, by the Companions hook in WcmeEnchantScripts.cpp, the same for every pet and talent.
    ApplySpellFix({ 81418, 81419, 81420, 81421, 81422 }, [](SpellInfo* spellInfo)
    {
        spellInfo->Effects[EFFECT_1].Effect = 0;
        spellInfo->Effects[EFFECT_1].ApplyAuraName = SPELL_AURA_NONE;
    });

'@ 'the start of SpellMgr::LoadSpellInfoCorrections'
