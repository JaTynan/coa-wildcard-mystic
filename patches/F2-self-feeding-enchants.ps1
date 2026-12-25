# Three enchants that fed themselves, found by the combat sim (25 Dec 2026).
# Astral Tempest (81479) and Overloaded Froststorm (81122): ten stacks of Overloaded call a storm, and the storm's own
# hits (954049, 954048) are direct Nature damage, so they added stacks and called the next storms. Against 8 enemies
# one 45 second fight reached 50,328 Astral Tempest hits. The storm's own damage no longer adds stacks; other
# direct hits still do.
# Overloaded Froststorm also gives 2 stacks against players now, as its text says and as Astral Tempest did.
# Sweeping Swings (912326): the extra strike on a lone target (26654) has no Warrior family, so it was taken for a new
# melee ability and struck again, with no end while Sweeping Strikes lasts: 6,653 strikes in one 2 minute fight. It now
# counts as Sweeping Strikes, and so do the two area strikes our name test missed (12723 and 997604): none of them
# strikes again, and all three deal the 25% less against players that the text asks for.
# No setting. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Astral Tempest, Overloaded Froststorm and Sweeping Swings no longer feed themselves"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
        uint32 const schools = SPELL_SCHOOL_MASK_NATURE | (Froststorm() ? SPELL_SCHOOL_MASK_FROST : SPELL_SCHOOL_MASK_ARCANE);
'@ @'
        // Wildcard: the storms' own hits are Nature damage too and would call storm after storm on a pack.
        uint32 const spellId = eventInfo.GetSpellInfo()->Id;
        if (spellId == 954048 || spellId == 954049)
            return false;
        uint32 const schools = SPELL_SCHOOL_MASK_NATURE | (Froststorm() ? SPELL_SCHOOL_MASK_FROST : SPELL_SCHOOL_MASK_ARCANE);
'@ 'the school test in spell_wcme_overloaded'

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' `
    'uint8 const add = !Froststorm() && target->GetTypeId() == TYPEID_PLAYER ? 2 : 1;' `
    'uint8 const add = target->GetTypeId() == TYPEID_PLAYER ? 2 : 1;' `
    'the stacks against players in spell_wcme_overloaded'

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' `
    '        if (IsSweeping(spellInfo))' `
    '        if (IsSweeping(spellInfo) || spellInfo->Id == 26654 || spellInfo->Id == 12723 || spellInfo->Id == 997604)' `
    'the extra strike in wcme_epic_batch3_hooks'
