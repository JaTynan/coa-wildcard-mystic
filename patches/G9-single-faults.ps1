# Single faults the retest found, each with its own cause (26 Dec 2026): Nature's Synthesis (418500), Critical Cycles
# (977782), Focal Point (979761), Healing Shields (966069), Lucifur (978218), Moon Guard (92132), Holy Supernova (81190,
# and the talent's 1567159) and Devour Mind (983120). The rows are in sql/enchants/505, with the faults that needed data
# only. No setting. Run by the build from the workspace root, after G8. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: single enchant faults that need code"

$file = 'core/src/server/coa/AscensionMysticEnchantProcs.cpp'
Edit-Core $file @'
    if (text == "no_pet" || text == "patch_g8")
'@.TrimEnd("`r", "`n") @'
    if (text == "no_pet" || text == "patch_g8" || text == "patch_g9")
'@.TrimEnd("`r", "`n") 'the conditions that wait for a build'

$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
Edit-Core $file @'
        TargetLacks,
        Within
'@.TrimEnd("`r", "`n") @'
        TargetLacks,
        Within,
        Periodic,
        CountMax
'@.TrimEnd("`r", "`n") 'the bonus condition kinds of G8'

Edit-Core $file @'
        {"no_pet", BonusCondition::Kind::NoPet},
'@.TrimEnd("`r", "`n") @'
        {"no_pet", BonusCondition::Kind::NoPet},
        // Wildcard (patch G9): the damage is a tick over time.
        {"periodic", BonusCondition::Kind::Periodic},
'@.TrimEnd("`r", "`n") 'the plain bonus conditions'

Edit-Core $file @'
        {"within", BonusCondition::Kind::Within}};
'@.TrimEnd("`r", "`n") @'
        {"within", BonusCondition::Kind::Within},
        // Wildcard (patch G9): the most auras of count_aura that count.
        {"count", BonusCondition::Kind::CountMax}};
'@.TrimEnd("`r", "`n") 'the bonus conditions with a number of G8'

Edit-Core $file @'
        case BonusCondition::Kind::TargetLacks:
            return target
'@.TrimEnd("`r", "`n") @'
        case BonusCondition::Kind::Periodic:
            return PeriodicTick;
        case BonusCondition::Kind::CountMax:
            return true;
        case BonusCondition::Kind::TargetLacks:
            return target
'@.TrimEnd("`r", "`n") 'the bonus condition checks of G8'

Edit-Core $file @'
                ++count;
        }
    return count;
'@.TrimEnd("`r", "`n") @'
                ++count;
        }
    for (BonusCondition const& condition : rule.Conditions)
        if (condition.What == BonusCondition::Kind::CountMax)
            count = std::min(count, uint32(std::max(condition.Value, 0)));
    return count;
'@.TrimEnd("`r", "`n") 'the count of a bonus rule'

Edit-Core $file @'
            return;
        Scale(damage, BonusPct(BonusKind::Damage, attacker, target, spellInfo));
    }

    void ModifyMeleeDamage(
'@.TrimEnd("`r", "`n") @'
            return;
        PeriodicTick = true;
        float const pct = BonusPct(BonusKind::Damage, attacker, target, spellInfo);
        PeriodicTick = false;
        Scale(damage, pct);
    }

    void ModifyMeleeDamage(
'@.TrimEnd("`r", "`n") 'the bonus for damage over time'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $file @'
        WcmeB42C::GrantDevilsClaws(GetTarget(), GetId() == WcmeB42C::DevilsClawsTalentCoa ?
'@.TrimEnd("`r", "`n") @'
        // Wildcard (patch G9): the enchant (978218) grants its own version, 3.5 sec for an Incinerate.
        if (GetId() == 978218)
        {
            std::string_view const name = spell && spell->SpellName[LOCALE_enUS] ? spell->SpellName[LOCALE_enUS] : "";
            WcmeB42C::GrantDevilsClaws(GetTarget(), 978417, name == "Berserk" ? WcmeB42C::DevilsClawsBerserkMs :
                name == "Incinerate" ? WcmeB42C::DevilsClawsCastMs / 2 : WcmeB42C::DevilsClawsCastMs);
            return;
        }
        WcmeB42C::GrantDevilsClaws(GetTarget(), GetId() == WcmeB42C::DevilsClawsTalentCoa ?
'@.TrimEnd("`r", "`n") 'the Devil''s Claws grant'

$file = 'core/src/server/coa/AscensionMysticEnchant.cpp'
Edit-Core $file @'
    return replacement == WCME_ROTTING_BREATH || replacement == WCME_SCORCHED_EARTH ||
        replacement == WCME_EMANATING_CONSECRATION;
'@.TrimEnd("`r", "`n") @'
    // Wildcard (patch G9): Holy Supernova and Devour Mind too.
    return replacement == WCME_ROTTING_BREATH || replacement == WCME_SCORCHED_EARTH ||
        replacement == WCME_EMANATING_CONSECRATION || replacement == 81191 || replacement == 983121;
'@.TrimEnd("`r", "`n") 'the replacements of the Reborn versions'

$file = 'core/src/server/scripts/Spells/spell_mage.cpp'
Edit-Core $file @'
        GetTarget()->CastSpell(procTarget, SPELL_MAGE_FOCUS_MAGIC_PROC, true, nullptr, aurEff);
'@.TrimEnd("`r", "`n") @'
        // Wildcard (patch G9): with Focal Point (979761) the mage's own buff is 2% for 5 sec and stacks 3 times (1194955).
        uint32 const buff = procTarget->HasAura(979761) ? 1194955 : uint32(SPELL_MAGE_FOCUS_MAGIC_PROC);
        GetTarget()->CastSpell(procTarget, buff, true, nullptr, aurEff);
'@.TrimEnd("`r", "`n") 'the Focus Magic buff'

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
class wcme_kit_target_mods : public UnitScript
{
'@.TrimEnd("`r", "`n") @'
// Wildcard (patch G9): single faults with their own cause. sql/enchants/505-single-faults.sql binds the scripts.
// Healing Shields (966069): Power Word: Shield heals its target for a share of what it absorbs.
class spell_wcme_g9_healing_shields : public AuraScript
{
    PrepareAuraScript(spell_wcme_g9_healing_shields);

    static constexpr uint32 HealingShields = 966069;
    static constexpr uint32 Heal = 1194954;

    void HealAbsorbed(AuraEffect* /*aurEff*/, DamageInfo& /*dmgInfo*/, uint32& absorbAmount)
    {
        Unit* caster = GetCaster();
        AuraEffect const* enchant = caster ? caster->GetAuraEffect(HealingShields, EFFECT_0) : nullptr;
        if (!enchant || !absorbAmount || !GetTarget()->IsAlive())
            return;
        int32 const heal = CalculatePct(int32(absorbAmount), enchant->GetAmount());
        if (heal > 0)
            caster->CastCustomSpell(GetTarget(), Heal, &heal, nullptr, nullptr, true);
    }

    void Register() override
    {
        AfterEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_g9_healing_shields::HealAbsorbed, EFFECT_0);
    }
};

// Moon Guard (92132) for a Hero: 10% of the maximum mana as maximum health.
class spell_wcme_g9_moon_guard : public AuraScript
{
    PrepareAuraScript(spell_wcme_g9_moon_guard);

    void FromMana(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        if (Unit const* owner = GetUnitOwner())
            amount = int32(owner->GetMaxPower(POWER_MANA) / 10);
    }

    void FollowMana(AuraEffect const* /*aurEff*/)
    {
        AuraEffect* bonus = GetEffect(EFFECT_0);
        Unit* owner = GetUnitOwner();
        if (!bonus || !owner || !owner->IsAlive() || bonus->GetAmount() == int32(owner->GetMaxPower(POWER_MANA) / 10))
            return;
        uint32 const health = owner->GetHealth();
        bonus->RecalculateAmount();
        owner->SetHealth(std::min(health, owner->GetMaxHealth()));
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_g9_moon_guard::FromMana, EFFECT_0,
            SPELL_AURA_MOD_INCREASE_HEALTH);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_g9_moon_guard::FollowMana, EFFECT_1,
            SPELL_AURA_PERIODIC_DUMMY);
    }
};

// Holy Supernova (81191, 1567159): the heal of the same level.
class spell_wcme_g9_holy_supernova : public SpellScript
{
    PrepareSpellScript(spell_wcme_g9_holy_supernova);

    // 30% less damage to players.
    void LessToPlayers()
    {
        if (Unit const* target = GetHitUnit(); target && target->IsCharmedOwnedByPlayerOrPlayer())
            SetHitDamage(GetHitDamage() * 7 / 10);
    }

    void HealRaid()
    {
        bool const enchant = GetSpellInfo()->Id < 1000000;
        uint32 const first = enchant ? 81201 : 1567169;
        for (uint32 id = first; id < first + 9; ++id)
            if (SpellInfo const* heal = sSpellMgr->GetSpellInfo(id); heal && heal->SpellLevel == GetSpellInfo()->SpellLevel)
            {
                GetCaster()->CastSpell(GetCaster(), id, true);
                break;
            }
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_g9_holy_supernova::LessToPlayers);
        AfterCast += SpellCastFn(spell_wcme_g9_holy_supernova::HealRaid);
    }
};

// Holy Supernova's heal (81201 to 81209): one negative effect less on each ally it heals (helper 1194963).
class spell_wcme_g9_supernova_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_g9_supernova_heal);

    void Cleanse()
    {
        if (Unit* ally = GetHitUnit())
            GetCaster()->CastSpell(ally, 1194963, true);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_g9_supernova_heal::Cleanse);
    }
};

// The Devourer (983130) lasts for the whole Mind Flay it makes stronger.
class spell_wcme_g9_mind_flay : public AuraScript
{
    PrepareAuraScript(spell_wcme_g9_mind_flay);

    void UseUp(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasDueToSpell(983130);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_g9_mind_flay::UseUp, EFFECT_0, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

class wcme_kit_target_mods : public UnitScript
{
'@.TrimEnd("`r", "`n") 'the kit damage rules'

Edit-Core $file @'
    new wcme_g8_aura_hooks();
'@.TrimEnd("`r", "`n") @'
    new wcme_g8_aura_hooks();
    RegisterSpellScript(spell_wcme_g9_healing_shields);
    RegisterSpellScript(spell_wcme_g9_moon_guard);
    RegisterSpellScript(spell_wcme_g9_holy_supernova);
    RegisterSpellScript(spell_wcme_g9_supernova_heal);
    RegisterSpellScript(spell_wcme_g9_mind_flay);
'@.TrimEnd("`r", "`n") 'the G8 registrations'

$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
Edit-Core $file @'
bool Holds(BonusCondition const& condition, Unit const* owner, Unit const* target)
'@.TrimEnd("`r", "`n") @'
// Wildcard (patch G9): set while the bonus of a damage tick is worked out.
thread_local bool PeriodicTick = false;

bool Holds(BonusCondition const& condition, Unit const* owner, Unit const* target)
'@.TrimEnd("`r", "`n") 'the bonus condition function'
