# Only the strongest Mending Tide heals (James, 25 Dec 2026). The Legendary enchant (965309, 256 a pulse at level 60) ran
# beside the Mending Tide talent (272657, 78 a pulse) and the Reborn enchant (1570865): a Restoration Shaman with both
# healed about 68% more in a group. While the Legendary is active the other two do not start their own Mending Tides.
# The scripts are bound in sql/enchants/493-tide-light-blessing.sql, the tooltip is in client-patch/spell_texts.py.
# No setting. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: only the strongest Mending Tide heals"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
// Mending Tides (944823): each 2-sec pulse heals the ally and up to 5 allies within 8 yards for about 256 at level 60
'@ @'
// The Mending Tide talent (272657) and the Reborn Mending Tide (1570865) rest while their holder has the stronger Legendary
// (965309): only one Mending Tide heals (James, 25 Dec 2026).
class spell_wcme_mending_tide_weaker : public AuraScript
{
    PrepareAuraScript(spell_wcme_mending_tide_weaker);

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        return !GetTarget()->HasAura(965309);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_mending_tide_weaker::CheckProc);
    }
};

// Mending Tides (944823): each 2-sec pulse heals the ally and up to 5 allies within 8 yards for about 256 at level 60
'@ 'the Mending Tides pulse'

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
    RegisterSpellScript(spell_wcme_mending_tide_pulse);
'@ @'
    RegisterSpellScript(spell_wcme_mending_tide_pulse);
    RegisterSpellScript(spell_wcme_mending_tide_weaker);
'@ 'the Mending Tide script registration'
