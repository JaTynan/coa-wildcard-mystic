# Two new Arcane tank Mystic Enchants beside Aegis Overdrive, which stays as it is (James, 12 Dec 2026: split its
# idea into a Retaliation-style cooldown and a passive; the passive triggers on shields only, leaving dodge, parry
# and block to other builds). Spells and cards: client-patch/custom_spells.py and custom_cards.py; spell_proc,
# wcme_enchant_teach: sql/enchants/316-arcane-shield-enchants.sql.
# - Missile Battery (Epic, 9990076): teaches Missile Battery (9990077, 2 min cooldown, 30 sec, 20 charges). Each enemy
#   hit on you while it is up fires one Arcane Missile (9990078) back at the attacker, once a second per attacker.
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

Write-Host "Patch: Missile Battery and Arcane Reactor Mystic Enchants"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'

$anchor = @'
// Virulent Harvest (custom card 9990006, spell 9990069): each tick of the holder's damage over time effects first gains
'@
$replacement = @'
// Wildcard (patch D0): Missile Battery (custom card, spell 9990076, teaches 9990077): while the 9990077 buff is up,
// each enemy hit on you (melee, ranged or spell; absorbed and blocked hits too, not damage over time ticks) fires one
// Arcane Missile (9990078) back at that attacker, at most once a second per attacker. Each missile uses one of the
// buff's 20 charges (spell_proc, sql/enchants/316-arcane-shield-enchants.sql).
class spell_wcme_missile_battery : public AuraScript
{
    PrepareAuraScript(spell_wcme_missile_battery);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* attacker = eventInfo.GetActor();
        if (!attacker || attacker == owner || !attacker->IsAlive() || !owner->IsValidAttackTarget(attacker))
            return false;
        auto ready = _nextMissile.find(attacker->GetGUID());
        return ready == _nextMissile.end() || GameTime::Now() >= ready->second;
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* attacker = eventInfo.GetActor();
        _nextMissile[attacker->GetGUID()] = GameTime::Now() + 1s;
        GetTarget()->CastSpell(attacker, 9990078, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_missile_battery::CheckProc);
        OnProc += AuraProcFn(spell_wcme_missile_battery::HandleProc);
    }

    std::unordered_map<ObjectGuid, TimePoint> _nextMissile;
};

// Wildcard (patch D0): Arcane Reactor (custom card, spell 9990079): while you are in Mana-forged Barrier (701463),
// damage your absorb shields soak fills Containment (9990081, shown): one stack per 5% of your maximum health
// absorbed, up to 10. At 10 the reactor vents: Reactor Vent (9990080) deals Arcane damage to enemies within 10 yards
// and gives back 2% of your maximum mana for each enemy it hits (spell_wcme_reactor_vent). Containment fades 30 sec
// after the last absorb, and what was stored with it.
class spell_wcme_arcane_reactor : public AuraScript
{
    PrepareAuraScript(spell_wcme_arcane_reactor);

    static constexpr uint32 CONTAINMENT = 9990081;
    static constexpr uint32 MAX_STACKS = 10;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return damage && damage->GetAbsorb() > 0 && GetTarget()->HasAura(701463);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        if (!owner->HasAura(CONTAINMENT))
            _absorbed = 0;
        _absorbed += eventInfo.GetDamageInfo()->GetAbsorb();

        uint64 const perStack = std::max<uint64>(1, owner->GetMaxHealth() / 20);
        uint32 const stacks = uint32(std::min<uint64>(MAX_STACKS, _absorbed / perStack));
        if (stacks >= MAX_STACKS)
        {
            _absorbed = 0;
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

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_arcane_reactor::CheckProc);
        OnProc += AuraProcFn(spell_wcme_arcane_reactor::HandleProc);
    }

    uint64 _absorbed = 0;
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

Edit-Core $file "    RegisterSpellScript(spell_wcme_aegis_overdrive);`n" "    RegisterSpellScript(spell_wcme_aegis_overdrive);`n    RegisterSpellScript(spell_wcme_missile_battery);`n    RegisterSpellScript(spell_wcme_arcane_reactor);`n    RegisterSpellScript(spell_wcme_reactor_vent);`n" 'the Aegis Overdrive script registration'
