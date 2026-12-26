# Burning Rush does what its text says. It costs health: the ability (954806) 5% of your maximum health every 2 sec, the
# version of the Artifact enchant (2304806) 3% every second. The drain is taken straight from your health, so it breaks
# no crowd control, and it never kills. While the ability is up you can cast and channel Fire spells on the move. The
# client already lets most Fire spells be started while moving, and the server decides; client-patch/burning_rush.py
# opens the others. For those channels the server now refuses a start on the move without Burning Rush, as the client
# did. No setting. Run by the build from the workspace root, after J1. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Burning Rush costs health and lets Fire spells be cast on the move"

Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' @'
    // Ascension Fire Walk With Me (Warcraft Reborn Mystic Enchant): "your Scorch can be cast while moving"
'@ @'
    // Wildcard (patch J2): Burning Rush lets you cast Fire spells while moving
    if (IsPlayer() && (info->GetSchoolMask() & SPELL_SCHOOL_MASK_FIRE) && HasAura(954806))
        return true;
    // Ascension Fire Walk With Me (Warcraft Reborn Mystic Enchant): "your Scorch can be cast while moving"
'@ 'the Scorch rule in CanCastSpellWhileMoving'

Edit-Core 'core/src/server/game/Spells/Spell.cpp' @'
    if ((m_spellInfo->IsChanneled() || m_casttime) && m_caster->IsPlayer() && m_caster->isMoving() &&
        m_spellInfo->InterruptFlags & SPELL_INTERRUPT_FLAG_MOVEMENT && !HasTriggeredCastFlag(TRIGGERED_FULL_MASK) &&
'@ @'
    // Wildcard (patch J2): the client no longer stops Fire channels itself, so moving counts for them here too
    bool const fireChannel = m_spellInfo->IsChanneled() && (m_spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_FIRE) &&
        (m_spellInfo->ChannelInterruptFlags & AURA_INTERRUPT_FLAG_MOVE);
    if ((m_spellInfo->IsChanneled() || m_casttime) && m_caster->IsPlayer() && m_caster->isMoving() &&
        (fireChannel || m_spellInfo->InterruptFlags & SPELL_INTERRUPT_FLAG_MOVEMENT) &&
        !HasTriggeredCastFlag(TRIGGERED_FULL_MASK) &&
'@ 'the moving check in Spell::prepare'

$scripts = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $scripts @'
// Paratrooper (956445): a Hunter shot
'@ @'
// Burning Rush (954806, and 2304806 of the Artifact enchant): each tick takes 5% of your maximum health (every 2 sec),
// or 3% (every second). The ability's own row says 3, its text 5. It takes the health directly and leaves at least 1.
class spell_wcme_burning_rush : public AuraScript
{
    PrepareAuraScript(spell_wcme_burning_rush);

    void HandleTick(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        int32 const share = GetId() == 954806 ? 5 : aurEff->GetAmount();
        if (owner->IsAlive() && owner->GetHealth() > 1)
            owner->ModifyHealth(-int32(std::min(owner->CountPctFromMaxHealth(share), owner->GetHealth() - 1)));
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_burning_rush::HandleTick, EFFECT_2,
            SPELL_AURA_PERIODIC_DUMMY);
    }
};

// Paratrooper (956445): a Hunter shot
'@ 'the place before Paratrooper'
Edit-Core $scripts @'
    RegisterSpellScript(spell_wcme_loas_assault);
'@ @'
    RegisterSpellScript(spell_wcme_loas_assault);
    RegisterSpellScript(spell_wcme_burning_rush);
'@ "the registration of Loa's Assault"
