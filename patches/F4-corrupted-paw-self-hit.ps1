# Corrupted Bear Form (talent 36472 and Mystic Enchant 1692510, 271403; 25 Dec 2026): each extra Shadow hit (Corrupted
# Paw, 271411) also hit the bear itself for the same amount. The Paw has a second effect on its caster, and our script
# kept the enemy's damage and set it again for that second target. The amount is now used once, for the enemy.
# No setting. Run by the build from the workspace root, after 55-talent-fixes.ps1. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Corrupted Bear Form's extra Shadow hit no longer hits the bear itself"

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        if (_base >= 0)
            SetHitDamage(_base);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_corrupted_paw::RememberBase
'@ @'
        if (_base < 0)
            return;
        SetHitDamage(_base);
        // Used once: the Paw's second effect targets its caster, who takes nothing.
        _base = -1;
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_corrupted_paw::RememberBase
'@ 'the damage step of spell_wcme_corrupted_paw'
