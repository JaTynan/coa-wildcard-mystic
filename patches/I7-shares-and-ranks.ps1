# The Epic Saber Slash (982348) hits as its text says: attack power per combo point, and at 5 points on a target with
# your Rupture a second hit, a cleave and the Rupture on everyone cleaved. Neither it nor Dispatch uses up the combo
# points any more, as their texts say. Shield Strike grows with attack power,
# Elemental Immolation with combo points and Aegis of the Martyr's shield with spell power (27 Dec). The rows are in
# sql/enchants/528-gear-shares-and-ranks.sql. The Overloaded enchants (81122, 81479) count every cast and Titanic
# Mutilate every Whirlwind: a cast that got the memory of the last one was taken for it. A channel or ground spell counts
# once, not with every strike. No setting. Run by the build
# from the workspace root, after I6. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Saber Slash, Shield Strike, Elemental Immolation and Aegis of the Martyr follow their texts"

$file = 'core/src/server/coa/AscensionWarcraftRebornRogue.cpp'
Edit-Core $file @'
        OnEffectHitTarget += SpellEffectFn(spell_ascension_reborn_saber_slash::HandleSpread, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};
'@ @'
        OnEffectHitTarget += SpellEffectFn(spell_ascension_reborn_saber_slash::HandleSpread, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// Wildcard (patch I7): Dispatch and the Epic Saber Slash do not use up the combo points, as their texts say. The core
// clears them for every finishing move, so they are given back when the cast is over.
class spell_wcme_keeps_combo_points : public SpellScript
{
    PrepareSpellScript(spell_wcme_keeps_combo_points);

    ObjectGuid _target;
    uint8 _points = 0;
    bool _missed = false;
    bool _weakened = false;

    // Dispatch on a target below 35% health: the next Eviscerate or Envenom is 20% stronger (the client's own buffs).
    static uint32 FollowUp(uint32 first)
    {
        return first == 2304553 ? 2304554 : first == 954553 ? 954554 : 0;
    }

    void Remember()
    {
        Unit* caster = GetCaster();
        _points = caster->GetComboPoints();
        _target = caster->GetComboTargetGUID();
        Unit const* target = GetExplTargetUnit();
        _weakened = target && target->HealthBelowPct(35);
    }

    void HandleMiss(SpellMissInfo missInfo)
    {
        if (missInfo != SPELL_MISS_NONE && GetHitUnit() && GetHitUnit() == GetExplTargetUnit())
            _missed = true;
    }

    void HandleHit()
    {
        uint32 const buff = FollowUp(GetSpellInfo()->GetFirstRankSpell()->Id);
        if (buff && _weakened && GetHitUnit() && GetHitUnit() != GetCaster())
            GetCaster()->CastSpell(GetCaster(), buff, true);
    }

    // The core keeps the points on a miss. After a hit, points gained from talents since then stay on top (at most 5).
    void GiveBack()
    {
        Unit* caster = GetCaster();
        if (!_points || _missed)
            return;
        Unit* target = ObjectAccessor::GetUnit(*caster, _target);
        if (target && target->IsAlive())
            caster->AddComboPoints(target, int8(_points));
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_keeps_combo_points::Remember);
        BeforeHit += BeforeSpellHitFn(spell_wcme_keeps_combo_points::HandleMiss);
        AfterHit += SpellHitFn(spell_wcme_keeps_combo_points::HandleHit);
        AfterCast += SpellCastFn(spell_wcme_keeps_combo_points::GiveBack);
    }
};

// Wildcard (patch I7): the Epic Saber Slash (982349 and ranks): 5.6% to 7% of attack power per combo point. At 5
// points on a target with the caster's Rupture it strikes again, cleaves up to 5 others and gives them the Rupture.
class spell_wcme_saber_slash_epic : public SpellScript
{
    PrepareSpellScript(spell_wcme_saber_slash_epic);

    static constexpr uint32 Strike = 1195012;
    static constexpr std::size_t CleaveTargets = 5;
    static constexpr float CleaveRange = 5.0f;

    int32 _damage = 0;

    bool Validate(SpellInfo const*) override
    {
        return ValidateSpellInfo({ Strike });
    }

    static Aura* FindRupture(Unit* target, ObjectGuid caster)
    {
        AuraEffect* effect = target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_ROGUE, ROGUE_RUPTURE, 0, 0,
            caster);
        return effect ? effect->GetBase() : nullptr;
    }

    void AddPower(SpellEffIndex)
    {
        Unit* caster = GetCaster();
        float const power = ComboPoints(caster) * caster->GetTotalAttackPowerValue(BASE_ATTACK);
        _damage = GetEffectValue() + irand(int32(power * DISPATCH_AP_MIN), int32(power * DISPATCH_AP_MAX));
        SetEffectValue(_damage);
    }

    void Cleave(SpellEffIndex)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!target || ComboPoints(caster) < SABER_SLASH_SPREAD_POINTS)
            return;
        Aura* rupture = FindRupture(target, caster->GetGUID());
        if (!rupture)
            return;

        uint32 const ruptureId = rupture->GetId();
        int32 const maxDuration = rupture->GetMaxDuration(), duration = rupture->GetDuration();
        std::array<int32, MAX_SPELL_EFFECTS> amounts = { };
        for (uint8 effect = 0; effect < MAX_SPELL_EFFECTS; ++effect)
            if (AuraEffect const* source = rupture->GetEffect(effect))
                amounts[effect] = source->GetAmount();

        std::list<Unit*> others;
        Acore::AnyUnfriendlyUnitInObjectRangeCheck check(target, caster, CleaveRange);
        Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(target, others, check);
        Cell::VisitObjects(target, searcher, CleaveRange);
        others.remove_if([caster, target](Unit* other)
        {
            return other == target || !other->IsAlive() || !caster->IsValidAttackTarget(other) ||
                other->HasBreakableByDamageCrowdControlAura();
        });
        others.sort([target](Unit const* left, Unit const* right)
        {
            return target->GetExactDistSq(left) < target->GetExactDistSq(right);
        });
        if (others.size() > CleaveTargets)
            others.resize(CleaveTargets);

        for (Unit* other : others)
        {
            if (!FindRupture(other, caster->GetGUID()))
                if (Aura* copy = caster->AddAura(ruptureId, other))
                {
                    copy->SetMaxDuration(maxDuration);
                    copy->SetDuration(duration);
                    for (uint8 effect = 0; effect < MAX_SPELL_EFFECTS; ++effect)
                        if (AuraEffect* copied = copy->GetEffect(effect))
                            copied->ChangeAmount(amounts[effect]);
                }
            caster->CastCustomSpell(Strike, SPELLVALUE_BASE_POINT0, _damage, other, true);
        }
        caster->CastCustomSpell(Strike, SPELLVALUE_BASE_POINT0, _damage, target, true);
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_saber_slash_epic::AddPower, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_saber_slash_epic::Cleave, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};
'@ 'the Reborn Saber Slash script'
Edit-Core $file @'
    RegisterSpellScript(spell_ascension_reborn_saber_slash);
'@ @'
    RegisterSpellScript(spell_ascension_reborn_saber_slash);
    RegisterSpellScript(spell_wcme_saber_slash_epic);
    RegisterSpellScript(spell_wcme_keeps_combo_points);
'@ 'the Reborn Saber Slash registration'

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_hoplite_ability::CheckCast);
        BeforeCast += SpellCastFn(spell_wcme_hoplite_ability::HandleBeforeCast);
        AfterCast += SpellCastFn(spell_wcme_hoplite_ability::HandleAfterCast);
    }
};
'@ @'
    // Wildcard (patch I7): Shield Strike adds 82% of attack power and 4% more per combo point.
    void AddShieldStrikePower(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        float const power = caster->GetTotalAttackPowerValue(BASE_ATTACK) * (0.82f + 0.04f * _combo);
        SetEffectValue(GetEffectValue() + int32(power));
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_hoplite_ability::CheckCast);
        BeforeCast += SpellCastFn(spell_wcme_hoplite_ability::HandleBeforeCast);
        AfterCast += SpellCastFn(spell_wcme_hoplite_ability::HandleAfterCast);
        if (m_scriptSpellId == 978533 || (m_scriptSpellId >= 978901 && m_scriptSpellId <= 978907))
            OnEffectLaunchTarget += SpellEffectFn(spell_wcme_hoplite_ability::AddShieldStrikePower, EFFECT_1,
                SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Wildcard (patch I7): Aegis of the Martyr (1181441) absorbs 150% of spell power more. The heal's share is in SQL.
class spell_wcme_aegis_of_the_martyr : public AuraScript
{
    PrepareAuraScript(spell_wcme_aegis_of_the_martyr);

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        if (Unit* caster = GetCaster())
            amount += int32(1.5f * std::max(0, caster->SpellBaseHealingBonusDone(GetSpellInfo()->GetSchoolMask())));
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_aegis_of_the_martyr::CalcAmount, EFFECT_0,
            SPELL_AURA_SCHOOL_ABSORB);
    }
};

// Wildcard (patch I7): Elemental Immolation (978668 and ranks): each combo point adds 6% to 14% of spell power to the
// hit and 2% to each tick. The shares without combo points (50% and 20%) are in SQL.
class spell_wcme_elemental_immolation : public SpellScript
{
    PrepareSpellScript(spell_wcme_elemental_immolation);

    void AddPower(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        float const power = float(std::max(0, caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask())));
        SetEffectValue(GetEffectValue() + int32(power * caster->GetComboPoints() * frand(0.06f, 0.14f)));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_elemental_immolation::AddPower, EFFECT_1,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

class spell_wcme_elemental_immolation_burn : public AuraScript
{
    PrepareAuraScript(spell_wcme_elemental_immolation_burn);

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        Unit* caster = GetCaster();
        if (!caster)
            return;
        float const power = float(std::max(0, caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask())));
        amount += int32(power * 0.02f * caster->GetComboPoints());
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_elemental_immolation_burn::CalcAmount, EFFECT_0,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};
'@ 'the Hoplite ability script''s registration'
Edit-Core $file @'
    RegisterSpellScript(spell_wcme_hoplite_ability);
'@ @'
    RegisterSpellScript(spell_wcme_hoplite_ability);
    RegisterSpellScript(spell_wcme_aegis_of_the_martyr);
    RegisterSpellScript(spell_wcme_elemental_immolation);
    RegisterSpellScript(spell_wcme_elemental_immolation_burn);
'@ 'the Hoplite ability registration'

Edit-Core $file @'
    Spell const* _lastCast = nullptr;

    bool Froststorm() const { return GetId() == 81122; }
'@ @'
    Spell const* _lastCast = nullptr;
    uint64 _lastCastMoment = 0;
    struct Strikes
    {
        uint32 tick = 0;
        uint64 last = 0;
        uint64 counted = 0;
    };
    std::unordered_map<uint32, Strikes> _strikes;   // by the channel or ground spell they come from

    static bool StrikesOverTime(SpellInfo const* info)
    {
        return info && info->GetMaxDuration() > 0 && (info->HasAura(SPELL_AURA_PERIODIC_TRIGGER_SPELL) ||
            info->HasAura(SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE) || info->HasAura(SPELL_AURA_PERIODIC_DUMMY));
    }

    // Wildcard: every strike of Blizzard, Hurricane, Starfall or Arcane Missiles is a spell of its own; the cast counts
    // once, with its first strike.
    bool IsLaterStrike(Spell const* cast, uint64 now)
    {
        SpellInfo const* source = cast->GetTriggeredByAuraSpellInfo();
        uint32 const tick = StrikesOverTime(source) ? cast->GetTriggeredByAuraTickNumber() : 0;
        if (!StrikesOverTime(source))
        {
            source = nullptr;
            if (cast->IsTriggered())
                for (auto const& [id, aura] : GetTarget()->GetOwnedAuras())
                    if (StrikesOverTime(aura->GetSpellInfo()) &&
                        !strcmp(aura->GetSpellInfo()->SpellName[0], cast->GetSpellInfo()->SpellName[0]))
                    {
                        source = aura->GetSpellInfo();
                        break;
                    }
            if (!source)
                return false;
        }
        uint64 const duration = uint64(source->GetMaxDuration());
        Strikes& strikes = _strikes[source->Id];
        bool const later = strikes.last && now - strikes.last < duration && (tick ? tick > strikes.tick ||
            now - strikes.last < 100 : now - strikes.counted < duration);
        strikes.tick = tick;
        strikes.last = now;
        if (!later)
            strikes.counted = now;
        return later;
    }

    bool Froststorm() const { return GetId() == 81122; }
'@ 'the last cast in spell_wcme_overloaded'
Edit-Core $file @'
        if (eventInfo.GetProcSpell() && eventInfo.GetProcSpell() == _lastCast)
            return;
        _lastCast = eventInfo.GetProcSpell();
        uint8 const add = target->GetTypeId() == TYPEID_PLAYER ? 2 : 1;
'@ @'
        if (Spell const* cast = eventInfo.GetProcSpell())
        {
            // Wildcard: a new cast can get the memory of the last one, so the moment has to match too.
            uint64 const moment = cast->GetDelayStart() ? cast->GetDelayStart() : GameTime::GetGameTimeMS().count();
            if (cast == _lastCast && moment == _lastCastMoment)
                return;
            _lastCast = cast;
            _lastCastMoment = moment;
            if (IsLaterStrike(cast, GameTime::GetGameTimeMS().count()))
                return;
        }
        uint8 const add = target->GetTypeId() == TYPEID_PLAYER ? 2 : 1;
'@ 'the once per cast check in spell_wcme_overloaded'

# Titanic Mutilate (954067) had the same check for its Bloodrage per Whirlwind.
Edit-Core $file @'
    Spell const* _lastWhirlwind = nullptr;
'@ @'
    Spell const* _lastWhirlwind = nullptr;
    uint64 _lastWhirlwindMoment = 0;
'@ 'the last Whirlwind in spell_wcme_titanic_mutilate'
Edit-Core $file @'
        return eventInfo.GetProcSpell() != _lastWhirlwind;   // one Bloodrage per Whirlwind, not per target hit
'@ @'
        return eventInfo.GetProcSpell() != _lastWhirlwind ||   // one Bloodrage per Whirlwind, not per target hit
            uint64(GameTime::GetGameTimeMS().count()) != _lastWhirlwindMoment;
'@ 'the once per Whirlwind check in spell_wcme_titanic_mutilate'
Edit-Core $file @'
        _lastWhirlwind = eventInfo.GetProcSpell();
'@ @'
        _lastWhirlwind = eventInfo.GetProcSpell();
        _lastWhirlwindMoment = GameTime::GetGameTimeMS().count();
'@ 'the Whirlwind that counted in spell_wcme_titanic_mutilate'
