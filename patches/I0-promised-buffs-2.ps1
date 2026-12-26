# Buffs and abilities that enchants promise, second group (26 Dec 2026): the parts that need code. Storm Bolt, Munitions
# Expert, Fingers of Death, Hour of Judgement, Wild Felfire's Chaos Bolt, From Life Comes Death, two renewals and the
# critical strikes of Hydra's Venom. The rest is data (sql/enchants/520-promised-buffs-2.sql, which also binds these
# scripts). No setting. Run by the build from the workspace root, after H3. Throws if an anchor is gone. Listed in
# CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: buffs and abilities that enchants promise, second group"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_blood_venom_strikes);
'@ @'
// Wildcard (patch I0): spells that renew your own effect on the target, whatever its rank: Desolate Dust Devil (hit by
// Desolate Wind Bolt, 1194978) and Jadefire Corruption (Everlasting Affliction, 300063).
class spell_wcme_renew_own : public SpellScript
{
    PrepareSpellScript(spell_wcme_renew_own);

    static constexpr uint32 DESOLATE_WIND_BOLT_HIT = 1194978;

    void Renew()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        char const* const name = GetSpellInfo()->Id == DESOLATE_WIND_BOLT_HIT ? "Desolate Dust Devil" :
            "Jadefire Corruption";
        for (auto const& [id, application] : target->GetAppliedAuras())
        {
            Aura* aura = application->GetBase();
            if (aura->GetCasterGUID() == caster->GetGUID() && WcmeNamed(aura->GetSpellInfo(), name))
                aura->RefreshDuration();
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_renew_own::Renew);
    }
};

// Wildcard (patch I0): Munitions Expert (284021, taught by 978716) puts Heavy Munitions on, then changes between them
// and High Velocity Munitions.
class spell_wcme_munitions_expert : public SpellScript
{
    PrepareSpellScript(spell_wcme_munitions_expert);

    static constexpr uint32 HEAVY = 978717;
    static constexpr uint32 HIGH_VELOCITY = 978718;

    void Change()
    {
        Unit* caster = GetCaster();
        uint32 const wanted = caster->HasAura(HEAVY) ? HIGH_VELOCITY : HEAVY;
        caster->RemoveAurasDueToSpell(HEAVY);
        caster->RemoveAurasDueToSpell(HIGH_VELOCITY);
        caster->CastSpell(caster, wanted, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_munitions_expert::Change);
    }
};

// Wildcard (patch I0): Storm Bolt (1572740) electrifies the ground around the target (1572743) and gives Storm Shield
// (1572741) when the target is a monster. With Throwing Mastery (1180530) the shield lasts longer (1180531).
class spell_wcme_storm_bolt : public SpellScript
{
    PrepareSpellScript(spell_wcme_storm_bolt);

    static constexpr uint32 STORM_SURGE = 1572743;
    static constexpr uint32 STORM_SHIELD = 1572741;
    static constexpr uint32 THROWING_MASTERY = 1180530;
    static constexpr uint32 LONGER_SHIELD = 1180531;
    static constexpr uint32 FREE_THROWS = 2414016;

    void Land()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        caster->CastSpell(target, STORM_SURGE, true);
        if (target->IsControlledByPlayer())
            return;
        caster->CastSpell(caster, STORM_SHIELD, true);
        if (caster->HasAura(THROWING_MASTERY))
            caster->CastSpell(caster, LONGER_SHIELD, true);
    }

    void Free()
    {
        Unit* caster = GetCaster();
        if (!caster->HasAura(THROWING_MASTERY))
            return;
        caster->CastSpell(caster, FREE_THROWS, true);
        if (Aura* throws = caster->GetAura(FREE_THROWS))
            throws->SetCharges(2);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_storm_bolt::Land);
        AfterCast += SpellCastFn(spell_wcme_storm_bolt::Free);
    }
};

// Hour of Judgement (92568): the channel uses up Final Hour (983464) once its longer duration is set.
class spell_wcme_hour_of_judgement : public SpellScript
{
    PrepareSpellScript(spell_wcme_hour_of_judgement);

    void Use()
    {
        GetCaster()->RemoveAurasDueToSpell(983464);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_hour_of_judgement::Use);
    }
};

// Final Hour (92568) comes from the abilities you cast, not from Hour of Judgement's own hammers.
class spell_wcme_final_hour_source : public AuraScript
{
    PrepareAuraScript(spell_wcme_final_hour_source);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        switch (spell->Id)
        {
            case 92570: case 92572: case 282984: case 282986: case 282987: case 1583232: case 1583252: case 1583253:
                return false;
            default:
                return true;
        }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_final_hour_source::CheckProc);
    }
};

// Wild Felfire's Chaos Bolt (300601): removes the target's absorb shields cast by players and leaves Mark of Anarchy.
class spell_wcme_pure_chaos_bolt : public SpellScript
{
    PrepareSpellScript(spell_wcme_pure_chaos_bolt);

    void Shields(SpellMissInfo missInfo)
    {
        Unit* target = GetHitUnit();
        if (!target || missInfo != SPELL_MISS_NONE)
            return;
        std::vector<Aura*> shields;
        for (AuraEffect const* effect : target->GetAuraEffectsByType(SPELL_AURA_SCHOOL_ABSORB))
            if (effect->GetCasterGUID().IsPlayer() && !effect->GetSpellInfo()->IsPassive())
                shields.push_back(effect->GetBase());
        std::sort(shields.begin(), shields.end());
        shields.erase(std::unique(shields.begin(), shields.end()), shields.end());
        for (Aura* shield : shields)
            if (!shield->IsRemoved())
                shield->Remove(AURA_REMOVE_BY_ENEMY_SPELL);
    }

    void Land()
    {
        if (Unit* target = GetHitUnit())
            GetCaster()->CastSpell(target, 984996, true);
    }

    void Register() override
    {
        BeforeHit += BeforeSpellHitFn(spell_wcme_pure_chaos_bolt::Shields);
        AfterHit += SpellHitFn(spell_wcme_pure_chaos_bolt::Land);
    }
};

// From Life Comes Death (280200): a mushroom (280206) stands where the enemy died and explodes after 2 sec (280202).
class spell_wcme_big_mushroom : public AuraScript
{
    PrepareAuraScript(spell_wcme_big_mushroom);

    void Grow(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* killer = GetTarget();
        Unit* victim = eventInfo.GetProcTarget();
        if (!victim || victim == killer)
            return;
        Position spot = victim->GetPosition();
        killer->SummonCreature(280206, spot, TEMPSUMMON_TIMED_DESPAWN, 2000);
        killer->m_Events.AddEventAtOffset([killer, spot]()
        {
            killer->CastSpell(spot.GetPositionX(), spot.GetPositionY(), spot.GetPositionZ(), 280202, true);
        }, 2s);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_big_mushroom::Grow, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Wildcard (patch I0): Fingers of Death (978208). An Ice Lance during Fingers of Death (978425) also throws a Shadow
// Lance and gives a stack of Touch of Death (978432); your next Vampiric Touch deals 100% more per stack and uses them.
class spell_wcme_fingers_of_death_lance : public AuraScript
{
    PrepareAuraScript(spell_wcme_fingers_of_death_lance);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetActionTarget() && WcmeNamed(eventInfo.GetSpellInfo(), "Ice Lance");
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_fingers_of_death_lance::CheckProc);
    }
};

// Brain Freeze (57761) also gives Mind Blast! (300173).
class spell_wcme_fingers_of_death_freeze : public AuraScript
{
    PrepareAuraScript(spell_wcme_fingers_of_death_freeze);

    void Gain(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        if (owner->HasAura(978208))
            owner->CastSpell(owner, 300173, true);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_fingers_of_death_freeze::Gain, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

class spell_wcme_touch_of_death_dot : public AuraScript
{
    PrepareAuraScript(spell_wcme_touch_of_death_dot);

    static constexpr uint32 TOUCH_OF_DEATH = 978432;

    void Raise(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        Unit* caster = GetCaster();
        if (AuraEffect const* touch = caster ? caster->GetAuraEffect(TOUCH_OF_DEATH, EFFECT_0) : nullptr)
            AddPct(amount, touch->GetAmount());
    }

    void Spend(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasDueToSpell(TOUCH_OF_DEATH);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_touch_of_death_dot::Raise, EFFECT_1,
            SPELL_AURA_PERIODIC_DAMAGE);
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_touch_of_death_dot::Spend, EFFECT_1,
            SPELL_AURA_PERIODIC_DAMAGE, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_renew_own);
    RegisterSpellScript(spell_wcme_munitions_expert);
    RegisterSpellScript(spell_wcme_storm_bolt);
    RegisterSpellScript(spell_wcme_hour_of_judgement);
    RegisterSpellScript(spell_wcme_final_hour_source);
    RegisterSpellScript(spell_wcme_pure_chaos_bolt);
    RegisterSpellScript(spell_wcme_big_mushroom);
    RegisterSpellScript(spell_wcme_fingers_of_death_lance);
    RegisterSpellScript(spell_wcme_fingers_of_death_freeze);
    RegisterSpellScript(spell_wcme_touch_of_death_dot);
    RegisterSpellScript(spell_wcme_blood_venom_strikes);
'@ 'the end of the enchant scripts'

$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
Edit-Core $file @'
            // Wildcard (patch 55): Conflagrate's damage over time can crit (17962 and the Reborn copy 1117962).
'@ @'
            // Wildcard (patch I0): Hydra's Venom can crit while you hold its enchant (997242).
            if (((GetId() >= 1590575 && GetId() <= 1590584) || (GetId() >= 997243 && GetId() <= 997252)) &&
                modOwner->HasAura(997242))
                critChance = modOwner->SpellDoneCritChance(nullptr, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(),
                    BASE_ATTACK, true);
            // Wildcard (patch 55): Conflagrate's damage over time can crit (17962 and the Reborn copy 1117962).
'@ 'the periodic crit list'

$file = 'core/src/server/game/Spells/SpellInfo.cpp'
Edit-Core $file @'
    // Wildcard (patch 55): Resourcefulness, Hunter melee abilities without a class flag (review batch 139).
'@ @'
    // Wildcard (patch I0): Final Hour lengthens Hour of Judgement, which has no class flag of its own.
    if (mod->spellId == 983464)
        return Id == 92570 || Id == 282984 || Id == 1583252;

    // Wildcard (patch 55): Resourcefulness, Hunter melee abilities without a class flag (review batch 139).
'@ 'the class flag check'

$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
Edit-Core $file @'
        // Wildcard (patch H1): the versions that cut Mark of the Wild down to 15 or 30 sec counted from its old 30 min;
'@ @'
        // Wildcard (patch I0): the Big Mushroom (280202) explodes where it stands, not around you, and Hydra's Fang
        // (983912) spends exactly three stacks, not two to six.
        ApplySpellFix({ 280202 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_0].TargetA = SpellImplicitTargetInfo(TARGET_DEST_DEST);
            spellInfo->Effects[EFFECT_0].TargetB = SpellImplicitTargetInfo(TARGET_UNIT_DEST_AREA_ENEMY);
            spellInfo->RangeEntry = sSpellRangeStore.LookupEntry(13); // 50000 yd
        });
        ApplySpellFix({ 983912 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_1].BasePoints = -3;
            spellInfo->Effects[EFFECT_1].DieSides = 0;
        });
        // Wildcard (patch H1): the versions that cut Mark of the Wild down to 15 or 30 sec counted from its old 30 min;
'@ 'the Mark of the Wild corrections'
