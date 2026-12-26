# Glyph of Shred, the enchant (118024), lengthens Rip by up to 10 sec, and every rank of Medicinal Sting heals for its
# own amount (27 Dec 2026). The rows are in sql/enchants/526-own-numbers.sql. No setting. Run by the build from the
# workspace root, after I4. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Glyph of Shred and Medicinal Sting use their own numbers"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
'@ @'
// Wildcard (patch I5): Glyph of Shred, the enchant, goes further than the glyph it used to borrow. Rows in
// sql/enchants/526.
namespace WcmeI5
{
static constexpr uint32 RIP_FLAG = 0x00800000;
static constexpr int32 MOST_ADDED = 10 * IN_MILLISECONDS;
}

// Glyph of Shred (118024): each Shred lengthens your Rip on the target by 2 seconds, 10 at most.
class spell_wcme_glyph_of_shred : public AuraScript
{
    PrepareAuraScript(spell_wcme_glyph_of_shred);

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* target = eventInfo.GetActionTarget();
        if (!target)
            return;
        AuraEffect* rip = target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_DRUID, WcmeI5::RIP_FLAG, 0, 0,
            GetTarget()->GetGUID());
        if (!rip)
            return;
        int32 const left = WcmeI5::MOST_ADDED - rip->GetBase()->GetLimitedTime();
        if (int32 const added = std::min<int32>(aurEff->GetAmount() * IN_MILLISECONDS, left); added > 0)
            rip->GetBase()->ExtendDuration(added, true);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_glyph_of_shred::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_glyph_of_shred);
'@ 'the script list'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $file @'
    PrepareSpellScript(spell_wcme_w1a_medicinal_heal);

'@ @'
    PrepareSpellScript(spell_wcme_w1a_medicinal_heal);

    // Wildcard (patch I5): each rank of the sting you know heals for its own amount, kept in 276936 to 276946.
    void AmountOfRank(SpellEffIndex /*effIndex*/)
    {
        static constexpr std::array<uint32, 11> STINGS = { 276909, 276910, 276911, 276912, 276913, 276914, 276915,
            276916, 276917, 276918, 276919 };
        int32 more = 0;
        for (std::size_t rank = 0; rank < STINGS.size(); ++rank)
            if (GetCaster()->HasSpell(STINGS[rank]))
                if (SpellInfo const* heal = sSpellMgr->GetSpellInfo(276936 + rank))
                    more = heal->Effects[EFFECT_0].BasePoints - GetSpellInfo()->Effects[EFFECT_0].BasePoints;
        SetEffectValue(GetEffectValue() + more);
    }

'@ 'Medicinal Sting''s heal'

Edit-Core $file @'
(spell_wcme_w1a_medicinal_heal::PickOne, EFFECT_0, TARGET_UNIT_DEST_AREA_ALLY);
'@ @'
(spell_wcme_w1a_medicinal_heal::PickOne, EFFECT_0, TARGET_UNIT_DEST_AREA_ALLY);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w1a_medicinal_heal::AmountOfRank, EFFECT_0, SPELL_EFFECT_HEAL);
'@ 'Medicinal Sting''s hooks'
