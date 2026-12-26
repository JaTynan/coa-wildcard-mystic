# The final balance pass (James, 27 Dec 2026: "Build all eleven"). Its numbers are in sql/enchants/496 and 514; this
# holds the three parts that sit in code:
# 1. Explosive Charges (274473): Lava Sweep counts as a Lava Lash and hits everyone in front, so each enemy got a charge
#    that then hit all of them. Now only the enemy you aim at gets one, as the text says.
# 2. Frozen Execution deals 49% of its formula, not 65%. The other elemental Executes keep 65%.
# 3. What a combo point adds to Compound Shot, Deadly Throw and Mayhem, which the balance table has no column for; the
#    client's copy of these numbers is in client-patch/tuning.py. Mayhem's gear share for each combo point doubles too, on every copy.
# No setting. Run by the build from the workspace root, after 55-talent-fixes.ps1 and mystic-enchants-scripts.patch.
# Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: final balance pass"

$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $enchants @'
// Explosive Charges (978955): when the charge goes off, it also hits the enemies around its target.
class spell_wcme_explosive_charge : public AuraScript
'@ @'
// Explosive Charges (274473, patch H6): Lava Sweep (271579) leaves a charge on the enemy you aim at only.
class spell_wcme_explosive_charges_one : public AuraScript
{
    PrepareAuraScript(spell_wcme_explosive_charges_one);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Spell const* spell = eventInfo.GetProcSpell();
        return !spell || spell->GetSpellInfo()->Id != 271579 ||
            spell->m_targets.GetUnitTarget() == eventInfo.GetActionTarget();
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_explosive_charges_one::CheckProc);
    }
};

// Explosive Charges (978955): when the charge goes off, it also hits the enemies around its target.
class spell_wcme_explosive_charge : public AuraScript
'@ 'Explosive Charges'
Edit-Core $enchants @'
    RegisterSpellScript(spell_wcme_explosive_charge);
'@ @'
    RegisterSpellScript(spell_wcme_explosive_charges_one);
    RegisterSpellScript(spell_wcme_explosive_charge);
'@ 'the Explosive Charges registration'

Edit-Core 'core/src/server/scripts/Spells/spell_warrior.cpp' @'
                bp = CalculatePct(bp, 65);
'@ @'
                bp = CalculatePct(bp, damageSpell == 913475 ? 49 : 65); // Frozen Execution (patch H6)
'@ 'the share of the elemental Executes'

$abilities = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $abilities @'
        if (perPoint > 0.0f)
            SetEffectValue(GetEffectValue() + int32(perPoint * points));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w2c17_mayhem::AddComboScaling, EFFECT_0,
'@ @'
        if (perPoint > 0.0f)
            SetEffectValue(GetEffectValue() + int32(perPoint * points * 2)); // doubled by the final balance pass (patch H6)
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w2c17_mayhem::AddComboScaling, EFFECT_0,
'@ "Mayhem's share"
Edit-Core $abilities @'
        if (info->Id == 289146 || (info->Id >= 289330 && info->Id <= 289336) || info->Id == 280431)
            info->UseRangedAttackPowerForDamage = true;
'@ @'
        if (info->Id == 289146 || (info->Id >= 289330 && info->Id <= 289336) || info->Id == 280431)
            info->UseRangedAttackPowerForDamage = true;
        // The final balance pass (patch H6): what a combo point adds. The same numbers are in client-patch/tuning.py.
        static std::unordered_map<uint32, std::pair<uint8, float>> const perCombo =
        {
            // Compound Shot
            { 275320, { 2, 64.00f } }, { 275330, { 2, 64.00f } }, { 275331, { 2, 64.00f } },
            { 275332, { 2, 64.00f } }, { 275333, { 2, 64.00f } }, { 275334, { 2, 64.00f } },
            { 275335, { 2, 64.00f } },
            // Deadly Throw
            { 26679, { 0, 23.37f } }, { 26803, { 0, 79.95f } }, { 26804, { 0, 81.18f } },
            { 26805, { 0, 129.15f } }, { 48673, { 0, 174.66f } }, { 48674, { 0, 275.52f } },
            // Mayhem
            { 285018, { 0, 348.66f } }, { 285020, { 0, 411.84f } }, { 285021, { 0, 491.40f } },
            { 285022, { 0, 587.60f } }, { 285023, { 0, 665.60f } }, { 285024, { 0, 774.80f } },
            // Its two copies: the Epic enchant Mayhem teaches 1588745
            { 982941, { 0, 348.66f } }, { 982942, { 0, 411.84f } }, { 982943, { 0, 491.40f } },
            { 982944, { 0, 587.60f } }, { 982945, { 0, 665.60f } }, { 982946, { 0, 774.80f } },
            { 1588745, { 0, 348.66f } }, { 1588746, { 0, 411.84f } }, { 1588747, { 0, 491.40f } },
            { 1588748, { 0, 587.60f } }, { 1588749, { 0, 665.60f } }, { 1588750, { 0, 774.80f } }
        };
        if (auto const itr = perCombo.find(info->Id); itr != perCombo.end())
            info->Effects[itr->second.first].PointsPerComboPoint = itr->second.second;
'@ 'the spell data hook of Rocket Launcher'
