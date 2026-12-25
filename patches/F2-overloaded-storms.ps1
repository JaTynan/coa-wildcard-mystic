# Two Legendary enchants that fed themselves on a pack, found by the combat sim (25 Dec 2026): Astral Tempest (81479)
# and Overloaded Froststorm (81122). Ten stacks of Overloaded call a storm, and the storm's own hits (954049, 954048)
# are direct Nature damage, so they added stacks and called the next storms. Against 8 enemies one 45 second fight
# reached 50,328 Astral Tempest hits. The storm's own damage no longer adds stacks; other direct hits still do.
# Overloaded Froststorm also gives 2 stacks against players now, as its text says and as Astral Tempest did.
# No setting. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Astral Tempest and Overloaded Froststorm no longer feed themselves"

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
