# Nine enchants whose text the server did not carry out (26 Dec 2026): Razor Claws, Syndicate Sniper Shot,
# Loa's Assault, Paratrooper, Battle Fervor, Tidecaller, Consumed by Fire, Twilight Paragon and Seething Flames. Also
# Frost Bomb (1590912): 4 sec instead of 8 on players. The rows are in sql/enchants/524-nine-scripted-enchants.sql. No
# setting. Run by the build from the workspace root, after I2. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: nine enchants do what their text says"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
'@ @'
// Wildcard (patch I3): nine enchants whose text the server did not carry out.
namespace
{
constexpr uint32 WcmeSniperEnchant = 982890;
constexpr uint32 WcmeSniperTraining = 983867;
constexpr uint32 WcmeSniperTrainingCapstone = 983869;
constexpr uint32 WcmeSniperHoneIn = 983887;
constexpr uint32 WcmeSniperHoneInDamage = 983888;
constexpr uint32 WcmeSniperStealth = 982901;
constexpr uint32 WcmeDarkParagonLight = 1572528;
constexpr uint32 WcmeDarkParagonDarkness = 1572531;
constexpr uint32 WcmeDarkParagonTorment = 1572532;

thread_local uint32 WcmeTormentPct = 0;     // percent added to the Twilight Torment cast right now

void WcmeKeepAura(Unit* owner, uint32 spellId, bool active)
{
    if (!active)
        owner->RemoveAurasDueToSpell(spellId);
    else if (!owner->HasAura(spellId))
        owner->AddAura(spellId, owner);
}

void WcmeExtendOwn(Unit* target, Unit* caster, std::initializer_list<char const*> names, int32 ms, bool refresh)
{
    std::vector<Aura*> found;
    for (auto const& [id, application] : target->GetAppliedAuras())
        if (Aura* aura = application->GetBase(); aura->GetCasterGUID() == caster->GetGUID())
            if (WcmeNamedAny(aura->GetSpellInfo(), names) && aura->GetSpellInfo()->HasAura(SPELL_AURA_PERIODIC_DAMAGE))
                found.push_back(aura);
    for (Aura* aura : found)
    {
        if (refresh)
        {
            aura->RefreshDuration();
            continue;
        }
        aura->ExtendDuration(ms);
    }
}

// The buff a passive of that name gives, or 0 when the unit doesn't know the passive.
uint32 WcmeBuffOfPassive(Unit const* unit, char const* name, uint32 family)
{
    for (auto const& [id, application] : unit->GetAppliedAuras())
    {
        SpellInfo const* info = application->GetBase()->GetSpellInfo();
        if (info->SpellFamilyName == family && info->IsPassive() && WcmeNamed(info, name))
            for (SpellEffectInfo const& effect : info->GetEffects())
                if (effect.ApplyAuraName == SPELL_AURA_PROC_TRIGGER_SPELL && effect.TriggerSpell)
                    return effect.TriggerSpell;
    }
    return 0;
}

bool WcmeIsMonster(Unit const* unit)
{
    return unit && unit->IsCreature() && !unit->IsControlledByPlayer();
}
}

// Razor Claws (977817): while it is on you have Bloody Claws (990115) and Traumatic Wounds (990109). Claw, Shred,
// Ravage and Bloodthirst hits make your Rip last 1 sec longer; Bloodthirst and Rip renew your Rake; Bloodthirst in Cat
// Form gives a combo point (990114). Tiger's Fury and the global cooldown of Bloodthirst are in the enchant's helper
// spells.
class spell_wcme_razor_claws_wounds : public AuraScript
{
    PrepareAuraScript(spell_wcme_razor_claws_wounds);

    static constexpr uint32 COMBO_POINT = 990114;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell || !target || target == GetTarget() || (eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK))
            return false;
        if (WcmeNamed(spell, "Rip"))
            return spell->HasAura(SPELL_AURA_PERIODIC_DAMAGE);
        return WcmeDealtDamage(eventInfo) && WcmeNamedAny(spell, { "Claw", "Shred", "Ravage", "Bloodthirst" });
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        bool const rip = WcmeNamed(eventInfo.GetSpellInfo(), "Rip");
        bool const bloodthirst = WcmeNamed(eventInfo.GetSpellInfo(), "Bloodthirst");
        if (!rip)
            WcmeExtendOwn(target, owner, { "Rip" }, 1000, false);
        if (rip || bloodthirst)
            WcmeExtendOwn(target, owner, { "Rake" }, 0, true);
        if (bloodthirst && owner->GetShapeshiftForm() == FORM_CAT)
            owner->CastSpell(target, COMBO_POINT, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_razor_claws_wounds::CheckProc);
        OnProc += AuraProcFn(spell_wcme_razor_claws_wounds::HandleProc);
    }
};

// Syndicate Sniper Shot (982890): each time Sniper Training comes up you gain a stack of its Syndicate Sniper Training
// (983867 to 983869, as the talent's buffs 64418 to 64420). With 4 stacks of the last rank an Aimed Shot on a monster
// readies Hone In (983887), at most every 8 sec: the next shot needs no Stealth, costs 20 less energy and deals 30%
// more.
class spell_wcme_sniper_training_gained : public AuraScript
{
    PrepareAuraScript(spell_wcme_sniper_training_gained);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        if (owner->HasAura(WcmeSniperEnchant))
            WcmeAddStackOn(owner, owner, WcmeSniperTraining + (GetId() % 100 - 18));
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_sniper_training_gained::HandleApply, EFFECT_0,
            SPELL_AURA_ADD_PCT_MODIFIER, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

class spell_wcme_syndicate_sniper : public AuraScript
{
    PrepareAuraScript(spell_wcme_syndicate_sniper);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Aura const* training = GetTarget()->GetAura(WcmeSniperTrainingCapstone);
        return training && training->GetStackAmount() >= training->GetSpellInfo()->StackAmount &&
            WcmeNamed(eventInfo.GetSpellInfo(), "Aimed Shot") && WcmeDealtDamage(eventInfo) &&
            WcmeIsMonster(eventInfo.GetActionTarget());
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), WcmeSniperHoneIn, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (uint32 buff : { WcmeSniperTraining, WcmeSniperTraining + 1, WcmeSniperTrainingCapstone, WcmeSniperHoneIn })
            GetTarget()->RemoveAurasDueToSpell(buff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_syndicate_sniper::CheckProc);
        OnProc += AuraProcFn(spell_wcme_syndicate_sniper::HandleProc);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_syndicate_sniper::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// The shot itself: 40% more from Stealth, 7% more for each stack of training at its last rank, 30% more with Hone In.
class spell_wcme_syndicate_sniper_hit : public SpellScript
{
    PrepareSpellScript(spell_wcme_syndicate_sniper_hit);

    int32 _pct = 0;

    static int32 Amount(uint32 spellId, uint8 effect)
    {
        SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId);
        return info ? info->Effects[effect].CalcValue() : 0;
    }

    void Count()
    {
        Unit* caster = GetCaster();
        _pct = 0;
        if (!caster->HasAura(WcmeSniperEnchant))
            return;
        if (caster->HasAuraType(SPELL_AURA_MOD_STEALTH))
            _pct += Amount(WcmeSniperStealth, EFFECT_2);
        for (uint32 training = WcmeSniperTraining; training <= WcmeSniperTrainingCapstone; ++training)
            if (AuraEffect const* effect = caster->GetAuraEffect(training, EFFECT_0))
                _pct += effect->GetAmount();
        if (caster->HasAura(WcmeSniperHoneIn))
        {
            _pct += Amount(WcmeSniperHoneInDamage, EFFECT_0);
            caster->RemoveAurasDueToSpell(WcmeSniperHoneIn);
        }
    }

    void Raise()
    {
        if (_pct)
            SetHitDamage(AddPct(GetHitDamage(), _pct));
    }

    static int32 AddPct(int32 damage, int32 pct)
    {
        return damage + int32(CalculatePct(int64(damage), pct));
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_syndicate_sniper_hit::Count);
        OnHit += SpellHitFn(spell_wcme_syndicate_sniper_hit::Raise);
    }
};

// Loa's Assault (852449): a hit of the ability (277550) drops a Shard of Gonk near you for 15 sec. Walking over it
// gives 10 rage, a little speed (902159) and Echo of Windreaver (277553); every third one makes the next Slam free.
class spell_wcme_loas_assault : public AuraScript
{
    PrepareAuraScript(spell_wcme_loas_assault);

    static constexpr uint32 LOAS_ASSAULT = 277551;
    static constexpr uint32 GONK_SPEED = 902159;
    static constexpr uint32 GONK_VISUAL = 902156;
    static constexpr uint32 ECHO = 277553;
    static constexpr uint32 FREE_SLAM = 902146;

    uint8 _picked = 0;
    std::vector<WcmeGonkShard> _shards;

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 250;
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(FREE_SLAM);
    }

    void HandleTick(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        TimePoint const now = GameTime::Now();
        uint8 reached = 0;
        std::erase_if(_shards, [&](WcmeGonkShard const& shard)
        {
            if (now >= shard.until || shard.map != owner->GetMapId())
                return true;
            if (!owner->IsAlive() || owner->GetExactDist2d(&shard.spot) > 2.0f)
                return false;
            ++reached;
            return true;
        });
        for (; reached; --reached)
        {
            owner->CastSpell(owner, GONK_SPEED, true);
            WcmeAddStackOn(owner, owner, ECHO);
            if (++_picked >= 3)
            {
                _picked = 0;
                owner->CastSpell(owner, FREE_SLAM, true);
            }
        }
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetSpellInfo() && eventInfo.GetSpellInfo()->Id == LOAS_ASSAULT && WcmeDealtDamage(eventInfo);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Position spot = owner->GetPosition();
        owner->MovePositionToFirstCollision(spot, frand(4.0f, 7.0f), frand(0.0f, 2.0f * float(M_PI)));
        _shards.push_back({ owner->GetMapId(), spot, GameTime::Now() + 15s });
        if (SpellInfo const* visual = sSpellMgr->GetSpellInfo(GONK_VISUAL))
        {
            SpellCastTargets targets;
            targets.SetDst(spot);
            owner->CastSpell(targets, visual, nullptr, TRIGGERED_FULL_MASK);
        }
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_loas_assault::CalcPeriod, EFFECT_0,
            SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_loas_assault::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_loas_assault::HandleTick, EFFECT_0, SPELL_AURA_DUMMY);
        DoCheckProc += AuraCheckProcFn(spell_wcme_loas_assault::CheckProc);
        OnProc += AuraProcFn(spell_wcme_loas_assault::HandleProc);
    }
};

// Paratrooper (956445): a Hunter shot that hits a monster takes 10.5 sec off Disengage and Paratrooper, at most once a
// second. Paratrooper opens the Combat Parachute (944795) until you land, which gives Automatic Fire (956447). Under
// the parachute a shot cast on a monster spots it (944797); a spotted target draws Orbital Arrows (997027).
class spell_wcme_paratrooper : public AuraScript
{
    PrepareAuraScript(spell_wcme_paratrooper);

    static constexpr uint32 PARACHUTE = 944795;
    static constexpr uint32 SPOTTED = 944797;
    static constexpr uint32 ORBITAL_ARROWS = 997027;
    static constexpr uint32 AUTOMATIC_FIRE = 956447;
    static constexpr int32 COOLDOWN_CUT = 10500;

    TimePoint _nextCut;
    TimePoint _opened;
    TimePoint _nextSpot;

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 200;
    }

    void HandleTick(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        if (!owner->HasAura(PARACHUTE) || GameTime::Now() < _opened + 1s ||
            owner->HasUnitMovementFlag(MOVEMENTFLAG_FALLING | MOVEMENTFLAG_FALLING_FAR))
            return;
        owner->RemoveAurasDueToSpell(PARACHUTE);
        if (owner->IsAlive())
            owner->CastSpell(owner, AUTOMATIC_FIRE, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(PARACHUTE);
    }

    static bool Launches(SpellInfo const* spell)
    {
        return WcmeNamed(spell, "Paratrooper") && spell->HasEffect(SPELL_EFFECT_LEAP_BACK);
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            return Launches(spell);
        return WcmeIsHunterShot(spell) && spell->Id != ORBITAL_ARROWS && WcmeDealtDamage(eventInfo) &&
            WcmeIsMonster(eventInfo.GetActionTarget());
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            _opened = GameTime::Now();
            owner->CastSpell(owner, PARACHUTE, true);
            return;
        }
        if (GameTime::Now() >= _nextCut)
        {
            _nextCut = GameTime::Now() + 1s;
            WcmeCutCooldownByName(owner, "Disengage", COOLDOWN_CUT);
            WcmeCutCooldownByName(owner, "Paratrooper", COOLDOWN_CUT);
        }
        if (!owner->HasAura(PARACHUTE) || GameTime::Now() < _nextSpot)
            return;
        _nextSpot = GameTime::Now() + 500ms;
        Unit* target = eventInfo.GetActionTarget();
        bool const spotted = target->HasAura(SPOTTED, owner->GetGUID());
        owner->CastSpell(target, SPOTTED, true);
        if (spotted)
            owner->CastSpell(target, ORBITAL_ARROWS, true);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_paratrooper::CalcPeriod, EFFECT_1,
            SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_paratrooper::HandleTick, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_paratrooper::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        DoCheckProc += AuraCheckProcFn(spell_wcme_paratrooper::CheckProc);
        OnProc += AuraProcFn(spell_wcme_paratrooper::HandleProc);
    }
};

// Orbital Arrows (997027): the parachute adds its third value (50%) to their damage.
class spell_wcme_orbital_arrows : public SpellScript
{
    PrepareSpellScript(spell_wcme_orbital_arrows);

    void Raise()
    {
        if (AuraEffect const* parachute = GetCaster()->GetAuraEffect(944795, EFFECT_2))
            SetHitDamage(GetHitDamage() + int32(CalculatePct(int64(GetHitDamage()), parachute->GetAmount())));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_orbital_arrows::Raise);
    }
};

// Battle Fervor (84459): teaches Battle Charge (983854, wcme_enchant_swap). A hit of either one gives Battle Fervor
// (84461), at most every 6 sec, crushes the enemies near the target (983855) and, with Improved Victory Rush, readies
// Victory Rush. Physical melee abilities on a crushed target take 3 sec off Battle Charge, at most every 3 sec.
class spell_wcme_battle_fervor : public AuraScript
{
    PrepareAuraScript(spell_wcme_battle_fervor);

    static constexpr uint32 FERVOR = 84461;
    static constexpr uint32 CRUSHING_IMPACT = 983855;
    static constexpr uint32 VICTORIOUS = 32216;

    TimePoint _nextFervor;
    TimePoint _nextCut;

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(FERVOR);
    }

    static bool IsCharge(SpellInfo const* spell)
    {
        return spell && spell->SpellFamilyName == SPELLFAMILY_WARRIOR && spell->HasEffect(SPELL_EFFECT_CHARGE) &&
            WcmeNamedAny(spell, { "Charge", "Battle Charge" });
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!target || !spell || target == GetTarget())
            return false;
        if (IsCharge(spell))
            return true;
        return WcmeDealtDamage(eventInfo) && (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_NORMAL) &&
            spell->DmgClass == SPELL_DAMAGE_CLASS_MELEE && !WcmeNamed(spell, "Battle Charge") &&
            target->HasAura(CRUSHING_IMPACT, GetTarget()->GetGUID());
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        TimePoint const now = GameTime::Now();
        if (!IsCharge(eventInfo.GetSpellInfo()))
        {
            if (now < _nextCut)
                return;
            _nextCut = now + 3s;
            WcmeCutCooldownByName(owner, "Battle Charge", 3000);
            return;
        }
        owner->CastSpell(eventInfo.GetActionTarget(), CRUSHING_IMPACT, true);
        if (WcmeKnowsPassive(owner, "Improved Victory Rush", SPELLFAMILY_WARRIOR))
            owner->CastSpell(owner, VICTORIOUS, true);
        if (now < _nextFervor)
            return;
        _nextFervor = now + 6s;
        owner->CastSpell(owner, FERVOR, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_battle_fervor::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        DoCheckProc += AuraCheckProcFn(spell_wcme_battle_fervor::CheckProc);
        OnProc += AuraProcFn(spell_wcme_battle_fervor::HandleProc);
    }
};

// Crushing Impact (983855): players take 5 points less from Warrior abilities and 40 less from Victory Rush (301094).
class spell_wcme_crushing_impact : public AuraScript
{
    PrepareAuraScript(spell_wcme_crushing_impact);

    template <int32 Less>
    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        if (GetUnitOwner()->IsControlledByPlayer())
            amount -= Less;
    }

    void NoAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        amount = 0;
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_crushing_impact::CalcAmount<5>, EFFECT_0,
            SPELL_AURA_MOD_DAMAGE_FROM_CASTER);
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_crushing_impact::CalcAmount<40>, EFFECT_1,
            SPELL_AURA_MOD_DAMAGE_FROM_CASTER);
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_crushing_impact::NoAmount, EFFECT_2,
            SPELL_AURA_MOD_DAMAGE_FROM_CASTER);
    }
};

// Tidecaller (954074): Healing Rain leaves Tidecaller's Boon (954075) on those it heals, a Rejuvenation gives a charge
// of Tidal Waves if you have the talent, and Nature heals over time have a chance to bring Healing Rain back 1 sec
// sooner. No record of that chance; 20% is assumed.
class spell_wcme_tidecaller : public AuraScript
{
    PrepareAuraScript(spell_wcme_tidecaller);

    static constexpr uint32 BOON = 954075;
    static constexpr int32 CHANCE = 20;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            return WcmeNamed(spell, "Rejuvenation") && spell->SpellFamilyName == SPELLFAMILY_DRUID;
        HealInfo const* heal = eventInfo.GetHealInfo();
        return heal && heal->GetHeal() && (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_NATURE) &&
            eventInfo.GetActionTarget();
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            if (uint32 const tide = WcmeBuffOfPassive(owner, "Tidal Waves", SPELLFAMILY_SHAMAN))
                WcmeAddStackOn(owner, owner, tide);
            return;
        }
        if (WcmeNamed(eventInfo.GetSpellInfo(), "Healing Rain"))
            WcmeAddStackOn(owner, eventInfo.GetActionTarget(), BOON);
        else if ((eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK) && roll_chance_i(CHANCE))
            WcmeCutCooldownByName(owner, "Healing Rain", 1000);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_tidecaller::CheckProc);
        OnProc += AuraProcFn(spell_wcme_tidecaller::HandleProc);
    }
};

class wcme_i3_heals : public UnitScript
{
public:
    wcme_i3_heals() : UnitScript("wcme_i3_heals", true, { UNITHOOK_MODIFY_HEAL_RECEIVED }) { }

    void ModifyHealReceived(Unit* target, Unit* healer, uint32& heal, SpellInfo const* spellInfo) override
    {
        if (!target || !healer || !heal || !spellInfo || !(spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_NATURE) ||
            WcmeLastHealTick.amount != &heal || WcmeLastHealTick.spell != spellInfo)
            return;
        WcmeHealParties(target, healer, heal, spellInfo);
        if (AuraEffect const* boon = target->GetAuraEffect(954075, EFFECT_2, healer->GetGUID()))
            heal += CalculatePct(heal, boon->GetAmount());
    }
};

// Consumed by Fire (414080): Immolate gives Backdraft if you have the talent. A direct Pyroblast hit renews your
// Corruption on the target and gives Soul Fire 10% more critical chance (301076). Backdraft and Molten Core are 20%
// stronger, and each Soul Fire has an 18% chance to keep their charges for 8 sec (414084).
class spell_wcme_consumed_by_fire : public AuraScript
{
    PrepareAuraScript(spell_wcme_consumed_by_fire);

    static constexpr uint32 SOUL_FIRE_CRIT = 301076;
    static constexpr uint32 KEEP_CHARGES = 414084;
    static constexpr int32 KEEP_CHANCE = 18;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            return spell->SpellFamilyName == SPELLFAMILY_WARLOCK && WcmeNamedAny(spell, { "Immolate", "Soul Fire" });
        return WcmeNamed(spell, "Pyroblast") && WcmeDealtDamage(eventInfo) && eventInfo.GetActionTarget() &&
            !(eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            if (WcmeNamed(spell, "Soul Fire"))
            {
                if (roll_chance_i(KEEP_CHANCE))
                    owner->CastSpell(owner, KEEP_CHARGES, true);
            }
            else if (uint32 const backdraft = WcmeBuffOfPassive(owner, "Backdraft", SPELLFAMILY_WARLOCK))
                owner->CastSpell(owner, backdraft, true);
            return;
        }
        WcmeExtendOwn(eventInfo.GetActionTarget(), owner, { "Corruption", "Jadefire Corruption" }, 0, true);
        owner->CastSpell(owner, SOUL_FIRE_CRIT, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_consumed_by_fire::CheckProc);
        OnProc += AuraProcFn(spell_wcme_consumed_by_fire::HandleProc);
    }
};

// Backdraft and Molten Core buffs: 20% stronger with Consumed by Fire.
class spell_wcme_consumed_by_fire_potency : public AuraScript
{
    PrepareAuraScript(spell_wcme_consumed_by_fire_potency);

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        Unit* owner = GetUnitOwner();
        if (AuraEffect const* enchant = owner ? owner->GetAuraEffect(414080, EFFECT_0) : nullptr)
            amount += CalculatePct(amount, enchant->GetAmount());
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_consumed_by_fire_potency::CalcAmount, EFFECT_ALL,
            SPELL_AURA_ANY);
    }
};

// Twilight Paragon (1572527): Shadow Word: Death uses up Paragon of Light (1572528): one Twilight Torment (1572532),
// 50% stronger for each stack, and Paragon of Darkness (1572531) for 1 sec per stack. In darkness Mind Flay, Mind Sear
// and Shadow Word: Pain damage adds a Twilight Torment and makes your Shadow Word: Pain last 3 sec longer.
class spell_wcme_dark_paragon : public AuraScript
{
    PrepareAuraScript(spell_wcme_dark_paragon);

    TimePoint _nextSear;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!target || !spell || target == GetTarget() || !WcmeDealtDamage(eventInfo))
            return false;
        if (WcmeNamed(spell, "Shadow Word: Death"))
            return GetTarget()->HasAura(WcmeDarkParagonLight);
        if (!GetTarget()->HasAura(WcmeDarkParagonDarkness))
            return false;
        if (WcmeNamed(spell, "Mind Sear"))
            return GameTime::Now() >= _nextSear;
        return WcmeNamedAny(spell, { "Mind Flay", "Shadow Word: Pain" });
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        if (WcmeNamed(eventInfo.GetSpellInfo(), "Shadow Word: Death"))
        {
            Aura* light = owner->GetAura(WcmeDarkParagonLight);
            uint8 const stacks = light->GetStackAmount();
            SpellInfo const* info = light->GetSpellInfo();
            WcmeTormentPct = info->Effects[EFFECT_2].CalcValue() * stacks;
            owner->RemoveAurasDueToSpell(WcmeDarkParagonLight);
            owner->CastSpell(target, WcmeDarkParagonTorment, true);
            WcmeTormentPct = 0;
            owner->CastSpell(owner, WcmeDarkParagonDarkness, true);
            if (Aura* darkness = owner->GetAura(WcmeDarkParagonDarkness))
            {
                darkness->SetMaxDuration(int32(stacks) * IN_MILLISECONDS);
                darkness->SetDuration(int32(stacks) * IN_MILLISECONDS);
            }
            return;
        }
        if (WcmeNamed(eventInfo.GetSpellInfo(), "Mind Sear"))
            _nextSear = GameTime::Now() + 800ms;
        owner->CastSpell(target, WcmeDarkParagonTorment, true);
        WcmeExtendOwn(target, owner, { "Shadow Word: Pain" }, 3000, false);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_dark_paragon::CheckProc);
        OnProc += AuraProcFn(spell_wcme_dark_paragon::HandleProc);
    }
};

// 32409 - Shadow Word: Death on yourself: 10% less for each Paragon of Light it has just used up. Paragon of Darkness
// lasts 1 sec per stack, so its full time tells how many there were.
class spell_wcme_dark_paragon_backlash : public AuraScript
{
    PrepareAuraScript(spell_wcme_dark_paragon_backlash);

    static constexpr int32 LESS = 10;

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        Unit* owner = GetUnitOwner();
        if (!owner)
            return;
        int32 stacks = 0;
        if (Aura const* light = owner->GetAura(WcmeDarkParagonLight))
            stacks = light->GetStackAmount();
        else if (Aura const* darkness = owner->GetAura(WcmeDarkParagonDarkness);
            darkness && darkness->GetDuration() == darkness->GetMaxDuration())
            stacks = darkness->GetMaxDuration() / IN_MILLISECONDS;
        amount -= CalculatePct(amount, LESS * stacks);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_dark_paragon_backlash::CalcAmount, EFFECT_0,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};

class spell_wcme_dark_paragon_torment : public SpellScript
{
    PrepareSpellScript(spell_wcme_dark_paragon_torment);

    void Raise()
    {
        SetHitDamage(GetHitDamage() + int32(CalculatePct(int64(GetHitDamage()), WcmeTormentPct)));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_dark_paragon_torment::Raise);
    }
};

// Seething Flames (84515): a cast of Arcane Shot also fires a Flame Shot (985230), and Arcane Shot and Explosive Shot
// give Chimeric Fire (985232). A Chimera Shot uses it up; at 4 stacks it also finishes the cooldown of Arcane Shot and
// Explosive Shot and deals all the damage your Explosive Shot did to that target in the last 12 sec again. Against
// players a stack adds 10% to Chimera Shot instead of 25%.
class spell_wcme_chimeric_fire : public AuraScript
{
    PrepareAuraScript(spell_wcme_chimeric_fire);

    static constexpr uint32 CHIMERIC_FIRE = 985232;
    static constexpr uint32 FLAME_SHOT = 985230;
    static constexpr Seconds MEMORY = 12s;

    struct Burn { ObjectGuid target; TimePoint at; uint32 amount; };
    std::deque<Burn> _burns;
    ObjectGuid _shotAt;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell || spell->SpellFamilyName != SPELLFAMILY_HUNTER || spell->Id == FLAME_SHOT)
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            return WcmeNamedAny(spell, { "Arcane Shot", "Explosive Shot" }) && eventInfo.GetProcSpell();
        return WcmeDealtDamage(eventInfo) && eventInfo.GetActionTarget() &&
            WcmeNamedAny(spell, { "Explosive Shot", "Chimera Shot" });
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            Unit* target = eventInfo.GetProcSpell()->m_targets.GetUnitTarget();
            if (WcmeNamed(spell, "Explosive Shot"))
                _shotAt = target ? target->GetGUID() : ObjectGuid::Empty;
            else if (target)
                owner->CastSpell(target, FLAME_SHOT, true);
            WcmeAddStackOn(owner, owner, CHIMERIC_FIRE);
            return;
        }
        Unit* target = eventInfo.GetActionTarget();
        TimePoint const now = GameTime::Now();
        while (!_burns.empty() && _burns.front().at + MEMORY < now)
            _burns.pop_front();
        if (WcmeNamed(spell, "Explosive Shot"))
        {
            if (target->GetGUID() == _shotAt)
                _burns.push_back({ _shotAt, now, eventInfo.GetDamageInfo()->GetDamage() });
            return;
        }
        Aura const* fire = owner->GetAura(CHIMERIC_FIRE);
        if (!fire)
            return;
        uint8 const stacks = fire->GetStackAmount();
        bool const full = stacks >= fire->GetSpellInfo()->StackAmount;
        int32 const pct = fire->GetSpellInfo()->Effects[EFFECT_0].CalcValue() * stacks;
        owner->RemoveAurasDueToSpell(CHIMERIC_FIRE);
        if (!full)
            return;
        WcmeCutCooldownByName(owner, "Arcane Shot", HOUR * IN_MILLISECONDS);
        WcmeCutCooldownByName(owner, "Explosive Shot", HOUR * IN_MILLISECONDS);
        int64 burned = 0;
        for (Burn const& burn : _burns)
            if (burn.target == target->GetGUID())
                burned += burn.amount;
        std::erase_if(_burns, [target](Burn const& burn) { return burn.target == target->GetGUID(); });
        if (SpellInfo const* ember = sSpellMgr->GetSpellInfo(FLAME_SHOT))
            WcmeExtraDamage(owner, target, ember, CalculatePct(burned, pct));
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_chimeric_fire::CheckProc);
        OnProc += AuraProcFn(spell_wcme_chimeric_fire::HandleProc);
    }
};

class spell_wcme_chimeric_fire_shot : public SpellScript
{
    PrepareSpellScript(spell_wcme_chimeric_fire_shot);

    uint8 _stacks = 0;      // while the shot is fired; the hit is dealt when it lands

    void Count(SpellEffIndex /*effIndex*/)
    {
        if (Aura const* fire = GetCaster()->GetAura(985232))
            _stacks = fire->GetStackAmount();
    }

    void LessOnPlayers()
    {
        if (_stacks && GetHitUnit() && GetHitUnit()->IsControlledByPlayer())
            SetHitDamage(int32(int64(GetHitDamage()) * (100 + 10 * _stacks) / (100 + 25 * _stacks)));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_chimeric_fire_shot::Count, EFFECT_2,
            SPELL_EFFECT_WEAPON_PERCENT_DAMAGE);
        OnHit += SpellHitFn(spell_wcme_chimeric_fire_shot::LessOnPlayers);
    }
};

// Arcane Shot, every rank: with Seething Flames 30% less damage to players if Intellect is your primary stat, 20% less
// if Agility is (84866 and 84865 are the paths you choose).
class spell_wcme_seething_arcane_shot : public SpellScript
{
    PrepareSpellScript(spell_wcme_seething_arcane_shot);

    void LessOnPlayers()
    {
        Unit* caster = GetCaster();
        if (!caster->HasAura(84515) || !GetHitUnit() || !GetHitUnit()->IsControlledByPlayer())
            return;
        int32 const less = caster->HasSpell(84866) ? 30 : (caster->HasSpell(84865) ? 20 : 0);
        SetHitDamage(GetHitDamage() - CalculatePct(GetHitDamage(), less));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_seething_arcane_shot::LessOnPlayers);
    }
};

// 1569556, 1569560-1569565 - Frost Bomb: goes off after 4 sec on a player (sql/enchants/523 and 524)
class spell_wcme_frost_bomb_on_player : public AuraScript
{
    PrepareAuraScript(spell_wcme_frost_bomb_on_player);

    static constexpr int32 PLAYER_MS = 4000;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTarget()->IsPlayer() || GetDuration() <= PLAYER_MS)
            return;
        SetMaxDuration(PLAYER_MS);
        SetDuration(PLAYER_MS);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_frost_bomb_on_player::HandleApply, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_razor_claws_wounds);
    RegisterSpellScript(spell_wcme_sniper_training_gained);
    RegisterSpellScript(spell_wcme_syndicate_sniper);
    RegisterSpellScript(spell_wcme_syndicate_sniper_hit);
    RegisterSpellScript(spell_wcme_loas_assault);
    RegisterSpellScript(spell_wcme_paratrooper);
    RegisterSpellScript(spell_wcme_orbital_arrows);
    RegisterSpellScript(spell_wcme_battle_fervor);
    RegisterSpellScript(spell_wcme_crushing_impact);
    RegisterSpellScript(spell_wcme_tidecaller);
    RegisterSpellScript(spell_wcme_consumed_by_fire);
    RegisterSpellScript(spell_wcme_consumed_by_fire_potency);
    RegisterSpellScript(spell_wcme_dark_paragon);
    RegisterSpellScript(spell_wcme_dark_paragon_backlash);
    RegisterSpellScript(spell_wcme_dark_paragon_torment);
    RegisterSpellScript(spell_wcme_chimeric_fire);
    RegisterSpellScript(spell_wcme_chimeric_fire_shot);
    RegisterSpellScript(spell_wcme_seething_arcane_shot);
    RegisterSpellScript(spell_wcme_frost_bomb_on_player);
    new wcme_i3_heals();
'@ 'the script list'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $file @'
static constexpr std::array<uint32, 2> BloodyClaws = { 273705, 1572419 };
'@ @'
// 1195003 carries the share of Razor Claws (977817, patch I3).
static constexpr std::array<uint32, 3> BloodyClaws = { 273705, 1572419, 1195003 };
'@ 'the Bloody Claws list'

Edit-Core $file @'
        return !GetTarget()->HasAura(277151) &&
'@ @'
        // The Legendary Consumed by Fire's buff (414084) keeps both (patch I3).
        return !GetTarget()->HasAura(277151) && !GetTarget()->HasAura(414084) &&
'@ 'Gul''dan''s Chosen''s kept charges'

$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
Edit-Core $file @'
        // Living Lightning (86441-86448, patch I2)
'@ @'
        // Twilight Torment (1572532, patch I3): a script lengthens every version of Shadow Word: Pain instead.
        ApplySpellFix({ 1572532 }, [](SpellInfo* spellInfo) { spellInfo->Effects[EFFECT_1].Effect = 0; });
        // Gul'dan's Chosen (414084) lowers Soul Fire against players only; Echo of Windreaver (277553) gives 10% there.
        ApplySpellFix({ 414084 }, [](SpellInfo* spellInfo) { spellInfo->Effects[EFFECT_1].MiscValue = 36; });
        ApplySpellFix({ 277553 }, [](SpellInfo* spellInfo) { spellInfo->Effects[EFFECT_1].BasePoints = -21; });
        // Paratrooper, all three versions (patch I3): the aura that rules them out, Blazing Wings, was cast on the
        // hunter as if it were a lockout: a minute of flight and speed, and no second leap while it lasted.
        ApplySpellFix({ 272136, 985433, 1569955 }, [](SpellInfo* spellInfo) { spellInfo->ExcludeCasterAuraSpell = 0; });
        // Living Lightning (86441-86448, patch I2)
'@ 'the Living Lightning corrections'
