# Arcane Thunder Seer (Mystic Enchant 997055): the second half of its text. A full channel of Arcane Missiles gives
# Arcane Overload for 10 sec (300135 and 300136; it can't be refreshed): the next Lightning Bolt or Chain Lightning
# casts faster, and each Arcane Missile sends Spellstorm Missiles (997060) at up to 5 enemies near your target. The
# client's marker 997234 keeps them off the target itself. A bolt at a player gives 2 stacks of Thunder Seer. Arcane
# Thunder (997056) also raises Chain Lightning, and the next bolt uses it up (it stayed for its whole 8 sec). The next
# Arcane Missiles uses Thunder Seer (997057) up the same way.
# Data: sql/enchants/541-arcane-thunder-seer.sql. No setting. Run by the build from the workspace root, after G8 and the
# scripts patch. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Arcane Thunder Seer's Arcane Overload"
$scripts = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $scripts @'
        if (!WcmeNamed(eventInfo.GetSpellInfo(), "Arcane Missiles") || !WcmeDealtDamage(eventInfo))
            return;
        Aura const* seer = owner->GetAura(THUNDER_SEER);
        uint8 const grants = 1 + (seer ? seer->GetStackAmount() : 0);
        for (uint8 i = 0; i < grants; ++i)
            owner->CastSpell(owner, ARCANE_THUNDER, true);
    }

    void Register() override
'@ @'
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            // Wildcard (patch J5): the next Lightning Bolt or Chain Lightning uses the faster cast up
            Spell const* cast = eventInfo.GetProcSpell();
            if (cast && !cast->IsTriggered() && (WcmeNamed(eventInfo.GetSpellInfo(), "Lightning Bolt") ||
                WcmeNamed(eventInfo.GetSpellInfo(), "Chain Lightning")))
                owner->RemoveAurasDueToSpell(OVERLOAD_HASTE);
            // Your next Arcane Missiles uses Thunder Seer up once it has its shorter channel; its missiles still count it
            if (cast && !cast->IsTriggered() && WcmeNamed(eventInfo.GetSpellInfo(), "Arcane Missiles"))
            {
                _seer = owner->GetAuraCount(THUNDER_SEER);
                if (_seer)
                    owner->m_Events.AddEventAtOffset([owner]() { owner->RemoveAurasDueToSpell(THUNDER_SEER); }, 1ms);
            }
            return;
        }
        if (!WcmeNamed(eventInfo.GetSpellInfo(), "Arcane Missiles") || !WcmeDealtDamage(eventInfo))
            return;
        // Wildcard (patch J5): Arcane Overload sends a wave at the enemies around the target, never at itself
        if (Unit* target = eventInfo.GetActionTarget(); target && owner->HasAura(OVERLOAD))
        {
            owner->AddAura(PRIMARY_TARGET, target);
            owner->CastSpell(target, SPELLSTORM_MISSILES, true);
        }
        for (uint32 i = 0; i <= _seer; ++i)
            owner->CastSpell(owner, ARCANE_THUNDER, true);
    }

    uint32 _seer = 0;

    void Register() override
'@ "Arcane Thunder Seer's damage rule"

Edit-Core $scripts @'
    static constexpr uint32 ARCANE_THUNDER = 997056;
    static constexpr uint32 THUNDER_SEER = 997057;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetSpellInfo() != nullptr;
'@ @'
    static constexpr uint32 ARCANE_THUNDER = 997056;
    static constexpr uint32 THUNDER_SEER = 997057;
    static constexpr uint32 OVERLOAD = 300135;
    static constexpr uint32 OVERLOAD_HASTE = 300136;
    static constexpr uint32 PRIMARY_TARGET = 997234;
    static constexpr uint32 SPELLSTORM_MISSILES = 997060;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetSpellInfo() != nullptr;
'@ "Arcane Thunder Seer's spells"

Edit-Core $scripts @'
// Arcane Thunder (997056, the buff): when Lightning Bolt uses it, you gain Thunder Seer. The buff itself is used up
// by its own spell modifier, so this proc takes no charge.
'@ @'
// Arcane Thunder (997056, the buff): the next Lightning Bolt or Chain Lightning uses it up and gives Thunder Seer. The
// damage is worked out before this proc, so the bolt keeps the bonus (patch J5).
'@ "Arcane Thunder's comment"

Edit-Core $scripts @'
        return WcmeNamed(eventInfo.GetSpellInfo(), "Lightning Bolt") && (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST);
    }

    void KeepCharge(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), THUNDER_SEER, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_arcane_thunder::CheckProc);
        DoPrepareProc += AuraProcFn(spell_wcme_arcane_thunder::KeepCharge);
        OnProc += AuraProcFn(spell_wcme_arcane_thunder::HandleProc);
    }
};
'@ @'
        return (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST) &&
            WcmeNamedAny(eventInfo.GetSpellInfo(), { "Lightning Bolt", "Chain Lightning" });
    }

    void KeepCharge(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        // Wildcard (patch J5): two stacks when the bolt is aimed at a player
        Spell const* cast = eventInfo.GetProcSpell();
        Unit const* enemy = cast ? cast->m_targets.GetUnitTarget() : nullptr;
        for (uint8 stacks = enemy && enemy->IsPlayer() ? 2 : 1; stacks; --stacks)
            GetTarget()->CastSpell(GetTarget(), THUNDER_SEER, true);
        Remove();
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_arcane_thunder::CheckProc);
        DoPrepareProc += AuraProcFn(spell_wcme_arcane_thunder::KeepCharge);
        OnProc += AuraProcFn(spell_wcme_arcane_thunder::HandleProc);
    }
};

// Spellstorm Missile (997060, Arcane Thunder Seer): not at the enemy your Arcane Missiles hit (patch J5).
class spell_wcme_spellstorm_missile : public SpellScript
{
    PrepareSpellScript(spell_wcme_spellstorm_missile);

    static constexpr uint32 PRIMARY_TARGET = 997234;

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        ObjectGuid const caster = GetCaster()->GetGUID();
        targets.remove_if([caster](WorldObject const* object)
        {
            Unit const* unit = object->ToUnit();
            return !unit || unit->HasAura(PRIMARY_TARGET, caster);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_spellstorm_missile::FilterTargets,
            EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};
'@ "Arcane Thunder's proc"

Edit-Core $scripts @'
    RegisterSpellScript(spell_wcme_arcane_thunder);
'@ @'
    RegisterSpellScript(spell_wcme_arcane_thunder);
    RegisterSpellScript(spell_wcme_spellstorm_missile);
'@ "the registration of Arcane Thunder"

Edit-Core $scripts @'
        Player* player = caster->ToPlayer();
        if (mode != AURA_REMOVE_BY_EXPIRE || !caster->HasAura(WcmeG8::ARCANE_DISPLACEMENT) ||
            player->HasSpellCooldown(WcmeG8::ARCANE_DISPLACEMENT))
            return;
'@ @'
        Player* player = caster->ToPlayer();
        // Wildcard (patch J5): Arcane Thunder Seer's Arcane Overload, which can't be refreshed
        if (mode == AURA_REMOVE_BY_EXPIRE && caster->HasAura(997055) && !caster->HasAura(300135))
            player->m_Events.AddEventAtOffset([player]()
            {
                player->CastSpell(player, 300135, true);
                player->CastSpell(player, 300136, true);
            }, 1ms);
        if (mode != AURA_REMOVE_BY_EXPIRE || !caster->HasAura(WcmeG8::ARCANE_DISPLACEMENT) ||
            player->HasSpellCooldown(WcmeG8::ARCANE_DISPLACEMENT))
            return;
'@ "the end of an Arcane Missiles channel"

Edit-Core $scripts @'
        if (affect->Id == 9990018)
            affected = WcmeNamed(check, "Temporal Blast");
'@ @'
        if (affect->Id == 9990018)
            affected = WcmeNamed(check, "Temporal Blast");
        // Wildcard (patch J5): Arcane Thunder's own class mask holds Lightning Bolt only
        if (affect->Id == 997056 && WcmeNamed(check, "Chain Lightning"))
            affected = true;
'@ "the spells that a modifier reaches"
