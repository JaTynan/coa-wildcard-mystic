# The last abilities that did nothing (27 Dec). The Hero's Frost Wyrm follows you and breathes on what you fight,
# the Tentacles of the Old Gods (Whispers of the Old Gods, Leap of the Old Gods, Void Herald, Embrace the Void) strike,
# Mirage leaves a copy, takes you forward and lets you return, the Raging Zephyr of the Mystic Enchant pulls enemies,
# Bone Spear has 2 charges (one back every 30 sec, the client's own charge category 20) and Envenomed adds its damage to
# your poisons on bleeding targets. The rows are in sql/enchants/529-last-silent-pieces.sql. No setting. Run by the
# build from the workspace root, after I7. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Frost Wyrm, Tentacles of the Old Gods, Mirage, Raging Zephyr, Bone Spear charges, Envenomed"

Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' @'
    Ranked(285234, 350004, Behaviour::Aura, 983482, 0),
'@ @'
    Ranked(285234, 350004, Behaviour::Aura, 983482, 0),
    // Wildcard (patch I8): Raging Zephyr (Mystic Enchant): its own aura pulls the enemies around it every 4 sec.
    Ranked(280325, 280328, Behaviour::Aura, 280326, 0),
    // Wildcard (patch I8): the Hero's Frost Wyrm flies behind you and breathes on what you fight every 2 sec.
    { 280740, 280741, Behaviour::Breath, 0, 280744, 0, 2000, Motion::Follow },
    // Wildcard (patch I8): Tentacles of the Old Gods strike the nearest enemy you fight every 1.5 sec.
    Timed(272951, 965447, Behaviour::Turret, 1195013, 1500),
    Timed(284809, 965447, Behaviour::Turret, 1195013, 1500),
    Timed(965446, 965446, Behaviour::Turret, 1195013, 1500),
    Timed(992728, 764719, Behaviour::Turret, 1195013, 1500),
    Timed(1588181, 11965447, Behaviour::Turret, 1195013, 1500),
    Timed(1571328, 1165447, Behaviour::Turret, 1195013, 1500),
    Timed(3571328, 1165447, Behaviour::Turret, 1195013, 1500),
    // Wildcard (patch I8): the copy that Mirage leaves behind.
    Still(280451, 280452),
'@ 'the summoned effects table'

Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' @'
    OutAndBack
};
'@ @'
    OutAndBack,
    Follow // Wildcard (patch I8): flies behind its owner
};
'@ 'the summoned effects motions'
Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' @'
    Return,
    Ravager
};
'@ @'
    Return,
    Ravager,
    Breath // Wildcard (patch I8): the payload lands around the nearest enemy its owner fights
};
'@ 'the summoned effects behaviours'

$file = 'core/src/server/coa/AscensionSummonedEffects.cpp'
Edit-Core $file @'
        if (row->Path != Motion::Stay)
            Launch(owner);
'@ @'
        if (row->Path == Motion::Follow)
        {
            me->SetHover(true);
            me->SetAnimTier(AnimTier::Fly);
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, float(M_PI));
        }
        else if (row->Path != Motion::Stay)
            Launch(owner);
'@ 'where a summoned effect is placed'
Edit-Core $file @'
            case Behaviour::Pulse:
            case Behaviour::Turret:
                events.ScheduleEvent(EVENT_ACT, 0ms);
'@ @'
            case Behaviour::Pulse:
            case Behaviour::Turret:
            case Behaviour::Breath:
                events.ScheduleEvent(EVENT_ACT, 0ms);
'@ 'where a summoned effect starts'
Edit-Core $file @'
            case Behaviour::Turret:
                Turret(owner);
                break;
'@ @'
            case Behaviour::Turret:
                Turret(owner);
                break;
            case Behaviour::Breath:
                Breath(owner);
                break;
'@ 'what a summoned effect does'
Edit-Core $file @'
    void Turret(Unit* owner)
    {
'@ @'
    // Wildcard (patch I8): the Frost Wyrm breathes on enemies its owner fights, never on bystanders it flies past.
    void Breath(Unit* owner)
    {
        std::list<Unit*> enemies = EnemiesNear(me, owner, BREATH_REACH);
        enemies.remove_if([this, owner](Unit* enemy)
            { return !owner->IsInCombatWith(enemy) || !me->IsWithinLOSInMap(enemy); });
        if (!enemies.empty())
        {
            enemies.sort(Acore::ObjectDistanceOrderPred(me));
            Unit* target = enemies.front();
            me->CastSpell(target->GetPositionX(), target->GetPositionY(), target->GetPositionZ(), row->Payload, true,
                nullptr, nullptr, ownerGuid);
        }
        events.ScheduleEvent(EVENT_ACT, Milliseconds(row->Milliseconds));
    }

    void Turret(Unit* owner)
    {
'@ 'the turret of a summoned effect'
Edit-Core $file @'
            enemies.remove_if([this](Unit* enemy) { return !me->IsWithinLOSInMap(enemy); });
'@ @'
            // Wildcard (patch I8): the Tentacles of the Old Gods only strike what their owner fights.
            if (row->Payload == TENTACLE_STRIKE)
                enemies.remove_if([owner](Unit* enemy) { return !owner->IsInCombatWith(enemy); });
            enemies.remove_if([this](Unit* enemy) { return !me->IsWithinLOSInMap(enemy); });
'@ 'the targets of a turret'
Edit-Core $file @'
constexpr uint32 PAYLOAD_GRACE_MS = 500;
'@ @'
constexpr uint32 PAYLOAD_GRACE_MS = 500;
constexpr uint32 TENTACLE_STRIKE = 1195013; // Wildcard (patch I8)
constexpr float BREATH_REACH = 40.0f; // Wildcard (patch I8)
'@ 'the summoned effects constants'
Edit-Core $file @'
void AddSC_AscensionSummonedEffects()
{
'@ @'
// Wildcard (patch I8): Mirage (280451) leaves a copy behind, takes you 20 yards forward and lets you return to the copy
// within 5 sec. Its 3 min cooldown starts once you have returned or the 5 sec are over.
namespace WcmeI8
{
constexpr uint32 Mirage = 280451;
constexpr uint32 MirageCopy = 280452;
constexpr uint32 MirageFade = 280453;
constexpr uint32 MirageReturn = 280454;
constexpr uint32 CloneMe = 45204;
constexpr float MirageYards = 20.0f;
constexpr float MirageSearch = 100.0f;
}

class spell_wcme_mirage : public SpellScript
{
    PrepareSpellScript(spell_wcme_mirage);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeI8::MirageFade, WcmeI8::MirageReturn, WcmeI8::CloneMe });
    }

    SpellCastResult Return()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !player->HasAura(WcmeI8::MirageReturn))
            return SPELL_CAST_OK;
        // Bots also ask whether they could cast it. Only a real key press returns.
        if (GetSpell()->getState() != SPELL_STATE_PREPARING)
            return SPELL_FAILED_DONT_REPORT;
        if (player->HasUnitState(UNIT_STATE_ROOT | UNIT_STATE_STUNNED))
            return SPELL_FAILED_ROOTED;
        if (Creature* copy = OwnedCreature(player, WcmeI8::MirageCopy, WcmeI8::MirageSearch))
            player->NearTeleportTo(copy->GetPositionX(), copy->GetPositionY(), copy->GetPositionZ(),
                player->GetOrientation());
        player->RemoveAurasDueToSpell(WcmeI8::MirageReturn);
        return SPELL_FAILED_DONT_REPORT;
    }

    void Leap()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;
        if (Creature* copy = OwnedCreature(player, WcmeI8::MirageCopy, WcmeI8::MirageSearch))
            player->CastSpell(copy, WcmeI8::CloneMe, true);
        player->CastSpell(player, WcmeI8::MirageFade, true);
        Position const ahead = player->GetFirstCollisionPosition(WcmeI8::MirageYards, 0.0f);
        player->NearTeleportTo(ahead.GetPositionX(), ahead.GetPositionY(), ahead.GetPositionZ(),
            player->GetOrientation());
        if (player->AddAura(WcmeI8::MirageReturn, player))
            player->RemoveSpellCooldown(WcmeI8::Mirage, true);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_mirage::Return);
        AfterCast += SpellCastFn(spell_wcme_mirage::Leap);
    }
};

class aura_wcme_mirage_return : public AuraScript
{
    PrepareAuraScript(aura_wcme_mirage_return);

    void StartCooldown(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        SpellInfo const* mirage = sSpellMgr->GetSpellInfo(WcmeI8::Mirage);
        if (!player || !mirage)
            return;
        uint32 const left = mirage->RecoveryTime - std::min<uint32>(mirage->RecoveryTime,
            uint32(std::max<int32>(GetMaxDuration() - GetDuration(), 0)));
        player->AddSpellCooldown(WcmeI8::Mirage, 0, left, true);
        WorldPacket data;
        player->BuildCooldownPacket(data, SPELL_COOLDOWN_FLAG_NONE, WcmeI8::Mirage, left);
        player->SendDirectMessage(&data);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(aura_wcme_mirage_return::StartCooldown, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

void AddSC_AscensionSummonedEffects()
{
    RegisterSpellScript(spell_wcme_mirage);
    RegisterSpellScript(aura_wcme_mirage_return);
'@ 'the summoned effects script loader'

$file = 'core/src/server/coa/WcmeEnchantActions.cpp'
Edit-Core $file @'
    std::vector<uint32> TargetAuras;
'@ @'
    std::vector<uint32> TargetAuras;
    bool MonstersOnly = false; // Wildcard (patch I8): target_aura 'monster', never a player or a player's pet
'@ 'the enchant action rule'
Edit-Core $file @'
            rule.TargetAuras = WcmeIds(fields[3].Get<std::string>());
'@ @'
            rule.TargetAuras = WcmeIds(fields[3].Get<std::string>());
            rule.MonstersOnly = fields[3].Get<std::string>() == "monster";
'@ 'the enchant action loader'
Edit-Core $file @'
            if (!rule.RequiresAuras.empty() &&
'@ @'
            if (rule.MonstersOnly && (!eventInfo.GetActionTarget() || eventInfo.GetActionTarget()->IsControlledByPlayer()))
                continue;
            if (!rule.RequiresAuras.empty() &&
'@ 'the enchant action check'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
            int32(owner->GetTotalAttackPowerValue(BASE_ATTACK));
        if (amount <= 0)
            return false;
        for (Unit* tentacle : tentacles)
'@ @'
            int32(owner->GetTotalAttackPowerValue(BASE_ATTACK));
        amount = CalculatePct(amount, 20); // Wildcard (patch I8): a fifth, for balance; the tooltip says so too
        if (amount <= 0)
            return false;
        for (Unit* tentacle : tentacles)
'@ 'the smash of Servant of the Old Gods'
Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        int32 const amount = std::max(0, roll) + int32(owner->GetLevel() * formula.RealPointsPerLevel) +
'@ @'
        int32 amount = std::max(0, roll) + int32(owner->GetLevel() * formula.RealPointsPerLevel) +
'@ 'the amount of Servant of the Old Gods'

Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' @'
        switch ((*i)->GetMiscValue())
        {
            case 6917: // Death's Embrace
'@ @'
        switch ((*i)->GetMiscValue())
        {
            case 81224: // Wildcard (patch I8): Envenomed (81224, 281612, 1580395): your poisons on bleeding targets
                if (victim->HasAuraState(AURA_STATE_BLEEDING))
                    AddPct(DoneTotalMod, (*i)->GetAmount());
                break;
            case 6917: // Death's Embrace
'@ "Death's Embrace in SpellPctDamageModsDone"

$file = 'core/src/server/coa/AscensionStormbringerZephyr.cpp'
Edit-Core $file @'
void AddSC_AscensionStormbringerZephyr()
{
'@ @'
// Wildcard (patch I8): the client gives Bone Spear (1588371, from the Mystic Enchant 982748) no charges, though its text
// says 2. The charge category 20 is the one its own "grant a charge" effect names: 2 charges, one back every 30 sec.
class wcme_bone_spear_charges : public GlobalScript
{
public:
    wcme_bone_spear_charges() : GlobalScript("wcme_bone_spear_charges", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        // Raging Zephyr's pull (280327) also kills its caster, the zephyr, which should pull more than once. The core
        // takes the same effect off the CoA pull (704210).
        if (info->Id == 280327)
            info->Effects[EFFECT_1].Effect = 0;
        if (info->Id != 1588371 || info->MaxCharges)
            return;
        info->MaxCharges = 2;
        info->ChargeRecoveryTime = 30000;
        info->ChargeRecoveryKey = 1588371;
        info->ChargeCategoryId = 20;
    }
};

void AddSC_AscensionStormbringerZephyr()
{
    new wcme_bone_spear_charges();
'@ 'the Raging Zephyr script loader'
