# Broken Death Knight abilities and talents made to work for Wildcard heroes (James, 12 Dec 2026: "start with restoring
# the broken DK abilities to be functional"; ability ledger rows marked broken or partial). Fixes only: each change makes
# the spell do what its tooltip says.
# - Reaping, Death Rune Mastery, Blood of the North and Blade Barrier (and the Death Knight T10 4-piece bonus) tested
#   for the stock Death Knight class, so a hero never turned runes into Death Runes or gained Blade Barrier. They now
#   test the Death Knight ability context, as the rest of the core does (a hero counts as a Death Knight there).
# - Will of the Necropolis, Blood Gorged and On a Pale Horse: the talent spell only teaches passives, and the core
#   refuses to learn a spell with a learn-spell effect, so the Wildcard card taught nothing. For a hero, learning such a
#   spell now learns its passives instead, and removing it removes them. Only spells whose taught spells are all
#   passives are affected; anything else behaves as before. Heroes who already hold one of these cards get the passives
#   at their next spec swap or reroll (nothing relearns cards at login).
# - Chains of Ice ranks 2 and 3 and Frost Strike rank 2 get the core's rank 1 corrections (the dummy third effect
#   blanked; Frost Strike rank 2 can be blocked, like its other ranks); Horn of Winter ranks 2 to 9 get the stacking correction ranks 1 and 10 had.
# - Dancing Rune Weapon deals 25% of your damage, and 50% while you know Dance Lessons (22 Dec 2026, ability review batch 93:
#   the talent's text says 75% less, and Dance Lessons adds 25 points; it was 50% and 75%). Its spells also count your percent
#   damage bonuses: the core passed them in the wrong place. Its auto attacks are in patch 55 (batch 93).
# - Soul Reaper (General ability): ticks deal triple damage while the target is below 35% health, and if the target is
#   below 35% when it expires you gain its haste buff (288815). New script spell_wcme_soul_reaper.
# - Breath of Sindragosa (General ability): each pulse deals 10% more to a target with your Frost Fever. New script
#   spell_wcme_breath_of_sindragosa. Both scripts are bound in sql/enchants/150-custom-spells.sql.
# Companion data PR: sql/enchants/314-dk-ability-fixes.sql (Killing Machine, Bloodworms, Chains of Ice bindings,
# Vendetta rank 2, coefficients). Run by the build from the workspace root, after every earlier script. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: DK ability fixes (death runes and Blade Barrier for heroes, taught passives, rank corrections, Dance Lessons, Soul Reaper, Breath of Sindragosa)"

$file = 'core/src/server/scripts/Spells/spell_dk.cpp'
Edit-Core $file "            if (!player || player->getClass() != CLASS_DEATH_KNIGHT)`n" "            if (!player || !player->IsClass(CLASS_DEATH_KNIGHT, CLASS_CONTEXT_ABILITY)) // Wildcard (patch C6)`n" 'the T10 4P class check'
Edit-Core $file "                if (player->getClass() == CLASS_DEATH_KNIGHT && player->IsBaseRuneSlotsOnCooldown(RUNE_BLOOD))`n" "                if (player->IsClass(CLASS_DEATH_KNIGHT, CLASS_CONTEXT_ABILITY) && player->IsBaseRuneSlotsOnCooldown(RUNE_BLOOD)) // Wildcard (patch C6)`n" 'the Blade Barrier class check'
Edit-Core $file "        return GetUnitOwner()->IsPlayer() && GetUnitOwner()->ToPlayer()->getClass() == CLASS_DEATH_KNIGHT;`n" "        return GetUnitOwner()->IsPlayer() && GetUnitOwner()->ToPlayer()->IsClass(CLASS_DEATH_KNIGHT, CLASS_CONTEXT_ABILITY); // Wildcard (patch C6)`n" 'the death rune script load check'
$anchor = @'
        Player* player = caster->ToPlayer();
        if (player->getClass() != CLASS_DEATH_KNIGHT)
            return false;
'@
$replacement = @'
        Player* player = caster->ToPlayer();
        if (!player->IsClass(CLASS_DEATH_KNIGHT, CLASS_CONTEXT_ABILITY)) // Wildcard (patch C6)
            return false;
'@
Edit-Core $file $anchor $replacement 'the death rune proc class check'

$anchor = @'
// 61257 - PvP 4P Bonus (Runic Power on Snare/Root)
'@
$replacement = @'
// Wildcard (patch C6): 288811, 288860-288865 - Soul Reaper. Ticks deal the second effect's percent (300) while the target
// is below the third effect's health percent (35); if it expires with the target below that, the caster gains 288815.
class spell_wcme_soul_reaper : public AuraScript
{
    PrepareAuraScript(spell_wcme_soul_reaper);

    static constexpr uint32 SPELL_SOUL_REAPER_HASTE = 288815;

    int32 _tickAmount = 0;

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SOUL_REAPER_HASTE });
    }

    int32 Threshold() const
    {
        return GetSpellInfo()->Effects[EFFECT_2].CalcValue();
    }

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        _tickAmount = amount;
    }

    void UpdatePeriodic(AuraEffect* aurEff)
    {
        int32 amount = _tickAmount;
        if (GetUnitOwner()->HealthBelowPct(Threshold()))
            amount = int32(int64(_tickAmount) * GetSpellInfo()->Effects[EFFECT_1].CalcValue() / 100);
        if (aurEff->GetAmount() != amount)
            aurEff->ChangeAmount(amount, false);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
            return;
        if (Unit* caster = GetCaster())
            if (GetTarget()->HealthBelowPct(Threshold()))
                caster->CastSpell(caster, SPELL_SOUL_REAPER_HASTE, true);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_soul_reaper::CalcAmount, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE);
        OnEffectUpdatePeriodic += AuraEffectUpdatePeriodicFn(spell_wcme_soul_reaper::UpdatePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_soul_reaper::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE, AURA_EFFECT_HANDLE_REAL);
    }
};

// Wildcard (patch C6): 288820, 288876-288879 - Breath of Sindragosa's pulse. A target with the caster's Frost Fever
// takes the second effect's percent (10) more.
class spell_wcme_breath_of_sindragosa : public SpellScript
{
    PrepareSpellScript(spell_wcme_breath_of_sindragosa);

    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        static constexpr uint32 FROST_FEVERS[] = { 55095, 118828, 365397, 1155095, 1255095 };
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        for (uint32 frostFever : FROST_FEVERS)
        {
            if (!target->HasAura(frostFever, caster->GetGUID()))
                continue;
            int32 damage = GetHitDamage();
            AddPct(damage, GetSpellInfo()->Effects[EFFECT_1].CalcValue(caster));
            SetHitDamage(damage);
            return;
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_breath_of_sindragosa::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// 61257 - PvP 4P Bonus (Runic Power on Snare/Root)
'@
Edit-Core $file $anchor $replacement 'the PvP 4P Bonus script header in spell_dk.cpp'
Edit-Core $file "    RegisterSpellScript(spell_wcme_death_tap);`n" "    RegisterSpellScript(spell_wcme_death_tap);`n    RegisterSpellScript(spell_wcme_soul_reaper);`n    RegisterSpellScript(spell_wcme_breath_of_sindragosa);`n" 'the Death Tap registration'

$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
Edit-Core $file "    ApplySpellFix({ 45524 }, [](SpellInfo* spellInfo)`n" "    ApplySpellFix({ 45524, 45539, 45540 }, [](SpellInfo* spellInfo) // Wildcard (patch C6): every rank`n" 'the Chains of Ice spell fix'
Edit-Core $file "    ApplySpellFix({ 57330, 57623 }, [](SpellInfo* spellInfo)`n" "    ApplySpellFix({ 57330, 57342, 57336, 59027, 59028, 59029, 59030, 59031, 59032, 57623 }, [](SpellInfo* spellInfo) // Wildcard (patch C6): every rank`n" 'the Horn of Winter spell fix'
Edit-Core $file "    ApplySpellFix({ 49143, 51416, 51417, 51418, 51419, 55268 }, [](SpellInfo* spellInfo)`n" "    ApplySpellFix({ 49143, 49144, 51416, 51417, 51418, 51419, 55268 }, [](SpellInfo* spellInfo) // Wildcard (patch C6): rank 2 too`n" 'the Frost Strike spell fix'

$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$anchor = @'
uint32 Unit::SpellDamageBonusDone(Unit* victim, SpellInfo const* spellProto, uint32 pdamage, DamageEffectType damagetype, uint8 effIndex, float TotalMod, uint32 stack)
'@
$replacement = @'
// Wildcard (patch C6): Dancing Rune Weapon deals 25% of its owner's damage, 50% with Dance Lessons (102215).
static uint32 WcmeRuneWeaponShare(Unit const* owner, uint32 damage)
{
    return owner->HasAura(102215) ? damage / 2 : damage / 4;
}

uint32 Unit::SpellDamageBonusDone(Unit* victim, SpellInfo const* spellProto, uint32 pdamage, DamageEffectType damagetype, uint8 effIndex, float TotalMod, uint32 stack)
'@
Edit-Core $file $anchor $replacement 'the SpellDamageBonusDone definition'
Edit-Core $file "                return owner->SpellDamageBonusDone(victim, spellProto, pdamage, damagetype, TotalMod, stack) / 2;`n" "                return WcmeRuneWeaponShare(owner, owner->SpellDamageBonusDone(victim, spellProto, pdamage, damagetype, effIndex, TotalMod, stack)); // Wildcard (patch C6)`n" 'the Dancing Rune Weapon spell damage share'
Edit-Core $file "                return owner->MeleeDamageBonusDone(victim, pdamage, attType, spellProto, damageSchoolMask) / 2;`n" "                return WcmeRuneWeaponShare(owner, owner->MeleeDamageBonusDone(victim, pdamage, attType, spellProto, damageSchoolMask)); // Wildcard (patch C6)`n" 'the Dancing Rune Weapon melee damage share'

$file = 'core/src/server/game/Entities/Player/Player.cpp'
$anchor = @'
void Player::_learnSpell(uint32 spellId, bool temporary, bool learnFromSkill, bool announce)
{
    if (IsAscensionClass(getClass()))
        if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId))
            if (spellInfo->IsDeprecatedForPlayers)
                return;
'@
$replacement = @'
// Wildcard (patch C6): the passives a talent spell only teaches (Will of the Necropolis, Blood Gorged, On a Pale Horse).
// Empty unless the spell teaches something and everything it teaches is passive.
static std::vector<uint32> WcmeTaughtPassives(uint32 spellId)
{
    std::vector<uint32> taught;
    SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId);
    if (!spellInfo)
        return taught;
    for (SpellEffectInfo const& effect : spellInfo->Effects)
    {
        if (effect.Effect != SPELL_EFFECT_LEARN_SPELL || !effect.TriggerSpell)
            continue;
        SpellInfo const* taughtInfo = sSpellMgr->GetSpellInfo(effect.TriggerSpell);
        if (!taughtInfo || !taughtInfo->IsPassive())
            return {};
        taught.push_back(effect.TriggerSpell);
    }
    return taught;
}

void Player::_learnSpell(uint32 spellId, bool temporary, bool learnFromSkill, bool announce)
{
    if (IsAscensionClass(getClass()))
        if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId))
            if (spellInfo->IsDeprecatedForPlayers)
                return;

    // Wildcard (patch C6): _addSpell refuses a spell with a learn-spell effect, so a hero learns what it teaches
    if (getClass() == CLASS_HERO)
        if (std::vector<uint32> const taught = WcmeTaughtPassives(spellId); !taught.empty())
        {
            for (uint32 taughtSpell : taught)
                _learnSpell(taughtSpell, temporary, learnFromSkill, announce);
            return;
        }
'@
Edit-Core $file $anchor $replacement 'the start of Player::_learnSpell'
$anchor = @'
    PlayerSpellMap::iterator itr = m_spells.find(spell_id);
    if (itr == m_spells.end())
        return;

    // pussywizard: nothing to do if already removed or not in specs of removeSpecMask
'@
$replacement = @'
    PlayerSpellMap::iterator itr = m_spells.find(spell_id);
    if (itr == m_spells.end())
    {
        // Wildcard (patch C6): the passives learned in its place (Player::_learnSpell) go with it
        if (getClass() == CLASS_HERO)
            for (uint32 taughtSpell : WcmeTaughtPassives(spell_id))
                removeSpell(taughtSpell, removeSpecMask, onlyTemporary);
        return;
    }

    // pussywizard: nothing to do if already removed or not in specs of removeSpecMask
'@
Edit-Core $file $anchor $replacement 'the start of Player::removeSpell'
