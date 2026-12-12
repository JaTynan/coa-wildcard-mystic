# Death Knight Mystic Enchant fixes (James chose "fix broken DK enchants", 12 Dec 2026; ability-auditor batch of 22).
# Four enchants whose tooltips promise more than the code does. Tooltips win (docs/balance/rulebook.md).
# - Glyph of Blood Strike (Mystic Enchant 118636, stock glyph 59332): the core added a fixed 20% to Blood Strike against
#   a snared target. With the Mystic Enchant copy it now adds that copy's own amount (45%); the stock glyph, whose
#   amount is 0, keeps 20%.
# - Rime Lash (taught by 852008, spell 907862, a Lava Lash copy): its +25% when the off-hand weapon carries Windfury was
#   a dummy only Lava Lash's script reads, and that script tests Flametongue. New script spell_wcme_rime_lash checks
#   for a Windfury Weapon aura cast by the equipped off-hand (bound in sql/enchants/150-custom-spells.sql).
# - Seal of Ebon Vengeance (taught by 852461, seal 288847): (1) melee abilities dealt the extra Shadow damage from the
#   first Ebon Corruption stack, scaled by stacks; the tooltip gives it only once Ebon Corruption is at full stacks,
#   so it now waits for full stacks and then deals the full amount. (2) Its Judgement (288850) was meant to deal more
#   per Ebon Corruption stack but its data has no amount; new script spell_wcme_judgement_of_ebon_vengeance adds 10%
#   per stack (the 10% in its data's second effect, which no handler read), bound in sql/enchants/150-custom-spells.sql.
# - Death Tap (taught by 852455, spell 288800): a bare dummy, so it did nothing. New script spell_wcme_death_tap costs
#   the percent of maximum health in its second effect (10%; never the last point) and turns one
#   ready rune into a Death Rune: its aura 288801 converts a Blood rune, and when none is ready the script converts a
#   ready Frost or Unholy rune under the same aura, so it reverts when the aura ends. With no ready rune the cast fails
#   and costs nothing. Bound in file 150.
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: DK enchant fixes (Glyph of Blood Strike amount, Rime Lash Windfury, Seal of Ebon Vengeance, Death Tap)"

$file = 'core/src/server/game/Spells/SpellEffects.cpp'
$anchor = @'
                    // Glyph of Blood Strike
                    if (m_caster->GetAuraEffectOfRankedSpellOrTwin(59332, EFFECT_0))
                        if (unitTarget->HasDecreaseSpeedAura())
                            AddPct(totalDamagePercentMod, 20.0f);
'@
$replacement = @'
                    // Glyph of Blood Strike
                    // Wildcard (patch C3): the Mystic Enchant copy (118636) gives its own 45%, the stock glyph 20%
                    if (m_caster->GetAuraEffectOfRankedSpellOrTwin(59332, EFFECT_0))
                        if (unitTarget->HasDecreaseSpeedAura())
                        {
                            float bloodStrikeGlyphPct = 20.0f;
                            if (AuraEffect const* enchantGlyph = m_caster->GetAuraEffect(118636, EFFECT_0))
                                bloodStrikeGlyphPct = std::max(bloodStrikeGlyphPct, float(enchantGlyph->GetAmount()));
                            AddPct(totalDamagePercentMod, bloodStrikeGlyphPct);
                        }
'@
Edit-Core $file $anchor $replacement 'the Glyph of Blood Strike bonus'

$file = 'core/src/server/scripts/Spells/spell_shaman.cpp'
$classAnchor = "    RegisterSpellScript(spell_sha_lava_lash);`n"
Edit-Core $file $classAnchor "    RegisterSpellScript(spell_sha_lava_lash);`n    RegisterSpellScript(spell_wcme_rime_lash);`n" 'the Lava Lash registration'

$anchor = @'
class spell_sha_lava_lash : public SpellScript
'@
$replacement = @'
// Wildcard (patch C3): 907862 - Rime Lash, the Mystic Enchant copy of Lava Lash: more damage when the off-hand weapon
// carries Windfury
class spell_wcme_rime_lash : public SpellScript
{
    PrepareSpellScript(spell_wcme_rime_lash);

    bool Load() override
    {
        return GetCaster()->IsPlayer();
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* caster = GetCaster()->ToPlayer();
        if (!caster)
            return;

        Item* offHand = caster->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
        if (!offHand)
            return;

        for (AuraEffect const* effect : caster->GetAuraEffectsByType(SPELL_AURA_DUMMY))
        {
            SpellInfo const* spellInfo = effect->GetSpellInfo();
            if (spellInfo->SpellFamilyName == SPELLFAMILY_SHAMAN && (spellInfo->SpellFamilyFlags[2] & 0x100) &&
                effect->GetBase()->GetCastItemGUID() == offHand->GetGUID())
            {
                int32 hitDamage = GetHitDamage();
                AddPct(hitDamage, GetEffectValue());
                SetHitDamage(hitDamage);
                return;
            }
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_rime_lash::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

class spell_sha_lava_lash : public SpellScript
'@
Edit-Core $file $anchor $replacement 'the Lava Lash script header'

$file = 'core/src/server/coa/AscensionWildcardSealOfEbonVengeance.cpp'
$anchor = @'
        uint8 const maxStacks = std::max<uint8>(1, corruption->GetSpellInfo()->StackAmount);
        int32 const amount = damageSpell->Effects[EFFECT_0].CalcValue() * corruption->GetStackAmount() / maxStacks;
'@
$replacement = @'
        uint8 const maxStacks = std::max<uint8>(1, corruption->GetSpellInfo()->StackAmount);
        if (corruption->GetStackAmount() < maxStacks)
            return;
        int32 const amount = damageSpell->Effects[EFFECT_0].CalcValue();
'@
Edit-Core $file $anchor $replacement 'the Seal of Ebon Vengeance melee damage'

$anchor = @'
void AddSC_AscensionWildcardSealOfEbonVengeance()
{
    RegisterSpellScript(aura_wildcard_seal_of_ebon_vengeance);
'@
$replacement = @'
class spell_wcme_judgement_of_ebon_vengeance : public SpellScript
{
    PrepareSpellScript(spell_wcme_judgement_of_ebon_vengeance);

    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        if (Aura const* corruption = target->GetAura(SPELL_EBON_CORRUPTION, caster->GetGUID()))
        {
            int32 damage = GetHitDamage();
            AddPct(damage, GetSpellInfo()->Effects[EFFECT_1].CalcValue(caster) * corruption->GetStackAmount());
            SetHitDamage(damage);
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_judgement_of_ebon_vengeance::HandleDamage, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

void AddSC_AscensionWildcardSealOfEbonVengeance()
{
    RegisterSpellScript(aura_wildcard_seal_of_ebon_vengeance);
    RegisterSpellScript(spell_wcme_judgement_of_ebon_vengeance);
'@
Edit-Core $file $anchor $replacement 'the Seal of Ebon Vengeance registration'


$file = 'core/src/server/scripts/Spells/spell_dk.cpp'
$anchor = @'
// 61257 - PvP 4P Bonus (Runic Power on Snare/Root)
'@
$replacement = @'
// Wildcard (patch C3): 288800 - Death Tap (taught by the Mystic Enchant 852455): costs a share of your maximum health and
// turns one ready Blood, Frost or Unholy rune into a Death Rune for as long as its aura (288801) lasts
class spell_wcme_death_tap : public SpellScript
{
    PrepareSpellScript(spell_wcme_death_tap);

    static constexpr uint32 SPELL_DEATH_TAP_CONVERSION = 288801;

    bool Load() override
    {
        return GetCaster()->IsPlayer();
    }

    static bool HasReadyRune(Player const* player)
    {
        if (!player->IsClass(CLASS_DEATH_KNIGHT, CLASS_CONTEXT_ABILITY))
            return false;
        for (uint8 i = 0; i < MAX_RUNES; ++i)
            if (player->GetCurrentRune(i) != RUNE_DEATH && !player->GetRuneCooldown(i))
                return true;
        return false;
    }

    SpellCastResult CheckCast()
    {
        Player const* caster = GetCaster()->ToPlayer();
        return caster && HasReadyRune(caster) ? SPELL_CAST_OK : SPELL_FAILED_NO_POWER;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* caster = GetCaster()->ToPlayer();
        if (!caster || !HasReadyRune(caster))
            return;

        uint32 const cost = std::min<uint32>(caster->CountPctFromMaxHealth(GetSpellInfo()->Effects[EFFECT_1].CalcValue(caster)),
            caster->GetHealth() - 1);
        caster->ModifyHealth(-int32(cost));

        auto deathRunes = [caster]()
        {
            uint8 count = 0;
            for (uint8 i = 0; i < MAX_RUNES; ++i)
                if (caster->GetCurrentRune(i) == RUNE_DEATH)
                    ++count;
            return count;
        };
        uint8 const before = deathRunes();
        caster->CastSpell(caster, SPELL_DEATH_TAP_CONVERSION, true);
        AuraEffect const* conversion = caster->GetAuraEffect(SPELL_DEATH_TAP_CONVERSION, EFFECT_0);
        if (!conversion || deathRunes() > before)
            return;

        for (RuneType type : { RUNE_BLOOD, RUNE_FROST, RUNE_UNHOLY })
            for (uint8 i = 0; i < MAX_RUNES; ++i)
                if (caster->GetCurrentRune(i) == type && !caster->GetRuneCooldown(i))
                {
                    caster->AddRuneByAuraEffect(i, RUNE_DEATH, conversion);
                    return;
                }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_death_tap::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_death_tap::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 61257 - PvP 4P Bonus (Runic Power on Snare/Root)
'@
Edit-Core $file $anchor $replacement 'the PvP 4P Bonus script header in spell_dk.cpp'
Edit-Core $file "    RegisterSpellScript(spell_dk_pvp_4p_bonus);`n" "    RegisterSpellScript(spell_dk_pvp_4p_bonus);`n    RegisterSpellScript(spell_wcme_death_tap);`n" 'the PvP 4P Bonus registration'
