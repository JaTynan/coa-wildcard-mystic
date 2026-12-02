# Companion talents work, on every permanent pet (James, 2 Dec 2026: "all pets benefit from all pet talents and abilities
# where possible", temporary pets excluded; pet audit of 2 Dec, fix group 5). Mystic, Smoldering, Glacial, Voltaic and
# Adumbral Companion turn your pet's auto attacks into arcane, fire, frost, nature or shadow damage. The script that does
# it (spell_wcme_companion) was bound only to the Mystic Enchant versions; sql/enchants/192-companion-talents.sql binds
# it to the Wildcard talents too. This patch lets the script work on any permanent pet, not only a tamed one (warlock
# demons, the Master of Ghouls ghoul, the Eternal Water elemental), and puts a pet's own attack school back when the
# talent goes (before, it always put physical back). The enchants' 10% damage cost is unchanged; the talents have none.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Companion talents change the attack school of every permanent pet"

$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $enchants "        return pet && pet->IsAlive() && pet->getPetType() == HUNTER_PET ? pet : nullptr;`n" `
    "        return pet && pet->IsAlive() && !pet->isTemporarySummoned() ? pet : nullptr; // Wildcard (patch 24): any permanent pet`n" `
    'the pet check in the Companions script (spell_wcme_companion::HunterPet)'
Edit-Core $enchants "            pet->SetMeleeDamageSchool(SPELL_SCHOOL_NORMAL);`n" `
    "            pet->SetMeleeDamageSchool(SpellSchools(pet->GetCreatureTemplate()->dmgschool)); // Wildcard (patch 24): its own school`n" `
    'the school reset in the Companions script (spell_wcme_companion::Remove)'
