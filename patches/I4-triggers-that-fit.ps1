# Enchants whose trigger never went off, or went off on everything (27 Dec 2026): The Bad Shepherd stunned with every
# damage spell; Lunar Spirits, Centered, Twilight Reaper, Controlled Typhoon, Frenzied Swipe and Savage Barricade did
# not carry out their text. The rows are in sql/enchants/525-triggers-that-fit.sql. No setting. Run by the build from
# the workspace root, after H5. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: enchant triggers go off when their text says"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
'@ @'
// Wildcard (patch I4): enchants whose trigger never went off or went off on everything. Rows in sql/enchants/525.
namespace WcmeI4
{
static constexpr uint32 LUNAR_SPIRITS_NEAR = 84536;
static constexpr uint32 CONTROLLED_TYPHOON = 977725;
static constexpr uint32 FRENZIED_SWIPE = 979107;
static constexpr uint32 SAVAGE_BARRICADE = 1162610;
static constexpr uint32 CENTERED = 1587114;
static constexpr uint32 CENTERED_BUFF = 1587115;
static constexpr uint32 CHASTISE_DAMAGE = 1587116;
static constexpr uint32 TWILIGHT_REAPER = 1180780;
static constexpr uint32 TWILIGHT_REAPER_FREE = 1180782;
static constexpr uint32 TWILIGHT_REAPER_HEAL = 1117940;
static constexpr uint32 SHADOW_TRANCE = 17941;
static constexpr uint32 SHADOW_TRANCE_REBORN = 1117941;
static constexpr uint32 POLYMORPH_FLAG = 0x01000000;

struct BadShepherd
{
    uint32 Enchant;
    uint32 Stun;
    uint32 SheepsClothing;
    bool MageOnly;
};

static constexpr std::array<BadShepherd, 3> SHEPHERDS =
{{
    { 979741, 411148, 284336, true },
    { 284333, 284334, 284336, false },
    { 1586965, 1586966, 1586968, true }
}};

BadShepherd const* ShepherdOf(Unit const* unit)
{
    for (BadShepherd const& shepherd : SHEPHERDS)
        if (unit->HasAura(shepherd.Enchant))
            return &shepherd;
    return nullptr;
}

bool IsShadowTrance(uint32 id)
{
    return id == SHADOW_TRANCE || id == SHADOW_TRANCE_REBORN;
}
}

// The Bad Shepherd: a direct damage spell on your polymorphed target stuns it as the Polymorph breaks (seen before the
// damage, which removes the Polymorph), and Polymorph leaves Sheep's Clothing. Twilight Reaper: Shadow Trance makes
// Shadow Bolt free for as long as it lasts.
class wcme_i4_hooks : public UnitScript
{
public:
    wcme_i4_hooks() : UnitScript("wcme_i4_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_ON_AURA_APPLY,
        UNITHOOK_ON_AURA_REMOVE }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (!target || !attacker || !spellInfo || damage <= 0 || !attacker->IsPlayer())
            return;
        WcmeI4::BadShepherd const* shepherd = WcmeI4::ShepherdOf(attacker);
        if (!shepherd || (shepherd->MageOnly && spellInfo->SpellFamilyName != SPELLFAMILY_MAGE))
            return;
        if (target->GetAuraEffect(SPELL_AURA_MOD_CONFUSE, SPELLFAMILY_MAGE, WcmeI4::POLYMORPH_FLAG, 0, 0,
            attacker->GetGUID()))
            attacker->CastSpell(target, shepherd->Stun, true);
    }

    void OnAuraApply(Unit* unit, Aura* aura) override
    {
        if (!unit || !aura)
            return;
        SpellInfo const* spell = aura->GetSpellInfo();
        if (WcmeI4::IsShadowTrance(spell->Id))
        {
            if (unit->HasAura(WcmeI4::TWILIGHT_REAPER))
                unit->CastSpell(unit, WcmeI4::TWILIGHT_REAPER_FREE, true);
            return;
        }
        if (spell->SpellFamilyName != SPELLFAMILY_MAGE || !(spell->SpellFamilyFlags[0] & WcmeI4::POLYMORPH_FLAG) ||
            !spell->HasAura(SPELL_AURA_MOD_CONFUSE))
            return;
        Unit* caster = aura->GetCaster();
        if (!caster || caster == unit || !caster->IsPlayer())
            return;
        if (WcmeI4::BadShepherd const* shepherd = WcmeI4::ShepherdOf(caster))
            caster->CastSpell(unit, shepherd->SheepsClothing, true);
    }

    void OnAuraRemove(Unit* unit, AuraApplication* application, AuraRemoveMode /*mode*/) override
    {
        if (unit && application && WcmeI4::IsShadowTrance(application->GetBase()->GetId()))
            unit->RemoveAurasDueToSpell(WcmeI4::TWILIGHT_REAPER_FREE);
    }
};

// Shadow Bolt with Twilight Reaper: one made instant by Shadow Trance heals you for half its damage.
class spell_wcme_twilight_reaper_bolt : public SpellScript
{
    PrepareSpellScript(spell_wcme_twilight_reaper_bolt);

    static constexpr int32 HEAL_PCT = 50;
    bool _entranced = false;

    void Remember()
    {
        Unit const* caster = GetCaster();
        _entranced = caster->HasAura(WcmeI4::TWILIGHT_REAPER) &&
            (caster->HasAura(WcmeI4::SHADOW_TRANCE) || caster->HasAura(WcmeI4::SHADOW_TRANCE_REBORN));
    }

    void Heal()
    {
        if (!_entranced || GetHitDamage() <= 0)
            return;
        int32 const heal = CalculatePct(GetHitDamage(), HEAL_PCT);
        GetCaster()->CastCustomSpell(WcmeI4::TWILIGHT_REAPER_HEAL, SPELLVALUE_BASE_POINT0, heal, GetCaster(), true);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_twilight_reaper_bolt::Remember);
        AfterHit += SpellHitFn(spell_wcme_twilight_reaper_bolt::Heal);
    }
};

// 1180051 - Holy Word: Chastise with Centered: deals Holy damage to monsters as well.
class spell_wcme_centered_chastise : public SpellScript
{
    PrepareSpellScript(spell_wcme_centered_chastise);

    void HandleBeforeHit(SpellMissInfo missInfo)
    {
        Unit* target = GetHitUnit();
        if (missInfo == SPELL_MISS_NONE && target && !target->IsControlledByPlayer() &&
            GetCaster()->HasAura(WcmeI4::CENTERED))
            GetCaster()->CastSpell(target, WcmeI4::CHASTISE_DAMAGE, true);
    }

    void Register() override
    {
        BeforeHit += BeforeSpellHitFn(spell_wcme_centered_chastise::HandleBeforeHit);
    }
};

// 1587116 - Holy Word: Chastise's damage: only monsters take it, and each one it jumps to adds a charge of Centered.
class spell_wcme_centered_jump : public SpellScript
{
    PrepareSpellScript(spell_wcme_centered_jump);

    void SparePlayers(SpellEffIndex effIndex)
    {
        if (Unit const* target = GetHitUnit(); target && target->IsControlledByPlayer())
            PreventHitDefaultEffect(effIndex);
    }

    void AddCharge()
    {
        Unit const* target = GetHitUnit();
        if (!target || target == GetExplTargetUnit() || target->IsControlledByPlayer())
            return;
        Unit* caster = GetCaster();
        caster->m_Events.AddEventAtOffset([caster]()
        {
            if (Aura* centered = caster->GetAura(WcmeI4::CENTERED_BUFF))
                centered->SetCharges(centered->GetCharges() + 1);
        }, 50ms);
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_centered_jump::SparePlayers, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
        AfterHit += SpellHitFn(spell_wcme_centered_jump::AddCharge);
    }
};

// 84536 - Lunar Spirits: your rank of Moonfire on three more enemies within 10 yards.
class spell_wcme_lunar_spirits_moonfire : public SpellScript
{
    PrepareSpellScript(spell_wcme_lunar_spirits_moonfire);

    static constexpr std::array<uint32, 14> MOONFIRE = { 8921, 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835,
        26987, 26988, 48462, 48463 };
    static constexpr float REACH = 10.0f;
    static constexpr size_t OTHERS = 3;

    void HandleDummy(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* caster = GetCaster();
        Unit* struck = GetHitUnit();
        if (!struck)
            return;
        std::list<Unit*> enemies = WcmeEnemiesNear(caster, struck, REACH, OTHERS + 1);
        enemies.remove(struck);
        if (enemies.size() > OTHERS)
            enemies.resize(OTHERS);
        for (Unit* enemy : enemies)
            caster->CastSpell(enemy, WcmeRankFor(caster, MOONFIRE), true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_lunar_spirits_moonfire::HandleDummy, EFFECT_0,
            SPELL_EFFECT_DUMMY);
    }
};

// Typhoon with Controlled Typhoon: enemies are not knocked back; 977726 sends you back instead.
class spell_wcme_controlled_typhoon : public SpellScript
{
    PrepareSpellScript(spell_wcme_controlled_typhoon);

    void NoKnockback(SpellEffIndex effIndex)
    {
        if (GetCaster()->HasAura(WcmeI4::CONTROLLED_TYPHOON))
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_controlled_typhoon::NoKnockback, EFFECT_0,
            SPELL_EFFECT_KNOCK_BACK);
    }
};

// Go for the Throat going off with Frenzied Swipe: 2 sec off its cooldown.
class spell_wcme_frenzied_swipe_throat : public SpellScript
{
    PrepareSpellScript(spell_wcme_frenzied_swipe_throat);

    void CutCooldown()
    {
        if (Unit* caster = GetCaster(); caster->HasAura(WcmeI4::FRENZIED_SWIPE))
            WcmeCutCooldownByName(caster, "Frenzied Swipe", 2000);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_frenzied_swipe_throat::CutCooldown);
    }
};

// 58914, 1158914 - Kill Command on the pet, with Frenzied Swipe: each use takes 2 sec off its cooldown.
class spell_wcme_frenzied_swipe_command : public AuraScript
{
    PrepareAuraScript(spell_wcme_frenzied_swipe_command);

    void CutCooldown(ProcEventInfo& /*eventInfo*/)
    {
        Unit* owner = GetTarget()->GetOwner();
        if (owner && owner->HasAura(WcmeI4::FRENZIED_SWIPE))
            WcmeCutCooldownByName(owner, "Frenzied Swipe", 2000);
    }

    void Register() override
    {
        AfterProc += AuraProcFn(spell_wcme_frenzied_swipe_command::CutCooldown);
    }
};

// Savage Defense with Savage Barricade: the shield it just gave blocks one attack more.
class spell_wcme_savage_barricade : public AuraScript
{
    PrepareAuraScript(spell_wcme_savage_barricade);

    void AddCharge(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        Unit* bear = GetTarget();
        if (!bear->HasAura(WcmeI4::SAVAGE_BARRICADE))
            return;
        Aura* shield = bear->GetAura(GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell);
        if (shield && shield->GetCharges() && shield->GetCharges() <= shield->CalcMaxCharges())
            shield->SetCharges(shield->CalcMaxCharges() + 1);
    }

    void Register() override
    {
        AfterEffectProc += AuraEffectProcFn(spell_wcme_savage_barricade::AddCharge, EFFECT_0,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_twilight_reaper_bolt);
    RegisterSpellScript(spell_wcme_centered_chastise);
    RegisterSpellScript(spell_wcme_centered_jump);
    RegisterSpellScript(spell_wcme_lunar_spirits_moonfire);
    RegisterSpellScript(spell_wcme_controlled_typhoon);
    RegisterSpellScript(spell_wcme_frenzied_swipe_throat);
    RegisterSpellScript(spell_wcme_frenzied_swipe_command);
    RegisterSpellScript(spell_wcme_savage_barricade);
    new wcme_i4_hooks();
'@ 'the script list'

$file = 'core/src/server/scripts/Spells/spell_druid.cpp'
Edit-Core $file @'
        absorbAmount = uint32(CalculatePct(target->GetTotalAttackPowerValue(BASE_ATTACK), absorbPct));
        aurEff->SetAmount(0);
'@ @'
        absorbAmount = uint32(CalculatePct(target->GetTotalAttackPowerValue(BASE_ATTACK), absorbPct));
        // Wildcard (patch I4): Savage Barricade's extra charge absorbs a hit too.
        if (GetCharges() < 2)
            aurEff->SetAmount(0);
'@ 'Savage Barricade''s second hit'

Edit-Core $file @'
            if (dmgInfo.GetAttacker() && dmgInfo.GetAttacker()->GetCharmerOrOwnerPlayerOrPlayerItself())
                aurEff->SetAmount(0);
'@ @'
            // Wildcard (patch I4): with Savage Barricade it takes two hits from players.
            bool const byPlayer = dmgInfo.GetAttacker() &&
                dmgInfo.GetAttacker()->GetCharmerOrOwnerPlayerOrPlayerItself();
            if (byPlayer && !_playerHit && target->HasAura(1162610))
                _playerHit = true;
            else if (byPlayer)
                aurEff->SetAmount(0);
'@ 'Savage Barricade''s second hit from a player'

Edit-Core $file @'
    PrepareAuraScript(spell_dru_savage_defense);

    uint32 absorbPct;

    bool Load() override
    {
        absorbPct = GetSpellInfo()->Effects[EFFECT_0].CalcValue(GetCaster());
        return true;
    }

    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        // Set absorbtion amount to unlimited
'@ @'
    PrepareAuraScript(spell_dru_savage_defense);

    uint32 absorbPct;
    bool _playerHit = false;

    bool Load() override
    {
        absorbPct = GetSpellInfo()->Effects[EFFECT_0].CalcValue(GetCaster());
        return true;
    }

    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        _playerHit = false;
        // Set absorbtion amount to unlimited
'@ 'Savage Defense''s shield'
