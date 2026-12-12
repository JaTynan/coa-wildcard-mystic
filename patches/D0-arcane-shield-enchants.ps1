# Two new Arcane tank Mystic Enchants beside Aegis Overdrive, which stays as it is (James, 12 Dec 2026: split its
# idea into a Retaliation-style cooldown and a passive; the passive triggers on shields only, leaving dodge, parry
# and block to other builds). Spells and cards: client-patch/custom_spells.py and custom_cards.py; spell_proc,
# wcme_enchant_teach: sql/enchants/316-arcane-shield-enchants.sql.
# - Polarity Shift (Epic, 9990076; James's merged design): teaches Polarity Shift (9990077, Mana-forged Barrier only,
#   2 min cooldown, 15 sec). Ranged attacks and spells that hit you get an Arcane Missile (9990078) back at any
#   distance, melee hits get Polarity Strike (9990082), once a second per attacker; each also charges Arcane Reactor.
#   When it ends, Collapse (9990083) pulls enemies within 30 yards in (not bosses) and the Reactor vents once, plus
#   once per 3 enemies pulled (up to 3 more). Trim the extra vents first if it plays too strong.
# - Arcane Reactor (Epic, 9990079; James's pick of three designs): in Mana-forged Barrier, damage your shields soak
#   fills Containment (9990081), one stack per 5% of maximum health absorbed; at 10 stacks Reactor Vent (9990080)
#   hits enemies within 10 yards and gives back 2% of your maximum mana per enemy hit (up to 10).
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Polarity Shift and Arcane Reactor Mystic Enchants"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'

$anchor = @'
// Virulent Harvest (custom card 9990006, spell 9990069): each tick of the holder's damage over time effects first gains
'@
$replacement = @'
// Wildcard (patch D0): Arcane Reactor's stored charge per player: absorbed damage (and Polarity Shift's answered
// hits) fill Containment (9990081, one stack per 5% of maximum health); at 10 stacks Reactor Vent (9990080) goes off.
// Containment fades 30 sec after it last grew, and the charge with it.
static std::unordered_map<ObjectGuid, uint64> WcmeReactorCharge;

static void WcmeChargeReactor(Unit* owner, uint64 amount)
{
    constexpr uint32 CONTAINMENT = 9990081;
    constexpr uint32 MAX_STACKS = 10;

    uint64 const perStack = std::max<uint64>(1, owner->GetMaxHealth() / 20);
    uint64& charge = WcmeReactorCharge[owner->GetGUID()];
    if (!owner->HasAura(CONTAINMENT) && charge >= perStack)
        charge = 0;
    charge += amount;

    uint32 const stacks = uint32(std::min<uint64>(MAX_STACKS, charge / perStack));
    if (stacks >= MAX_STACKS)
    {
        charge = 0;
        owner->RemoveAurasDueToSpell(CONTAINMENT);
        owner->CastSpell(owner, 9990080, true);
        return;
    }
    if (!stacks)
        return;

    Aura* containment = owner->GetAura(CONTAINMENT);
    if (!containment)
        containment = owner->AddAura(CONTAINMENT, owner);
    if (containment)
    {
        containment->SetStackAmount(uint8(stacks));
        containment->RefreshDuration();
    }
}

// Wildcard (patch D0): Polarity Shift (custom card 9990076 teaches 9990077; Mana-forged Barrier only, 2 min cooldown,
// 15 sec). Each enemy hit on you is answered, at most once a second per attacker: ranged attacks and spells with an
// Arcane Missile (9990078) at any distance, melee with Polarity Strike (9990082). With Arcane Reactor, each answered
// hit also charges the reactor by 1% of your maximum health. When it ends the field collapses: Collapse (9990083)
// pulls enemies within 30 yards to you (not bosses), then Reactor Vent goes off once, plus once more for each 3
// enemies pulled, up to 3 more (spell_wcme_polarity_collapse). If it plays too strong, trim the extra vents first.
class spell_wcme_polarity_shift : public AuraScript
{
    PrepareAuraScript(spell_wcme_polarity_shift);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* attacker = eventInfo.GetActor();
        if (!attacker || attacker == owner || !attacker->IsAlive() || !owner->IsValidAttackTarget(attacker))
            return false;
        auto ready = _nextAnswer.find(attacker->GetGUID());
        return ready == _nextAnswer.end() || GameTime::Now() >= ready->second;
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* attacker = eventInfo.GetActor();
        _nextAnswer[attacker->GetGUID()] = GameTime::Now() + 1s;
        bool const melee = eventInfo.GetTypeMask() & (PROC_FLAG_TAKEN_MELEE_AUTO_ATTACK | PROC_FLAG_TAKEN_SPELL_MELEE_DMG_CLASS);
        owner->CastSpell(attacker, melee ? 9990082 : 9990078, true);
        if (owner->HasAura(9990079))
            WcmeChargeReactor(owner, owner->GetMaxHealth() / 100);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        AuraRemoveMode const mode = GetTargetApplication()->GetRemoveMode();
        Unit* owner = GetTarget();
        if ((mode == AURA_REMOVE_BY_EXPIRE || mode == AURA_REMOVE_BY_CANCEL) && owner->IsAlive())
            owner->CastSpell(owner, 9990083, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_polarity_shift::CheckProc);
        OnProc += AuraProcFn(spell_wcme_polarity_shift::HandleProc);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_polarity_shift::HandleRemove, EFFECT_0, SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }

    std::unordered_map<ObjectGuid, TimePoint> _nextAnswer;
};

// Wildcard (patch D0): 9990083 - Collapse: after the pull, one Reactor Vent plus one for each 3 enemies pulled (up to
// 3 more), 0.5 sec apart so the enemies have landed.
class spell_wcme_polarity_collapse : public SpellScript
{
    PrepareSpellScript(spell_wcme_polarity_collapse);

    void CountTargets(std::list<WorldObject*>& targets)
    {
        _pulled = uint32(targets.size());
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint32 const vents = 1 + std::min<uint32>(3, _pulled / 3);
        for (uint32 i = 0; i < vents; ++i)
            caster->m_Events.AddEventAtOffset([caster]()
            {
                if (caster->IsAlive())
                    caster->CastSpell(caster, 9990080, true);
            }, Milliseconds(500 * (i + 1)));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_polarity_collapse::CountTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        AfterCast += SpellCastFn(spell_wcme_polarity_collapse::HandleAfterCast);
    }

    uint32 _pulled = 0;
};

// Wildcard (patch D0): Arcane Reactor (custom card, spell 9990079): while you are in Mana-forged Barrier (701463),
// damage your absorb shields soak charges the reactor (WcmeChargeReactor above). At 10 Containment stacks Reactor Vent
// (9990080) deals Arcane damage to enemies within 10 yards and gives back 2% of your maximum mana for each enemy it
// hits (spell_wcme_reactor_vent).
class spell_wcme_arcane_reactor : public AuraScript
{
    PrepareAuraScript(spell_wcme_arcane_reactor);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return damage && damage->GetAbsorb() > 0 && GetTarget()->HasAura(701463);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        WcmeChargeReactor(GetTarget(), eventInfo.GetDamageInfo()->GetAbsorb());
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_arcane_reactor::CheckProc);
        OnProc += AuraProcFn(spell_wcme_arcane_reactor::HandleProc);
    }
};

// Wildcard (patch D0): 9990080 - Reactor Vent: 2% of the caster's maximum mana back for each enemy it hits.
class spell_wcme_reactor_vent : public SpellScript
{
    PrepareSpellScript(spell_wcme_reactor_vent);

    void CountTargets(std::list<WorldObject*>& targets)
    {
        _hits = uint32(targets.size());
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (!caster || !_hits || caster->GetMaxPower(POWER_MANA) == 0)
            return;
        uint32 const refund = CalculatePct(caster->GetMaxPower(POWER_MANA), 2) * std::min<uint32>(_hits, 10);
        caster->EnergizeBySpell(caster, 9990080, refund, POWER_MANA);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_reactor_vent::CountTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        AfterCast += SpellCastFn(spell_wcme_reactor_vent::HandleAfterCast);
    }

    uint32 _hits = 0;
};

// Virulent Harvest (custom card 9990006, spell 9990069): each tick of the holder's damage over time effects first gains
'@
Edit-Core $file $anchor $replacement 'the Virulent Harvest comment'

Edit-Core $file "    RegisterSpellScript(spell_wcme_aegis_overdrive);`n" "    RegisterSpellScript(spell_wcme_aegis_overdrive);`n    RegisterSpellScript(spell_wcme_polarity_shift);`n    RegisterSpellScript(spell_wcme_polarity_collapse);`n    RegisterSpellScript(spell_wcme_arcane_reactor);`n    RegisterSpellScript(spell_wcme_reactor_vent);`n" 'the Aegis Overdrive script registration'
