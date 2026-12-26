# Buffs that enchants promise and nothing handed out (26 Dec 2026): the parts that need code. Astral Bomber counts every rank
# of Astral Flare and Astral Plasma, Blood Venom turns Bloody Strikes into Toxic Strikes and spends ten of them, and
# Flashpoint Operative gets Flashpoint from Burst Shot hits and renews Living Bomb. The rest is data
# (sql/enchants/510-promised-buffs.sql, which also binds these scripts). No setting. Run by the build from the workspace
# root, after H1. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: buffs that enchants promise"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
        bool const astral = spell->Id == ASTRAL_FLARE || spell->Id == ASTRAL_PLASMA;
        bool const fire = WcmeNamedAny(
'@ @'
        // Wildcard (patch H3): every rank of Astral Flare and Astral Plasma counts, not only the first.
        bool const astral = WcmeNamedAny(spell, { "Astral Flare", "Astral Plasma" });
        bool const fire = WcmeNamedAny(
'@ 'the Astral Bomber check'

Edit-Core $file @'
        bool const astral = spell->Id == ASTRAL_FLARE || spell->Id == ASTRAL_PLASMA;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            if (spell->Id == ASTRAL_PLASMA)
                owner->m_Events.AddEventAtOffset([owner]() { owner->RemoveAurasDueToSpell(ASTRAL_STRIKE); }, 500ms);
'@ @'
        bool const astral = WcmeNamedAny(spell, { "Astral Flare", "Astral Plasma" });
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
'@ 'the Astral Bomber cast'

Edit-Core $file @'
            if (spell->Id == ASTRAL_FLARE && crit)
'@ @'
            if (WcmeNamed(spell, "Astral Flare") && crit)
'@ 'the Astral Flare critical strike'

Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_storm_of_swords);
'@ @'
// Wildcard (patch H3): Blood Venom (978219, listener 1194975): Hemorrhage turns your Bloody Strikes into as many Toxic
// Strikes; a Mortal Strike with 10 or more Toxic Strikes spends 10 to put Blood Venom on the target and give you Venom
// Coated Blade.
class spell_wcme_blood_venom_strikes : public AuraScript
{
    PrepareAuraScript(spell_wcme_blood_venom_strikes);

    static constexpr uint32 BLOODY_STRIKES = 978984;
    static constexpr uint32 TOXIC_STRIKES = 979683;
    static constexpr uint32 BLOOD_VENOM = 978549;
    static constexpr uint32 VENOM_COATED_BLADE = 979685;
    static constexpr int32 SPENT = 10;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetActionTarget() && WcmeDealtDamage(eventInfo) &&
            WcmeNamedAny(eventInfo.GetSpellInfo(), { "Hemorrhage", "Mortal Strike" });
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        if (WcmeNamed(eventInfo.GetSpellInfo(), "Hemorrhage"))
        {
            int32 const stacks = int32(owner->GetAuraCount(BLOODY_STRIKES));
            if (!stacks)
                return;
            owner->RemoveAurasDueToSpell(BLOODY_STRIKES);
            if (Aura* toxic = owner->GetAura(TOXIC_STRIKES))
                toxic->ModStackAmount(stacks);
            else if (Aura* added = owner->AddAura(TOXIC_STRIKES, owner))
                added->SetStackAmount(uint8(stacks));
            return;
        }
        Aura* toxic = owner->GetAura(TOXIC_STRIKES);
        if (!toxic || toxic->GetStackAmount() < SPENT)
            return;
        toxic->ModStackAmount(-SPENT);
        owner->CastSpell(eventInfo.GetActionTarget(), BLOOD_VENOM, true);
        owner->AddAura(VENOM_COATED_BLADE, owner);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_blood_venom_strikes::CheckProc);
        OnProc += AuraProcFn(spell_wcme_blood_venom_strikes::HandleProc);
    }
};

// Wildcard (patch H3): Flashpoint Operative (984448, listener 1194972): casting Explosive Shot renews your Living
// Bomb on its target.
class spell_wcme_flashpoint_living_bomb : public AuraScript
{
    PrepareAuraScript(spell_wcme_flashpoint_living_bomb);

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Spell const* spell = eventInfo.GetProcSpell();
        Unit* target = spell ? spell->m_targets.GetUnitTarget() : nullptr;
        if (!target)
            return;
        for (AuraEffect* effect : target->GetAuraEffectsByType(SPELL_AURA_PERIODIC_DAMAGE))
            if (effect->GetCasterGUID() == GetTarget()->GetGUID() && WcmeNamed(effect->GetSpellInfo(), "Living Bomb"))
                effect->GetBase()->RefreshDuration();
    }

    void Register() override { OnProc += AuraProcFn(spell_wcme_flashpoint_living_bomb::HandleProc); }
};

// Wildcard (patch H3): Flashpoint Operative (984448): each Burst Shot (984447) that hits gives a stack of Flashpoint
// and takes 1 sec off Aimed Shot. The shot itself is marked as triggering nothing, so a proc rule never sees it.
class spell_wcme_flashpoint_burst_shot : public SpellScript
{
    PrepareSpellScript(spell_wcme_flashpoint_burst_shot);

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        if (!GetHitUnit() || GetHitDamage() <= 0 || !caster->HasAura(984448))
            return;
        caster->CastSpell(caster, 984439, true);
        caster->CastSpell(caster, 984442, true);
    }

    void Register() override { AfterHit += SpellHitFn(spell_wcme_flashpoint_burst_shot::HandleAfterHit); }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_blood_venom_strikes);
    RegisterSpellScript(spell_wcme_flashpoint_burst_shot);
    RegisterSpellScript(spell_wcme_flashpoint_living_bomb);
    RegisterSpellScript(spell_wcme_storm_of_swords);
'@ 'the enchant scripts'
