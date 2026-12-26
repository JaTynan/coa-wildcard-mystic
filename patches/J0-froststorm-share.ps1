# Overloaded Mind (954046, from the Mystic Enchant Overloaded Froststorm, 81122) adds the share its own spell row gives
# as Froststorm damage. The script had 20% written in; James made it 13% (27 Dec), a row in
# sql/enchants/496-balance-numbers.sql. No setting. Run by the build from the workspace root, after I9. Throws if an
# anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Overloaded Mind's extra damage follows its spell row"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
        if (Froststorm() && owner->HasAura(954046))
            if (SpellInfo const* storm = sSpellMgr->GetSpellInfo(954048))
            {
                DamageInfo const* damage = eventInfo.GetDamageInfo();
                WcmeExtraDamage(owner, target, storm, int64(damage->GetDamage() + damage->GetAbsorb()) * 20 / 100);
            }
'@ @'
        AuraEffect const* mind = Froststorm() ? owner->GetAuraEffect(954046, EFFECT_0) : nullptr;
        if (mind)
            if (SpellInfo const* storm = sSpellMgr->GetSpellInfo(954048))
            {
                DamageInfo const* damage = eventInfo.GetDamageInfo();
                WcmeExtraDamage(owner, target, storm,
                    int64(damage->GetDamage() + damage->GetAbsorb()) * mind->GetAmount() / 100);
            }
'@ 'the extra damage of Overloaded Mind'
