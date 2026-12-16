# Phaseblade Vanguard (Legendary Mystic Enchant, card 1725442, spell 9990086; James, 16 Dec 2026): Mana-forged Barrier
# becomes a dual wield tank stance. Design: https://claude.ai/artifact/Koeuj9EDrS66tWJhG3ezGR. Needs
# 60-manaforged-barrier.ps1 (its WcmeManaforged namespace and Power Surge state). Spells and card:
# client-patch/custom_spells.py and custom_cards.py; spell_proc, spell_bonus_data, spell_threat and
# wcme_enchant_teach rows: sql/enchants/327-phaseblade-vanguard.sql.
# - While the card is on, the Barrier's mana absorb (9990009) is off. Overcharged Ward replaces it: in the Barrier with
#   a one-handed weapon in each hand, it arms by taking 25% of maximum mana (9990087 holds it). When damage would leave
#   you below 75% health it fires (9990088, 4 sec): the part of that hit under 75% and every later hit is stopped at
#   1 mana a point from what was paid; what is left comes back when it ends. Ward Drained (9990089, 20 sec) follows;
#   each landed auto attack and each enemy Phase Lunge strikes takes 2 sec off it. Damage that breaks the ward makes
#   Phase Lunge ready. A landed auto attack can trigger Power Surge, as a hit taken while casting does.
# - Phase Lunge (9990090): dash 15 yards forward at 25 yards a second, striking each enemy in the path with both
#   weapons (9990091, 9990092), swing both weapons at the end, and 0.8 sec later dash back striking again for half.
#   Phasing (9990093) makes attacks miss during each dash. Below 50% health its cooldown is 6 sec instead of 12.
# - Twin Strikes (9990095), Phase Swap (9990096), Disrupting Pulse (9990097: 9990098, or 9990099 on bosses) and
#   Purging Beam (9990100, data only) are taught by the card's script while it is on.
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 60-manaforged-barrier.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Phaseblade Vanguard Legendary"

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'

$anchor = @'
            for (uint32 spell : {WcmeManaforged::Shield, WcmeManaforged::Penalty})
                if (!player->HasAura(spell))
                    player->AddAura(spell, player);
'@
$replacement = @'
            // Wildcard (patch D2): Phaseblade Vanguard (9990086) replaces the Barrier's mana absorb with its ward.
            bool const vanguard = player->HasAura(9990086);
            if (vanguard && player->HasAura(WcmeManaforged::Shield))
                player->RemoveAurasDueToSpell(WcmeManaforged::Shield);
            for (uint32 spell : {WcmeManaforged::Shield, WcmeManaforged::Penalty})
                if (!(vanguard && spell == WcmeManaforged::Shield) && !player->HasAura(spell))
                    player->AddAura(spell, player);
'@
Edit-Core $file $anchor $replacement 'the Mana-forged Barrier stance auras loop'

$anchor = "void AddSC_AscensionAdventurerCache()`n{`n"
$replacement = @'
// Wildcard: Phaseblade Vanguard, the dual wield Mana-forged Barrier Legendary (patches/D2-phaseblade-vanguard.ps1).
#include "Creature.h"
#include "MotionMaster.h"
#include "ScriptMgr.h"

namespace WcmeVanguard
{
    constexpr uint32 Card = 9990086;
    constexpr uint32 Armed = 9990087;
    constexpr uint32 Ward = 9990088;
    constexpr uint32 Drained = 9990089;
    constexpr uint32 Lunge = 9990090;
    constexpr uint32 Strike = 9990091;
    constexpr uint32 StrikeOffHand = 9990092;
    constexpr uint32 Phasing = 9990093;
    constexpr uint32 Lunging = 9990094;
    constexpr uint32 Disrupted = 9990098;
    constexpr uint32 DisruptedBoss = 9990099;
    constexpr std::array<uint32, 4> CardTeaches = {9990095, 9990096, 9990097, 9990100};
    constexpr uint32 WardCostPct = 25;
    constexpr int32 WardThresholdPct = 75;
    constexpr int32 RechargePerHitMs = 2000;
    constexpr float LungeDistance = 15.0f;
    constexpr float LungeSpeed = 25.0f;
    constexpr float LungePathWidth = 2.5f;
    constexpr uint32 LungePauseMs = 800;

    inline bool Ready(Player const* player)
    {
        return player->IsAlive() && player->HasAura(WcmeManaforged::Stance) && player->HasAura(WcmeManaforged::Penalty) &&
            player->HasAura(Card) && player->HasOffhandWeaponForAttack();
    }

    inline bool IsBoss(Unit const* unit)
    {
        Creature const* creature = unit->ToCreature();
        return creature && (creature->isWorldBoss() || creature->IsDungeonBoss());
    }

    inline void Recharge(Unit* unit, int32 ms)
    {
        Aura* drained = unit->GetAura(Drained);
        if (!drained)
            return;
        int32 const left = drained->GetDuration() - ms;
        if (left <= 0)
            drained->Remove();
        else
            drained->SetDuration(left);
    }

    inline void Refund(Player* player, AuraEffect* effect)
    {
        if (effect && effect->GetAmount() > 0 && player->IsAlive())
            player->ModifyPower(POWER_MANA, effect->GetAmount());
    }

    inline void Lasting(Unit* unit, uint32 spell, int32 duration)
    {
        unit->RemoveAurasDueToSpell(spell);
        if (Aura* aura = unit->AddAura(spell, unit))
        {
            aura->SetMaxDuration(duration);
            aura->SetDuration(duration);
        }
    }

    inline bool OnSegment(Position const& from, Position const& to, Unit const* unit, float width)
    {
        float const dx = to.GetPositionX() - from.GetPositionX();
        float const dy = to.GetPositionY() - from.GetPositionY();
        float const lengthSq = dx * dx + dy * dy;
        float t = 0.0f;
        if (lengthSq > 0.0f)
            t = std::clamp(((unit->GetPositionX() - from.GetPositionX()) * dx + (unit->GetPositionY() - from.GetPositionY()) * dy) / lengthSq, 0.0f, 1.0f);
        float const px = from.GetPositionX() + t * dx - unit->GetPositionX();
        float const py = from.GetPositionY() + t * dy - unit->GetPositionY();
        float const reach = width + unit->GetCombatReach();
        return px * px + py * py <= reach * reach && std::fabs(unit->GetPositionZ() - (from.GetPositionZ() + t * (to.GetPositionZ() - from.GetPositionZ()))) <= 5.0f;
    }

    inline std::vector<ObjectGuid> EnemiesOnPath(Player* player, Position const& from, Position const& to)
    {
        std::list<Unit*> nearby;
        float const radius = from.GetExactDist2d(to.GetPositionX(), to.GetPositionY()) + 5.0f;
        Acore::AnyUnfriendlyUnitInObjectRangeCheck check(player, player, radius);
        Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(player, nearby, check);
        Cell::VisitObjects(player, searcher, radius);
        std::vector<ObjectGuid> path;
        for (Unit* unit : nearby)
            if (unit->IsAlive() && player->IsValidAttackTarget(unit) && OnSegment(from, to, unit, LungePathWidth))
                path.push_back(unit->GetGUID());
        return path;
    }

    inline void StrikePath(Player* player, std::vector<ObjectGuid> const& path, int32 weaponPct)
    {
        for (ObjectGuid const& guid : path)
        {
            Unit* enemy = ObjectAccessor::GetUnit(*player, guid);
            if (!enemy || !enemy->IsAlive() || !player->IsValidAttackTarget(enemy))
                continue;
            player->CastCustomSpell(Strike, SPELLVALUE_BASE_POINT0, weaponPct, enemy, true);
            if (player->HasOffhandWeaponForAttack())
                player->CastCustomSpell(StrikeOffHand, SPELLVALUE_BASE_POINT0, weaponPct, enemy, true);
            Recharge(player, RechargePerHitMs);
        }
    }

    inline void SwingBoth(Player* player, Unit* enemy)
    {
        player->AttackerStateUpdate(enemy, BASE_ATTACK, true);
        if (player->HasOffhandWeaponForAttack())
            player->AttackerStateUpdate(enemy, OFF_ATTACK, true);
        player->resetAttackTimer(BASE_ATTACK);
        player->resetAttackTimer(OFF_ATTACK);
    }

    inline uint32 DashMs(Position const& from, Position const& to)
    {
        return uint32(from.GetExactDist(&to) / LungeSpeed * 1000.0f) + 100;
    }

    inline void Dash(Player* player, Position const& to)
    {
        player->GetMotionMaster()->MoveCharge(to.GetPositionX(), to.GetPositionY(), to.GetPositionZ(), LungeSpeed);
        sScriptMgr->AnticheatSetUnderACKmount(player);
    }

    inline bool CanMove(Player const* player)
    {
        return player->IsAlive() && !player->HasUnitState(UNIT_STATE_ROOT | UNIT_STATE_STUNNED | UNIT_STATE_CONFUSED | UNIT_STATE_FLEEING) &&
            !player->GetVehicle() && !player->IsInFlight();
    }
}

// 9990086 - Phaseblade Vanguard: the card. Its hidden absorb (effect 1) is how Overcharged Ward stops damage; its proc
// (effect 0, sql/enchants/327) shortens Ward Drained on each landed auto attack and can trigger Power Surge.
class spell_wcme_phaseblade_vanguard : public AuraScript
{
    PrepareAuraScript(spell_wcme_phaseblade_vanguard);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return damage && damage->GetDamage() > 0 && GetTarget()->IsPlayer();
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        WcmeVanguard::Recharge(player, WcmeVanguard::RechargePerHitMs);
        if (!WcmeVanguard::Ready(player) || uint64(GameTime::GetGameTimeMS().count()) < player->WcmeSurgeReady || !roll_chance_i(50))
            return;
        player->WcmeSurgeReady = GameTime::GetGameTimeMS().count() + 2000;
        uint32 const missing = player->GetMaxPower(POWER_MANA) - player->GetPower(POWER_MANA);
        if (int32 const tick = int32(missing * 0.3f / 4.0f))
            WcmeManaforged::Lasting(player, WcmeManaforged::Surge, 4000, tick);
    }

    void Absorb(AuraEffect* /*effect*/, DamageInfo& damageInfo, uint32& absorb)
    {
        absorb = 0;
        _fromWard = false;
        Player* player = GetTarget()->ToPlayer();
        uint32 const damage = damageInfo.GetDamage();
        if (!player || !damage)
            return;

        if (AuraEffect* ward = player->GetAuraEffect(WcmeVanguard::Ward, EFFECT_0))
        {
            absorb = std::min<uint32>(damage, uint32(std::max<int32>(0, ward->GetAmount())));
            _fromWard = absorb > 0;
            return;
        }

        AuraEffect* armed = player->GetAuraEffect(WcmeVanguard::Armed, EFFECT_0);
        if (!armed || !WcmeVanguard::Ready(player))
            return;
        uint32 const threshold = player->CountPctFromMaxHealth(WcmeVanguard::WardThresholdPct);
        uint32 const health = player->GetHealth();
        if (health > threshold && health - threshold > damage)
            return;

        int32 const pool = armed->GetAmount();
        armed->SetAmount(0);
        armed->GetBase()->Remove();
        Aura* ward = player->AddAura(WcmeVanguard::Ward, player);
        AuraEffect* wardEffect = ward ? ward->GetEffect(EFFECT_0) : nullptr;
        if (!wardEffect)
        {
            if (pool > 0)
                player->ModifyPower(POWER_MANA, pool);
            return;
        }
        wardEffect->ChangeAmount(pool);
        player->AddAura(WcmeVanguard::Drained, player);
        uint32 const underThreshold = health > threshold ? damage - (health - threshold) : damage;
        absorb = std::min<uint32>(underThreshold, uint32(std::max<int32>(0, pool)));
        _fromWard = absorb > 0;
    }

    void AfterAbsorb(AuraEffect* /*effect*/, DamageInfo& /*damageInfo*/, uint32& absorbed)
    {
        if (!_fromWard)
            return;
        _fromWard = false;
        Player* player = GetTarget()->ToPlayer();
        AuraEffect* ward = player ? player->GetAuraEffect(WcmeVanguard::Ward, EFFECT_0) : nullptr;
        if (!ward)
            return;
        int32 const left = ward->GetAmount() - int32(absorbed);
        if (left > 0)
        {
            ward->ChangeAmount(left);
            return;
        }
        ward->ChangeAmount(0);
        ward->GetBase()->Remove(AURA_REMOVE_BY_ENEMY_SPELL);
        player->RemoveSpellCooldown(WcmeVanguard::Lunge, true);
    }

    void HandleApply(AuraEffect const* /*effect*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            for (uint32 spell : WcmeVanguard::CardTeaches)
                if (!player->HasSpell(spell))
                    player->learnSpell(spell, true);
    }

    void HandleRemove(AuraEffect const* /*effect*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        WcmeVanguard::Refund(player, player->GetAuraEffect(WcmeVanguard::Armed, EFFECT_0));
        player->RemoveAurasDueToSpell(WcmeVanguard::Armed);
        player->RemoveAurasDueToSpell(WcmeVanguard::Ward);
        player->RemoveAurasDueToSpell(WcmeVanguard::Drained);
        for (uint32 spell : WcmeVanguard::CardTeaches)
            player->removeSpell(spell, SPEC_MASK_ALL, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_phaseblade_vanguard::CheckProc);
        OnProc += AuraProcFn(spell_wcme_phaseblade_vanguard::HandleProc);
        OnEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_phaseblade_vanguard::Absorb, EFFECT_1);
        AfterEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_phaseblade_vanguard::AfterAbsorb, EFFECT_1);
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_phaseblade_vanguard::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_phaseblade_vanguard::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

    bool _fromWard = false;
};

// 9990088 - Overcharged Ward: gives back the mana it did not spend when it ends.
class spell_wcme_overcharged_ward : public AuraScript
{
    PrepareAuraScript(spell_wcme_overcharged_ward);

    void HandleRemove(AuraEffect const* effect, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            WcmeVanguard::Refund(player, const_cast<AuraEffect*>(effect));
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_overcharged_ward::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Overcharged Ward arms itself: in the Barrier with the card and two weapons, once Ward Drained is gone, it takes 25%
// of maximum mana and holds it. Out of the Barrier, or without two weapons, the held mana comes back.
class wcme_phaseblade_vanguard : public PlayerScript
{
public:
    wcme_phaseblade_vanguard() : PlayerScript("wcme_phaseblade_vanguard", {PLAYERHOOK_ON_UPDATE}) { }

    void OnPlayerUpdate(Player* player, uint32 /*diff*/) override
    {
        if (!player->HasAura(WcmeVanguard::Card))
            return;
        AuraEffect* armed = player->GetAuraEffect(WcmeVanguard::Armed, EFFECT_0);
        if (!WcmeVanguard::Ready(player))
        {
            if (armed)
            {
                WcmeVanguard::Refund(player, armed);
                armed->SetAmount(0);
                armed->GetBase()->Remove();
            }
            return;
        }
        if (armed || player->HasAura(WcmeVanguard::Ward) || player->HasAura(WcmeVanguard::Drained))
            return;
        uint32 const cost = CalculatePct(player->GetMaxPower(POWER_MANA), WcmeVanguard::WardCostPct);
        if (!cost || player->GetPower(POWER_MANA) < cost)
            return;
        player->ModifyPower(POWER_MANA, -int32(cost));
        if (Aura* aura = player->AddAura(WcmeVanguard::Armed, player))
            if (AuraEffect* effect = aura->GetEffect(EFFECT_0))
                effect->ChangeAmount(int32(cost));
    }
};

// 9990090 - Phase Lunge: out 15 yards striking the path, both weapons at the end, back after 0.8 sec striking for half.
class spell_wcme_phase_lunge : public SpellScript
{
    PrepareSpellScript(spell_wcme_phase_lunge);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !WcmeVanguard::Ready(player))
            return SPELL_FAILED_EQUIPPED_ITEM_CLASS;
        if (player->HasAuraType(SPELL_AURA_MOD_ROOT) || player->HasUnitState(UNIT_STATE_ROOT))
            return SPELL_FAILED_ROOTED;
        if (player->HasAura(WcmeVanguard::Lunging) || !WcmeVanguard::CanMove(player))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;
        Position const origin = player->GetPosition();
        Position const target = player->GetFirstCollisionPosition(WcmeVanguard::LungeDistance, 0.0f);
        std::vector<ObjectGuid> const path = WcmeVanguard::EnemiesOnPath(player, origin, target);
        uint32 const dashMs = WcmeVanguard::DashMs(origin, target);
        WcmeVanguard::Lasting(player, WcmeVanguard::Lunging, int32(dashMs * 2 + WcmeVanguard::LungePauseMs + 200));
        WcmeVanguard::Lasting(player, WcmeVanguard::Phasing, int32(dashMs));
        WcmeVanguard::Dash(player, target);

        player->m_Events.AddEventAtOffset([player, path]()
        {
            if (!player->IsAlive())
                return;
            WcmeVanguard::StrikePath(player, path, 100);
            Unit* enemy = player->GetSelectedUnit();
            if (!enemy || !player->IsValidAttackTarget(enemy) || !player->IsWithinMeleeRange(enemy))
                enemy = player->SelectNearbyTarget(nullptr, NOMINAL_MELEE_RANGE);
            if (enemy && player->IsValidAttackTarget(enemy) && player->IsWithinMeleeRange(enemy))
                WcmeVanguard::SwingBoth(player, enemy);
        }, Milliseconds(dashMs));

        player->m_Events.AddEventAtOffset([player, origin, target]()
        {
            if (!WcmeVanguard::CanMove(player) || player->GetExactDist(&origin) > WcmeVanguard::LungeDistance * 2.0f)
                return;
            Position back = origin;
            if (!player->IsWithinLOS(origin.GetPositionX(), origin.GetPositionY(), origin.GetPositionZ()))
                back = player->GetFirstCollisionPosition(player->GetExactDist2d(origin.GetPositionX(), origin.GetPositionY()),
                    player->GetRelativeAngle(origin.GetPositionX(), origin.GetPositionY()));
            Position const from = player->GetPosition();
            std::vector<ObjectGuid> const returnPath = WcmeVanguard::EnemiesOnPath(player, from, back);
            uint32 const returnMs = WcmeVanguard::DashMs(from, back);
            WcmeVanguard::Lasting(player, WcmeVanguard::Phasing, int32(returnMs));
            WcmeVanguard::Dash(player, back);
            player->m_Events.AddEventAtOffset([player, returnPath]()
            {
                if (player->IsAlive())
                    WcmeVanguard::StrikePath(player, returnPath, 50);
            }, Milliseconds(returnMs));
        }, Milliseconds(dashMs + WcmeVanguard::LungePauseMs));
    }

    void HandleAfterCast()
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (player->HealthBelowPct(50))
                player->ModifySpellCooldown(WcmeVanguard::Lunge, -6000);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_phase_lunge::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_phase_lunge::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
        AfterCast += SpellCastFn(spell_wcme_phase_lunge::HandleAfterCast);
    }
};

// 9990095 - Twin Strikes: both weapons swing at once (each counts as a landed auto attack for the ward).
class spell_wcme_twin_strikes : public SpellScript
{
    PrepareSpellScript(spell_wcme_twin_strikes);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !WcmeVanguard::Ready(player))
            return SPELL_FAILED_EQUIPPED_ITEM_CLASS;
        if (player->HasAura(WcmeVanguard::Lunging))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* enemy = GetHitUnit();
        if (player && enemy && enemy->IsAlive())
            WcmeVanguard::SwingBoth(player, enemy);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_twin_strikes::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_twin_strikes::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 9990096 - Phase Swap: swap places with an enemy and interrupt it; bosses are interrupted but not moved.
class spell_wcme_phase_swap : public SpellScript
{
    PrepareSpellScript(spell_wcme_phase_swap);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !WcmeVanguard::Ready(player))
            return SPELL_FAILED_EQUIPPED_ITEM_CLASS;
        if (player->HasAura(WcmeVanguard::Lunging) || !WcmeVanguard::CanMove(player))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* enemy = GetHitUnit();
        if (!player || !enemy || !enemy->IsAlive())
            return;
        enemy->InterruptNonMeleeSpells(false);
        if (WcmeVanguard::IsBoss(enemy) || enemy->GetVehicle() || enemy->GetVehicleKit() || enemy->IsInFlight())
            return;
        Position const mine = player->GetPosition();
        Position const theirs = enemy->GetPosition();
        player->NearTeleportTo(theirs.GetPositionX(), theirs.GetPositionY(), theirs.GetPositionZ(), player->GetOrientation());
        enemy->NearTeleportTo(mine.GetPositionX(), mine.GetPositionY(), mine.GetPositionZ(), enemy->GetOrientation());
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_phase_swap::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_phase_swap::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 9990097 - Disrupting Pulse: enemies within 10 yards of the target can't melee for 4 sec (9990098); bosses deal 30%
// less melee damage instead (9990099).
class spell_wcme_disrupting_pulse : public SpellScript
{
    PrepareSpellScript(spell_wcme_disrupting_pulse);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        return player && WcmeVanguard::Ready(player) ? SPELL_CAST_OK : SPELL_FAILED_EQUIPPED_ITEM_CLASS;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* center = GetHitUnit();
        if (!player || !center)
            return;
        std::list<Unit*> enemies;
        Acore::AnyUnfriendlyUnitInObjectRangeCheck check(center, player, 10.0f);
        Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(player, enemies, check);
        Cell::VisitObjects(center, searcher, 10.0f);
        if (std::find(enemies.begin(), enemies.end(), center) == enemies.end())
            enemies.push_back(center);
        for (Unit* enemy : enemies)
            if (enemy->IsAlive() && player->IsValidAttackTarget(enemy))
                player->AddAura(WcmeVanguard::IsBoss(enemy) ? WcmeVanguard::DisruptedBoss : WcmeVanguard::Disrupted, enemy);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_disrupting_pulse::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_disrupting_pulse::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

void AddSC_AscensionAdventurerCache()
{

'@
Edit-Core $file $anchor $replacement 'the AddSC_AscensionAdventurerCache loader'

Edit-Core $file "    RegisterSpellScript(spell_wcme_manaforged_barrier);`n" "    RegisterSpellScript(spell_wcme_manaforged_barrier);`n    new wcme_phaseblade_vanguard();`n    RegisterSpellScript(spell_wcme_phaseblade_vanguard);`n    RegisterSpellScript(spell_wcme_overcharged_ward);`n    RegisterSpellScript(spell_wcme_phase_lunge);`n    RegisterSpellScript(spell_wcme_twin_strikes);`n    RegisterSpellScript(spell_wcme_phase_swap);`n    RegisterSpellScript(spell_wcme_disrupting_pulse);`n" 'the Mana-forged Barrier script registration'
