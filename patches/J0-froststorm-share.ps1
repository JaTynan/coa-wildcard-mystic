# Overloaded Mind (954046, from the Mystic Enchant Overloaded Froststorm, 81122) adds the share its own spell row gives
# as Froststorm damage. The script had 20% written in; James made it 13% (27 Dec), a row in
# sql/enchants/496-balance-numbers.sql. For both Overloaded enchants, two Hailstorms or Localized Storms that overlap
# count once each, not with every strike. No setting. Run by the build from the workspace root, after I9. Throws if an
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

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
    struct Strikes
    {
        uint32 tick = 0;
        uint64 last = 0;
        uint64 counted = 0;
    };
    std::unordered_map<uint32, Strikes> _strikes;   // by the channel or ground spell they come from
'@ @'
    std::unordered_map<uint32, uint64> _counted;   // when each channel or ground spell last counted
'@ 'the strikes in spell_wcme_overloaded'
Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
        Strikes& strikes = _strikes[source->Id];
        bool const later = strikes.last && now - strikes.last < duration && (tick ? tick > strikes.tick ||
            now - strikes.last < 100 : now - strikes.counted < duration);
        strikes.tick = tick;
        strikes.last = now;
        if (!later)
            strikes.counted = now;
        return later;
'@ @'
        // The first strike counts, also while an older one of the same spell still strikes.
        uint64& counted = _counted[source->Id];
        if (counted && now - counted < (tick == 1 ? 100 : duration))
            return true;
        counted = now;
        return false;
'@ 'the once per cast rule in spell_wcme_overloaded'
Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' 'Nature and Frost spells deal 20% of their damage' `
    'Nature and Frost spells deal 13% of their damage' 'the comment above spell_wcme_overloaded'
