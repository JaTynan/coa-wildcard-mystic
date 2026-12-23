# Phaseblade Vanguard (Legendary Mystic Enchant, card 1725442, spell 9990086; James, 16 Dec 2026): Mana-forged Barrier
# becomes a melee tank stance for any weapons (dual wield at first; any weapons, James 17 Dec). Design: https://claude.ai/artifact/Koeuj9EDrS66tWJhG3ezGR. Needs
# 60-manaforged-barrier.ps1 (its WcmeManaforged namespace and Power Surge state). Spells and card:
# client-patch/custom_spells.py and custom_cards.py; spell_proc, spell_bonus_data, spell_threat and
# wcme_enchant_teach rows: sql/enchants/327-phaseblade-vanguard.sql.
# - With the card, the Barrier's mana absorb (9990009) is half as strong (up to 45%); the 30% damage penalty stays
#   (James 18 Dec: the kit and synergies must make up for it). The stance's shield look moves from 701463 (client patch) to
#   a hidden aura (9990108) the Barrier keeps on you; with the card it is removed and Overcharged Ward wears that look
#   instead, so the shield shows only while the ward protects you (James 19 Dec). Overcharged Ward adds to it: ready (9990087) in the Barrier with any weapons, it fires when damage would leave you below 75% health
#   (9990088), and the ward stops the part of that hit under 75% and every later hit. It works like an automatic Mana
#   Shield (James 19 Dec): firing takes up to 20% of maximum mana and turns 15 of those 20 parts into the shield at Mana
#   Shield's rate (Arcane Shielding makes it bigger), raised by Empowered Mana Shield (percent, and the capstone's defense
#   rating part) and used-up Power Surge stacks (828577) the same way they raise Mana Shield (low mana, small ward). It
#   fades evenly to nothing over 10 sec. Whenever Ward Drained clears while the ward is up, it fires again at once and
#   refreshes (paying again) if the new ward is bigger than what is left, so attack speed sets how fast it burns mana. Ward Drained (9990089, 20 sec) follows; each auto attack or extra attack, landed or not (Windfury and
#   other triggered weapon strikes; in or out of the Barrier, James 17 Dec) takes off 75% of that weapon's base speed, doubled with one weapon (two-hander, or one-hander with a shield), so recharge per
#   second of swinging is the same for every setup (missed swings count; abilities and Lunge's strikes don't, James 19 Dec; James 18 Dec: a fully buffed attack-speed build reaches 100% ward uptime). Damage that breaks the ward makes Phase Lunge ready. A landed auto
#   attack can trigger Power Surge, at most once every 6 sec.
# - Ward up or down (James 19 Dec; all kept in the Legendary until tested, then split into Epics): Phase Lunge makes
#   attacks miss you for the whole lunge; Twin
#   Strikes' follow-ups add Arcane damage worth 10% of a standing ward, or give 1% maximum mana each when it is down;
#   Phase Swap fires a ready ward (so it can open a fight), or discharges a standing one into the marked enemies, split
#   between them (counts as a break); Disrupting Pulse (5% base mana) adds 2 sec to a standing ward.
# - Phase Mark (9990109, 15 sec, up to 5 stacks, James 19 Dec: the build's second mechanic): each stack makes the enemy
#   deal 3% less damage. Channeled Mana (277423, the Barrier's taunt) adds 1 stack (no marks on players for now); Phase Swap adds 3 to its
#   target and up to 4 enemies within 8 yards of where you land (and taunts only its target); Disrupting Pulse adds 3 to every
#   enemy within 10 yards of its target and then lowers the hit chance of every enemy carrying your mark. Phase Lunge's strikes pop the mark for Arcane damage (9990110) worth
#   15% of attack power or spell power, whichever is higher, per stack (James 19 Dec: no restrictive builds); Twin
#   Strikes' follow-up pops it as if it had 2 more stacks; Arcane damage from spells you cast or channel (Arcane Barrage, Arcane Shot,
#   Arcane Explosion, Arcane Missiles and the like; not procs) pops it too (spell_proc row in sql 327). Auto attacks don't pop it,
#   so marks stay up until you choose. Bosses hold at most 2 stacks (6%), so the mark never becomes a must-have raid
#   debuff. The burst can't miss. Each Vanguard keeps their own marks and adds to or pops only their own; only the
#   strongest mark on an enemy lowers its damage (James 19 Dec, like Sunder vs Expose Armor: another player must not strip
#   a tank's mitigation, and two Vanguards don't double it). Numbers are placeholders until tested.
# - Phase Lunge (9990090): dash 15 yards forward as fast as the core allows a dash (28 yards a second, or 4x run speed,
#   at most 50), striking up to 5 enemies in the path with your weapons (9990091, and 9990092 when dual wielding), swing
#   them at the end, and 0.75 sec later blink back to the start, facing the enemy, striking those on the way for half.
#   Phasing (9990093) makes attacks miss during each dash. Below 50% health its cooldown is 6 sec instead of 12.
# - Twin Strikes (9990095), Phase Swap (9990096) and Disrupting Pulse (9990097) are taught by the card's script while
#   it is on (reworked after James's test, 18 Dec). Twin Strikes: 30 sec, off the global cooldown, 10 sec less per
#   broken ward; leap at an enemy within 10 yards, and your next landed melee attack or ability is followed at once by a
#   strike with each weapon (9990106, 9990092). Phase Swap interrupts only what a normal interrupt could, moves only
#   free-moving creatures (not players, bosses, pets, totems, triggers, rooted or stunned creatures, creatures that never
#   move, training dummies, or grip-immune ones), hits the target with a small Arcane blast (9990104) and taunts only that target for 3 sec (9990105).
#   Disrupting Pulse (James 19 Dec: one long cooldown, 3 min, no charges): every enemy within 10 yards of the target
#   takes the small Arcane blast and gets 3 Phase Mark stacks, then every enemy within 40 yards carrying your mark has
#   5% less chance to hit per stack (25% at 5, 10% on a boss) for 6 sec (9990098).
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 60-manaforged-barrier.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Phaseblade Vanguard Legendary"

Edit-Core 'core/src/server/game/Entities/Player/Player.h' "    uint64 WcmeSurgeReady = 0;`n" "    uint64 WcmeSurgeReady = 0;`n    int32 WcmeWardFadePerSecond = 0;`n    uint32 WcmeWardFadeMs = 0;`n" 'the Mana-forged Barrier fields on Player (patch 60)'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'

$anchor = @'
            for (uint32 spell : {WcmeManaforged::Shield, WcmeManaforged::Penalty})
                if (!player->HasAura(spell))
                    player->AddAura(spell, player);
'@
$replacement = @'
            for (uint32 spell : {WcmeManaforged::Shield, WcmeManaforged::Penalty})
                if (!player->HasAura(spell))
                    player->AddAura(spell, player);
            // Wildcard (patch D2): the stance's look (9990108) shows unless Phaseblade Vanguard (9990086) moves it to its ward.
            if (player->HasAura(9990086))
            {
                if (player->HasAura(9990108))
                    player->RemoveAurasDueToSpell(9990108);
            }
            else if (!player->HasAura(9990108))
                player->AddAura(9990108, player);
'@
Edit-Core $file $anchor $replacement 'the Mana-forged Barrier stance auras loop'

$anchor = "        player->RemoveAurasDueToSpell(WcmeManaforged::Penalty);`n"
$replacement = "        player->RemoveAurasDueToSpell(WcmeManaforged::Penalty);`n        player->RemoveAurasDueToSpell(9990108);`n"
Edit-Core $file $anchor $replacement 'the Mana-forged Barrier stance exit'

$anchor = "        float share = 0.9f * float(target->GetPower(POWER_MANA)) / float(maxMana);`n"
$replacement = "        // Wildcard (patch D2): with Phaseblade Vanguard the mana absorb is half as strong; Overcharged Ward does the rest.`n        float share = (target->HasAura(9990086) ? 0.45f : 0.9f) * float(target->GetPower(POWER_MANA)) / float(maxMana);`n"
Edit-Core $file $anchor $replacement 'the Mana-forged Barrier absorb share'

$anchor = "void AddSC_AscensionAdventurerCache()`n{`n"
$replacement = @'
// Wildcard: Phaseblade Vanguard, the melee Mana-forged Barrier Legendary (patches/D2-phaseblade-vanguard.ps1).
#include "Creature.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "ScriptMgr.h"
#include <string_view>

namespace WcmeVanguard
{
    constexpr uint32 Card = 9990086;
    constexpr uint32 Armed = 9990087;
    constexpr uint32 Ward = 9990088;
    constexpr uint32 Drained = 9990089;
    constexpr uint32 Lunge = 9990090;
    constexpr uint32 Strike = 9990091;
    constexpr uint32 StrikeOffHand = 9990092;
    constexpr uint32 TwinStrikes = 9990095;
    constexpr uint32 TwinReady = 9990107;
    constexpr int32 TwinStrikesPerWardBreakMs = 10000;
    constexpr int32 TwinReadyMs = 15000;
    constexpr uint32 TwinFollowUp = 9990106;
    constexpr uint32 Phasing = 9990093;
    constexpr uint32 Lunging = 9990094;
    constexpr uint32 PulseBlast = 9990104;
    constexpr uint32 SwapTaunt = 9990105;
    constexpr uint32 PhaseMark = 9990109;
    constexpr uint32 MarkBurst = 9990110;
    constexpr uint32 ChanneledMana = 277423;
    constexpr int32 MarkBurstPowerPctPerStack = 15;
    constexpr uint8 TwinPopExtraStacks = 2;
    constexpr uint8 TauntMarkStacks = 1;
    constexpr uint8 AbilityMarkStacks = 3;
    constexpr uint8 MarkMaxStacks = 5;
    constexpr int32 PulseHitPctPerStack = 5;
    constexpr float PulseDisruptRadius = 40.0f;
    constexpr uint32 Disrupted = 9990098;
    constexpr int32 MarkPctPerStack = -3;
    constexpr uint8 BossMarkMaxStacks = 2;
    constexpr float SwapMarkRadius = 8.0f;
    constexpr size_t SwapMarkMaxTargets = 5;
    constexpr std::array<uint32, 3> CardTeaches = {9990095, 9990096, 9990097};
    constexpr uint32 WardCostPct = 20;
    constexpr uint32 WardShieldPct = 15;
    constexpr int32 WardFadeMs = 10000;
    constexpr uint32 WardFadeStepMs = 500;
    constexpr uint32 ManaShield = 1463;
    constexpr uint32 ManaShieldSurge = 828577;
    constexpr std::array<uint32, 3> EmpoweredManaShield = {102226, 102225, 102224};
    constexpr int32 WardThresholdPct = 75;
    constexpr int32 TwinWardDamagePct = 10;
    constexpr int32 TwinFollowUpManaPct = 1;
    constexpr int32 PulseWardExtraMs = 2000;
    constexpr float RechargePerSwingOfSpeed = 0.75f;
    constexpr float LungeDistance = 15.0f;
    constexpr float LungeMaxSpeed = 50.0f;
    constexpr float LungeCappedSpeed = 28.0f;
    constexpr float LungePathWidth = 2.5f;
    constexpr uint32 LungePauseMs = 750;
    constexpr uint32 BlinkVisual = 263;
    constexpr size_t LungeMaxTargets = 5;
    constexpr uint64 SurgeFromSwingsMs = 6000;

    inline bool Ready(Player const* player)
    {
        return player->IsAlive() && player->HasAura(WcmeManaforged::Stance) && player->HasAura(WcmeManaforged::Penalty) &&
            player->HasAura(Card);
    }

    inline int32 SwingRechargeMs(Player const* player, WeaponAttackType hand)
    {
        Item const* weapon = player->GetWeaponForAttack(hand, true);
        uint32 const speed = weapon ? weapon->GetTemplate()->Delay : player->GetAttackTime(hand);
        float const hands = player->HasOffhandWeaponForAttack() ? 1.0f : 2.0f;
        return int32(speed * RechargePerSwingOfSpeed * hands);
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

    inline float WardManaPerDamage(Player* player)
    {
        SpellInfo const* shield = sSpellMgr->GetSpellInfo(ManaShield);
        float const rate = shield ? shield->Effects[EFFECT_0].CalcValueMultiplier(player) : 1.0f;
        return rate > 0.0f ? rate : 1.0f;
    }

    inline int32 WardCapacity(Player* player, int32 pool)
    {
        int32 amount = int32(float(pool) * WardShieldPct / WardCostPct / WardManaPerDamage(player));
        for (uint32 empowered : EmpoweredManaShield)
        {
            AuraEffect const* rank = player->GetAuraEffect(empowered, EFFECT_0);
            if (!rank)
                continue;
            AddPct(amount, rank->GetAmount());
            amount += CalculatePct(int32(player->GetUInt32Value(
                static_cast<uint16>(PLAYER_FIELD_COMBAT_RATING_1) + CR_DEFENSE_SKILL)), rank->GetMiscValueB());
            break;
        }
        if (Aura const* surge = player->GetAura(ManaShieldSurge))
            AddPct(amount, surge->GetSpellInfo()->Effects[EFFECT_1].CalcValue(player) * surge->GetStackAmount());
        return std::max(1, amount);
    }

    inline int32 WardLeft(Player const* player)
    {
        AuraEffect const* ward = player->GetAuraEffect(Ward, EFFECT_0);
        return ward ? std::max(0, ward->GetAmount()) : 0;
    }

    inline void SetWardFade(Player* player, AuraEffect const* ward)
    {
        int32 const remaining = std::max(1, ward->GetBase()->GetDuration());
        player->WcmeWardFadePerSecond = int32(int64(ward->GetAmount()) * IN_MILLISECONDS / remaining);
        player->WcmeWardFadeMs = 0;
    }

    inline AuraEffect* FireWard(Player* player)
    {
        int32 const pool = int32(std::min<uint32>(player->GetPower(POWER_MANA),
            CalculatePct(player->GetMaxPower(POWER_MANA), WardCostPct)));
        if (pool <= 0)
            return nullptr;
        Aura* ward = player->GetAura(Ward);
        int32 const capacity = WardCapacity(player, pool);
        if (ward && capacity <= WardLeft(player))
            return nullptr;
        if (!player->AddAura(Drained, player))
            return nullptr;
        player->ModifyPower(POWER_MANA, -pool);
        player->RemoveAurasDueToSpell(Armed);
        if (ward)
        {
            ward->SetMaxDuration(WardFadeMs);
            ward->SetDuration(WardFadeMs);
        }
        else
            ward = player->AddAura(Ward, player);
        AuraEffect* wardEffect = ward ? ward->GetEffect(EFFECT_0) : nullptr;
        if (!wardEffect)
        {
            player->RemoveAurasDueToSpell(Drained);
            player->ModifyPower(POWER_MANA, pool);
            return nullptr;
        }
        wardEffect->ChangeAmount(capacity);
        SetWardFade(player, wardEffect);
        player->RemoveAurasDueToSpell(ManaShieldSurge);
        return wardEffect;
    }

    inline void FadeWard(Player* player, uint32 diff)
    {
        AuraEffect* ward = player->GetAuraEffect(Ward, EFFECT_0);
        if (!ward)
            return;
        player->WcmeWardFadeMs += diff;
        if (player->WcmeWardFadeMs < WardFadeStepMs)
            return;
        int32 const fade = int32(int64(player->WcmeWardFadePerSecond) * player->WcmeWardFadeMs / IN_MILLISECONDS);
        player->WcmeWardFadeMs = 0;
        int32 const left = ward->GetAmount() - fade;
        if (left > 0)
            ward->ChangeAmount(left);
        else
            ward->GetBase()->Remove(AURA_REMOVE_BY_EXPIRE);
    }

    inline void KeepStrongestMark(Unit* enemy)
    {
        std::vector<AuraEffect*> marks;
        auto const bounds = enemy->GetAppliedAuras().equal_range(PhaseMark);
        for (auto itr = bounds.first; itr != bounds.second; ++itr)
            if (!itr->second->GetBase()->IsRemoved())
                if (AuraEffect* effect = itr->second->GetBase()->GetEffect(EFFECT_0))
                    marks.push_back(effect);
        AuraEffect* strongest = nullptr;
        for (AuraEffect* effect : marks)
            if (!strongest || effect->GetBase()->GetStackAmount() > strongest->GetBase()->GetStackAmount())
                strongest = effect;
        for (AuraEffect* effect : marks)
        {
            int32 const amount = effect == strongest ? MarkPctPerStack * effect->GetBase()->GetStackAmount() : 0;
            if (effect->GetAmount() != amount)
                effect->ChangeAmount(amount);
        }
    }

    inline bool CanMark(Player* player, Unit* enemy)
    {
        return enemy && !enemy->IsPlayer() && enemy->IsAlive() && player->IsValidAttackTarget(enemy);
    }

    inline bool Mark(Player* player, Unit* enemy, uint8 stacks)
    {
        if (!CanMark(player, enemy))
            return false;
        uint8 const cap = IsBoss(enemy) ? BossMarkMaxStacks : MarkMaxStacks;
        Aura* mark = enemy->GetAura(PhaseMark, player->GetGUID());
        if (!mark)
        {
            mark = player->AddAura(PhaseMark, enemy);
            if (!mark)
                return false;
            --stacks;
        }
        int32 const room = std::max(0, int32(cap) - int32(mark->GetStackAmount()));
        int32 const added = std::min(int32(stacks), room);
        if (added > 0)
            mark->ModStackAmount(added);
        else
            mark->RefreshDuration();
        KeepStrongestMark(enemy);
        return true;
    }

    inline bool Pop(Player* player, Unit* enemy, uint8 extraStacks)
    {
        Aura* mark = enemy ? enemy->GetAura(PhaseMark, player->GetGUID()) : nullptr;
        if (!mark || !enemy->IsAlive())
            return false;
        int32 const stacks = mark->GetStackAmount() + extraStacks;
        mark->Remove();
        float const power = std::max(player->GetTotalAttackPowerValue(BASE_ATTACK),
            float(player->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_ARCANE)));
        int32 const damage = int32(std::max(power, player->GetTotalAttackPowerValue(RANGED_ATTACK))
            * MarkBurstPowerPctPerStack * stacks / 100);
        player->CastCustomSpell(MarkBurst, SPELLVALUE_BASE_POINT0, std::max(1, damage), enemy, true);
        return true;
    }

    inline void OnWardBroken(Player* player)
    {
        player->RemoveSpellCooldown(Lunge, true);
        player->ModifySpellCooldown(TwinStrikes, -TwinStrikesPerWardBreakMs);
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
        std::vector<Unit*> onPath;
        for (Unit* unit : nearby)
            if (unit->IsAlive() && player->IsValidAttackTarget(unit) && OnSegment(from, to, unit, LungePathWidth))
                onPath.push_back(unit);
        std::sort(onPath.begin(), onPath.end(), [&from](Unit const* a, Unit const* b) { return a->GetExactDist(&from) < b->GetExactDist(&from); });
        std::vector<ObjectGuid> path;
        for (Unit* unit : onPath)
            if (path.size() < LungeMaxTargets)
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
            Pop(player, enemy, 0);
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

    inline float DashSpeed(Player const* player)
    {
        return std::min(LungeMaxSpeed, std::max(LungeCappedSpeed, player->GetSpeed(MOVE_RUN) * 4.0f));
    }

    inline uint32 DashMs(Player const* player, Position const& from, Position const& to)
    {
        return uint32(from.GetExactDist(&to) / DashSpeed(player) * 1000.0f) + 100;
    }

    inline void Dash(Player* player, Position const& to)
    {
        player->GetMotionMaster()->MoveCharge(to.GetPositionX(), to.GetPositionY(), to.GetPositionZ(), DashSpeed(player));
        sScriptMgr->AnticheatSetUnderACKmount(player);
    }

    inline std::list<Unit*> EnemiesNear(Player* player, WorldObject* center, float radius)
    {
        std::list<Unit*> enemies;
        Acore::AnyUnfriendlyUnitInObjectRangeCheck check(center, player, radius);
        Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(player, enemies, check);
        Cell::VisitObjects(center, searcher, radius);
        if (Unit* unit = center->ToUnit())
            if (std::find(enemies.begin(), enemies.end(), unit) == enemies.end())
                enemies.push_back(unit);
        enemies.remove_if([player](Unit* enemy) { return !enemy->IsAlive() || !player->IsValidAttackTarget(enemy); });
        return enemies;
    }

    inline bool CanMove(Player const* player)
    {
        return player->IsAlive() && !player->HasUnitState(UNIT_STATE_ROOT | UNIT_STATE_STUNNED | UNIT_STATE_CONFUSED | UNIT_STATE_FLEEING) &&
            !player->GetVehicle() && !player->IsInFlight();
    }
}

// 9990086 - Phaseblade Vanguard: the card. Its hidden absorb (effect 1) is how Overcharged Ward stops damage; its proc
// (effect 0, sql/enchants/327) shortens Ward Drained on each auto attack or extra attack, landed or not (James 18 Dec:
// a fully buffed attack-speed build must reach 100% ward uptime), and landed ones can trigger Power Surge.
class spell_wcme_phaseblade_vanguard : public AuraScript
{
    PrepareAuraScript(spell_wcme_phaseblade_vanguard);

    uint64 _swingSurgeReady = 0;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damage = eventInfo.GetDamageInfo();
        if (!damage || !GetTarget()->IsPlayer())
            return false;
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return true;
        if (IsOwnStrike(spell))
            return false;
        return IsExtraAttack(spell, eventInfo.GetProcSpell()) ||
            (Landed(eventInfo) && GetTarget()->HasAura(WcmeVanguard::TwinReady) && spell->DmgClass == SPELL_DAMAGE_CLASS_MELEE);
    }

    static bool Landed(ProcEventInfo& eventInfo)
    {
        return (eventInfo.GetHitMask() & (PROC_HIT_NORMAL | PROC_HIT_CRITICAL)) && eventInfo.GetDamageInfo()->GetDamage() > 0;
    }

    static bool IsOwnStrike(SpellInfo const* spell)
    {
        return spell->Id == WcmeVanguard::Strike || spell->Id == WcmeVanguard::StrikeOffHand || spell->Id == WcmeVanguard::TwinFollowUp;
    }

    static bool IsWeaponStrike(SpellInfo const* spell)
    {
        return spell->HasEffect(SPELL_EFFECT_WEAPON_DAMAGE) || spell->HasEffect(SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL)
            || spell->HasEffect(SPELL_EFFECT_NORMALIZED_WEAPON_DMG) || spell->HasEffect(SPELL_EFFECT_WEAPON_PERCENT_DAMAGE);
    }

    static bool IsExtraAttack(SpellInfo const* spell, Spell const* cast)
    {
        return cast && cast->IsTriggered() && !IsOwnStrike(spell) && IsWeaponStrike(spell);
    }

    static void FollowUp(Player* player, Unit* enemy)
    {
        if (!enemy || !enemy->IsAlive() || !player->IsValidAttackTarget(enemy))
            return;
        player->CastCustomSpell(WcmeVanguard::TwinFollowUp, SPELLVALUE_BASE_POINT0, 100, enemy, true);
        WcmeVanguard::Pop(player, enemy, WcmeVanguard::TwinPopExtraStacks);
        Empower(player, enemy);
        WcmeVanguard::Recharge(player, WcmeVanguard::SwingRechargeMs(player, BASE_ATTACK));
        if (!player->HasOffhandWeaponForAttack())
            return;
        player->CastCustomSpell(WcmeVanguard::StrikeOffHand, SPELLVALUE_BASE_POINT0, 100, enemy, true);
        Empower(player, enemy);
        WcmeVanguard::Recharge(player, WcmeVanguard::SwingRechargeMs(player, OFF_ATTACK));
    }

    static void Empower(Player* player, Unit* enemy)
    {
        if (!player->HasAura(WcmeVanguard::Ward))
        {
            player->ModifyPower(POWER_MANA, int32(CalculatePct(player->GetMaxPower(POWER_MANA), WcmeVanguard::TwinFollowUpManaPct)));
            return;
        }
        if (int32 const charge = CalculatePct(WcmeVanguard::WardLeft(player), WcmeVanguard::TwinWardDamagePct))
            if (enemy->IsAlive())
                player->CastCustomSpell(WcmeVanguard::PulseBlast, SPELLVALUE_BASE_POINT0, charge, enemy, true);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        bool const attack = !spell || IsExtraAttack(spell, eventInfo.GetProcSpell());
        if (attack)
            WcmeVanguard::Recharge(player, WcmeVanguard::SwingRechargeMs(player, eventInfo.GetDamageInfo()->GetAttackType()));
        if (!Landed(eventInfo))
            return;
        if (Aura* twin = player->GetAura(WcmeVanguard::TwinReady))
        {
            twin->Remove();
            FollowUp(player, eventInfo.GetActionTarget());
        }
        if (!attack || !WcmeVanguard::Ready(player) || uint64(GameTime::GetGameTimeMS().count()) < _swingSurgeReady || !roll_chance_i(50))
            return;
        _swingSurgeReady = GameTime::GetGameTimeMS().count() + WcmeVanguard::SurgeFromSwingsMs;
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

        if (player->HasAura(WcmeVanguard::Ward))
        {
            absorb = std::min<uint32>(damage, uint32(WcmeVanguard::WardLeft(player)));
            _fromWard = true;
            return;
        }

        if (!player->HasAura(WcmeVanguard::Armed) || !WcmeVanguard::Ready(player))
            return;
        uint32 const threshold = player->CountPctFromMaxHealth(WcmeVanguard::WardThresholdPct);
        uint32 const health = player->GetHealth();
        if (health > threshold && health - threshold > damage)
            return;
        AuraEffect* wardEffect = WcmeVanguard::FireWard(player);
        if (!wardEffect)
            return;
        uint32 const underThreshold = health > threshold ? damage - (health - threshold) : damage;
        absorb = std::min<uint32>(underThreshold, uint32(WcmeVanguard::WardLeft(player)));
        _fromWard = true;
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
        WcmeVanguard::OnWardBroken(player);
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
        player->RemoveAurasDueToSpell(WcmeVanguard::Armed);
        player->RemoveAurasDueToSpell(WcmeVanguard::Ward);
        player->RemoveAurasDueToSpell(WcmeVanguard::Drained);
        player->RemoveAurasDueToSpell(WcmeVanguard::TwinReady);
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

// Overcharged Ward is ready (9990087) in the Barrier with the card once Ward Drained is gone.
class wcme_phaseblade_vanguard : public PlayerScript
{
public:
    wcme_phaseblade_vanguard() : PlayerScript("wcme_phaseblade_vanguard", {PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_SPELL_CAST}) { }

    void OnPlayerSpellCast(Player* player, Spell* spell, bool /*skipCheck*/) override
    {
        if (spell->GetSpellInfo()->Id == WcmeVanguard::ChanneledMana && player->HasAura(WcmeVanguard::Card))
            WcmeVanguard::Mark(player, spell->m_targets.GetUnitTarget(), WcmeVanguard::TauntMarkStacks);
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        if (!player->HasAura(WcmeVanguard::Card))
            return;
        WcmeVanguard::FadeWard(player, diff);
        bool const armed = player->HasAura(WcmeVanguard::Armed);
        if (!WcmeVanguard::Ready(player))
        {
            if (armed)
                player->RemoveAurasDueToSpell(WcmeVanguard::Armed);
            return;
        }
        if (player->HasAura(WcmeVanguard::Drained))
            return;
        if (player->HasAura(WcmeVanguard::Ward))
            WcmeVanguard::FireWard(player);
        else if (!armed)
            player->AddAura(WcmeVanguard::Armed, player);
    }
};

// 9990090 - Phase Lunge: out 15 yards striking the path, your weapons swing at the end, blink back after 0.75 sec striking the way back for half; a Phase Swap that lands first cancels the rest.
class spell_wcme_phase_lunge : public SpellScript
{
    PrepareSpellScript(spell_wcme_phase_lunge);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !WcmeVanguard::Ready(player))
            return SPELL_FAILED_ONLY_SHAPESHIFT;
        if (player->HasAuraType(SPELL_AURA_MOD_ROOT) || player->HasUnitState(UNIT_STATE_ROOT))
            return SPELL_FAILED_ROOTED;
        if (player->GetTransport())
            return SPELL_FAILED_NOT_ON_TRANSPORT;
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
        uint32 const dashMs = WcmeVanguard::DashMs(player, origin, target);
        WcmeVanguard::Lasting(player, WcmeVanguard::Lunging, int32(dashMs + WcmeVanguard::LungePauseMs + 200));
        WcmeVanguard::Lasting(player, WcmeVanguard::Phasing, int32(dashMs + WcmeVanguard::LungePauseMs + 200));
        WcmeVanguard::Dash(player, target);

        player->m_Events.AddEventAtOffset([player, path]()
        {
            if (!player->IsAlive() || !player->HasAura(WcmeVanguard::Lunging))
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
            if (!player->HasAura(WcmeVanguard::Lunging) || !WcmeVanguard::CanMove(player)
                || player->GetExactDist(&origin) > WcmeVanguard::LungeDistance * 2.0f)
                return;
            Position back = origin;
            if (!player->IsWithinLOS(origin.GetPositionX(), origin.GetPositionY(), origin.GetPositionZ()))
                back = player->GetFirstCollisionPosition(player->GetExactDist2d(origin.GetPositionX(), origin.GetPositionY()),
                    player->GetRelativeAngle(origin.GetPositionX(), origin.GetPositionY()));
            Position const from = player->GetPosition();
            std::vector<ObjectGuid> const returnPath = WcmeVanguard::EnemiesOnPath(player, from, back);
            Unit* enemy = player->GetSelectedUnit();
            float const facing = enemy && player->IsValidAttackTarget(enemy)
                ? back.GetAbsoluteAngle(enemy) : player->GetOrientation();
            WcmeVanguard::StrikePath(player, returnPath, 50);
            player->SendPlaySpellVisual(WcmeVanguard::BlinkVisual);
            player->NearTeleportTo(back.GetPositionX(), back.GetPositionY(), back.GetPositionZ(), facing);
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

// 9990095 - Twin Strikes (James, 18 Dec): off the global cooldown, 30 sec (10 sec less each time damage breaks Overcharged
// Ward); leap at an enemy within 10 yards and gain Twin Strikes Ready (9990107, 15 sec), which the card's proc spends on
// your next landed melee attack (auto attack or any melee ability) to follow up at once with a main hand strike (9990106) and, when dual wielding, an off-hand strike
// (9990092), 100% weapon damage each, double threat, each recharging Overcharged Ward like an auto attack.
class spell_wcme_twin_strikes : public SpellScript
{
    PrepareSpellScript(spell_wcme_twin_strikes);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !WcmeVanguard::Ready(player))
            return SPELL_FAILED_ONLY_SHAPESHIFT;
        if (player->HasAura(WcmeVanguard::Lunging))
            return SPELL_FAILED_DONT_REPORT;
        Unit* enemy = GetExplTargetUnit();
        if (enemy && !player->IsWithinMeleeRange(enemy))
        {
            if (player->HasAuraType(SPELL_AURA_MOD_ROOT) || player->HasUnitState(UNIT_STATE_ROOT))
                return SPELL_FAILED_ROOTED;
            if (player->GetTransport())
                return SPELL_FAILED_NOT_ON_TRANSPORT;
            if (!WcmeVanguard::CanMove(player))
                return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void HandleLeap(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* enemy = GetHitUnit();
        if (!player || !enemy)
            return;
        WcmeVanguard::Lasting(player, WcmeVanguard::TwinReady, WcmeVanguard::TwinReadyMs);
        if (player->IsWithinMeleeRange(enemy) || !WcmeVanguard::CanMove(player))
            return;
        float const gap = std::max(0.0f, player->GetExactDist2d(enemy) - enemy->GetCombatReach() - player->GetCombatReach());
        Position const spot = player->GetFirstCollisionPosition(gap, player->GetRelativeAngle(enemy));
        WcmeVanguard::Dash(player, spot);
        player->SetFacingToObject(enemy);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_twin_strikes::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_twin_strikes::HandleLeap, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 9990096 - Phase Swap (a projectile, 24 yards a second; landing ends a Phase Lunge so it doesn't blink back): swap places with a free-moving creature and interrupt what a normal interrupt could; then taunt
// (9990105, 3 sec) only the swapped enemy and hit it with a small Arcane blast (9990104); it and up to 4 enemies within
// 8 yards of where you land get 3 Phase Mark stacks, and a standing ward discharges between the ones marked (James 19 Dec).
class spell_wcme_phase_swap : public SpellScript
{
    PrepareSpellScript(spell_wcme_phase_swap);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !WcmeVanguard::Ready(player))
            return SPELL_FAILED_ONLY_SHAPESHIFT;
        if (player->GetTransport())
            return SPELL_FAILED_NOT_ON_TRANSPORT;
        if (!WcmeVanguard::CanMove(player))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* enemy = GetHitUnit();
        if (!player || !enemy || !enemy->IsAlive())
            return;
        player->RemoveAurasDueToSpell(WcmeVanguard::Lunging);
        player->RemoveAurasDueToSpell(WcmeVanguard::Phasing);
        Interrupt(enemy);
        bool const swap = CanSwapWith(enemy);
        std::list<Unit*> candidates = WcmeVanguard::EnemiesNear(player,
            swap ? static_cast<WorldObject*>(enemy) : player, WcmeVanguard::SwapMarkRadius);
        candidates.remove(enemy);
        candidates.push_front(enemy);
        if (swap)
        {
            Position const mine = player->GetPosition();
            Position const theirs = enemy->GetPosition();
            player->SendPlaySpellVisual(WcmeVanguard::BlinkVisual);
            player->NearTeleportTo(theirs.GetPositionX(), theirs.GetPositionY(), theirs.GetPositionZ(), player->GetOrientation());
            enemy->NearTeleportTo(mine.GetPositionX(), mine.GetPositionY(), mine.GetPositionZ(), enemy->GetOrientation());
        }
        player->CastSpell(enemy, WcmeVanguard::SwapTaunt, true);
        player->CastSpell(enemy, WcmeVanguard::PulseBlast, true);
        std::list<Unit*> marked;
        for (Unit* target : candidates)
            if (marked.size() < WcmeVanguard::SwapMarkMaxTargets
                && WcmeVanguard::Mark(player, target, WcmeVanguard::AbilityMarkStacks))
                marked.push_back(target);
        if (AuraEffect* ward = player->GetAuraEffect(WcmeVanguard::Ward, EFFECT_0))
            Discharge(player, ward, marked);
        else if (player->HasAura(WcmeVanguard::Armed))
            WcmeVanguard::FireWard(player);
    }

    static void Discharge(Player* player, AuraEffect* ward, std::list<Unit*> const& targets)
    {
        int32 const charge = WcmeVanguard::WardLeft(player);
        ward->ChangeAmount(0);
        ward->GetBase()->Remove(AURA_REMOVE_BY_DEFAULT);
        std::vector<Unit*> hit;
        for (Unit* target : targets)
            if (target->IsAlive() && hit.size() < WcmeVanguard::LungeMaxTargets)
                hit.push_back(target);
        if (charge > 0 && !hit.empty())
            for (Unit* target : hit)
                player->CastCustomSpell(WcmeVanguard::PulseBlast, SPELLVALUE_BASE_POINT0, charge / int32(hit.size()), target, true);
        WcmeVanguard::OnWardBroken(player);
    }

    static void Interrupt(Unit* enemy)
    {
        if (enemy->m_spellImmune[IMMUNITY_MECHANIC].count(MECHANIC_INTERRUPT))
            return;
        for (CurrentSpellTypes type : { CURRENT_GENERIC_SPELL, CURRENT_CHANNELED_SPELL })
        {
            Spell* spell = enemy->GetCurrentSpell(type);
            if (!spell || !spell->IsInterruptable())
                continue;
            SpellInfo const* info = spell->m_spellInfo;
            bool const casting = spell->getState() == SPELL_STATE_CASTING
                || (spell->getState() == SPELL_STATE_PREPARING && spell->GetCastTime() > 0);
            bool const flagged = type == CURRENT_GENERIC_SPELL
                ? (info->InterruptFlags & SPELL_INTERRUPT_FLAG_INTERRUPT) != 0
                : (info->ChannelInterruptFlags & CHANNEL_INTERRUPT_FLAG_INTERRUPT) != 0;
            if (casting && flagged && info->PreventionType == SPELL_PREVENTION_TYPE_SILENCE)
                enemy->InterruptSpell(type, false);
        }
    }

    static bool CanSwapWith(Unit* enemy)
    {
        Creature* creature = enemy->ToCreature();
        return creature && !WcmeVanguard::IsBoss(enemy) && !creature->IsTotem() && !creature->IsTrigger()
            && !creature->IsPet() && !creature->GetOwnerGUID() && !creature->GetCharmerGUID() && !creature->GetTransport() && !creature->HasUnitState(UNIT_STATE_ROOT | UNIT_STATE_STUNNED)
            && !creature->HasAuraType(SPELL_AURA_MOD_ROOT) && !creature->GetVehicle() && !creature->GetVehicleKit()
            && !creature->IsInFlight() && !creature->m_spellImmune[IMMUNITY_MECHANIC].count(MECHANIC_GRIP)
            && !creature->IsRooted() && !IsDummy(creature);
    }

    static bool IsDummy(Creature* creature)
    {
        std::string const& script = creature->GetScriptName();
        return script == "npc_training_dummy" || script == "npc_target_dummy"
            || creature->GetName().find("Dummy") != std::string::npos
            || creature->GetName().find("Simulator") != std::string::npos;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_phase_swap::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_phase_swap::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 9990109 - Phase Mark: each Vanguard keeps their own mark (only the strongest on an enemy lowers its damage); its
// owner's direct Arcane damage from spells they cast or channel pops it (James 19 Dec); not procs that fire on
// their own, the kit's own blasts, or a hit that sets off Twin Strikes (the follow-up pops it with 2 more stacks).
class spell_wcme_phase_mark : public AuraScript
{
    PrepareAuraScript(spell_wcme_phase_mark);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* actor = eventInfo.GetActor();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        if (!actor || !actor->IsPlayer() || actor->GetGUID() != GetCasterGUID() || !spell
            || spell->Id == WcmeVanguard::PulseBlast || spell->Id == WcmeVanguard::MarkBurst
            || !damage || !damage->GetDamage() || actor->HasAura(WcmeVanguard::TwinReady))
            return false;
        Spell const* cast = eventInfo.GetProcSpell();
        if (cast && cast->IsTriggered())
        {
            SpellInfo const* source = cast->GetTriggeredByAuraSpellInfo();
            return source && source->IsChanneled();
        }
        return true;
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        WcmeVanguard::Pop(eventInfo.GetActor()->ToPlayer(), GetTarget(), 0);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        WcmeVanguard::KeepStrongestMark(GetTarget());
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_phase_mark::HandleRemove, EFFECT_0,
            SPELL_AURA_MOD_DAMAGE_PERCENT_DONE, AURA_EFFECT_HANDLE_REAL);
        DoCheckProc += AuraCheckProcFn(spell_wcme_phase_mark::CheckProc);
        OnProc += AuraProcFn(spell_wcme_phase_mark::HandleProc);
    }
};

// 9990097 - Disrupting Pulse (3 min, James 19 Dec: the long blinding cooldown): every enemy within 10 yards of the
// target takes a small Arcane blast with high threat (9990104) and gets 3 Phase Mark stacks (9990109); then every enemy
// within 40 yards carrying your mark has 5% less chance to hit per stack for 6 sec (9990098); a standing ward lasts 2 sec more.
class spell_wcme_disrupting_pulse : public SpellScript
{
    PrepareSpellScript(spell_wcme_disrupting_pulse);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        return player && WcmeVanguard::Ready(player) ? SPELL_CAST_OK : SPELL_FAILED_ONLY_SHAPESHIFT;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* center = GetHitUnit();
        if (!player || !center)
            return;
        Aura* ward = player->GetAura(WcmeVanguard::Ward);
        if (ward)
        {
            ward->SetMaxDuration(ward->GetDuration() + WcmeVanguard::PulseWardExtraMs);
            ward->SetDuration(ward->GetMaxDuration());
            if (AuraEffect const* wardEffect = ward->GetEffect(EFFECT_0))
                WcmeVanguard::SetWardFade(player, wardEffect);
        }
        std::list<Unit*> enemies = WcmeVanguard::EnemiesNear(player, center, 10.0f);
        enemies.remove(center);
        enemies.push_front(center);
        for (Unit* enemy : enemies)
        {
            player->CastSpell(enemy, WcmeVanguard::PulseBlast, true);
            WcmeVanguard::Mark(player, enemy, WcmeVanguard::AbilityMarkStacks);
        }
        for (Unit* enemy : WcmeVanguard::EnemiesNear(player, player, WcmeVanguard::PulseDisruptRadius))
            if (Aura* mark = enemy->GetAura(WcmeVanguard::PhaseMark, player->GetGUID()))
            {
                int32 const hit = -WcmeVanguard::PulseHitPctPerStack * mark->GetStackAmount();
                AuraEffect const* stronger = enemy->GetAuraEffect(WcmeVanguard::Disrupted, EFFECT_0);
                if (stronger && stronger->GetCasterGUID() != player->GetGUID() && stronger->GetAmount() < hit)
                    continue;
                player->CastCustomSpell(enemy, WcmeVanguard::Disrupted, &hit, &hit, nullptr, true);
            }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_disrupting_pulse::CheckCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_disrupting_pulse::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 9990088 - Overcharged Ward: an absorb aura only so the client shows what is left on the health bar; the card's
// hidden absorb (9990086) does the absorbing, so this one never takes damage itself.
class spell_wcme_ward_shield : public AuraScript
{
    PrepareAuraScript(spell_wcme_ward_shield);

    void Absorb(AuraEffect* /*effect*/, DamageInfo& /*damageInfo*/, uint32& absorb)
    {
        absorb = 0;
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_ward_shield::Absorb, EFFECT_0);
    }
};

void AddSC_AscensionAdventurerCache()
{

'@
Edit-Core $file $anchor $replacement 'the AddSC_AscensionAdventurerCache loader'

Edit-Core $file "    RegisterSpellScript(spell_wcme_manaforged_barrier);`n" "    RegisterSpellScript(spell_wcme_manaforged_barrier);`n    new wcme_phaseblade_vanguard();`n    RegisterSpellScript(spell_wcme_phaseblade_vanguard);`n    RegisterSpellScript(spell_wcme_phase_lunge);`n    RegisterSpellScript(spell_wcme_twin_strikes);`n    RegisterSpellScript(spell_wcme_phase_swap);`n    RegisterSpellScript(spell_wcme_disrupting_pulse);`n    RegisterSpellScript(spell_wcme_phase_mark);`n    RegisterSpellScript(spell_wcme_ward_shield);`n" 'the Mana-forged Barrier script registration'
