# Blessing of the Divines (Legendary enchant 965476; 25 Dec 2026): the Circle of Healing it casts no longer sets it off
# again. Each of the up to 5 heals rolled the 35% chance, so one blessing brought almost two more and they kept coming.
# A Circle of Healing cast by the player still counts.
# No setting. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Blessing of the Divines does not set itself off"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
        HealInfo const* heal = eventInfo.GetHealInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return heal && heal->GetHeal() > 0 && spell && (spell->GetSchoolMask() & (SPELL_SCHOOL_MASK_HOLY | SPELL_SCHOOL_MASK_NATURE));
'@ @'
        HealInfo const* heal = eventInfo.GetHealInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        // Its own Circle of Healing is cast for free; the player's is not.
        Spell const* cast = eventInfo.GetProcSpell();
        if (spell && cast && cast->IsTriggered() &&
            std::find(CIRCLE_OF_HEALING.begin(), CIRCLE_OF_HEALING.end(), spell->Id) != CIRCLE_OF_HEALING.end())
            return false;
        return heal && heal->GetHeal() > 0 && spell && (spell->GetSchoolMask() & (SPELL_SCHOOL_MASK_HOLY | SPELL_SCHOOL_MASK_NATURE));
'@ 'the Blessing of the Divines trigger check'
