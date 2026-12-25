# Templar of Flame (Mystic Enchant 954424, 25 Dec 2026): its double threat was on for every Mage spell all the time.
# Its text gives it to the next Dragon's Breath or Blast Wave after a Judgement. sql/enchants/492-enchant-class-slips.sql
# names those spells; here the bonus starts at 0, a Judgement switches it on, and one cast of either spell uses it up.
# The bonus stays for a moment after that cast, so every enemy it hits counts.
# No setting. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Templar of Flame's threat bonus is for the next Dragon's Breath or Blast Wave after a Judgement"

$scripts = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $scripts @'
    PrepareAuraScript(spell_wcme_templar_of_flame);

'@ @'
    PrepareAuraScript(spell_wcme_templar_of_flame);

    // Wildcard: the threat bonus is off until a Judgement.
    void NoThreat(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/) { amount = 0; }

    static void SetThreat(Unit* owner, int32 amount)
    {
        if (AuraEffect* threat = owner->GetAuraEffect(954424, EFFECT_1))
            threat->ChangeAmount(amount);
    }

'@ 'the start of spell_wcme_templar_of_flame'

Edit-Core $scripts `
    '            return std::strncmp(spell->SpellName[0], "Judgement", 9) == 0;' `
    '            return std::strncmp(spell->SpellName[0], "Judgement", 9) == 0 || WcmeNamedAny(spell, { "Dragon''s Breath", "Blast Wave" });' `
    'the Judgement test in spell_wcme_templar_of_flame'

Edit-Core $scripts @'
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            owner->CastSpell(owner, 272095, true);
'@ @'
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            if (WcmeNamedAny(eventInfo.GetSpellInfo(), { "Dragon's Breath", "Blast Wave" }))
            {
                // After the hits of this cast, which come in the same moment.
                owner->m_Events.AddEventAtOffset([owner]() { SetThreat(owner, 0); }, 200ms);
                return;
            }
            SetThreat(owner, 100);
            owner->CastSpell(owner, 272095, true);
        }
'@ 'the Judgement branch in spell_wcme_templar_of_flame'

Edit-Core $scripts @'
        DoCheckProc += AuraCheckProcFn(spell_wcme_templar_of_flame::CheckProc);
'@ @'
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_templar_of_flame::NoThreat, EFFECT_1, SPELL_AURA_ADD_PCT_MODIFIER);
        DoCheckProc += AuraCheckProcFn(spell_wcme_templar_of_flame::CheckProc);
'@ 'the hooks of spell_wcme_templar_of_flame'
