# Enchants that need scripts of their own, and single repairs (26 Dec 2026): Knight of the Eclipse, Wind Rager,
# Thunder Slam, Thermal Void, Dawn of the Second Day, Curse of Arugal, Ice Barrage, Ice Lash, Cryotherapist, Wave of
# Despair, Seed of Life, Flow of Life, Ragefire Nova, Fire Watch, Holy Ascension's seals, Elemental Lord against
# players and Ragefire Cleave. The data is in sql/enchants/521-scripted-enchants.sql, which also binds the scripts. No
# setting. Run by the build from the workspace root, after I0. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: enchants that need scripts of their own"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
'@ @'
// Wildcard (patch I1): enchants that need scripts of their own.
// Knight of the Eclipse (978226): its Solar Strike burns the target (20% per combo point) and, while Knightfall is on,
// calls a star down on every enemy within 8 yards for each combo point, one every 0.6 sec.
class spell_wcme_knight_solar_strike : public SpellScript
{
    PrepareSpellScript(spell_wcme_knight_solar_strike);

    static constexpr uint32 SOLAR_BURN = 978623;
    static constexpr uint32 KNIGHTFALL = 979023;
    static constexpr float RANGE = 8.0f;
    static constexpr std::array<uint32, 6> STARS = { 50288, 50393, 50394, 53191, 53194, 53195 };

    uint8 _points = 0;

    void Count()
    {
        _points = GetCaster()->GetComboPoints();
    }

    void Hit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!target || !_points || GetHitDamage() <= 0)
            return;
        if (roll_chance_i(20 * _points))
            caster->CastSpell(target, SOLAR_BURN, true);
        if (!caster->HasAura(KNIGHTFALL))
            return;
        for (uint8 star = 0; star < _points; ++star)
            caster->m_Events.AddEventAtOffset([caster]()
            {
                std::list<Unit*> enemies;
                Acore::AnyUnfriendlyUnitInObjectRangeCheck check(caster, caster, RANGE);
                Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(caster, enemies, check);
                Cell::VisitObjects(caster, searcher, RANGE);
                for (Unit* enemy : enemies)
                    if (caster->IsValidAttackTarget(enemy) && (enemy->IsInCombatWith(caster) ||
                        enemy == caster->GetVictim()) && caster->IsWithinLOSInMap(enemy))
                        caster->CastSpell(enemy, WcmeRankFor(caster, STARS), true);
            }, Milliseconds(600 * star));
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_knight_solar_strike::Count);
        AfterHit += SpellHitFn(spell_wcme_knight_solar_strike::Hit);
    }
};

// Knightfall's stars hit every enemy themselves, so they do not splash as Starfall's do.
class spell_wcme_knightfall_star : public SpellScript
{
    PrepareSpellScript(spell_wcme_knightfall_star);

    void NoSplash(SpellEffIndex effIndex)
    {
        if (GetCaster()->HasAura(979023))
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_knightfall_star::NoSplash, EFFECT_1,
            SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// Wind Rager (978232): ten Rising Winds (978938) become a Rampant Tornado.
class spell_wcme_rising_winds : public AuraScript
{
    PrepareAuraScript(spell_wcme_rising_winds);

    void Count(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetStackAmount() < 10)
            return;
        Unit* owner = GetTarget();
        Remove();
        owner->CastSpell(owner, 978939, true);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_rising_winds::Count, EFFECT_1, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

// Doom Winds (983974): 10% instead of 20% with Titan's Grip.
class spell_wcme_doom_winds : public AuraScript
{
    PrepareAuraScript(spell_wcme_doom_winds);

    void Halve(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        if (GetUnitOwner()->HasAura(49152))
            amount = 10;
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_doom_winds::Halve, EFFECT_0, SPELL_AURA_ANY);
    }
};

// Abilities shown only while their buff is up: Storm Blade (978822) turns Slam into Thunder Slam and Stormstrike into
// Lightning Blade; Crack of Dawn (983955) turns Light of Dawn into Dawn of the Second Day.
class spell_wcme_storm_blade : public AuraScript
{
    PrepareAuraScript(spell_wcme_storm_blade);

    void Show(bool active)
    {
        Unit* owner = GetTarget();
        if (GetId() == 978822)
        {
            WcmeSyncSwap(owner, "Slam", SPELLFAMILY_WARRIOR, 978826, active);
            WcmeSyncSwap(owner, "Stormstrike", SPELLFAMILY_SHAMAN, 978823, active);
            // Wind Rager (978232) gets its Wind Strike back.
            if (!active && owner->HasAura(978232))
                WcmeSyncSwap(owner, "Stormstrike", SPELLFAMILY_SHAMAN, 978945, true);
        }
        else
            WcmeSyncSwap(owner, "Light of Dawn", SPELLFAMILY_PALADIN, 983952, active);
    }

    void Applied(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/) { Show(true); }
    void Removed(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/) { Show(false); }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_storm_blade::Applied, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_storm_blade::Removed, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// What these abilities use up and bring back once cast.
class spell_wcme_uses_buff : public SpellScript
{
    PrepareSpellScript(spell_wcme_uses_buff);

    static constexpr uint32 STORM_BLADE = 978822;
    static constexpr uint32 CALM_BEFORE_THE_STORM = 983986;
    static constexpr uint32 ARCTIC_BULWARK = 984112;
    static constexpr uint32 CRACK_OF_DAWN = 983955;
    static constexpr uint32 AVENGING_WRATH = 31884;

    void FrostBlast(Player* player)
    {
        WcmeCutCooldownByName(player, "Ice Barrier", 4 * IN_MILLISECONDS);
        uint8 fingers = 0;
        for (uint32 id : { 44544, 1144544, 74396, 1174396, 271943, 997633 })
            if (Aura const* aura = player->GetAura(id))
            {
                fingers = std::max<uint8>({ fingers, aura->GetCharges(), aura->GetStackAmount() });
                player->RemoveAurasDueToSpell(id);
            }
        if (!fingers || player->HasSpellCooldown(ARCTIC_BULWARK))
            return;
        player->AddSpellCooldown(ARCTIC_BULWARK, 0, 12 * IN_MILLISECONDS);
        player->CastSpell(player, ARCTIC_BULWARK, true);
        if (Aura* bulwark = player->GetAura(ARCTIC_BULWARK))
            bulwark->SetStackAmount(fingers);
    }

    void SecondDay(Player* player)
    {
        player->RemoveAurasDueToSpell(CRACK_OF_DAWN);
        if (!WcmeKnownByName(player, "Avenging Wrath", SPELLFAMILY_PALADIN))
            return;
        Aura* wrath = player->GetAura(AVENGING_WRATH);
        if (!wrath)
            wrath = player->AddAura(AVENGING_WRATH, player);
        else if (wrath->GetDuration() >= 6 * IN_MILLISECONDS)
            return;
        if (wrath)
            wrath->SetDuration(6 * IN_MILLISECONDS);
    }

    void Use()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;
        if (WcmeNamedAny(GetSpellInfo(), { "Thunder Slam", "Lightning Blade" }))
        {
            WcmeCutCooldownByName(player, "Thunder Clap", 2 * IN_MILLISECONDS);
            if (Aura* blade = player->GetAura(STORM_BLADE))
                blade->ModStackAmount(-1);
        }
        else if (WcmeNamed(GetSpellInfo(), "Hurricane Strike"))
            player->RemoveAurasDueToSpell(CALM_BEFORE_THE_STORM);
        else if (WcmeNamed(GetSpellInfo(), "Frost Blast"))
            FrostBlast(player);
        else
            SecondDay(player);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_uses_buff::Use);
    }
};

// Dawn of the Second Day (983950): Infusion of Light used up gives Second Sunrise; Light of Dawn turns it into Crack of
// Dawn, 25% per stack.
class spell_wcme_second_sunrise_gain : public AuraScript
{
    PrepareAuraScript(spell_wcme_second_sunrise_gain);

    void Used(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEFAULT && GetTarget()->HasAura(983950))
            GetTarget()->CastSpell(GetTarget(), 983951, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_second_sunrise_gain::Used, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_second_sunrise : public AuraScript
{
    PrepareAuraScript(spell_wcme_second_sunrise);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetSpellInfo() && WcmeNamed(eventInfo.GetSpellInfo(), "Light of Dawn") &&
            roll_chance_i(25 * GetStackAmount());
    }

    void Dawn(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Remove();
        owner->CastSpell(owner, 983955, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_second_sunrise::CheckProc);
        OnProc += AuraProcFn(spell_wcme_second_sunrise::Dawn);
    }
};

// Fingers of Frost: Frost Blast and its explosions use it up and never bring it.
class spell_wcme_fingers_not_from_frost_blast : public AuraScript
{
    PrepareAuraScript(spell_wcme_fingers_not_from_frost_blast);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return !WcmeNamedAny(eventInfo.GetSpellInfo(), { "Frost Blast", "Arctic Explosion", "Echoing Frost" });
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_fingers_not_from_frost_blast::CheckProc);
    }
};

// Curse of Arugal (982806): using up three Goldrinn's Focus (982810) with Worgen Instinct gives Shadowfang.
class spell_wcme_goldrinns_focus : public AuraScript
{
    PrepareAuraScript(spell_wcme_goldrinns_focus);

    void Used(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        // A charge used by a spell also counts as "expired"; only the time that is left tells the two apart.
        AuraRemoveMode const mode = GetTargetApplication()->GetRemoveMode();
        bool const used = mode == AURA_REMOVE_BY_DEFAULT || (mode == AURA_REMOVE_BY_EXPIRE && GetDuration() > 0);
        if (used && GetStackAmount() >= 3 && owner->HasAura(982813))
            owner->CastSpell(owner, 984421, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_goldrinns_focus::Used, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Ice Barrage (965294): Brain Freeze also readies Frostflame Shock (990180), and both are used up together.
constexpr std::array<uint32, 3> WCME_BRAIN_FREEZE_BUFFS = { 57761, 1157761, 1257761 };
constexpr uint32 WCME_FROSTFLAME_READY = 990180;

class spell_wcme_frostflame_ready : public AuraScript
{
    PrepareAuraScript(spell_wcme_frostflame_ready);

    void Applied(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        if (owner->HasAura(965294))
            owner->CastSpell(owner, WCME_FROSTFLAME_READY, true);
    }

    void Removed(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEFAULT)
            GetTarget()->RemoveAurasDueToSpell(WCME_FROSTFLAME_READY);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_frostflame_ready::Applied, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_frostflame_ready::Removed, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_frostflame_used : public AuraScript
{
    PrepareAuraScript(spell_wcme_frostflame_used);

    void Removed(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEFAULT)
            for (uint32 buff : WCME_BRAIN_FREEZE_BUFFS)
                GetTarget()->RemoveAurasDueToSpell(buff);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_frostflame_used::Removed, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// The fifth Icicle brings Brain Freeze, for those who have the talent.
class spell_wcme_fifth_icicle : public AuraScript
{
    PrepareAuraScript(spell_wcme_fifth_icicle);

    void Applied(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        if (WcmeHasAnyAura(owner, { 44546, 44548, 44549, 1144546, 1144548, 1144549, 1244546, 1244548,
            1244549 }))
            owner->CastSpell(owner, WCME_BRAIN_FREEZE_BUFFS[0], true);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_fifth_icicle::Applied, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Ice Lash (977764): stronger with Frostbrand on the off hand; with Fingers of Frost it always crits and refills it.
class spell_wcme_ice_lash_strike : public SpellScript
{
    PrepareSpellScript(spell_wcme_ice_lash_strike);

    static constexpr uint32 ALWAYS_CRITS = 1194998;
    static constexpr uint32 ICE_CRASH = 860105;
    static constexpr int32 ICE_CRASH_AGAINST_PLAYERS = 20;
    static constexpr std::array<uint32, 4> FINGERS = { 74396, 1174396, 271943, 997633 };

    void Prepare()
    {
        Unit* caster = GetCaster();
        for (uint32 id : FINGERS)
            if (caster->HasAura(id))
            {
                caster->AddAura(ALWAYS_CRITS, caster);
                return;
            }
    }

    void Frostbrand(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (player && spell_wcme_ice_lash::OffhandFrostbrand(player))
            SetHitDamage(GetHitDamage() + CalculatePct(GetHitDamage(), GetEffectValue()));
        if (GetHitUnit() && GetHitUnit()->IsPlayer() && GetCaster()->HasAura(ICE_CRASH))
            SetHitDamage(GetHitDamage() + CalculatePct(GetHitDamage(), ICE_CRASH_AGAINST_PLAYERS));
    }

    void Finish()
    {
        Unit* caster = GetCaster();
        if (!caster->HasAura(ALWAYS_CRITS))
            return;
        caster->RemoveAurasDueToSpell(ALWAYS_CRITS);
        for (uint32 id : FINGERS)
            if (Aura* fingers = caster->GetAura(id))
            {
                if (uint8 const charges = fingers->CalcMaxCharges(caster))
                    fingers->SetCharges(charges);
                else if (uint32 const stacks = fingers->GetSpellInfo()->StackAmount)
                    fingers->SetStackAmount(stacks);
            }
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_ice_lash_strike::Prepare);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_ice_lash_strike::Frostbrand, EFFECT_1, SPELL_EFFECT_DUMMY);
        AfterCast += SpellCastFn(spell_wcme_ice_lash_strike::Finish);
    }
};

// Ice Crash (860105) makes Ice Lash ready again.
class spell_wcme_ice_crash : public AuraScript
{
    PrepareAuraScript(spell_wcme_ice_crash);

    void Applied(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        for (uint32 id : { 860103, 860106, 860107, 860108, 860109, 860110, 860111, 860112 })
            if (player->HasSpellCooldown(id))
                player->RemoveSpellCooldown(id, true);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_ice_crash::Applied, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

// Cryotherapist (86576): Flash Heal, Greater Heal and Prayer of Healing use up to two Spirit Frost (92753), and only
// those two make them faster and cheaper; Icy Penance uses one when it ends.
class spell_wcme_spirit_frost : public AuraScript
{
    PrepareAuraScript(spell_wcme_spirit_frost);

    void TwoAtMost(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        if (GetStackAmount() > 2)
            amount = int32(std::lround(2.0f * float(amount) / float(GetStackAmount())));
    }

    void Use(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        ModStackAmount(-2);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_spirit_frost::TwoAtMost, EFFECT_1, SPELL_AURA_ANY);
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_spirit_frost::TwoAtMost, EFFECT_2, SPELL_AURA_ANY);
        OnProc += AuraProcFn(spell_wcme_spirit_frost::Use);
    }
};

class spell_wcme_icy_penance_end : public AuraScript
{
    PrepareAuraScript(spell_wcme_icy_penance_end);

    void Ended(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            if (Aura* frost = caster->GetAura(92753))
                frost->ModStackAmount(-1);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_icy_penance_end::Ended, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

std::list<Unit*> WcmeFriendsNear(Unit* caster, Unit* center, float radius)
{
    std::list<Unit*> friends;
    Acore::AnyFriendlyUnitInObjectRangeCheck check(center, caster, radius);
    Acore::UnitListSearcher<Acore::AnyFriendlyUnitInObjectRangeCheck> searcher(center, friends, check);
    Cell::VisitObjects(center, searcher, radius);
    friends.remove_if([](Unit* unit) { return !unit->IsAlive(); });
    return friends;
}

// Icy Penance's damage heals the ally who carries your Frozen Light (92752) for a quarter of it.
class spell_wcme_frozen_light : public SpellScript
{
    PrepareSpellScript(spell_wcme_frozen_light);

    static constexpr uint32 FROZEN_LIGHT = 92752;

    void Heal()
    {
        Unit* caster = GetCaster();
        if (GetHitDamage() <= 0 || !caster->HasAura(86576))
            return;
        for (Unit* ally : WcmeFriendsNear(caster, caster, 40.0f))
            if (AuraEffect const* light = ally->GetAuraEffect(FROZEN_LIGHT, EFFECT_0, caster->GetGUID()))
            {
                SpellInfo const* spell = light->GetSpellInfo();
                HealInfo heal(caster, ally, CalculatePct(GetHitDamage(), light->GetAmount()), spell,
                    spell->GetSchoolMask());
                caster->HealBySpell(heal);
            }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_frozen_light::Heal);
    }
};

// Wave of Despair (901048): with five Dreading Despair (901056), the wave leaves Unstable Affliction (Despair) on
// everyone it hits, for those who know Unstable Affliction.
class spell_wcme_wave_of_despair : public SpellScript
{
    PrepareSpellScript(spell_wcme_wave_of_despair);

    static constexpr uint32 DREADING_DESPAIR = 901056;
    static constexpr std::array<uint32, 5> AFFLICTIONS = { 283177, 283178, 283179, 283180, 283188 };

    bool _afflicts = false;

    void Count()
    {
        Player* player = GetCaster()->ToPlayer();
        _afflicts = player && player->GetAuraCount(DREADING_DESPAIR) >= 5 &&
            WcmeKnownByName(player, "Unstable Affliction", SPELLFAMILY_WARLOCK);
    }

    void Afflict()
    {
        if (_afflicts && GetHitUnit() && GetHitUnit()->IsAlive())
            GetCaster()->CastSpell(GetHitUnit(), WcmeRankFor(GetCaster(), AFFLICTIONS), true);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_wave_of_despair::Count);
        AfterHit += SpellHitFn(spell_wcme_wave_of_despair::Afflict);
    }
};

// Seed of Life (965937): Bloom heals the seeded ally who needs it most, then jumps to three more seeded allies at a
// time until no seed is left within 40 yards. Each Seed of Life makes it heal 40% more, and the seeds are used up.
constexpr std::array<uint32, 2> WCME_SEEDS_OF_LIFE = { 273347, 944827 };

uint8 WcmeSeedsOfLife(Unit* unit, ObjectGuid caster)
{
    uint8 seeds = 0;
    for (uint32 id : WCME_SEEDS_OF_LIFE)
        if (Aura const* seed = unit->GetAura(id, caster))
            seeds = std::max(seeds, seed->GetStackAmount());
    return seeds;
}

void WcmeBloom(Unit* caster, Unit* center, size_t targets)
{
    std::list<Unit*> seeded = WcmeFriendsNear(caster, center, 40.0f);
    seeded.remove_if([caster](Unit* unit)
    {
        return !WcmeSeedsOfLife(unit, caster->GetGUID()) || !caster->IsWithinDistInMap(unit, 40.0f);
    });
    seeded.sort([](Unit* first, Unit* second) { return first->GetHealthPct() < second->GetHealthPct(); });
    if (seeded.size() > targets)
        seeded.resize(targets);
    for (Unit* ally : seeded)
        caster->CastSpell(ally, 966753, true);
}

class spell_wcme_bloom : public SpellScript
{
    PrepareSpellScript(spell_wcme_bloom);

    SpellCastResult CheckSeeds()
    {
        for (Unit* ally : WcmeFriendsNear(GetCaster(), GetCaster(), 40.0f))
            if (WcmeSeedsOfLife(ally, GetCaster()->GetGUID()))
                return SPELL_CAST_OK;
        return SPELL_FAILED_BAD_TARGETS;
    }

    void Start()
    {
        WcmeBloom(GetCaster(), GetCaster(), 1);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_bloom::CheckSeeds);
        AfterCast += SpellCastFn(spell_wcme_bloom::Start);
    }
};

class spell_wcme_bloom_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_bloom_heal);

    void Strengthen(SpellEffIndex /*effIndex*/)
    {
        if (Unit* ally = GetHitUnit())
            SetHitHeal(GetHitHeal() + CalculatePct(GetHitHeal(), 40 * WcmeSeedsOfLife(ally, GetCaster()->GetGUID())));
    }

    void Jump()
    {
        Unit* caster = GetCaster();
        Unit* ally = GetHitUnit();
        if (!ally)
            return;
        for (uint32 id : WCME_SEEDS_OF_LIFE)
            ally->RemoveAurasDueToSpell(id, caster->GetGUID());
        ObjectGuid const from = ally->GetGUID();
        caster->m_Events.AddEventAtOffset([caster, from]()
        {
            if (Unit* center = ObjectAccessor::GetUnit(*caster, from))
                WcmeBloom(caster, center, 3);
        }, 500ms);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_bloom_heal::Strengthen, EFFECT_1, SPELL_EFFECT_HEAL);
        AfterHit += SpellHitFn(spell_wcme_bloom_heal::Jump);
    }
};

// Flow of Life (1586133): each heal adds 2 sec to your Rejuvenation, Regrowth and Wild Growth on the ally, never past
// their full length.
class spell_wcme_flow_of_life : public SpellScript
{
    PrepareSpellScript(spell_wcme_flow_of_life);

    void Restore()
    {
        Unit* ally = GetHitUnit();
        if (!ally)
            return;
        for (auto const& [id, application] : ally->GetAppliedAuras())
        {
            Aura* aura = application->GetBase();
            if (aura->GetCasterGUID() == GetCaster()->GetGUID() && aura->GetMaxDuration() > 0 &&
                WcmeNamedAny(aura->GetSpellInfo(), { "Rejuvenation", "Regrowth", "Wild Growth" }))
                aura->SetDuration(std::min(aura->GetMaxDuration(), aura->GetDuration() + 2 * IN_MILLISECONDS));
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_flow_of_life::Restore);
    }
};

// Explosive Charges (978955): when the charge goes off, it also hits the enemies around its target.
class spell_wcme_explosive_charge : public AuraScript
{
    PrepareAuraScript(spell_wcme_explosive_charge);

    void Explode(AuraEffect const* /*aurEff*/)
    {
        Unit* caster = GetCaster();
        if (caster)
            caster->CastSpell(GetTarget(), 274478, true);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_explosive_charge::Explode, EFFECT_0,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};

class spell_wcme_explosive_charge_splash : public SpellScript
{
    PrepareSpellScript(spell_wcme_explosive_charge_splash);

    void NotTheTarget(std::list<WorldObject*>& targets)
    {
        targets.remove(GetExplTargetUnit());
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_explosive_charge_splash::NotTheTarget,
            EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_knight_solar_strike);
    RegisterSpellScript(spell_wcme_knightfall_star);
    RegisterSpellScript(spell_wcme_rising_winds);
    RegisterSpellScript(spell_wcme_doom_winds);
    RegisterSpellScript(spell_wcme_storm_blade);
    RegisterSpellScript(spell_wcme_uses_buff);
    RegisterSpellScript(spell_wcme_second_sunrise_gain);
    RegisterSpellScript(spell_wcme_second_sunrise);
    RegisterSpellScript(spell_wcme_fingers_not_from_frost_blast);
    RegisterSpellScript(spell_wcme_goldrinns_focus);
    RegisterSpellScript(spell_wcme_frostflame_ready);
    RegisterSpellScript(spell_wcme_frostflame_used);
    RegisterSpellScript(spell_wcme_fifth_icicle);
    RegisterSpellScript(spell_wcme_ice_lash_strike);
    RegisterSpellScript(spell_wcme_ice_crash);
    RegisterSpellScript(spell_wcme_spirit_frost);
    RegisterSpellScript(spell_wcme_icy_penance_end);
    RegisterSpellScript(spell_wcme_frozen_light);
    RegisterSpellScript(spell_wcme_wave_of_despair);
    RegisterSpellScript(spell_wcme_bloom);
    RegisterSpellScript(spell_wcme_bloom_heal);
    RegisterSpellScript(spell_wcme_flow_of_life);
    RegisterSpellScript(spell_wcme_explosive_charge);
    RegisterSpellScript(spell_wcme_explosive_charge_splash);
'@ 'the script list'

Edit-Core $file @'
    static bool OffhandFrostbrand(Player* player)
'@ @'
public:
    static bool OffhandFrostbrand(Player* player)
'@ 'the off-hand Frostbrand check'

Edit-Core $file @'
        if (damage && caster->HasAura(825958) && UnsealedTriggers(spell, info))
'@ @'
        // Holy Ascension (965858): Exorcism and Holy Shock too, though instant (Holy Shock's damage is triggered).
        if (damage && caster->HasAura(825958) && (UnsealedTriggers(spell, info) || (caster->HasAura(965858) &&
            ((WcmeNamed(info, "Exorcism") && !spell->IsTriggered()) || WcmeNamed(info, "Holy Shock")))))
'@ 'the seals that Unsealed triggers'

$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
Edit-Core $file @'
RagefireFlatPerLevel = 5.78f;
'@ @'
RagefireFlatPerLevel = 2.89f; // its own text (patch I1)
'@ 'the growth of Ragefire Cleave'

$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
Edit-Core $file @'
        // Wildcard (patch H1): the versions that cut Mark of the Wild down to 15 or 30 sec counted from its old 30 min;
'@ @'
        // Wildcard (patch I1): Storm Blade (978822) stacks to four and Arctic Bulwark (984112) to three; Thunder Slam's
        // weapon part is a share of the weapon's damage, as its text says.
        ApplySpellFix({ 978822 }, [](SpellInfo* spellInfo) { spellInfo->StackAmount = 4; });
        ApplySpellFix({ 984112 }, [](SpellInfo* spellInfo) { spellInfo->StackAmount = 3; });
        // Lightning Blade's own third effect took every stack of Storm Blade; the script takes one.
        ApplySpellFix({ 978823, 979073, 979074, 979075, 979076, 979077, 979078, 979079 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_2].Effect = 0;
        });
        ApplySpellFix({ 978826, 978992, 978993, 978994, 978995, 978996, 978997, 978998 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_1].Effect = SPELL_EFFECT_WEAPON_PERCENT_DAMAGE;
        });
        // Frozen Light (92752) and Lesser Frozen Light (300024) raise the healing of your Cryotherapy, not damage.
        ApplySpellFix({ 92752 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_1].ApplyAuraName = SPELL_AURA_MOD_HEALING_RECEIVED;
        });
        ApplySpellFix({ 300024 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_0].ApplyAuraName = SPELL_AURA_MOD_HEALING_RECEIVED;
        });
        // Bloom (966753) grows by 6 a level, as its text says.
        ApplySpellFix({ 966753 }, [](SpellInfo* spellInfo) { spellInfo->Effects[EFFECT_1].RealPointsPerLevel = 6.0f; });
        // Flow of Life's script now adds the time its own helper (1586134) gave to three of the spells only.
        ApplySpellFix({ 1586134 }, [](SpellInfo* spellInfo)
        {
            for (SpellEffectInfo& effect : spellInfo->Effects)
                effect.Effect = 0;
        });
        // Ragefire Nova (982854) ends in the Fire Nova that asks the Fire Totem, not in the wave the totem sends.
        ApplySpellFix({ 982854 }, [](SpellInfo* spellInfo) { spellInfo->Effects[EFFECT_0].TriggerSpell = 11314; });
        // Elemental Lord against players (990276-990278): 30%, as agreed with its cut against monsters.
        ApplySpellFix({ 990276, 990277, 990278 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_0].BasePoints = 29; // the die adds 1
        });
        // Wildcard (patch H1): the versions that cut Mark of the Wild down to 15 or 30 sec counted from its old 30 min;
'@ 'the Mark of the Wild corrections'
