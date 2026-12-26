# Mystic Enchants whose trigger could never go off, needing server code (26 Dec 2026): Arcane Displacement (977882),
# Raging Momentum (983650), Power of Omens (986266), Feral Shadow Charge (983115), Stay Frosty (414032), Spiderbite
# (982950), Repentant Reconciliation (979290) and Swift Justice's critical strikes (81027). Four new conditions for the
# enchant tables serve Heroic Entrance, Dual Innervation, Unfurling Time, Contagious and Shadow Arsenal. The rows are in
# sql/enchants/504. No setting. Run by the build from the workspace root, after G7. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: enchants whose trigger could never go off, the ones that need code"

$file = 'core/src/server/coa/AscensionMysticEnchantProcs.cpp'
Edit-Core $file @'
        MeleeAbility,
        Energy,
        TwoHanded
'@.TrimEnd("`r", "`n") @'
        MeleeAbility,
        Energy,
        TwoHanded,
        OutOfCombat,
        TargetOther,
        Within,
        NoPet,
        PatchG8
'@.TrimEnd("`r", "`n") 'the proc condition kinds'

Edit-Core $file @'
    if (text == "critical")
    {
        condition.What = Condition::Kind::Critical;
'@.TrimEnd("`r", "`n") @'
    // Wildcard (patch G8): you are out of combat; the target is somebody else.
    if (text == "out_of_combat" || text == "target_other")
    {
        condition.What = text == "out_of_combat" ? Condition::Kind::OutOfCombat : Condition::Kind::TargetOther;
        return condition;
    }
    // Wildcard (patch G8): you have no living pet; always, for rows that need the scripts of this patch.
    if (text == "no_pet" || text == "patch_g8")
    {
        condition.What = text == "no_pet" ? Condition::Kind::NoPet : Condition::Kind::PatchG8;
        return condition;
    }
    if (text == "critical")
    {
        condition.What = Condition::Kind::Critical;
'@.TrimEnd("`r", "`n") 'the plain proc conditions'

Edit-Core $file @'
        {"energy", Condition::Kind::Energy},
        {"target_health", Condition::Kind::TargetHealth},
'@.TrimEnd("`r", "`n") @'
        {"energy", Condition::Kind::Energy},
        // Wildcard (patch G8): yards to the target.
        {"within", Condition::Kind::Within},
        {"target_health", Condition::Kind::TargetHealth},
'@.TrimEnd("`r", "`n") 'the proc conditions with a number'

Edit-Core $file @'
        case Condition::Kind::TwoHanded:
            return WcmeB67B::WieldsOneTwoHander(owner);
        case Condition::Kind::Health:
'@.TrimEnd("`r", "`n") @'
        case Condition::Kind::TwoHanded:
            return WcmeB67B::WieldsOneTwoHander(owner);
        case Condition::Kind::OutOfCombat:
            return !owner->IsInCombat();
        case Condition::Kind::TargetOther:
            return target && target != owner;
        case Condition::Kind::Within:
            return target && Compare(int32(std::ceil(owner->GetDistance(target))), condition.Op, condition.Value);
        case Condition::Kind::NoPet:
        {
            Player const* player = owner->ToPlayer();
            return !player || !player->GetPet() || !player->GetPet()->IsAlive();
        }
        case Condition::Kind::PatchG8:
            return true;
        case Condition::Kind::Health:
'@.TrimEnd("`r", "`n") 'the proc condition checks'

$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
Edit-Core $file @'
        Lacks,
        Energy,
        TwoHanded
'@.TrimEnd("`r", "`n") @'
        Lacks,
        Energy,
        TwoHanded,
        TargetLacks,
        Within
'@.TrimEnd("`r", "`n") 'the bonus condition kinds'

Edit-Core $file @'
    if (text.starts_with("knows:"))
    {
'@.TrimEnd("`r", "`n") @'
    // Wildcard (patch G8): the target has none of these auras from you.
    if (text.starts_with("target_lacks:"))
    {
        condition.What = BonusCondition::Kind::TargetLacks;
        condition.Spells = Ids(text.substr(13), '|');
        if (condition.Spells.empty())
            return {};
        return condition;
    }
    if (text.starts_with("knows:"))
    {
'@.TrimEnd("`r", "`n") 'the bonus condition that names auras'

Edit-Core $file @'
        {"mana_pct", BonusCondition::Kind::ManaPct}, {"energy", BonusCondition::Kind::Energy}};
'@.TrimEnd("`r", "`n") @'
        {"mana_pct", BonusCondition::Kind::ManaPct}, {"energy", BonusCondition::Kind::Energy},
        {"within", BonusCondition::Kind::Within}};
'@.TrimEnd("`r", "`n") 'the bonus conditions with a number'

Edit-Core $file @'
        case BonusCondition::Kind::TargetMonster:
            return target && target->IsCreature() && !target->IsControlledByPlayer();
'@.TrimEnd("`r", "`n") @'
        case BonusCondition::Kind::TargetLacks:
            return target && std::none_of(condition.Spells.begin(), condition.Spells.end(),
                [owner, target](uint32 spell) { return target->HasAura(spell, owner->GetGUID()); });
        case BonusCondition::Kind::Within:
            return target && Compare(int32(std::ceil(owner->GetDistance(target))), condition.Op, condition.Value);
        case BonusCondition::Kind::TargetMonster:
            return target && target->IsCreature() && !target->IsControlledByPlayer();
'@.TrimEnd("`r", "`n") 'the bonus condition checks'

$file = 'core/src/server/coa/AscensionWildcardReconstruction.cpp'
Edit-Core $file @'
    static std::array<std::string_view, 6> const& Abilities()
    {
        static std::array<std::string_view, 6> const abilities =
        {
            "Death Wish", "Hunger For Blood", "Bloodrage", "Recklessness", "Berserker Rage", "Bestial Wrath"
        };
        return abilities;
    }
'@.TrimEnd("`r", "`n") @'
    // Wildcard (patch G8): the enchant (983650) takes 4 sec off and counts Enrage where the talent has Bestial Wrath.
    static constexpr uint32 ENCHANT = 983650;

    std::array<std::string_view, 6> const& Abilities() const
    {
        static std::array<std::string_view, 6> const talent =
        {
            "Death Wish", "Hunger For Blood", "Bloodrage", "Recklessness", "Berserker Rage", "Bestial Wrath"
        };
        static std::array<std::string_view, 6> const enchant =
        {
            "Death Wish", "Hunger For Blood", "Bloodrage", "Recklessness", "Berserker Rage", "Enrage"
        };
        return GetId() == ENCHANT ? enchant : talent;
    }
'@.TrimEnd("`r", "`n") 'the Raging Momentum abilities'

Edit-Core $file @'
                owner->ModifySpellCooldown(id, -3000);
'@.TrimEnd("`r", "`n") @'
                owner->ModifySpellCooldown(id, GetId() == ENCHANT ? -4000 : -3000);
'@.TrimEnd("`r", "`n") 'the Raging Momentum cooldown cut'

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
        if (!spell || !owner->HasAura(SURGE) || !WcmeHasAnyAura(owner, { 281315, 1579540 }))
'@.TrimEnd("`r", "`n") @'
        // Swift Justice (81027) says the same of the Surge of Light it uses up (patch G8).
        if (!spell || !owner->HasAura(SURGE) || !WcmeHasAnyAura(owner, { 281315, 1579540, 81027 }))
'@.TrimEnd("`r", "`n") 'the Elemental Surge of Light check'

Edit-Core $file @'
class wcme_kit_target_mods : public UnitScript
{
'@.TrimEnd("`r", "`n") @'
// Wildcard (patch G8): enchants whose trigger the client data leaves empty. Rows in sql/enchants/504.
namespace WcmeG8
{
static constexpr uint32 ARCANE_DISPLACEMENT = 977882;
static constexpr uint32 DISPLACE = 977884;
static constexpr uint32 DISPLACEMENT_COOLDOWN = 15000;
static constexpr uint32 STAY_FROSTY = 414032;
static constexpr uint32 STAY_FROSTY_STACKS = 414051;
static constexpr uint32 MASTER_OF_ICE = 997621;
static constexpr uint32 SPIDERS_KISS = 982962;
static constexpr uint32 OMEN_OF_FATALITY = 986267;
static constexpr uint32 OMEN_OF_HARM = 986269;
static constexpr uint32 RECONCILIATION = 979293;

bool IsFingersOfFrost(uint32 id)
{
    return id == 44544 || id == 74396 || id == 844544 || id == 1144544 || id == 1244544;
}

bool IsArcaneMissilesChannel(SpellInfo const* spell)
{
    return spell->SpellFamilyName == SPELLFAMILY_MAGE && spell->IsChanneled() &&
        (spell->SpellFamilyFlags[0] & 0x800);
}

bool IsDrainLife(SpellInfo const* spell)
{
    return spell->SpellFamilyName == SPELLFAMILY_WARLOCK && spell->IsChanneled() &&
        (spell->SpellFamilyFlags[0] & 0x8) && spell->HasAura(SPELL_AURA_PERIODIC_LEECH);
}
}

// Arcane Displacement: a full Arcane Missiles channel sends you behind the target with a strike, at most every 15 sec.
// Stay Frosty: Fingers of Frost uses the stacks up and gives Master of Ice. Spiderbite: the end of Drain Life uses
// Spider's Kiss up; its start renews the buff so that it lasts through the channel.
class wcme_g8_aura_hooks : public UnitScript
{
public:
    wcme_g8_aura_hooks() :
        UnitScript("wcme_g8_aura_hooks", true, { UNITHOOK_ON_AURA_APPLY, UNITHOOK_ON_AURA_REMOVE }) { }

    void OnAuraApply(Unit* unit, Aura* aura) override
    {
        if (!unit || !aura)
            return;
        if (WcmeG8::IsFingersOfFrost(aura->GetId()) && unit->HasAura(WcmeG8::STAY_FROSTY))
            unit->m_Events.AddEventAtOffset([unit]()
            {
                unit->RemoveAurasDueToSpell(WcmeG8::STAY_FROSTY_STACKS);
                unit->CastSpell(unit, WcmeG8::MASTER_OF_ICE, true);
            }, 1ms);
        else if (WcmeG8::IsDrainLife(aura->GetSpellInfo()))
            if (Unit* caster = aura->GetCaster(); caster && caster != unit)
                if (Aura* kiss = caster->GetAura(WcmeG8::SPIDERS_KISS))
                    kiss->RefreshDuration();
    }

    void OnAuraRemove(Unit* unit, AuraApplication* application, AuraRemoveMode mode) override
    {
        Aura* aura = application ? application->GetBase() : nullptr;
        if (!unit || !aura)
            return;
        bool const drainLife = WcmeG8::IsDrainLife(aura->GetSpellInfo());
        if (!drainLife && !WcmeG8::IsArcaneMissilesChannel(aura->GetSpellInfo()))
            return;
        Unit* caster = aura->GetCaster();
        if (!caster || caster == unit || !caster->IsPlayer())
            return;
        if (drainLife)
        {
            if (caster->HasAura(WcmeG8::SPIDERS_KISS))
                caster->m_Events.AddEventAtOffset([caster]()
                {
                    caster->RemoveAurasDueToSpell(WcmeG8::SPIDERS_KISS);
                }, 1ms);
            return;
        }
        Player* player = caster->ToPlayer();
        if (mode != AURA_REMOVE_BY_EXPIRE || !caster->HasAura(WcmeG8::ARCANE_DISPLACEMENT) ||
            player->HasSpellCooldown(WcmeG8::ARCANE_DISPLACEMENT))
            return;
        player->AddSpellCooldown(WcmeG8::ARCANE_DISPLACEMENT, 0, WcmeG8::DISPLACEMENT_COOLDOWN);
        player->m_Events.AddEventAtOffset([player, target = unit->GetGUID()]()
        {
            Unit* enemy = ObjectAccessor::GetUnit(*player, target);
            if (enemy && enemy->IsAlive() && player->IsAlive() && player->IsValidAttackTarget(enemy))
                player->CastSpell(enemy, WcmeG8::DISPLACE, true);
        }, 1ms);
    }
};

// Spider's Kiss: Drain Life ticks 2.5% sooner for each stack. Unbounded Drain Life is another spell and stays as it is.
class spell_wcme_g8_spiders_kiss : public AuraScript
{
    PrepareAuraScript(spell_wcme_g8_spiders_kiss);

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& /*isPeriodic*/, int32& amplitude)
    {
        if (Unit* caster = GetCaster())
            if (Aura const* kiss = caster->GetAura(WcmeG8::SPIDERS_KISS))
                amplitude = amplitude * (1000 - 25 * std::min<int32>(10, kiss->GetStackAmount())) / 1000;
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_g8_spiders_kiss::CalcPeriod, EFFECT_0,
            SPELL_AURA_PERIODIC_LEECH);
    }
};

// Power of Omens: the damaging Energy ability that uses Clearcasting up gives Omen of Fatality, a damaging Rage ability
// Omen of Harm. Abilities that wait for the next attack do not count.
class spell_wcme_g8_power_of_omens : public AuraScript
{
    PrepareAuraScript(spell_wcme_g8_power_of_omens);

    // Clearcasting is up and its own row says that this ability uses it up.
    bool UsesUp(uint32 clearcasting, SpellInfo const* spell) const
    {
        if (!GetTarget()->HasAura(clearcasting))
            return false;
        SpellProcEntry const* entry = sSpellMgr->GetSpellProcEntry(clearcasting);
        return entry && (!entry->SpellFamilyName || (entry->SpellFamilyName == spell->SpellFamilyName &&
            (!entry->SpellFamilyMask || (entry->SpellFamilyMask & spell->SpellFamilyFlags))));
    }

    static bool Damages(SpellInfo const* spell)
    {
        for (SpellEffectInfo const& effect : spell->Effects)
            if (effect.Effect == SPELL_EFFECT_SCHOOL_DAMAGE || effect.Effect == SPELL_EFFECT_WEAPON_DAMAGE ||
                effect.Effect == SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL ||
                effect.Effect == SPELL_EFFECT_NORMALIZED_WEAPON_DMG ||
                effect.Effect == SPELL_EFFECT_WEAPON_PERCENT_DAMAGE || effect.IsAura(SPELL_AURA_PERIODIC_DAMAGE))
                return true;
        return false;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && (spell->PowerType == POWER_ENERGY || spell->PowerType == POWER_RAGE) &&
            !spell->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING) &&
            !spell->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING_NO_DAMAGE) && Damages(spell) &&
            (UsesUp(16870, spell) || UsesUp(1116870, spell) || UsesUp(1216870, spell));
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), eventInfo.GetSpellInfo()->PowerType == POWER_ENERGY ?
            WcmeG8::OMEN_OF_FATALITY : WcmeG8::OMEN_OF_HARM, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_g8_power_of_omens::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_g8_power_of_omens::HandleProc, EFFECT_1,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Feral Shadow Charge: the first melee auto attack that lands within 6 sec of a Feral Charge leaves the pool.
class spell_wcme_g8_feral_shadow_charge : public AuraScript
{
    PrepareAuraScript(spell_wcme_g8_feral_shadow_charge);

    TimePoint _until{};

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        if (SpellInfo const* spell = eventInfo.GetSpellInfo())
        {
            if (spell->SpellFamilyName == SPELLFAMILY_DRUID &&
                (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST) &&
                ((spell->SpellFamilyFlags[1] & 0x1) || (spell->SpellFamilyFlags[2] & 0x20)) && !spell->IsPassive())
                _until = GameTime::Now() + 6s;
            return false;
        }
        if (!(eventInfo.GetTypeMask() & PROC_FLAG_DONE_MELEE_AUTO_ATTACK) ||
            !(eventInfo.GetHitMask() & (PROC_HIT_NORMAL | PROC_HIT_CRITICAL)) || GameTime::Now() > _until)
            return false;
        _until = TimePoint();
        return true;
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_g8_feral_shadow_charge::CheckProc);
    }
};

// Repentant Reconciliation: its Circle of Healing reaches one ally for each stack.
class spell_wcme_g8_reconciliation_circle : public SpellScript
{
    PrepareSpellScript(spell_wcme_g8_reconciliation_circle);

    void Limit(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Aura const* stacks = caster ? caster->GetAura(WcmeG8::RECONCILIATION) : nullptr;
        std::size_t const limit = stacks ? stacks->GetStackAmount() : 0;
        targets.remove_if([](WorldObject* target)
            { return !target->ToUnit() || !target->ToUnit()->IsAlive() || target->ToUnit()->IsFullHealth(); });
        targets.sort([](WorldObject* first, WorldObject* second)
            { return first->ToUnit()->GetHealthPct() < second->ToUnit()->GetHealthPct(); });
        if (targets.size() > limit)
            targets.resize(limit);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_g8_reconciliation_circle::Limit, EFFECT_0,
            TARGET_UNIT_DEST_AREA_ALLY);
    }
};

class wcme_kit_target_mods : public UnitScript
{
'@.TrimEnd("`r", "`n") 'the kit damage rules'

Edit-Core $file @'
    RegisterSpellScript(spell_wcme_free_next_ability);
'@.TrimEnd("`r", "`n") @'
    RegisterSpellScript(spell_wcme_free_next_ability);
    new wcme_g8_aura_hooks();
    RegisterSpellScript(spell_wcme_g8_spiders_kiss);
    RegisterSpellScript(spell_wcme_g8_power_of_omens);
    RegisterSpellScript(spell_wcme_g8_feral_shadow_charge);
    RegisterSpellScript(spell_wcme_g8_reconciliation_circle);
'@.TrimEnd("`r", "`n") 'the free ability registration'

# Perforation (helper 986192) lengthens your own Garrote, never past its longest time; Turning Tides (986194) your own
# Riptide only.
$file = 'core/src/server/game/Spells/SpellEffects.cpp'
Edit-Core $file @'
    bool const cleanseInFlames = m_spellInfo->Id == 954102 || m_spellInfo->Id == 1194830 || m_spellInfo->Id == 1194831;
'@.TrimEnd("`r", "`n") @'
    // Wildcard (patch G8): and Perforation (81215) your own Garrote.
    bool const cleanseInFlames = m_spellInfo->Id == 986192 ||
        m_spellInfo->Id == 954102 || m_spellInfo->Id == 1194830 || m_spellInfo->Id == 1194831;
'@.TrimEnd("`r", "`n") 'the durations with a limit'

Edit-Core $file @'
        m_spellInfo->Id != 277711 && m_spellInfo->Id != 1190060)
'@.TrimEnd("`r", "`n") @'
        // Wildcard (patch G8): Turning Tides (81218), your own Riptide
        m_spellInfo->Id != 986194 &&
        m_spellInfo->Id != 277711 && m_spellInfo->Id != 1190060)
'@.TrimEnd("`r", "`n") 'the durations of your own auras'
