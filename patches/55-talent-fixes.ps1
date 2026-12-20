# Talent fixes: talents whose Ascension tooltip does more than the AzerothCore data or scripts. Each talent is an
# aura script registered in the shared script loader (from 40-battlegrounds.ps1) and switched on by a row in
# sql/enchants/140-talent-fixes.sql. Run by the build from the workspace root. Throws if an anchor is gone.
# Listed in CHANGES.md. One GitHub issue per talent.
$ErrorActionPreference = 'Stop'

# ---- Backdraft (47258-47260, issue #152) and the Mystic Enchant Immolating Backdraft (271548)
Write-Host "Patch: Backdraft procs from Conflagrate, Shadowburn, Shadowfury and Mind Blast (and Immolate with Immolating Backdraft)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$include = "#include `"PlayerScript.h`"`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($include, $register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# AzerothCore's Backdraft procs only from Conflagrate (spell_proc family mask). Ascension's tooltip: "When you cast
# Conflagrate, Mind Blast, Shadowfury or Shadowburn"; Mind Blast is a Priest spell, so one family mask cannot cover
# it. The SQL row drops the family filter and this check picks the spells by family flags (every rank and copy).
$class = @'
// Wildcard: Backdraft triggers (issue #152).
class spell_wcme_backdraft : public AuraScript
{
    PrepareAuraScript(spell_wcme_backdraft);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        flag96 const& flags = spell->SpellFamilyFlags;
        if (spell->SpellFamilyName == SPELLFAMILY_WARLOCK)
        {
            if ((flags[0] & 0x80) || (flags[1] & (0x800000 | 0x1000))) // Shadowburn; Conflagrate, Shadowfury
                return true;
            return (flags[0] & 0x4) && GetTarget()->HasAura(271548);   // Immolate, with Immolating Backdraft
        }
        return spell->SpellFamilyName == SPELLFAMILY_PRIEST && (flags[0] & 0x2000); // Mind Blast
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_backdraft::CheckProc);
    }
};

'@
$text = $text.Replace($include, $include + "#include `"SpellInfo.h`"`n#include `"SpellScript.h`"`n")
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_backdraft);`n")
Set-Content $file $text -NoNewline
}

# ---- Nemesis capstone (rank 3, 63123, issue #150)
Write-Host "Patch: Nemesis rank 3 lets Hand of Gul'dan be cast twice within 6 seconds in Metamorphosis before its cooldown"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
$included = "#include `"SpellScript.h`"`n"
foreach ($anchor in @($register, $loader, $included)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# The talent's cooldown cuts work from the game data (class masks). Its rank 3 bonus does not: the data holds a hidden
# proc aura (863123) and helpers, but the order of events was in Ascension's server code. The rules, from the tooltip
# ("while in Metamorphosis, Hand of Gul'dan can be cast twice within 6 sec before going on cooldown"):
#   1. A Hand of Gul'dan cast in Metamorphosis form with rank 3 opens a window: the game's own buff 863121 (6 sec,
#      the one the tooltip names) goes on, and the spell's cooldown is cleared.
#   2. A second cast of the same spell while the buff is on closes the window; its cooldown stands.
#   3. The window also closes when the buff goes for any other reason (it runs out, death, a purge) or when the
#      character leaves Metamorphosis form; then the spell's normal cooldown starts at once, as if just cast.
#   4. A second cast that was started inside the window still counts if it finishes after (the spell has a 2 sec
#      cast; without this rule it would fail "not ready", or worse count as a new first cast).
# Never more than two casts per window and cooldown: each way out of the window ends with the cooldown running.
# Casts made by a proc (triggered) are ignored. Metamorphosis form counts whichever spell gave it (Metamorphosis,
# Dark Apotheosis and the rest), as the form is what the tooltip names. Bound by sql/enchants/140-talent-fixes.sql:
# the cast script to both learnable Hand of Gul'dan versions, the window script to 863121, the form script to every
# spell that gives Metamorphosis form.
$class = @'
// Wildcard: Nemesis capstone (issue #150).
#include "SpellMgr.h"
#include <algorithm>
#include <array>

constexpr uint32 WCME_NEMESIS_RANK_3 = 63123;
constexpr uint32 WCME_NEMESIS_WINDOW = 863121;
constexpr std::array<uint32, 2> WCME_HAND_OF_GULDAN = { 954611, 2304611 };

struct WcmeNemesisState : public DataMap::Base
{
    uint32 opener = 0;       // the Hand of Gul'dan version whose cooldown the open window cleared (0 = not known)
    bool consuming = false;  // true only while the second cast takes the window buff away
    bool pending = false;    // the window ended while a Hand of Gul'dan cast was still in progress (rule 4)
};

static WcmeNemesisState* WcmeNemesis(Player* player)
{
    return player->CustomData.GetDefault<WcmeNemesisState>("WcmeNemesisState");
}

static bool WcmeIsHandOfGuldan(uint32 spellId)
{
    return std::find(WCME_HAND_OF_GULDAN.begin(), WCME_HAND_OF_GULDAN.end(), spellId) != WCME_HAND_OF_GULDAN.end();
}

// Is the character in the middle of casting the Hand of Gul'dan that opened the window (or any, if not known)?
static bool WcmeCastingHandOfGuldan(Player* player, uint32 opener)
{
    Spell const* spell = player->GetCurrentSpell(CURRENT_GENERIC_SPELL);
    return spell && spell->getState() == SPELL_STATE_PREPARING && WcmeIsHandOfGuldan(spell->GetSpellInfo()->Id) &&
        (!opener || spell->GetSpellInfo()->Id == opener);
}

// Rule 3: the normal cooldown, with every modifier the character has, as after a cast; and the client is told.
static void WcmeStartHandOfGuldanCooldown(Player* player, uint32 opener)
{
    for (uint32 spellId : WCME_HAND_OF_GULDAN)
    {
        // A known opener always gets its cooldown back; without one (after a relog), only the versions it knows.
        if ((opener && spellId != opener) || (!opener && !player->HasSpell(spellId)) || player->HasSpellCooldown(spellId))
            continue;
        SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId);
        if (!spellInfo)
            continue;
        player->AddSpellAndCategoryCooldowns(spellInfo, 0);
        if (uint32 const left = player->GetSpellCooldownDelay(spellId))
        {
            WorldPacket data;
            player->BuildCooldownPacket(data, SPELL_COOLDOWN_FLAG_NONE, spellId, left);
            player->SendDirectMessage(&data);
        }
    }
}

static void WcmeFinishNemesisWindow(Player* player)
{
    WcmeNemesisState* state = WcmeNemesis(player);
    uint32 const opener = state->opener;
    state->opener = 0;
    state->pending = false;
    WcmeStartHandOfGuldanCooldown(player, opener);
}

// Rule 4: while the cast started in the window is still going, wait; if it ends without being cast, rule 3.
static void WcmeWatchPendingCast(Player* player)
{
    player->m_Events.AddEventAtOffset([player]()
    {
        WcmeNemesisState* state = WcmeNemesis(player);
        if (!state->pending)
            return;  // the cast went through and counted as the second cast
        if (player->IsInWorld() && WcmeCastingHandOfGuldan(player, state->opener))
            WcmeWatchPendingCast(player);
        else
            WcmeFinishNemesisWindow(player);
    }, 250ms);
}

class spell_wcme_nemesis_hand_of_guldan : public SpellScript
{
    PrepareSpellScript(spell_wcme_nemesis_hand_of_guldan);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || GetSpell()->IsTriggered())
            return;
        uint32 const spellId = GetSpellInfo()->Id;
        WcmeNemesisState* state = WcmeNemesis(player);

        if (state->pending)  // rule 4: started in the window, finished after it; its cooldown stands
        {
            state->pending = false;
            state->opener = 0;
            return;
        }
        if (player->HasAura(WCME_NEMESIS_WINDOW))  // rule 2
        {
            if (state->opener && spellId != state->opener)
                return;  // the other version: its own cooldown applies, the window stays
            state->consuming = true;
            player->RemoveAurasDueToSpell(WCME_NEMESIS_WINDOW);
            state->consuming = false;
            state->opener = 0;
            return;
        }
        // Rule 1.
        if (!player->HasAura(WCME_NEMESIS_RANK_3) || player->GetShapeshiftForm() != FORM_METAMORPHOSIS)
            return;
        player->AddAura(WCME_NEMESIS_WINDOW, player);
        if (!player->HasAura(WCME_NEMESIS_WINDOW))
            return;  // the buff did not stay on: no window, the normal cooldown stands
        state->opener = spellId;
        player->RemoveSpellCooldown(spellId, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_nemesis_hand_of_guldan::HandleAfterCast);
    }
};

class spell_wcme_nemesis_window : public AuraScript
{
    PrepareAuraScript(spell_wcme_nemesis_window);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        WcmeNemesisState* state = WcmeNemesis(player);
        if (state->consuming || !player->IsInWorld())
            return;  // the second cast (rule 2), or logging out (the buff is saved and comes back at login)
        if (WcmeCastingHandOfGuldan(player, state->opener))
        {
            state->pending = true;  // rule 4
            WcmeWatchPendingCast(player);
            return;
        }
        WcmeFinishNemesisWindow(player);  // rule 3
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_nemesis_window::AfterRemove, EFFECT_0,
            SPELL_AURA_ADD_PCT_MODIFIER, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_nemesis_form_end : public AuraScript
{
    PrepareAuraScript(spell_wcme_nemesis_form_end);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (!target->IsPlayer() || !target->HasAura(WCME_NEMESIS_WINDOW))
            return;
        // Checked on the next update, so that one Metamorphosis form replacing another does not close the window.
        target->m_Events.AddEventAtOffset([target]()
        {
            if (target->IsInWorld() && target->HasAura(WCME_NEMESIS_WINDOW) &&
                target->GetShapeshiftForm() != FORM_METAMORPHOSIS)
                target->RemoveAurasDueToSpell(WCME_NEMESIS_WINDOW);  // rule 3, through the window script
        }, 1ms);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_nemesis_form_end::AfterRemove, EFFECT_ALL,
            SPELL_AURA_MOD_SHAPESHIFT, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_nemesis_hand_of_guldan);`n    RegisterSpellScript(spell_wcme_nemesis_window);`n    RegisterSpellScript(spell_wcme_nemesis_form_end);`n")
Set-Content $file $text -NoNewline
}

# ---- Demonic Persistence (276506, issue #149; the Epic Mystic Enchant of the same spell too)
Write-Host "Patch: Demonic Persistence sacrifices the lowest-health Wild Imp on Incinerate and Mind Blast"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# CoA's own rule (coa_mystic_enchant_proc, unchanged) fires 276508 when Incinerate or Mind Blast is cast. 276508 is a
# "script spell": in the game data its effects only stand in for Ascension's server code (a hidden marker aura, the
# demon buff 276509, and the explosion 276511 centred on the caster). So it gave the demon a buff with no sacrifice,
# exploded around the warlock, and killed no imp. This script replaces those stand-ins with the tooltip's rules:
#   1. No living Wild Imp from Hand of Gul'dan (creatures 855350 and 855352) of the caster's: nothing happens.
#   2. Otherwise the one with the least health is sacrificed (equal health: the one closest to expiring). It casts the
#      explosion 276511 at itself (Fire, 8 yd, the warlock's spell power and kill credit) and dies.
#   3. The warlock gains a stack of 276513 (up to 4, 20 sec): Hand of Gul'dan's imps last 1 sec longer per stack
#      (game data, the same way Master Summoner lengthens them). The demon gains a stack of 276509 (+20% damage).
#   4. Every Wild Imp from Hand of Gul'dan the warlock has, and every one summoned while the stacks last, gets 276512
#      at the same number of stacks for the time the stacks have left (+20% damage per stack).
#   5. "Deteriorate over time": every Wild Imp from Hand of Gul'dan summoned by a warlock with the talent carries
#      990142, Ascension's own deterioration for this talent's Legendary version, at a fixed 4% of its health a second.
#      The longest an imp can live is 21 sec (12 base, +5 Master Summoner, +4 at 4 stacks), so at most 84% is lost: it
#      never dies of this alone, and the oldest imp is reliably the weakest (rule 2). Our copy ignores immunities,
#      cannot crit and deals fixed damage, so the rate is steady.
# 276509, 276512 and 990142 are given working data in sql/enchants/140-talent-fixes.sql. Bound to 276508 there too.
$class = @'
// Wildcard: Demonic Persistence (issue #149).
#include "AllCreatureScript.h"
#include "TemporarySummon.h"
#include <limits>
#include <vector>

constexpr uint32 WCME_DP_EXPLOSION = 276511;
constexpr uint32 WCME_DP_DEMON_DAMAGE = 276509;
constexpr uint32 WCME_DP_IMP_DAMAGE = 276512;
constexpr uint32 WCME_DP_STACKS = 276513;
constexpr uint32 WCME_DP_TALENT = 276506;
constexpr uint32 WCME_DP_DETERIORATION = 990142;

static bool WcmeIsHandOfGuldanImp(Unit const* unit)
{
    return unit && unit->IsInWorld() && unit->IsAlive() && unit->GetTypeId() == TYPEID_UNIT &&
        (unit->GetEntry() == 855350 || unit->GetEntry() == 855352);
}

static uint32 WcmeTimeLeft(Unit* unit)
{
    TempSummon* summon = unit->ToTempSummon();
    return summon ? summon->GetTimer() : std::numeric_limits<uint32>::max();
}

// Rule 4: the imp's damage stacks follow its owner's stacks of Demonic Persistence, and end with them.
static void WcmeEmpowerImp(Unit* owner, Unit* imp)
{
    Aura const* stacks = owner->GetAura(WCME_DP_STACKS);
    if (!stacks || stacks->GetDuration() <= 0)
        return;
    Aura* aura = imp->GetAura(WCME_DP_IMP_DAMAGE);
    if (!aura)
        aura = imp->AddAura(WCME_DP_IMP_DAMAGE, imp);
    if (!aura)
        return;
    aura->SetStackAmount(stacks->GetStackAmount());
    aura->SetMaxDuration(stacks->GetDuration());
    aura->SetDuration(stacks->GetDuration());
}

class spell_wcme_demonic_persistence_talent : public SpellScript
{
    PrepareSpellScript(spell_wcme_demonic_persistence_talent);

    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);  // the stand-in demon buff and the explosion around the caster
    }

    void PreventMarker(SpellEffIndex /*effIndex*/)
    {
        PreventHitAura();  // the stand-in hidden marker aura
    }

    void HandleCast()
    {
        Unit* owner = GetCaster();
        if (!owner)
            return;
        std::vector<Unit*> const minions(owner->m_Controlled.begin(), owner->m_Controlled.end());
        Unit* imp = nullptr;
        for (Unit* minion : minions)
            if (WcmeIsHandOfGuldanImp(minion) && (!imp || minion->GetHealth() < imp->GetHealth() ||
                (minion->GetHealth() == imp->GetHealth() && WcmeTimeLeft(minion) < WcmeTimeLeft(imp))))
                imp = minion;
        if (!imp)
            return;  // rule 1
        imp->CastSpell(imp, WCME_DP_EXPLOSION, true, nullptr, nullptr, owner->GetGUID());  // rule 2
        imp->KillSelf(false);
        owner->CastSpell(owner, WCME_DP_STACKS, true);  // rule 3
        owner->CastSpell(owner, WCME_DP_DEMON_DAMAGE, true);
        for (Unit* minion : minions)  // rule 4
            if (WcmeIsHandOfGuldanImp(minion))
                WcmeEmpowerImp(owner, minion);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_demonic_persistence_talent::PreventTrigger, EFFECT_ALL,
            SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_demonic_persistence_talent::PreventTrigger, EFFECT_ALL,
            SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHit += SpellEffectFn(spell_wcme_demonic_persistence_talent::PreventTrigger, EFFECT_ALL,
            SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_demonic_persistence_talent::PreventTrigger, EFFECT_ALL,
            SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_demonic_persistence_talent::PreventMarker, EFFECT_0,
            SPELL_EFFECT_APPLY_AURA);
        OnCast += SpellCastFn(spell_wcme_demonic_persistence_talent::HandleCast);
    }
};

// Rules 4 and 5 for each new Wild Imp from Hand of Gul'dan.
class wcme_demonic_persistence_new_imps : public AllCreatureScript
{
public:
    wcme_demonic_persistence_new_imps() : AllCreatureScript("wcme_demonic_persistence_new_imps") { }

    void OnCreatureAddWorld(Creature* creature) override
    {
        if (!creature->IsSummon() || (creature->GetEntry() != 855350 && creature->GetEntry() != 855352))
            return;
        Unit* owner = creature->GetOwner();
        if (!owner)
            return;
        if (owner->HasAura(WCME_DP_TALENT))  // rule 5
            creature->AddAura(WCME_DP_DETERIORATION, creature);
        if (owner->HasAura(WCME_DP_STACKS))  // rule 4
            WcmeEmpowerImp(owner, creature);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_demonic_persistence_talent);`n    new wcme_demonic_persistence_new_imps();`n")
Set-Content $file $text -NoNewline
}

# ---- Ability companions (talent companions batch 4: Thrust, Two-Handed Weapon Mastery)
Write-Host "Patch: passives held by an ability (wcme_spell_companion): while a player knows the ability, they have the passive"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# Some abilities keep part of their effect in a hidden passive that Ascension's server gave to whoever knew the
# ability (Thrust's armour-ignore, 274337). A plain link needs an aura to hang off, and an active ability has none;
# this core has no spell_learn_spell table either. So: a table, wcme_spell_companion (ability_spell, passive_spell,
# flags), read at start-up. While a player knows ability_spell they have the aura passive_spell, and lose it when
# they no longer do. flags 1: only while no weapon is in the off hand (Two-Handed Weapon Mastery: a single two-handed
# weapon, not with Titan's Grip). A passive with an item requirement is held only while the gear fits it; a linked
# aura could not do this, because the core takes it off with the weapon and never puts it back.
# Checked at login, when a listed ability is learnt or forgotten, and when gear changes for a player who knows a
# gear-dependent ability; each check runs 200 ms later, so the change has settled. The aura is not saved: login
# puts it back. Empty table (the default): nothing happens. Rows in sql/enchants/144-ability-companions.sql.
$class = @'
// Wildcard: passives held by an ability (wcme_spell_companion).
#include "DatabaseEnv.h"
#include "ObjectAccessor.h"
#include "WorldScript.h"
#include <unordered_map>
#include <unordered_set>

struct WcmeSpellCompanion
{
    uint32 Ability;
    uint32 Passive;
    uint32 Flags;
};

constexpr uint32 WCME_COMPANION_NO_OFFHAND_WEAPON = 1;

extern void (*WcmeItemAurasApplied)(Player*); // defined in Player.cpp (this patch)

std::vector<WcmeSpellCompanion> WcmeSpellCompanions;
std::unordered_set<uint32> WcmeSpellCompanionAbilities;
std::vector<uint32> WcmeGearDependentAbilities;

void WcmeSyncSpellCompanions(Player* player)
{
    if (!player || !player->IsInWorld() || WcmeSpellCompanions.empty())
        return;
    // One passive may be held by several abilities: hold it if any of them allows it.
    std::unordered_map<uint32, bool> wanted;
    for (WcmeSpellCompanion const& row : WcmeSpellCompanions)
    {
        // A talent learnt through a classic talent tree sits in the talent map, not the spell map.
        bool hold = player->HasSpell(row.Ability) || player->HasTalent(row.Ability, player->GetActiveSpec());
        // Any off-hand weapon counts, broken or disarmed too: it is still in the hand.
        if (hold && (row.Flags & WCME_COMPANION_NO_OFFHAND_WEAPON) && player->GetWeaponForAttack(OFF_ATTACK, false))
            hold = false;
        if (hold)
            if (SpellInfo const* info = sSpellMgr->GetSpellInfo(row.Passive))
                if (info->EquippedItemClass != -1 && !player->HasItemFitToSpellRequirements(info))
                    hold = false;
        wanted[row.Passive] = wanted[row.Passive] || hold;
    }
    for (auto const& [passive, hold] : wanted)
    {
        if (hold && !player->HasAura(passive))
            player->CastSpell(player, passive, true);
        else if (!hold && player->HasAura(passive))
            player->RemoveAurasDueToSpell(passive);
    }
}

void WcmeQueueSpellCompanionSync(Player* player)
{
    ObjectGuid const guid = player->GetGUID();
    player->m_Events.AddEventAtOffset([guid]()
    {
        if (Player* target = ObjectAccessor::FindPlayer(guid))
            WcmeSyncSpellCompanions(target);
    }, 200ms);
}

// Gear-dependent passives: the core strips them on unequip, disarm and when the weapon breaks, and on the way back
// only re-adds passives in the player's own spell and talent maps. Ours are in neither, so Player.cpp calls this
// whenever it re-applies item-dependent auras (equip, disarm ending, repair, leaving a form).
bool WcmeKnowsGearDependentAbility(Player* player)
{
    for (uint32 ability : WcmeGearDependentAbilities)
        if (player->HasSpell(ability) || player->HasTalent(ability, player->GetActiveSpec()))
            return true;
    return false;
}

void WcmeOnItemDependentAurasApplied(Player* player)
{
    if (player && WcmeKnowsGearDependentAbility(player))
        WcmeQueueSpellCompanionSync(player);
}

class wcme_spell_companions_world : public WorldScript
{
public:
    wcme_spell_companions_world() : WorldScript("wcme_spell_companions_world", { WORLDHOOK_ON_STARTUP }) { }

    void OnStartup() override
    {
        WcmeSpellCompanions.clear();
        WcmeSpellCompanionAbilities.clear();
        WcmeGearDependentAbilities.clear();
        if (!WorldDatabase.Query("SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() "
            "AND TABLE_NAME = 'wcme_spell_companion'"))
            return;
        if (QueryResult result = WorldDatabase.Query("SELECT ability_spell, passive_spell, flags FROM wcme_spell_companion"))
            do
            {
                Field* fields = result->Fetch();
                WcmeSpellCompanion row{ fields[0].Get<uint32>(), fields[1].Get<uint32>(), fields[2].Get<uint32>() };
                SpellInfo const* passive = sSpellMgr->GetSpellInfo(row.Passive);
                if (!passive || !sSpellMgr->GetSpellInfo(row.Ability))
                {
                    LOG_ERROR("sql.sql", "wcme_spell_companion: ability {} or passive {} does not exist", row.Ability, row.Passive);
                    continue;
                }
                WcmeSpellCompanions.push_back(row);
                WcmeSpellCompanionAbilities.insert(row.Ability);
                if ((row.Flags & WCME_COMPANION_NO_OFFHAND_WEAPON) || passive->EquippedItemClass != -1)
                    WcmeGearDependentAbilities.push_back(row.Ability);
            } while (result->NextRow());
        WcmeItemAurasApplied = &WcmeOnItemDependentAurasApplied;
        LOG_INFO("server.loading", ">> Loaded {} ability companions (wcme_spell_companion)", WcmeSpellCompanions.size());
    }
};

class wcme_spell_companions_player : public PlayerScript
{
public:
    wcme_spell_companions_player() : PlayerScript("wcme_spell_companions_player", { PLAYERHOOK_ON_LOGIN,
        PLAYERHOOK_ON_LEARN_SPELL, PLAYERHOOK_ON_FORGOT_SPELL, PLAYERHOOK_ON_PLAYER_LEARN_TALENTS,
        PLAYERHOOK_ON_TALENTS_RESET, PLAYERHOOK_ON_UNEQUIP_ITEM }) { }

    void OnPlayerLogin(Player* player) override
    {
        if (!WcmeSpellCompanions.empty())
            WcmeQueueSpellCompanionSync(player);
    }

    void OnPlayerLearnSpell(Player* player, uint32 spellId) override
    {
        if (WcmeSpellCompanionAbilities.count(spellId))
            WcmeQueueSpellCompanionSync(player);
    }

    void OnPlayerForgotSpell(Player* player, uint32 spellId) override
    {
        if (WcmeSpellCompanionAbilities.count(spellId))
            WcmeQueueSpellCompanionSync(player);
    }

    void OnPlayerLearnTalents(Player* player, uint32 /*talentId*/, uint32 /*talentRank*/, uint32 spellId) override
    {
        if (WcmeSpellCompanionAbilities.count(spellId))
            WcmeQueueSpellCompanionSync(player);
    }

    void OnPlayerTalentsReset(Player* player, bool /*noCost*/) override
    {
        if (!WcmeSpellCompanions.empty())
            WcmeQueueSpellCompanionSync(player);
    }

    // Equipping is covered by the Player.cpp call above. Unequipping is not (the core only strips there), and a
    // free off-hand can be what makes a passive due, so moving an item to a bag checks again. Selling or
    // destroying an equipped item fires no hook: the passive then waits for the next gear change or login.
    void OnPlayerUnequip(Player* player, Item* /*item*/) override
    {
        if (WcmeKnowsGearDependentAbility(player))
            WcmeQueueSpellCompanionSync(player);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_spell_companions_world();`n    new wcme_spell_companions_player();`n")
Set-Content $file $text -NoNewline
}
& {
# The core's own re-apply of item-dependent auras tells the ability-companion code (above) to check again. A plain
# function pointer, set by that code at start-up, keeps the game library from depending on the coa one.
$file = 'core/src/server/game/Entities/Player/Player.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$head = "void Player::ApplyItemDependentAuras(Item* item, bool apply)`n{`n    if (apply)`n    {`n"
$tail = "                AddAura(spellId, this);`n        }`n    }`n    else`n        RemoveItemDependentAurasAndCasts(item);`n}`n"
foreach ($anchor in @($head, $tail)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Player::ApplyItemDependentAuras was not found exactly once in $file" }
}
$text = $text.Replace($head, "void (*WcmeItemAurasApplied)(Player*) = nullptr; // set by the ability-companion code (patch 55)`n`n" + $head)
$text = $text.Replace($tail, "                AddAura(spellId, this);`n        }`n`n        if (WcmeItemAurasApplied)`n            WcmeItemAurasApplied(this);`n    }`n    else`n        RemoveItemDependentAurasAndCasts(item);`n}`n")
Set-Content $file $text -NoNewline
}

# ---- Capped aura extensions (talent companions batch 4: Battle Fatigue)
Write-Host "Patch: effect 173 (refresh aura) can cap the total extension of one application"
& {
# Ascension's effect 173 sets an aura's duration (second value 0) or adds to it (any other value). Its data uses
# only 0 and 1, so a second value of 2 or more now means: add, but at most that many ms in total per application of
# the aura, the way Glyph of Shred caps its Rip extensions. Each extension also raises the aura's max duration by
# the same amount, and a fresh application resets the max (Aura::RefreshTimers), so "max minus base" is what has
# been added since the aura was applied. With a cap, only the caster's own copy of the aura is extended: two
# players with the talent on one target each extend their own debuff. Battle Fatigue uses it (sql/enchants/145).
$file = 'core/src/server/game/Spells/SpellEffects.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "    int32 duration = effect.MiscValueB ? aura->GetDuration() + damage : damage;`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: EffectAscensionRefreshAura's duration line was not found exactly once in $file" }
$cap = @'
    if (effect.MiscValueB > 1 && damage > 0)
    {
        aura = target->GetAura(effect.MiscValue, m_caster->GetGUID());
        if (!aura)
            return;
        int32 const base = aura->CalcMaxDuration();
        if (base <= 0)
            return;
        int32 const add = std::min<int32>(damage, base + effect.MiscValueB - aura->GetMaxDuration());
        if (add <= 0)
            return;
        aura->SetMaxDuration(aura->GetMaxDuration() + add);
        aura->SetDuration(aura->GetDuration() + add);
        return;
    }

'@
$text = $text.Replace($anchor, $cap.Replace("`r`n", "`n") + "`n" + $anchor)
Set-Content $file $text -NoNewline
}

# ---- Percent-of-damage companions (aura 354) the core does not list (talent companions batch 4: Harbinger of
#      Plague, Reave)
Write-Host "Patch: Harbinger of Plague and Reave deal their share of damage (aura 354 scripts)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# Ascension's aura 354 deals a percentage of the triggering damage as another spell. The core runs it only for its
# own list of spells (AuraEffect::CheckEffectProc and HandleAscensionPercentEventProc); for any other spell it asks
# the aura's scripts whether to proc and then does nothing. These scripts answer and do the casting, so the core's
# code is not touched. Each needs its spell_proc row and binding (sql/enchants/146).
$class = @'
static int32 WcmePercentOfDamage(uint32 damage, int32 pct)
{
    return pct <= 0 ? 0 : int32(std::min<uint64>(std::numeric_limits<int32>::max(), uint64(damage) * uint32(pct) / 100));
}

// Wildcard: Harbinger of Plague (talent 276427, companion 276433). While a Harbinger of Plague buff from Wrath is on
// you (276430 or 276432), Haunt also hits up to 10 enemies near its target for 30% of its damage (276435).
class spell_wcme_harbinger_of_plague : public AuraScript
{
    PrepareAuraScript(spell_wcme_harbinger_of_plague);

    bool CheckProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return owner && eventInfo.GetActor() == owner && target && target != owner && damage && damage->GetDamage() &&
            aurEff->GetAmount() > 0 && (owner->HasAura(276430) || owner->HasAura(276432));
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        int32 const amount = WcmePercentOfDamage(eventInfo.GetDamageInfo()->GetDamage(), aurEff->GetAmount());
        if (amount)
            GetTarget()->CastCustomSpell(eventInfo.GetActionTarget(), 276435, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckEffectProc += AuraCheckEffectProcFn(spell_wcme_harbinger_of_plague::CheckProc, EFFECT_0, SPELL_AURA_ASCENSION_PROC_PERCENT_EVENT);
        OnEffectProc += AuraEffectProcFn(spell_wcme_harbinger_of_plague::HandleProc, EFFECT_0, SPELL_AURA_ASCENSION_PROC_PERCENT_EVENT);
    }
};

// Harbinger's Bile (276435) hits enemies around Haunt's target; from Harbinger of Plague it spares that target,
// which Haunt itself already hit ("nearby targets"). Any other use of the spell is left alone.
class spell_wcme_harbinger_bile : public SpellScript
{
    PrepareSpellScript(spell_wcme_harbinger_bile);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        SpellInfo const* from = GetTriggeringSpell();
        if (from && from->Id == 276433)
            if (Unit* primary = GetSpell()->GetOriginalTarget()) // the explicit unit is dropped for a destination spell
                targets.remove(primary);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_harbinger_bile::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

// Wildcard: Reave (280990-280997, the Hero version; its passive 280998 is held by wcme_spell_companion). Each hit adds
// Shadow damage as a share of Reave's damage, per condition met: behind the enemy (effect 0, 100%, 280999), the
// enemy below 35% health before the hit (effect 1, 125%, 281000), the enemy bleeding (effect 2, 100%, 281001). The
// conditions are the ones the core uses for the Bloodmage class's own Reave (AscensionBloodmageSecondary.cpp).
class spell_wcme_reave_passive : public AuraScript
{
    PrepareAuraScript(spell_wcme_reave_passive);

    bool CheckProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!owner || eventInfo.GetActor() != owner || !target || target == owner || !damage || !damage->GetDamage() ||
            !spell || spell->Id < 280990 || spell->Id > 280997 || aurEff->GetAmount() <= 0)
            return false;
        switch (aurEff->GetEffIndex())
        {
            case EFFECT_0:
                return !target->HasInArc(float(M_PI), owner);
            case EFFECT_1:
                return (uint64(target->GetHealth()) + damage->GetDamage()) * 100 < uint64(target->GetMaxHealth()) * 35;
            default:
                return target->HasAuraState(AURA_STATE_BLEEDING);
        }
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        uint32 const trigger = GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell;
        int32 const amount = WcmePercentOfDamage(eventInfo.GetDamageInfo()->GetDamage(), aurEff->GetAmount());
        if (amount && sSpellMgr->GetSpellInfo(trigger))
            GetTarget()->CastCustomSpell(eventInfo.GetActionTarget(), trigger, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckEffectProc += AuraCheckEffectProcFn(spell_wcme_reave_passive::CheckProc, EFFECT_ALL, SPELL_AURA_ASCENSION_PROC_PERCENT_EVENT);
        OnEffectProc += AuraEffectProcFn(spell_wcme_reave_passive::HandleProc, EFFECT_ALL, SPELL_AURA_ASCENSION_PROC_PERCENT_EVENT);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_harbinger_of_plague);`n    RegisterSpellScript(spell_wcme_harbinger_bile);`n    RegisterSpellScript(spell_wcme_reave_passive);`n")
Set-Content $file $text -NoNewline
}

# ---- Talent companion scripts (talent companions batch 4, part 4: Beacon of Virtue, Holy Concentration, Pack
#      Leader, Flare Strike, Bloodletting, Corrupted Bear Form)
Write-Host "Patch: talent companion scripts (Beacon of Virtue, Holy Concentration, Pack Leader, Flare Strike, Bloodletting, Corrupted Bear Form)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# Six talents whose hidden companion or scaling lived in Ascension's own server code. The rows that hold each companion
# and give the scripts their proc rules are in sql/enchants/147-talent-companion-scripts.sql.
$class = @'
// Wildcard (patch 55, talent companions part 4): does the target carry an aura of this class family and flag
// (SpellFamilyFlags[0]) from this caster? Rend 4/0x20, Rupture 8/0x100000, Hunter's Mark 9/0x400.
static bool WcmeHasOwnFamilyAura(Unit const* target, ObjectGuid caster, uint32 family, uint32 flags0)
{
    for (auto const& [id, application] : target->GetAppliedAuras())
    {
        Aura const* aura = application->GetBase();
        SpellInfo const* info = aura->GetSpellInfo();
        if (info->SpellFamilyName == family && (info->SpellFamilyFlags[0] & flags0) && aura->GetCasterGUID() == caster)
            return true;
    }
    return false;
}

// Ascension's class-script auras (aura 112) carry a script id in MiscValue; ours read them by that id. A class mask on
// the aura effect limits it to those spells, as the core's own spell modifiers do.
static int32 WcmeClassScriptPct(Unit const* unit, int32 script, SpellInfo const* spell)
{
    int32 pct = 0;
    for (AuraEffect const* effect : unit->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS))
        if (effect->GetMiscValue() == script &&
            (!effect->GetSpellInfo()->Effects[effect->GetEffIndex()].SpellClassMask || effect->IsAffectedOnSpell(spell)))
            pct += effect->GetAmount();
    return pct;
}

// The player and their party or raid members within range (the player alone when not grouped).
static std::vector<Unit*> WcmeGroupWithin(Player* player, float range)
{
    std::vector<Unit*> units{ player };
    if (Group* group = player->GetGroup())
        for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
            if (Player* member = ref->GetSource())
                if (member != player && member->IsInWorld() && member->IsAlive() && member->IsInMap(player) &&
                    member->IsWithinDistInMap(player, range))
                    units.push_back(member);
    return units;
}

// Beacon of Virtue (277680): beacons the target and up to 4 injured allies of its party near it (the most injured
// first) with 277682 for 10 sec. The heal itself is the companion's (277684, held by wcme_spell_companion). The caster
// keeps the list of what it beaconed last, so the heals reach every beacon, in a group or not, pets included.
struct WcmeBeaconTargets final : DataMap::Base
{
    std::vector<ObjectGuid> Targets;
};
constexpr char WcmeBeaconTargetsKey[] = "wcme_beacon_of_virtue_targets";

class spell_wcme_beacon_of_virtue : public SpellScript
{
    PrepareSpellScript(spell_wcme_beacon_of_virtue);

    void ClearTargets()
    {
        GetCaster()->CustomData.GetDefault<WcmeBeaconTargets>(WcmeBeaconTargetsKey)->Targets.clear();
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* primary = GetExplTargetUnit();
        targets.remove_if([primary](WorldObject* object)
        {
            Unit* unit = object->ToUnit();
            return !unit || unit == primary || !unit->IsAlive() || unit->IsFullHealth();
        });
        targets.sort([](WorldObject* left, WorldObject* right)
        {
            return left->ToUnit()->GetHealthPct() < right->ToUnit()->GetHealthPct();
        });
        uint32 const others = GetSpellInfo()->MaxAffectedTargets > 1 ? GetSpellInfo()->MaxAffectedTargets - 1 : 4;
        if (targets.size() > others)
            targets.resize(others);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
        {
            GetCaster()->CastSpell(target, 277682, true);
            GetCaster()->CustomData.GetDefault<WcmeBeaconTargets>(WcmeBeaconTargetsKey)->Targets.push_back(target->GetGUID());
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_beacon_of_virtue::FilterTargets, EFFECT_0, TARGET_UNIT_LASTTARGET_AREA_PARTY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_beacon_of_virtue::FilterTargets, EFFECT_1, TARGET_UNIT_LASTTARGET_AREA_PARTY);
        BeforeCast += SpellCastFn(spell_wcme_beacon_of_virtue::ClearTargets);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_beacon_of_virtue::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// Beacon of Virtue's companion (277684): each hit of your Holy heals with a cast time also heals everyone carrying
// your beacon (277682) within 60 yards, other than the heal's own target, for 25% of it (277681, a plain heal).
class spell_wcme_beacon_of_virtue_heals : public AuraScript
{
    PrepareAuraScript(spell_wcme_beacon_of_virtue_heals);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo* heal = eventInfo.GetHealInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return GetTarget()->IsPlayer() && eventInfo.GetActor() == GetTarget() && heal && heal->GetHeal() && spell &&
            spell->Id != 277681 && (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_HOLY) && spell->CastTimeEntry &&
            spell->CastTimeEntry->CastTime > 0;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        int32 const amount = int32(uint64(eventInfo.GetHealInfo()->GetHeal()) * uint32(std::max(0, aurEff->GetAmount())) / 100);
        if (!amount)
            return;
        Unit* healed = eventInfo.GetActionTarget();
        WcmeBeaconTargets const* beacons = player->CustomData.Get<WcmeBeaconTargets>(WcmeBeaconTargetsKey);
        if (!beacons)
            return;
        std::vector<ObjectGuid> const targets = beacons->Targets;
        for (ObjectGuid const& guid : targets)
            if (Unit* unit = ObjectAccessor::GetUnit(*player, guid))
                if (unit != healed && unit->IsAlive() && unit->IsWithinDistInMap(player, 60.0f) &&
                    unit->HasAura(277682, player->GetGUID()))
                    player->CastCustomSpell(unit, 277681, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_beacon_of_virtue_heals::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_beacon_of_virtue_heals::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Holy Concentration's companions (966083-966085, ranks 1-3, linked to the talent ranks): Flash Heal, Greater Heal,
// Binding Heal and Circle of Healing (their proc rules) have the rank's chance to extend your Renew on you and your
// party or raid within 40 yards by 3 sec. Capped at +50% of Renew's duration per application (James, 24 November:
// the tooltip's cap value is missing from the client data); each extension raises the aura's maximum by the same
// amount, and a fresh Renew resets it, so "maximum minus base" is what has been added since it was applied.
class spell_wcme_holy_concentration_renew : public AuraScript
{
    PrepareAuraScript(spell_wcme_holy_concentration_renew);

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        int32 const step = std::max(0, aurEff->GetAmount()) * IN_MILLISECONDS;
        for (Unit* unit : WcmeGroupWithin(player, 40.0f))
            for (auto const& [id, application] : unit->GetAppliedAuras())
            {
                Aura* aura = application->GetBase();
                SpellInfo const* info = aura->GetSpellInfo();
                if (info->SpellFamilyName != SPELLFAMILY_PRIEST || !(info->SpellFamilyFlags[0] & 0x40) ||
                    !info->HasAura(SPELL_AURA_PERIODIC_HEAL) || aura->GetCasterGUID() != player->GetGUID())
                    continue;
                int32 const base = aura->CalcMaxDuration();
                if (base <= 0)
                    continue;
                int32 const add = std::min(step, base + base / 2 - aura->GetMaxDuration());
                if (add <= 0)
                    continue;
                aura->SetMaxDuration(aura->GetMaxDuration() + add);
                aura->SetDuration(aura->GetDuration() + add);
            }
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_holy_concentration_renew::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Damage and healing changes that hang on the target's state:
// - Bloodletting (283986, Rupture +25% on targets with your Rend; its companion 283987, Rend +30% on targets with your
//   Rupture) and the Mystic Enchant Garrote (982178, Garrote +5% on targets with your Rend): class scripts 982178 and
//   982132, limited by the aura's class mask.
// - Flare Strike (283151-283155): its rain of arrows (417802, 417816-417819) deals 100% more to the target of your Hunter's Mark (companion
//   283150, class script 417800, held by wcme_spell_companion). The rain is cast by the flare on its owner's behalf.
// - Pack Leader (277566; companion 277750): Spirit Wolves' Spirit Hunt heals (58879) heal for 30% (Pack Leader adds
//   wolves). The heal is a direct heal, so the hook's first unit is the healing wolf.
class wcme_talent_companion_hooks : public UnitScript
{
public:
    wcme_talent_companion_hooks() : UnitScript("wcme_talent_companion_hooks", true,
        { UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK, UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_HEAL_RECEIVED }) { }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!target || !attacker || !spellInfo || !damage || spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL))
            return;
        // The attacker's class scripts first: an empty list for nearly everyone, so the target is rarely scanned.
        int32 const rend = WcmeClassScriptPct(attacker, 982178, spellInfo);
        int32 const rupture = WcmeClassScriptPct(attacker, 982132, spellInfo);
        if (!rend && !rupture)
            return;
        int32 pct = 0;
        if (rend && WcmeHasOwnFamilyAura(target, attacker->GetGUID(), SPELLFAMILY_WARRIOR, 0x20))
            pct += rend;
        if (rupture && WcmeHasOwnFamilyAura(target, attacker->GetGUID(), SPELLFAMILY_ROGUE, 0x100000))
            pct += rupture;
        if (pct > 0)
            damage = uint32(std::min<uint64>(std::numeric_limits<uint32>::max(), uint64(damage) * (100 + pct) / 100));
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        // The rain of each Flare Strike rank (the core's AscensionSummonedEffects payloads), not Volley and its kin,
        // which share the class flag.
        if (!target || !attacker || !spellInfo || damage <= 0 ||
            (spellInfo->Id != 417802 && (spellInfo->Id < 417816 || spellInfo->Id > 417819)))
            return;
        Unit* owner = attacker->GetCharmerOrOwnerOrSelf();
        if (!owner || !WcmeHasOwnFamilyAura(target, owner->GetGUID(), SPELLFAMILY_HUNTER, 0x400))
            return;
        if (int32 const pct = WcmeClassScriptPct(owner, 417800, spellInfo); pct > 0)
            damage = int32(std::min<int64>(std::numeric_limits<int32>::max(), int64(damage) * (100 + pct) / 100));
    }

    void ModifyHealReceived(Unit* first, Unit* second, uint32& heal, SpellInfo const* spellInfo) override
    {
        if (!spellInfo || spellInfo->Id != 58879 || !heal || !first)
            return;
        Unit* owner = first->GetOwner();
        if (!owner && second)
            owner = second->GetOwner();
        if (!owner)
            return;
        if (AuraEffect const* pack = owner->GetAuraEffect(277750, EFFECT_0))
            heal = uint32(uint64(heal) * uint32(std::clamp(pack->GetAmount(), 0, 100)) / 100);
    }
};
// Corrupted Bear Form (271403, the core's own script syncs its -20% Physical penalty, 271408): each melee hit in Bear
// Form also deals Shadow damage (Corrupted Paw, 271411), which the data leaves at a flat 2. Ours scales it to 25% of
// the hit as dealt, after armour and the penalty, so the total matches a plain bear (0.8 x 1.25 = 1.0). The penalty
// needs the core's form script on the CoA forms too (bound in 147). Ascension's
// own elemental weapon attacks keep Physical in their school so armour still counts; taking the share from the hit
// after armour does the same for a pure Shadow spell. James asked for scaling on 25 Nov 2026 (patch 55).
class spell_wcme_corrupted_bear_paw : public AuraScript
{
    PrepareAuraScript(spell_wcme_corrupted_bear_paw);

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        if (!owner || !target || target == owner || !damage)
            return;
        // Never from the Paw itself, so it cannot feed on its own damage.
        if (SpellInfo const* spell = eventInfo.GetSpellInfo(); spell && spell->Id == 271411)
            return;
        int32 const amount = WcmePercentOfDamage(damage->GetDamage(), 25);
        if (amount)
            owner->CastCustomSpell(target, 271411, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_corrupted_bear_paw::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Corrupted Paw (271411) has no spell power coefficient in the data, so the core would add its default for an instant
// spell (about 43% of spell power) and the caster's damage-done bonuses on top of the share above. The Paw keeps only
// the value it was cast with; crits and the target's damage-taken modifiers still apply afterwards.
class spell_wcme_corrupted_paw : public SpellScript
{
    PrepareSpellScript(spell_wcme_corrupted_paw);

    int32 _base = -1;

    void RememberBase(SpellEffIndex /*effIndex*/)
    {
        _base = GetEffectValue();
    }

    void KeepBase()
    {
        if (_base >= 0)
            SetHitDamage(_base);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_corrupted_paw::RememberBase, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
        OnHit += SpellHitFn(spell_wcme_corrupted_paw::KeepBase);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_beacon_of_virtue);`n    RegisterSpellScript(spell_wcme_beacon_of_virtue_heals);`n    RegisterSpellScript(spell_wcme_holy_concentration_renew);`n    RegisterSpellScript(spell_wcme_corrupted_bear_paw);`n    RegisterSpellScript(spell_wcme_corrupted_paw);`n    new wcme_talent_companion_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Talent companion scripts, part 6 (scan "probable" list: Explosive Shot's Explosive Charge, Authority)
Write-Host "Patch: talent companion scripts part 6 (Explosive Charge, Authority)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# The rows that hold each companion and give the scripts their proc rules are in
# sql/enchants/149-talent-companion-scripts-2.sql.
$class = @'
// Explosive Charge (906142, held while you know Explosive Shot): each hit of Explosive Shot's damage (53352, the
// first blast and every tick) also deals the companion's share (40%) to the other enemies within 5 yards (906143).
// Only 53352 itself: its class flag is shared with other area shots, whose every hit would splash again.
// Ascension ran this percent-of-damage aura (354) in its own code; this core runs it only for its own list.
class spell_wcme_explosive_charge : public AuraScript
{
    PrepareAuraScript(spell_wcme_explosive_charge);

    bool CheckProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return owner && eventInfo.GetActor() == owner && target && target != owner && damage && damage->GetDamage() &&
            aurEff->GetAmount() > 0 && eventInfo.GetSpellInfo() && eventInfo.GetSpellInfo()->Id == 53352;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        int32 const amount = WcmePercentOfDamage(eventInfo.GetDamageInfo()->GetDamage(), aurEff->GetAmount());
        if (amount)
            GetTarget()->CastCustomSpell(eventInfo.GetActionTarget(), 906143, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckEffectProc += AuraCheckEffectProcFn(spell_wcme_explosive_charge::CheckProc, EFFECT_0, SPELL_AURA_ASCENSION_PROC_PERCENT_EVENT);
        OnEffectProc += AuraEffectProcFn(spell_wcme_explosive_charge::HandleProc, EFFECT_0, SPELL_AURA_ASCENSION_PROC_PERCENT_EVENT);
    }
};

// The splash (906143) spares the shot's own target and splits the share between the enemies it does hit, as the
// companion's tooltip says. Any other use of the spell is left whole.
class spell_wcme_explosive_charge_splash : public SpellScript
{
    PrepareSpellScript(spell_wcme_explosive_charge_splash);

    uint32 _targets = 0;

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        SpellInfo const* from = GetTriggeringSpell();
        if (!from || from->Id != 906142)
            return;
        if (Unit* primary = GetSpell()->GetOriginalTarget()) // the explicit unit is dropped for a destination spell
            targets.remove(primary);
        _targets = uint32(targets.size());
    }

    void Split()
    {
        if (_targets > 1)
            SetHitDamage(GetHitDamage() / int32(_targets));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_explosive_charge_splash::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnHit += SpellHitFn(spell_wcme_explosive_charge_splash::Split);
    }
};

// Authority (299120): Execution Sentence's ticks stack Authority (299121) on the target (the talent's own trigger,
// given its proc rule in 149). Shield of Righteousness then consumes the stacks: after its hit, the paladin's own
// stacks on that target are removed and the paladin takes 3% less damage per stack consumed (299122, 8 sec; a new
// consume replaces the old buff, it does not add to it). The
// stacks' damage bonus to Shield of Righteousness itself is the debuff's own data and applies before they go.
class spell_wcme_authority_consume : public SpellScript
{
    PrepareSpellScript(spell_wcme_authority_consume);

    void Consume()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !caster->HasAura(299120))
            return;
        Aura* authority = target->GetAura(299121, caster->GetGUID());
        if (!authority)
            return;
        uint8 const stacks = authority->GetStackAmount();
        authority->Remove();
        if (!stacks)
            return;
        // 299122 is "per stack" in its data (3% each, up to 4): a fresh buff with one stack per Authority consumed.
        caster->RemoveAurasDueToSpell(299122);
        if (Aura* reduction = caster->AddAura(299122, caster))
            reduction->SetStackAmount(stacks);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_authority_consume::Consume);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_explosive_charge);`n    RegisterSpellScript(spell_wcme_explosive_charge_splash);`n    RegisterSpellScript(spell_wcme_authority_consume);`n")
Set-Content $file $text -NoNewline
}

# ---- Talent companion scripts, part 7 (scan "stock-data" list: Improved Kick, Fanaticism, Fiery Payback, Improved Blood Presence)
Write-Host "Patch: talent companion scripts part 7 (Improved Kick, Fanaticism, Fiery Payback, Improved Blood Presence)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# The rows that hold each companion and bind the aura script are in sql/enchants/152-talent-companion-scripts-3.sql.
$class = @'
// Improved Kick: a Kick that interrupts a cast gives the rogue energy, the amount held by the rank's companion
// (13869: 20, 13870: 40) and given by 813868. The core has no proc result for "interrupted", so this uses its
// successful-interrupt hook. Kick is Rogue class flag 0x10; the other spells with that flag cannot interrupt.
class wcme_improved_kick_energy : public AllSpellScript
{
public:
    wcme_improved_kick_energy() : AllSpellScript("wcme_improved_kick_energy", { ALLSPELLHOOK_ON_SUCCESSFUL_INTERRUPT }) { }

    void OnSpellSuccessfulInterrupt(Spell* spell, Unit* /*target*/) override
    {
        if (!spell)
            return;
        SpellInfo const* info = spell->GetSpellInfo();
        if (info->SpellFamilyName != SPELLFAMILY_ROGUE || !(info->SpellFamilyFlags[0] & 0x10))
            return;
        Unit* caster = spell->GetCaster();
        if (!caster)
            return;
        for (uint32 companion : { 13870u, 13869u })
            if (AuraEffect const* energy = caster->GetAuraEffect(companion, EFFECT_0))
            {
                int32 amount = energy->GetAmount();
                if (amount > 0)
                    caster->CastCustomSpell(caster, 813868, &amount, nullptr, nullptr, true, nullptr, energy);
                return;
            }
    }
};

// Fanaticism: Crusader Strike, Seals and Judgements deal more damage to a target carrying the paladin's own
// Execution Sentence (Paladin flag 0x2000000 in the third mask). The amount is the rank's companion (31891, 31894,
// 31895), whose data is a modifier with no target. The spell groups by class flag: Judgements (0x800000 / 0x8 in
// the third mask, as the talent's own crit bonus picks them), Seal of Command (0x2000000), the Seal of
// Righteousness family (0x20000000 in the second), Vengeance and Corruption (0x800, their damage over time too),
// Blood and the Martyr (0x400), Crusader Strike and its elemental versions (0x8000), the Judgements of Command
// and Blood (0x8 / 0x200 in the second, 0x10 in the third).
static bool WcmeIsFanaticismSpell(SpellInfo const* spell)
{
    if (!spell || spell->SpellFamilyName != SPELLFAMILY_PALADIN)
        return false;
    flag96 const& flags = spell->SpellFamilyFlags;
    return (flags[0] & (0x800000 | 0x2000000)) || (flags[1] & (0x20000000 | 0x800 | 0x400 | 0x8000 | 0x8 | 0x200)) ||
        (flags[2] & (0x8 | 0x10));
}

static bool WcmeHasOwnExecutionSentence(Unit const* target, ObjectGuid caster)
{
    for (auto const& [id, application] : target->GetAppliedAuras())
    {
        Aura const* aura = application->GetBase();
        SpellInfo const* info = aura->GetSpellInfo();
        if (info->SpellFamilyName == SPELLFAMILY_PALADIN && (info->SpellFamilyFlags[2] & 0x2000000) &&
            aura->GetCasterGUID() == caster)
            return true;
    }
    return false;
}

static int32 WcmeFanaticismPct(Unit const* attacker, Unit const* target, SpellInfo const* spell)
{
    if (!attacker || !target || attacker == target || !WcmeIsFanaticismSpell(spell))
        return 0;
    int32 pct = 0;
    for (uint32 companion : { 31895u, 31894u, 31891u })
        if (AuraEffect const* effect = attacker->GetAuraEffect(companion, EFFECT_0))
        {
            pct = effect->GetAmount();
            break;
        }
    if (pct <= 0 || !WcmeHasOwnExecutionSentence(target, attacker->GetGUID()))
        return 0;
    return pct;
}

class wcme_fanaticism_hooks : public UnitScript
{
public:
    wcme_fanaticism_hooks() : UnitScript("wcme_fanaticism_hooks", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0)
            return;
        if (int32 const pct = WcmeFanaticismPct(attacker, target, spellInfo))
            damage = int32(std::min<int64>(std::numeric_limits<int32>::max(), int64(damage) * (100 + pct) / 100));
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!damage)
            return;
        if (int32 const pct = WcmeFanaticismPct(attacker, target, spellInfo))
            damage = uint32(std::min<uint64>(std::numeric_limits<uint32>::max(), uint64(damage) * (100 + pct) / 100));
    }
};

// Fiery Payback (44440, 44441): passives that only count below 35% health (their data asks for that health state).
// The core switches such an aura's effects on and off as the state comes and goes, but only a learned spell starts
// switched off. Held through a link instead, the aura starts switched off here when the state is missing, the way
// the core does it for a learned spell.
class spell_wcme_health_state_passive : public AuraScript
{
    PrepareAuraScript(spell_wcme_health_state_passive);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        AuraStateType const state = AuraStateType(GetSpellInfo()->CasterAuraState);
        if (!target || state == AURA_STATE_NONE || target->HasAuraState(state))
            return;
        // At login the health states are not set yet; the core sets them afterwards and switches such auras off itself.
        if (Player* player = target->ToPlayer(); player && player->isBeingLoaded())
            return;
        if (AuraApplication* application = GetAura()->GetApplicationOfTarget(target->GetGUID()))
            GetAura()->HandleAllEffects(application, AURA_EFFECT_HANDLE_REAL, false);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_health_state_passive::HandleApply, EFFECT_2, SPELL_AURA_ADD_FLAT_MODIFIER, AURA_EFFECT_HANDLE_REAL);
    }
};

// Improved Blood Presence, rank 5 capstone (51376, +3 to the heal share of 63611): the tooltip gives it to Blood
// Presence's heal only. The stock script also casts 63611 in Frost and Unholy Presence with the talent (2%), and the
// modifier would reach that too (James, 25 Nov 2026: hold it at 2%). Outside Blood Presence, its share is taken
// back out. The stock script casts 63611 after the new presence is on, and the core recalculates it when the
// capstone comes or goes, so the check always sees the current presence. Only the stock Blood Presence (48266)
// counts: it is the one in the presence group with Frost and Unholy, and the one the stock script casts 63611 for.
class spell_wcme_blood_presence_capstone_scope : public AuraScript
{
    PrepareAuraScript(spell_wcme_blood_presence_capstone_scope);

    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        Unit* owner = GetUnitOwner();
        if (!owner)
            return;
        AuraEffect const* capstone = owner->GetAuraEffect(51376, EFFECT_0);
        if (!capstone || owner->HasAura(48266))
            return;
        amount = std::max(0, amount - capstone->GetAmount());
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_blood_presence_capstone_scope::CalculateAmount, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_improved_kick_energy();`n    new wcme_fanaticism_hooks();`n    RegisterSpellScript(spell_wcme_health_state_passive);`n    RegisterSpellScript(spell_wcme_blood_presence_capstone_scope);`n")
Set-Content $file $text -NoNewline
}

# ---- Talent companion scripts, part 8 (Single-Minded Fury)
Write-Host "Patch: talent companion scripts part 8 (Single-Minded Fury)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# The bindings and the proc rule are in sql/enchants/153-single-minded-fury.sql.
$class = @'
#include "Item.h"
#include <cctype>

// Single-Minded Fury (988256, the Ascension talent; the core scripts only its own copy, 1988256): while a one-handed
// weapon that is not a dagger is in each hand, Mortal Strike, Overpower and Slam deal 5% less damage (988258's
// amount) and are followed by an off-hand attack. Ascension made an off-hand twin for each of them and for each
// elemental version, named "<ability> (Off-hand)"; the follow-up casts the twin of the ability that hit.
static std::unordered_map<std::string, uint32> const& WcmeOffHandTwins()
{
    static std::unordered_map<std::string, uint32> const twins = []
    {
        std::unordered_map<std::string, uint32> map;
        std::unordered_set<uint32> alreadyTriggered;
        std::string const suffix = " (off-hand)";
        for (uint32 id = 0; id < sSpellMgr->GetSpellInfoStoreSize(); ++id)
        {
            SpellInfo const* info = sSpellMgr->GetSpellInfo(id);
            if (!info || info->SpellFamilyName != SPELLFAMILY_WARRIOR || !info->SpellName[0])
                continue;
            for (SpellEffectInfo const& effect : info->Effects)
                if (effect.Effect == SPELL_EFFECT_TRIGGER_SPELL && effect.TriggerSpell)
                    alreadyTriggered.insert(effect.TriggerSpell);
            std::string name = info->SpellName[0];
            if (name.size() <= suffix.size())
                continue;
            std::string tail = name.substr(name.size() - suffix.size());
            std::transform(tail.begin(), tail.end(), tail.begin(), [](unsigned char c) { return std::tolower(c); });
            if (tail != suffix)
                continue;
            map.try_emplace(name.substr(0, name.size() - suffix.size()), id); // lowest id wins: the Ascension twin
        }
        // Abilities that strike with both weapons by themselves (Hateful Strike, Loa's Assault, Overwhelm) trigger
        // their twin through their own data; they are not Single-Minded Fury abilities and get no second twin.
        std::erase_if(map, [&](auto const& entry) { return alreadyTriggered.contains(entry.second); });
        return map;
    }();
    return twins;
}

static uint32 WcmeSingleMindedFuryTwin(SpellInfo const* spell)
{
    if (!spell || spell->SpellFamilyName != SPELLFAMILY_WARRIOR || !(spell->SpellFamilyFlags[0] & 0x2200004) ||
        !spell->SpellName[0])
        return 0;
    auto const twin = WcmeOffHandTwins().find(spell->SpellName[0]);
    return twin != WcmeOffHandTwins().end() ? twin->second : 0;
}

static bool WcmeSingleMindedFuryWeapons(Player const* player)
{
    for (WeaponAttackType attack : { BASE_ATTACK, OFF_ATTACK })
    {
        Item const* weapon = player->GetWeaponForAttack(attack, true);
        if (!weapon)
            return false;
        ItemTemplate const* proto = weapon->GetTemplate();
        if (proto->InventoryType == INVTYPE_2HWEAPON || proto->SubClass == ITEM_SUBCLASS_WEAPON_DAGGER)
            return false;
    }
    return true;
}

class spell_wcme_single_minded_fury : public AuraScript
{
    PrepareAuraScript(spell_wcme_single_minded_fury);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        WcmeOffHandTwins(); // built once at startup, not at the first hit
        return ValidateSpellInfo({ 988258 });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        bool const qualifies = WcmeSingleMindedFuryWeapons(player);
        bool const active = player->HasAura(988258);
        if (qualifies && !active)
            player->CastSpell(player, 988258, true, nullptr, aurEff);
        else if (!qualifies && active)
            player->RemoveAurasDueToSpell(988258);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(988258);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_single_minded_fury::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_single_minded_fury::HandleRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 988258 is on while the weapons qualify; its proc rule (153) brings every warrior hit with the talent's class
// flags here, and only an ability with an off-hand twin is followed up. The twins carry no twin of their own.
class spell_wcme_single_minded_fury_follow_up : public AuraScript
{
    PrepareAuraScript(spell_wcme_single_minded_fury_follow_up);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        Player* player = owner ? owner->ToPlayer() : nullptr;
        return player && eventInfo.GetActor() == owner && target && target != owner && damage && damage->GetDamage() &&
            WcmeSingleMindedFuryTwin(eventInfo.GetSpellInfo()) && WcmeSingleMindedFuryWeapons(player);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        if (uint32 const twin = WcmeSingleMindedFuryTwin(eventInfo.GetSpellInfo()))
            GetTarget()->CastSpell(eventInfo.GetActionTarget(), twin, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_single_minded_fury_follow_up::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_single_minded_fury_follow_up::HandleProc, EFFECT_0, SPELL_AURA_ANY);
    }
};

class wcme_single_minded_fury_hooks : public UnitScript
{
public:
    wcme_single_minded_fury_hooks() : UnitScript("wcme_single_minded_fury_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* /*target*/, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !attacker || !spellInfo || spellInfo->SpellFamilyName != SPELLFAMILY_WARRIOR)
            return;
        AuraEffect const* penalty = attacker->GetAuraEffect(988258, EFFECT_0);
        if (!penalty || !WcmeSingleMindedFuryTwin(spellInfo))
            return;
        int32 const pct = std::clamp(penalty->GetAmount(), -100, 0);
        damage = int32(int64(damage) * (100 + pct) / 100);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_single_minded_fury);`n    RegisterSpellScript(spell_wcme_single_minded_fury_follow_up);`n    new wcme_single_minded_fury_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Talent companion scripts, part 9 (Righteous Fury's Fierce Block)
Write-Host "Patch: Righteous Fury raises the chance to block Fierce Blow (Unit.cpp hook and its rule)"
& {
# The core has no script hook for a spell's block chance, so Unit::isSpellBlocked hands its chance to a function
# pointer, set by the rule below at start-up, and uses what comes back; a plain pointer keeps the game library from
# depending on the coa one. Null: no change.
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$head = "bool Unit::isSpellBlocked(Unit* victim, SpellInfo const* spellProto, WeaponAttackType attackType)`n{`n"
$skill = "        else`n            blockChance += (weaponSkill - victimMaxSkill) * 0.04f;`n"
foreach ($anchor in @($head, $skill)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Unit::isSpellBlocked was not found as expected in $file" }
}
$text = $text.Replace($head, "float (*WcmeSpellBlockChance)(Unit const*, SpellInfo const*, float) = nullptr; // set by patch 55 (Fierce Block)`n`n" + $head)
$text = $text.Replace($skill, $skill + "`n        if (WcmeSpellBlockChance)`n            blockChance = WcmeSpellBlockChance(victim, spellProto, blockChance);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# The link that gives Righteous Fury its companion is in sql/enchants/153-single-minded-fury.sql.
$class = @'
// Righteous Fury makes Fierce Blows easier to block: the block chance against them is multiplied by 1 + amount, so
// 6000 (986051's amount, in hundredths of a percent) gives 1.6 times the usual chance. James, 25 Nov 2026: a
// multiplier, not 60 points added, so block gear keeps mattering instead of near immunity for anyone with a shield.
// 986051 is linked to Righteous Fury (sql/enchants/153-single-minded-fury.sql). Fierce Blow is the
// CoA strike creatures use on their target (975011), plus the boss strikes whose text says they count as a Fierce
// Blow (Sartura's cuts, the Fierce Draconic Strikes and the rest, listed from our spell data on 25 Nov 2026). Only
// with something to block with: a player needs the block skill and an unbroken shield.
extern float (*WcmeSpellBlockChance)(Unit const*, SpellInfo const*, float); // defined in Unit.cpp (this patch)

static bool WcmeIsFierceBlow(uint32 spellId)
{
    static std::unordered_set<uint32> const fierceBlows = { 975011,
        2108314, 2111425, 2116056, 2116116, 2116118, 2116120, 2116122, 2116124, 2118250, 2118251, 2119102, 2119402,
        2119502, 2119602, 2119702, 2123500, 2123902, 2124092, 2124093, 2125490, 2125491, 2125492, 2130936, 2131355,
        2132021, 2141704, 2145508, 2145807, 2147154, 2148902, 2149952, 2152161, 2152162, 2152165, 2154026, 2154402,
        2157500, 2157902, 2158092, 2158093, 2159002, 2165014, 2180275 };
    return fierceBlows.contains(spellId);
}

static bool WcmeCanBlockWithShield(Unit const* victim)
{
    Player const* player = victim->ToPlayer();
    if (!player)
        return victim->GetUnitBlockChance() > 0.0f;
    if (!player->CanBlock())
        return false;
    Item const* shield = player->GetUseableItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
    return shield && !shield->IsBroken() && shield->GetTemplate()->Block;
}

static float WcmeFierceBlockChance(Unit const* victim, SpellInfo const* spell, float blockChance)
{
    if (blockChance <= 0.0f || !victim || !spell || !WcmeIsFierceBlow(spell->Id))
        return blockChance;
    AuraEffect const* fierceBlock = victim->GetAuraEffect(986051, EFFECT_0);
    if (!fierceBlock || fierceBlock->GetAmount() <= 0 || !WcmeCanBlockWithShield(victim))
        return blockChance;
    return blockChance * (1.0f + fierceBlock->GetAmount() / 10000.0f);
}

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    WcmeSpellBlockChance = &WcmeFierceBlockChance;`n")
Set-Content $file $text -NoNewline
}

# ---- Showcase talents, batch 1 (docs/bot-builds/showcase-audit.md): Raging Onslaught, Master of Kunai, Toss and Throw.
# Their data needs code: see sql/enchants/175-talent-code-showcase-1.sql, which binds these scripts and gives the
# rest of the fixes. James, 28 Nov 2026: restore the showcase builds' talents.
Write-Host "Patch: Raging Onslaught refunds a Raging Blow charge; Master of Kunai and Toss and Throw do their whole tooltip"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Raging Onslaught (275920). A Raging Blow cast has the talent's own 20% chance to refund its charge. The
// core spends one Rage! charge (954881) after the cast (spell_hero_warrior_spend_rage_charge, AfterCast); this proc
// runs on the cast phase, before that, so the charge added here is the one the cast then spends. Casting Rage! again
// would reset its charges instead, so the charge is added directly. Bound in sql 175.
class spell_wcme_raging_onslaught : public AuraScript
{
    PrepareAuraScript(spell_wcme_raging_onslaught);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && spell->Id == 954836 && GetTarget()->HasAura(954881);
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        if (Aura* charges = GetTarget()->GetAura(954881))
            charges->SetCharges(charges->GetCharges() + 1);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_raging_onslaught::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_raging_onslaught::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Wildcard: Master of Kunai's Kunai (277477) raises the damage of your next Deadly Throw by its stacks; that Deadly
// Throw uses them up. Ascension's server removed the stacks; here, after a Deadly Throw hits, the thrower's Kunai on
// that target goes. Bound in sql 175 to every rogue Deadly Throw (stock and CoA ranks). The stacks themselves are
// data (sql 176 gives the Master of Kunai buff its trigger, once this build is installed).
class spell_wcme_kunai_consume : public SpellScript
{
    PrepareSpellScript(spell_wcme_kunai_consume);

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (caster && target)
            target->RemoveAurasDueToSpell(277477, caster->GetGUID());
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_kunai_consume::HandleAfterHit);
    }
};

// Wildcard: Master of Kunai's buff (277476) puts a Kunai stack (277477) on each enemy a Shuriken Toss hits (sql 176
// gives the buff its trigger). Shadow Dagger shares Shuriken Toss's class flag, so the trigger alone would count it
// too; the tooltip names Shuriken Toss only (James, 3 Dec: "do not leave our functions or features").
class spell_wcme_master_of_kunai_stacks : public AuraScript
{
    PrepareAuraScript(spell_wcme_master_of_kunai_stacks);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        static std::unordered_set<uint32> const shurikenToss = { 954835, 955223, 955224, 955225, 955226, 955227, 955228,
            2304835 };
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && shurikenToss.contains(spell->Id);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_master_of_kunai_stacks::CheckProc);
    }
};

// Wildcard: Master of Kunai's buff (277476) also gives Shuriken Toss 2 more targets through the same class flag, which
// Shadow Dagger shares; the tooltip names Shuriken Toss (and Glaive Toss, handled in its own script), so Shadow Dagger
// keeps its own target count.
class wcme_master_of_kunai_targets : public GlobalScript
{
public:
    wcme_master_of_kunai_targets() : GlobalScript("wcme_master_of_kunai_targets", { GLOBALHOOK_ON_SPELL_MOD_FAMILY_MASK }) { }

    void OnSpellModFamilyMask(SpellInfo const* /*affectSpell*/, SpellInfo const* checkSpell, SpellModifier const* mod,
        bool& affected) override
    {
        static std::unordered_set<uint32> const shadowDagger = { 284570, 982466, 982499, 982500, 982501, 982502, 982503,
            982504, 1587629, 1587633 };
        if (affected && mod && mod->spellId == 277476 && checkSpell && shadowDagger.contains(checkSpell->Id))
            affected = false;
    }
};

// Wildcard: two Shuriken Toss talents, checked when a player casts Shuriken Toss (before its spell modifiers and their
// charges are used up, so the third cast of Toss and Throw still counts).
// Shuriken Toss here means the ids carrying the class flag Toss and Throw's cost reduction uses (so each counted
// cast also uses one of its three charges); 1569626, which has no class flags and is not on the talent list, is
// left out.
// - Master of Kunai (talent 277475): Shuriken Toss cuts Adrenaline Rush's cooldown by 4 sec (its helper 277479),
//   for the stock spell (13750) and the CoA copy (1113750) alike.
// - Toss and Throw (buff 277456): each of its three Shuriken Tosses gives one more combo point (34071) to the target.
//   The buff's own proc is left without a trigger on purpose: as a proc it would also use up one of the three charges
//   the cost reduction uses, and the buff would end after two throws.
class wcme_shuriken_toss_talents : public PlayerScript
{
public:
    wcme_shuriken_toss_talents() : PlayerScript("wcme_shuriken_toss_talents", { PLAYERHOOK_ON_SPELL_CAST }) { }

    void OnPlayerSpellCast(Player* player, Spell* spell, bool /*skipCheck*/) override
    {
        if (!player || !spell || !spell->GetSpellInfo())
            return;
        static std::unordered_set<uint32> const shurikenToss = { 954835, 955223, 955224, 955225, 955226, 955227, 955228,
            2304835 };
        if (!shurikenToss.contains(spell->GetSpellInfo()->Id))
            return;
        if (player->HasAura(277475))
            for (uint32 adrenalineRush : { 13750u, 1113750u })
                if (player->HasSpellCooldown(adrenalineRush))
                    player->ModifySpellCooldown(adrenalineRush, -4000);
        if (player->HasAura(277456))
            if (Unit* target = spell->m_targets.GetUnitTarget())
                player->CastSpell(target, 34071, true);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_raging_onslaught);`n    RegisterSpellScript(spell_wcme_kunai_consume);`n    RegisterSpellScript(spell_wcme_master_of_kunai_stacks);`n    new wcme_master_of_kunai_targets();`n    new wcme_shuriken_toss_talents();`n")
Set-Content $file $text -NoNewline
}

# ---- Showcase talents, batch 2 (docs/bot-builds/showcase-audit.md): Blades of Blood, Swirling Maelstrom.
# sql/enchants/177-talent-code-showcase-2.sql binds the Whirlwind script. James, 28 Nov 2026: restore the showcase
# builds' talents.
Write-Host "Patch: Blades of Blood widens Whirlwind and applies Rend; Swirling Maelstrom stacks from spending Maelstrom Weapon"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Blades of Blood (talent 285895). Charge or Colossus Smash gives its 3-sec buff 285899 (the core's rule);
// while it lasts, Whirlwind hits 5 more targets and puts your Rend on each enemy it hits. The buff's own data asks for
// both with a spell modifier our core lacks (34) and a placeholder, so this script does them. The target limit is
// raised before the targets are chosen (BeforeCast runs before SelectSpellTargets in Spell::_cast); Rend is the
// highest rank you know, stock or CoA, and is applied by the main-hand Whirlwind only. Whether the buff is up is read
// once, before the cast, and kept for the hits. Bound in sql 177 to Whirlwind only, not Bladestorm's Whirlwind ticks.
class spell_wcme_blades_of_blood_whirlwind : public SpellScript
{
    PrepareSpellScript(spell_wcme_blades_of_blood_whirlwind);

    static constexpr uint32 BLADES_OF_BLOOD_BUFF = 285899;

    bool _empowered = false;

    void HandleBeforeCast()
    {
        Unit* caster = GetCaster();
        _empowered = caster && caster->HasAura(BLADES_OF_BLOOD_BUFF);
        if (!_empowered)
            return;
        if (uint32 const limit = GetSpellInfo()->MaxAffectedTargets)
            GetSpell()->SetSpellValue(SPELLVALUE_MAX_TARGETS, int32(limit + 5));
    }

    void HandleAfterHit()
    {
        static std::unordered_set<uint32> const mainHand = { 1680, 1101680 };
        if (!_empowered || !mainHand.contains(GetSpellInfo()->Id))
            return;
        Player* player = GetCaster()->ToPlayer();
        Unit* target = GetHitUnit();
        if (!player || !target || !target->IsAlive())
            return;
        static constexpr std::array<uint32, 20> rend = { 772, 6546, 6547, 6548, 11572, 11573, 11574, 25208, 46845,
            47465, 1100772, 1106546, 1106547, 1106548, 1111572, 1111573, 1111574, 1125208, 1146845, 1147465 };
        uint32 best = 0;
        uint32 bestLevel = 0;
        for (uint32 spellId : rend)
            if (player->HasSpell(spellId))
                if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId))
                    if (!best || info->SpellLevel >= bestLevel)
                    {
                        best = spellId;
                        bestLevel = info->SpellLevel;
                    }
        if (best)
            player->CastSpell(target, best, true);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_blades_of_blood_whirlwind::HandleBeforeCast);
        AfterHit += SpellHitFn(spell_wcme_blades_of_blood_whirlwind::HandleAfterHit);
    }
};

// Wildcard: Swirling Maelstrom (Mystic Enchant 984616). Spending five Maelstrom Weapon stacks always gives a Swirling
// Maelstrom stack (984617). Its Lava Lash and Stormstrike part is data (sql 171). A Maelstrom Weapon buff is used up by
// the spell it speeds up in one of two ways: one with a spell_proc row (stock 53817) by the proc system, which uses its
// only charge and removes it in the default mode (Aura::ConsumeProcCharges); one without, by Player::RemoveSpellMods,
// which removes it as expired while time remains. A buff that simply timed out is removed as expired with no time
// left, and keeps its charge, so neither test matches it.
class wcme_swirling_maelstrom : public UnitScript
{
public:
    wcme_swirling_maelstrom() : UnitScript("wcme_swirling_maelstrom", true, { UNITHOOK_ON_AURA_REMOVE }) { }

    void OnAuraRemove(Unit* unit, AuraApplication* application, AuraRemoveMode mode) override
    {
        if (!unit || !application || !unit->IsPlayer())
            return;
        Aura const* aura = application->GetBase();
        uint32 const id = aura->GetId();
        if (id != 53817 && id != 853817 && id != 1253817)
            return;
        bool const spentByProc = mode == AURA_REMOVE_BY_DEFAULT && aura->IsUsingCharges() && aura->GetCharges() == 0;
        bool const spentBySpellMod = mode == AURA_REMOVE_BY_EXPIRE && aura->GetDuration() > 0;
        if (!(spentByProc || spentBySpellMod) || aura->GetStackAmount() < 5 || !unit->HasAura(984616))
            return;
        unit->CastSpell(unit, 984617, true);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_blades_of_blood_whirlwind);`n    new wcme_swirling_maelstrom();`n")
Set-Content $file $text -NoNewline
}

# ---- Showcase talents, batch 3 (docs/bot-builds/showcase-audit.md): Blooming Growth, Gul'dan's Chosen, Shadow Shot,
# Time Bomb. sql/enchants/179-talent-code-showcase-3.sql binds the scripts and gives Time Bomb its proc row.
# James, 28 Nov 2026: restore the showcase builds' talents.
Write-Host "Patch: Blooming Growth spreads Regrowth; Gul'dan's Chosen keeps Backdraft and Molten Core; Shadow Shot applies Corruption; Time Bomb stores and detonates"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Blooming Growth (talent and Mystic Enchant 272214). A critical direct heal from Regrowth puts that
// Regrowth's heal over time, 10% weaker, on up to 3 other party or raid members within 20 yards of the healed ally.
// The spell data fires on every helpful spell and casts a placeholder heal (272215, 6 per tick), so this script picks
// the event and sets the amount. The amount is the Regrowth's own per-tick value, which already holds the caster's
// healing bonus (taken when the heal over time was applied, AuraEffect::CalculateAmount); 272215 is applied and then
// given 90% of it, so the bonus is not counted twice. Party members are taken in group order.
class spell_wcme_blooming_growth : public AuraScript
{
    PrepareAuraScript(spell_wcme_blooming_growth);

    static constexpr uint32 SPREAD_HOT = 272215;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        HealInfo const* heal = eventInfo.GetHealInfo();
        return spell && heal && heal->GetHeal() && heal->GetTarget() && spell->SpellFamilyName == SPELLFAMILY_DRUID &&
            (spell->SpellFamilyFlags[0] & 0x40) && spell->HasEffect(SPELL_EFFECT_HEAL) &&
            (eventInfo.GetHitMask() & PROC_HIT_CRITICAL);
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Player* caster = GetTarget()->ToPlayer();
        Unit* healed = eventInfo.GetHealInfo()->GetTarget();
        uint32 const regrowth = eventInfo.GetSpellInfo()->Id;
        if (!caster || !healed)
            return;
        int32 perTick = 0;
        for (AuraEffect const* hot : healed->GetAuraEffectsByType(SPELL_AURA_PERIODIC_HEAL))
            if (hot->GetId() == regrowth && hot->GetCasterGUID() == caster->GetGUID())
                perTick = CalculatePct(hot->GetAmount(), 90);
        Group* group = caster->GetGroup();
        if (perTick <= 0 || !group)
            return;
        uint8 spread = 0;
        for (GroupReference* ref = group->GetFirstMember(); ref && spread < 3; ref = ref->next())
        {
            Player* member = ref->GetSource();
            if (!member || member == healed || !member->IsAlive() || !member->IsInMap(healed) ||
                !member->IsWithinDistInMap(healed, 20.0f))
                continue;
            if (Aura* aura = caster->AddAura(SPREAD_HOT, member))
                if (AuraEffect* effect = aura->GetEffect(EFFECT_0))
                {
                    effect->ChangeAmount(perTick);
                    ++spread;
                }
        }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_blooming_growth::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_blooming_growth::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Wildcard: Gul'dan's Chosen (talent 277150). While its buff 277151 lasts, Backdraft and Molten Core are not used up.
// The core's own rule gives the buff; the buff is a placeholder. Every version of the Backdraft and Molten Core buffs
// has a proc entry (a spell_proc row, or one the core makes from the spell's proc flags), so their charges go only
// through the proc system (Player::RemoveSpellMods skips spells with a proc entry). Refusing the proc while the
// buff is up keeps the charge; the cast-time, cost and crit modifiers still apply. Bound in sql 179 to those buffs.
class spell_wcme_guldans_chosen_keep : public AuraScript
{
    PrepareAuraScript(spell_wcme_guldans_chosen_keep);

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        return !GetTarget()->HasAura(277151);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_guldans_chosen_keep::CheckProc);
    }
};

// Wildcard: Shadow Shot (talent 276811; ranks 2-8 are 276828-276834) also applies your Corruption, the highest rank you know, stock or CoA. Its
// damage needs no script: it carries Steady Shot's class flag, so the core's Steady Shot code handles it.
class spell_wcme_shadow_shot : public SpellScript
{
    PrepareSpellScript(spell_wcme_shadow_shot);

    void HandleAfterHit()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Unit* target = GetHitUnit();
        if (!player || !target || !target->IsAlive())
            return;
        static constexpr std::array<uint32, 20> corruption = { 172, 6222, 6223, 7648, 11671, 11672, 25311, 27216,
            47812, 47813, 1100172, 1106222, 1106223, 1107648, 1111671, 1111672, 1125311, 1127216, 1147812, 1147813 };
        uint32 best = 0;
        uint32 bestLevel = 0;
        for (uint32 spellId : corruption)
            if (player->HasSpell(spellId))
                if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId))
                    if (!best || info->SpellLevel >= bestLevel)
                    {
                        best = spellId;
                        bestLevel = info->SpellLevel;
                    }
        if (best)
            player->CastSpell(target, best, true);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_shadow_shot::HandleAfterHit);
    }
};

// Wildcard: Time Bomb (talent 284591). The bomb on the enemy stores 50% of the Arcane damage its caster deals to that
// enemy, and when it runs out the caster's explosion (982483, area) deals the stored amount around the enemy. Both of
// its effects are placeholders. Its spell_proc row (sql 179) lets the bomb's aura see Arcane damage it takes, including
// damage from triggered spells; only damage from the bomb's own caster is stored. Dispelled or dying, it does not go
// off: the tooltip names only the end of the duration.
class spell_wcme_time_bomb : public AuraScript
{
    PrepareAuraScript(spell_wcme_time_bomb);

    static constexpr uint32 EXPLOSION = 982483;

    uint32 _stored = 0;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        Unit const* actor = eventInfo.GetActor();
        return damage && damage->GetDamage() && actor && actor->GetGUID() == GetCasterGUID() &&
            (damage->GetSchoolMask() & SPELL_SCHOOL_MASK_ARCANE) &&
            !(eventInfo.GetSpellInfo() && eventInfo.GetSpellInfo()->Id == EXPLOSION);
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        _stored = uint32(std::min<uint64>(uint64(_stored) + CalculatePct(eventInfo.GetDamageInfo()->GetDamage(), 50), INT32_MAX));
    }

    void HandleRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE || !_stored)
            return;
        Unit* caster = GetCaster();
        SpellInfo const* explosion = sSpellMgr->GetSpellInfo(EXPLOSION);
        if (!caster || !explosion || !caster->IsInMap(GetTarget()))
            return;
        SpellCastTargets targets;
        targets.SetDst(*GetTarget());
        CustomSpellValues values;
        values.AddSpellMod(SPELLVALUE_BASE_POINT0, int32(_stored));
        caster->CastSpell(targets, explosion, &values, TRIGGERED_FULL_MASK, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_time_bomb::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_time_bomb::HandleProc, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_time_bomb::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Wildcard: Time Bomb's other part: Arcane Barrage that deals damage takes 8 sec off Time Bomb's cooldown (284592, an
// effect the core already handles), once per cast. Bound in sql 179 to every version of Arcane Barrage.
class spell_wcme_time_bomb_barrage : public SpellScript
{
    PrepareSpellScript(spell_wcme_time_bomb_barrage);

    bool _done = false;

    void HandleAfterHit()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (_done || !player || GetHitDamage() <= 0 || !player->HasSpell(284591))
            return;
        _done = true;
        player->CastSpell(player, 284592, true);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_time_bomb_barrage::HandleAfterHit);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_blooming_growth);`n    RegisterSpellScript(spell_wcme_guldans_chosen_keep);`n    RegisterSpellScript(spell_wcme_shadow_shot);`n    RegisterSpellScript(spell_wcme_time_bomb);`n    RegisterSpellScript(spell_wcme_time_bomb_barrage);`n")
Set-Content $file $text -NoNewline
}

# ---- Showcase talents, batch 4 (docs/bot-builds/showcase-audit.md): Preservation (Prayer of Preservation build).
# sql/enchants/180-talent-code-showcase-4.sql binds the scripts, gives Preservation its proc row and fixes its data.
# James, 28 Nov 2026: restore the showcase builds' talents.
Write-Host "Patch: Preservation from Prayer of Preservation, used up by your next direct heal on that ally"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Preservation (talent 276273). Each heal of your Prayer of Preservation on an injured ally gives that ally
// Preservation (276259) for 10 sec: your heals crit it 20% more often (aura 308 in sql 180's copy of 276259), and your
// next direct heal on it uses it up to heal 3 other allies near it (276258), give it Shield of Preservation (276257)
// and take 3 sec off Prayer of Preservation's cooldown. All of it was placeholders. Prayer of Preservation's ranks are
// not one rank chain in our data, so the cooldown is cut here on every version you have on cooldown. Each version of
// the channel's heal grants it (stock S10 276261-276267 and the two other copies); none of them uses it up.
static thread_local ObjectGuid WcmePreservationHolder;

static bool WcmeIsPrayerOfPreservationHeal(uint32 spellId)
{
    return (spellId >= 276261 && spellId <= 276267) || (spellId >= 888581 && spellId <= 888587) ||
        (spellId >= 1576676 && spellId <= 1576682);
}

class spell_wcme_preservation_grant : public SpellScript
{
    PrepareSpellScript(spell_wcme_preservation_grant);

    bool _injured = false;

    // Set from the heal effect only: the channel's other effects pick other units (the caster, a second area pick),
    // which must not get Preservation. Health here is still the value before this heal.
    void HandleHeal(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        _injured = target && !target->IsFullHealth();
    }

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (_injured && caster && target && target->IsAlive() && caster->HasAura(276273))
            caster->AddAura(276259, target);
        _injured = false;
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_preservation_grant::HandleHeal, EFFECT_0, SPELL_EFFECT_HEAL);
        AfterHit += SpellHitFn(spell_wcme_preservation_grant::HandleAfterHit);
    }
};

class spell_wcme_preservation : public AuraScript
{
    PrepareAuraScript(spell_wcme_preservation);

    static constexpr uint32 EXTRA_HEAL = 276258;
    static constexpr uint32 SHIELD = 276257;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo const* heal = eventInfo.GetHealInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit const* actor = eventInfo.GetActor();
        return heal && heal->GetHeal() && spell && actor && actor->GetGUID() == GetCasterGUID() &&
            spell->Id != EXTRA_HEAL && !WcmeIsPrayerOfPreservationHeal(spell->Id);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        SpellInfo const* extraHeal = sSpellMgr->GetSpellInfo(EXTRA_HEAL);
        if (!caster || !extraHeal || !caster->IsInMap(target))
            return;
        SpellCastTargets targets;
        targets.SetDst(*target);
        WcmePreservationHolder = target->GetGUID();
        caster->CastSpell(targets, extraHeal, nullptr, TRIGGERED_FULL_MASK, nullptr, aurEff);
        WcmePreservationHolder.Clear();
        caster->CastSpell(target, SHIELD, true, nullptr, aurEff);
        if (Player* player = caster->ToPlayer())
        {
            static constexpr std::array<uint32, 21> prayer = { 276250, 276251, 276252, 276253, 276254, 276255, 276256,
                888571, 888572, 888573, 888574, 888575, 888576, 888577,
                1576669, 1576670, 1576671, 1576672, 1576673, 1576674, 1576675 };
            for (uint32 spellId : prayer)
                if (player->HasSpellCooldown(spellId))
                    player->ModifySpellCooldown(spellId, -3000);
        }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_preservation::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_preservation::HandleProc, EFFECT_1, SPELL_AURA_DUMMY);
    }
};

// Preservation's extra heal (276258) heals 3 allies other than the one whose Preservation was used.
class spell_wcme_preservation_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_preservation_heal);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (!WcmePreservationHolder)
            return;
        ObjectGuid const holder = WcmePreservationHolder;
        targets.remove_if([holder](WorldObject const* target) { return target->GetGUID() == holder; });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_preservation_heal::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ALLY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_preservation_heal::FilterTargets, EFFECT_1, TARGET_UNIT_DEST_AREA_ALLY);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_preservation_grant);`n    RegisterSpellScript(spell_wcme_preservation);`n    RegisterSpellScript(spell_wcme_preservation_heal);`n")
Set-Content $file $text -NoNewline
}

# ---- Showcase talents, batch 5 (docs/bot-builds/showcase-audit.md): Heavyweight (Titan's Grip Crush build).
# sql/enchants/181-talent-code-showcase-5.sql gives the stack buff its effects, Ready to Strike its charge, and binds
# the script. James, 28 Nov 2026: Heroic Strike resets the stacks; auto attacks do not.
Write-Host "Patch: Heavyweight stacks (2 from Overpower and Execute), Ready to Strike at 6, Heroic Strike resets, Thunder Clap aftershock"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Heavyweight (talent 273378). The core's rule gives one stack of Heavyweight (273379; 3% slower swings and
// 4% more Physical damage per stack, from sql 181's copy) for each Slam, Overpower or Execute. This adds:
// - a second stack for Overpower and Execute (added before the core's rule runs, in the same cast);
// - Heroic Strike removes the stacks (James, 28 Nov: Heroic Strike resets them, auto attacks do not; the tooltip's
//   "auto attacks reset" line would make 6 stacks unreachable);
// - Thunder Clap with Ready to Strike (273381) up casts its aftershock (273384, 275% weapon damage around you) and
//   uses Ready to Strike up. Mortal Strike uses it up through its proc row (sql 181).
class wcme_heavyweight_casts : public PlayerScript
{
public:
    wcme_heavyweight_casts() : PlayerScript("wcme_heavyweight_casts", { PLAYERHOOK_ON_SPELL_CAST }) { }

    void OnPlayerSpellCast(Player* player, Spell* spell, bool /*skipCheck*/) override
    {
        if (!player || !spell || !spell->GetSpellInfo())
            return;
        static std::unordered_set<uint32> const doubleStack = { 7384, 1107384, 5308, 5309, 20658, 20660, 20661, 20662,
            25234, 25236, 47470, 47471, 1105308, 1120658, 1120660, 1120661, 1120662, 1125234, 1125236, 1147470, 1147471 };
        static std::unordered_set<uint32> const heroicStrike = { 78, 284, 285, 1608, 11564, 11565, 11566, 11567, 25286,
            29707, 30324, 47449, 47450, 1100078, 1100284, 1100285, 1101608, 1111564, 1111565, 1111566, 1111567, 1125286,
            1129707, 1130324, 1147449, 1147450 };
        static std::unordered_set<uint32> const thunderClap = { 6343, 8198, 8204, 8205, 11580, 11581, 25264, 47501, 47502,
            1106343, 1108198, 1108204, 1108205, 1111580, 1111581, 1125264, 1147501, 1147502 };
        uint32 const id = spell->GetSpellInfo()->Id;
        if (doubleStack.contains(id))
        {
            if (player->HasAura(273378))
                player->CastSpell(player, 273379, true);
        }
        else if (heroicStrike.contains(id))
        {
            if (player->HasAura(273378))
                player->RemoveAurasDueToSpell(273379);
        }
        else if (thunderClap.contains(id) && player->HasAura(273381))
        {
            if (SpellInfo const* aftershock = sSpellMgr->GetSpellInfo(273384))
            {
                SpellCastTargets targets;
                targets.SetDst(*player);
                player->CastSpell(targets, aftershock, nullptr, TRIGGERED_FULL_MASK);
            }
            player->RemoveAurasDueToSpell(273381);
        }
    }
};

// Heavyweight's stack buff gives Ready to Strike when it reaches its most stacks (6), once per climb: staying at 6
// does not give it again; losing the stacks and building them back does.
class spell_wcme_heavyweight_stacks : public AuraScript
{
    PrepareAuraScript(spell_wcme_heavyweight_stacks);

    uint8 _lastStacks = 0;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        uint8 const stacks = GetStackAmount();
        uint8 const max = uint8(GetSpellInfo()->StackAmount);
        if (max && stacks >= max && _lastStacks < max)
            GetTarget()->CastSpell(GetTarget(), 273381, true);
        _lastStacks = stacks;
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_heavyweight_stacks::HandleApply, EFFECT_0, SPELL_AURA_MOD_MELEE_HASTE, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_heavyweight_casts();`n    RegisterSpellScript(spell_wcme_heavyweight_stacks);`n")
Set-Content $file $text -NoNewline
}

# ---- Showcase talents, batch 6 (docs/bot-builds/showcase-audit.md): Divine Concord's extra stack, Glaive Toss with
# Kunai and Toss and Throw, and Toss and Throw against monsters. sql/enchants/183-talent-code-showcase-6.sql binds them.
# James, 28 Nov 2026: restore the showcase builds' talents.
Write-Host "Patch: Divine Concord stacks; Kunai and Toss and Throw on Glaive Toss; Toss and Throw vs monsters"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Divine Concord (talent 277860). When Arcane Blast uses the Arcane Blast Art of War buff (984293, given by
// sql 182's aura link), the buff's cleanup (984295) runs; with Divine Concord that also grants one more Arcane Blast
// stack, or, while Harnessed Energy (283732 or 1585523) is up, one more Harnessed Energy charge instead. The charge is
// added past the buff's usual most, as the tooltip says "additional".
class spell_wcme_divine_concord_bonus : public SpellScript
{
    PrepareSpellScript(spell_wcme_divine_concord_bonus);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !player->HasAura(277860))
            return;
        // The cleanup runs while Arcane Blast hits its target, before Arcane Blast puts its own stack on you, so the
        // extra stack is added just after (as the core's own spell_mage scripts defer aura changes).
        player->m_Events.AddEventAtOffset([player]()
        {
            for (uint32 harnessedEnergy : { 283732u, 1585523u })
                if (Aura* aura = player->GetAura(harnessedEnergy))
                {
                    if (aura->IsUsingCharges())
                        aura->SetCharges(aura->GetCharges() + 1);
                    return;
                }
            for (uint32 arcaneBlast : { 36032u, 1136032u })
                if (Aura* aura = player->GetAura(arcaneBlast))
                {
                    aura->ModStackAmount(1);
                    return;
                }
        }, 1ms);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_divine_concord_bonus::HandleAfterCast);
    }
};

// Wildcard: Glaive Toss with the rogue talents Master of Kunai (277475) and Toss and Throw (277455). Glaive Toss is a
// hunter-family spell, so their rogue-family modifiers never reach it. Bound in sql 183 to each glaive's damage spell
// (two per cast). With Toss and Throw's buff (277456) up when the glaives are thrown: they deal 100% more damage to
// monsters (the buff's second value; its modifier type, 38, does not exist in this core), and the second glaive gives
// a combo point and uses one of the buff's three charges. Kunai (277477, your stacks on the enemy) adds 70% damage per
// stack against monsters and 5% against players (its own two values), and the second glaive to hit uses them up.
class spell_wcme_glaive_toss_ninja : public SpellScript
{
    PrepareSpellScript(spell_wcme_glaive_toss_ninja);

    static constexpr uint32 TOSS_AND_THROW = 277456;
    static constexpr uint32 KUNAI = 277477;
    static constexpr uint32 COMBO_POINT = 34071;

    bool _tossAndThrow = false;

    static bool IsSecondGlaive(uint32 spellId)
    {
        return spellId == 954825 || (spellId >= 955279 && spellId <= 955284) || spellId == 2304825;
    }

    void HandleBeforeCast()
    {
        Unit* caster = GetCaster();
        _tossAndThrow = caster && caster->HasAura(TOSS_AND_THROW);
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (!_tossAndThrow || !caster || !IsSecondGlaive(GetSpellInfo()->Id))
            return;
        if (Unit* target = GetExplTargetUnit())
            caster->CastSpell(target, COMBO_POINT, true);
        if (Aura* aura = caster->GetAura(TOSS_AND_THROW))
            aura->ModCharges(-1);
    }

    void HandleOnHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        int32 const damage = GetHitDamage();
        if (!caster || !target || damage <= 0)
            return;
        bool const monster = !target->IsControlledByPlayer();
        float multiplier = 1.0f;
        if (_tossAndThrow && monster)
            multiplier *= 2.0f;
        if (Aura const* kunai = target->GetAura(KUNAI, caster->GetGUID()))
            multiplier *= 1.0f + (monster ? 0.70f : 0.05f) * float(kunai->GetStackAmount());
        if (multiplier != 1.0f)
            SetHitDamage(int32(float(damage) * multiplier));
    }

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (caster && target && IsSecondGlaive(GetSpellInfo()->Id))
            target->RemoveAurasDueToSpell(KUNAI, caster->GetGUID());
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_glaive_toss_ninja::HandleBeforeCast);
        AfterCast += SpellCastFn(spell_wcme_glaive_toss_ninja::HandleAfterCast);
        OnHit += SpellHitFn(spell_wcme_glaive_toss_ninja::HandleOnHit);
        AfterHit += SpellHitFn(spell_wcme_glaive_toss_ninja::HandleAfterHit);
    }
};

// Wildcard: Toss and Throw (277455) on Shuriken Toss: with its buff (277456) up, Shuriken Toss deals 100% more damage
// to monsters (modifier type 38 in its data does not exist in this core). The buff is read before the cast uses its
// charge (BeforeCast runs before Player::RemoveSpellMods in Spell::_cast), so the third toss keeps the bonus.
class spell_wcme_shuriken_toss_monsters : public SpellScript
{
    PrepareSpellScript(spell_wcme_shuriken_toss_monsters);

    bool _tossAndThrow = false;

    void HandleBeforeCast()
    {
        Unit* caster = GetCaster();
        _tossAndThrow = caster && caster->HasAura(277456);
    }

    void HandleOnHit()
    {
        Unit* target = GetHitUnit();
        if (_tossAndThrow && target && !target->IsControlledByPlayer() && GetHitDamage() > 0)
            SetHitDamage(GetHitDamage() * 2);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_shuriken_toss_monsters::HandleBeforeCast);
        OnHit += SpellHitFn(spell_wcme_shuriken_toss_monsters::HandleOnHit);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_divine_concord_bonus);`n    RegisterSpellScript(spell_wcme_glaive_toss_ninja);`n    RegisterSpellScript(spell_wcme_shuriken_toss_monsters);`n")
Set-Content $file $text -NoNewline
}

# ---- Custom Mystic Enchant cards, batch 2 (client-patch/custom_cards.py): the three Arcane talents James approved as
# cards on 28 Nov, Arcane Crusade (Legendary), Arcanesworn and Arcane Divinity (Epic). Their spell data only names the
# effects (placeholders and procs nothing fires), so these scripts do them. sql/enchants/186-custom-card-effects-2.sql
# binds them and changes Arcane Crusade's own effects.
Write-Host "Patch: Arcane Crusade, Arcanesworn and Arcane Divinity (custom Mystic Enchant cards)"
& {
# Arcane Divinity changes a cast's school; the Spell class keeps it protected, so it gets a setter.
$spellHeader = 'core/src/server/game/Spells/Spell.h'
$headerText = (Get-Content $spellHeader -Raw) -replace "`r`n", "`n"
$getter = "    [[nodiscard]] SpellSchoolMask GetSpellSchoolMask() const { return m_spellSchoolMask; }`n"
if (([regex]::Matches($headerText, [regex]::Escape($getter))).Count -ne 1) { throw "Core changed: Spell::GetSpellSchoolMask was not found exactly once in $spellHeader" }
Set-Content $spellHeader $headerText.Replace($getter, $getter + "    void WcmeSetSpellSchoolMask(SpellSchoolMask mask) { m_spellSchoolMask = mask; }   // Wildcard: Arcane Divinity (patch 55)`n") -NoNewline
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: the Arcane cards (custom Mystic Enchants). Shared helpers.
namespace WcmeArcaneCards
{
    constexpr uint32 ARCANE_CRUSADE = 277880;
    constexpr uint32 ARCANESWORN = 277850;
    constexpr uint32 ARCANE_DIVINITY = 275462;
    constexpr uint32 MISSILE_BARRAGE = 44401;           // the buff: next Arcane Missiles faster
    constexpr uint32 ARCANESWORN_STRIKE = 277851;       // 75% off-hand weapon damage as Arcane to up to 3 enemies
    constexpr uint32 MISSILE_BARRAGE_BUFFS[] = { 44401, 1144401, 1244401 };
    constexpr uint32 MISSILE_BARRAGE_TALENT[] = { 44404, 54486, 54488, 54489, 54490, 1144404, 1154486, 1154488, 1154489,
        1154490, 1244404, 1254486, 1254488, 1254489, 1254490 };
    constexpr uint32 DIVINE_ILLUMINATION[] = { 31842, 1131842, 1231842, 1575125 };
    constexpr uint32 AVENGING_WRATH[] = { 31884, 66011, 984325, 1131884 };
    // Every Arcane Missiles channel (stock and CoA ranks), so its cooldown covers each rank the player knows.
    constexpr uint32 ARCANE_MISSILES[] = { 5143, 5144, 5145, 5146, 8416, 8417, 10211, 10212, 25345, 27075, 38699, 38704,
        42843, 42846, 1105143, 1105144, 1105145, 1108416, 1108417, 1110211, 1110212, 1125345, 1127075, 1138699, 1138704,
        1142843, 1142846 };

    bool KnowsMissileBarrage(Unit const* unit)
    {
        for (uint32 talent : MISSILE_BARRAGE_TALENT)
            if (unit->HasAura(talent))
                return true;
        return false;
    }

    // Against players and their pets the cards' damage bonuses are smaller, as the tooltips say.
    bool AgainstPlayer(Unit const* target)
    {
        return target && target->IsControlledByPlayer();
    }
}

// Arcane Crusade (277880), Arcane Missiles' damage: 150% more (30% against players). Bound to each rank's missile.
// (The faster channel is the card's own two modifiers, sql 186.)
class spell_wcme_arcane_crusade_missiles : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcane_crusade_missiles);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster || !caster->HasAura(WcmeArcaneCards::ARCANE_CRUSADE) || GetHitDamage() <= 0)
            return;
        SetHitDamage(int32(GetHitDamage() * (WcmeArcaneCards::AgainstPlayer(GetHitUnit()) ? 1.3f : 2.5f)));
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_arcane_crusade_missiles::HandleHit, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Arcane Crusade, Arcane Missiles itself: a 12 sec cooldown, on every rank the player knows (cooldowns are kept per
// spell, so a lower rank would otherwise be free). Bound to each rank's channel.
class spell_wcme_arcane_crusade_channel : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcane_crusade_channel);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !player->HasAura(WcmeArcaneCards::ARCANE_CRUSADE) || GetSpell()->IsTriggered())
            return;
        for (uint32 missiles : WcmeArcaneCards::ARCANE_MISSILES)
            if (missiles == GetSpellInfo()->Id || player->HasSpell(missiles))
                player->AddSpellCooldown(missiles, 0, 12000, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_arcane_crusade_channel::HandleAfterCast);
    }
};

// Arcane Crusade, Arcane Barrage: 100% more damage (30% against players), and a 35% chance on each cast to grant
// Missile Barrage if you know the Missile Barrage talent.
class spell_wcme_arcane_crusade_barrage : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcane_crusade_barrage);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster || !caster->HasAura(WcmeArcaneCards::ARCANE_CRUSADE) || GetHitDamage() <= 0)
            return;
        SetHitDamage(int32(GetHitDamage() * (WcmeArcaneCards::AgainstPlayer(GetHitUnit()) ? 1.3f : 2.0f)));
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (caster && !GetSpell()->IsTriggered() && caster->HasAura(WcmeArcaneCards::ARCANE_CRUSADE) &&
            WcmeArcaneCards::KnowsMissileBarrage(caster) && roll_chance_i(35))
            caster->CastSpell(caster, WcmeArcaneCards::MISSILE_BARRAGE, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_arcane_crusade_barrage::HandleHit, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
        AfterCast += SpellCastFn(spell_wcme_arcane_crusade_barrage::HandleAfterCast);
    }
};

// Arcane Crusade, Arcane Explosion: a second explosion, and a Missile Barrage charge if you know the talent. The second
// explosion is a free copy of the same rank; being triggered, it does not explode again.
class spell_wcme_arcane_crusade_explosion : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcane_crusade_explosion);

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (!caster || GetSpell()->IsTriggered() || !caster->HasAura(WcmeArcaneCards::ARCANE_CRUSADE))
            return;
        caster->CastSpell(caster, GetSpellInfo()->Id, TRIGGERED_FULL_MASK);
        if (WcmeArcaneCards::KnowsMissileBarrage(caster))
            caster->CastSpell(caster, WcmeArcaneCards::MISSILE_BARRAGE, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_arcane_crusade_explosion::HandleAfterCast);
    }
};

// Arcane Divinity (275462): while Divine Illumination is up, Arcane Blast, Arcane Missiles and Arcane Barrage deal
// Divine damage (Holy and Arcane together). The hit becomes Holy and Arcane (resistances, absorbs and the combat log
// see both), and it is raised to the Holy damage bonus when that is higher than the Arcane one (the "best of either
// school" rule Ascension uses for mixed-school damage). Bound to Arcane Blast, each Arcane Missiles missile and Arcane
// Barrage. Known limit: the crit chance becomes the Holy one (the core takes the first school of a mixed hit for a
// player's spell crit), so an Arcane-only crit bonus does not count while it lasts.
class spell_wcme_arcane_divinity : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcane_divinity);

    bool _divine = false;

    void HandleBeforeCast()
    {
        Unit* caster = GetCaster();
        _divine = false;
        if (!caster || !caster->HasAura(WcmeArcaneCards::ARCANE_DIVINITY))
            return;
        for (uint32 illumination : WcmeArcaneCards::DIVINE_ILLUMINATION)
            if (caster->HasAura(illumination))
            {
                _divine = true;
                GetSpell()->WcmeSetSpellSchoolMask(SpellSchoolMask(SPELL_SCHOOL_MASK_HOLY | SPELL_SCHOOL_MASK_ARCANE));
                return;
            }
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!_divine || !caster || GetHitDamage() <= 0)
            return;
        float const holy = caster->GetTotalAuraMultiplierByMiscMask(SPELL_AURA_MOD_DAMAGE_PERCENT_DONE, SPELL_SCHOOL_MASK_HOLY);
        float const arcane = caster->GetTotalAuraMultiplierByMiscMask(SPELL_AURA_MOD_DAMAGE_PERCENT_DONE, SPELL_SCHOOL_MASK_ARCANE);
        if (arcane > 0.0f && holy > arcane)
            SetHitDamage(int32(GetHitDamage() * holy / arcane));
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_arcane_divinity::HandleBeforeCast);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_arcane_divinity::HandleHit, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Arcanesworn (277850): Crusader Strike and Divine Storm use up Missile Barrage to strike with Arcanesworn (277851:
// 75% of your off-hand weapon damage as Arcane to up to 3 enemies at the target) and take 10 sec off Avenging Wrath and
// 4 sec off Divine Illumination. Once per cast (Divine Storm hits several enemies). Bound to every Crusader Strike and
// Divine Storm.
class spell_wcme_arcanesworn : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcanesworn);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !player->HasAura(WcmeArcaneCards::ARCANESWORN))
            return;
        bool used = false;
        for (uint32 barrage : WcmeArcaneCards::MISSILE_BARRAGE_BUFFS)
            if (player->HasAura(barrage))
            {
                player->RemoveAurasDueToSpell(barrage);
                used = true;
                break;
            }
        if (!used)
            return;
        Unit* target = GetExplTargetUnit();
        if (!target || !target->IsAlive() || !player->IsValidAttackTarget(target))
            target = player->GetVictim();
        if (target && target->IsAlive())
            player->CastSpell(target, WcmeArcaneCards::ARCANESWORN_STRIKE, true);
        for (uint32 wrath : WcmeArcaneCards::AVENGING_WRATH)
            if (player->HasSpellCooldown(wrath))
                player->ModifySpellCooldown(wrath, -10000);
        for (uint32 illumination : WcmeArcaneCards::DIVINE_ILLUMINATION)
            if (player->HasSpellCooldown(illumination))
                player->ModifySpellCooldown(illumination, -4000);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_arcanesworn::HandleAfterCast);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_arcane_crusade_missiles);`n    RegisterSpellScript(spell_wcme_arcane_crusade_channel);`n    RegisterSpellScript(spell_wcme_arcane_crusade_barrage);`n    RegisterSpellScript(spell_wcme_arcane_crusade_explosion);`n    RegisterSpellScript(spell_wcme_arcane_divinity);`n    RegisterSpellScript(spell_wcme_arcanesworn);`n")
Set-Content $file $text -NoNewline
}

# ---- Talent companion scripts, part 10 (Spider Bomb Factory)
Write-Host "Patch: Spider Bomb Factory (Ascension Tinker build: factory, spider bombs)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or an earlier patch did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
# The creatures (289203 factory, 289204 spider bomb), the proc rule and the binding are in
# sql/enchants/154-spider-bomb-factory.sql.
$class = @'
#include "AscensionTinker.h"
#include "MotionMaster.h"
#include "ScriptedCreature.h"

// Spider Bomb Factory (289200, an Ascension Tinker build in the Wildcard pool): builds a factory in front of you for
// 20 sec; meanwhile damaging spells and abilities send a Spider Bomb from it to your target, which detonate for
// Fire damage, at most once every 4 sec. The spell summons creature 289203, which our world data lacked, and the
// rest ran in Ascension's code. The core's own Tinker factory and bombs work for Tinkers only (their scripts drop
// anyone else), so these are copies with scripts of their own: 289203 copies the CoA factory (467073), 289204 the
// CoA Spider Bomb (226012). A bomb detonates like the CoA ones: the CoA Spider Bomb Explosion (801982) on every
// enemy within its radius (at most its target limit). Its damage follows the explosion's own tooltip (its base +
// 28.85% of the player's attack power + 15% of their Fire spell power), worked out here and cast as a fixed amount:
// the core's own scaling of that spell is for Tinkers only, and the bomb has no owner set so it never applies twice.
struct WcmeSpiderBombFactory final : DataMap::Base
{
    ObjectGuid Factory;
};
static constexpr char const* WcmeSpiderBombFactoryKey = "WcmeSpiderBombFactory";

struct npc_wcme_spider_bomb_factory : public ScriptedAI
{
    explicit npc_wcme_spider_bomb_factory(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(WorldObject* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->MoveIdle();
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
            return;
        player->CustomData.GetDefault<WcmeSpiderBombFactory>(WcmeSpiderBombFactoryKey)->Factory = me->GetGUID();
        // The bombs come while the factory stands: the trigger aura lasts as long as the factory does.
        int32 duration = 20000;
        if (TempSummon* summon = me->ToTempSummon(); summon && summon->GetTimer())
            duration = int32(summon->GetTimer());
        if (Aura* bombs = player->AddAura(289201, player))
        {
            bombs->SetMaxDuration(duration);
            bombs->SetDuration(duration);
        }
    }

    void AttackStart(Unit* /*victim*/) override { }

    void UpdateAI(uint32 /*diff*/) override
    {
        // A guardian is told to follow its owner after it is summoned; the factory stays where it was built.
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != IDLE_MOTION_TYPE)
        {
            me->GetMotionMaster()->Clear(false);
            me->StopMoving(); // the follow has already launched a short walk; stop it where it is
            me->GetMotionMaster()->MoveIdle();
        }
    }
};

struct npc_wcme_spider_bomb : public ScriptedAI
{
    explicit npc_wcme_spider_bomb(Creature* creature) : ScriptedAI(creature) { }

    ObjectGuid _owner;
    ObjectGuid _target;
    uint32 _checkTimer = 200;
    int32 _base = 0; // set by Build: Spider Bomb to its rank's explosion base; 0 keeps the CoA explosion's own
    bool _done = false;

    void IsSummonedBy(WorldObject* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        if (Player* player = summoner ? summoner->ToPlayer() : nullptr)
        {
            _owner = player->GetGUID();
            me->SetFaction(player->GetFaction());
        }
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != 1)
            return;
        _target = guid;
        if (Unit* target = ObjectAccessor::GetUnit(*me, guid))
            me->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f, MOTION_SLOT_ACTIVE, false, false);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == 2)
            _base = int32(value);
    }

    void AttackStart(Unit* /*victim*/) override { }

    void Explode(Player* player)
    {
        SpellInfo const* explosion = sSpellMgr->GetSpellInfo(801982);
        if (!explosion)
            return;
        float const radius = explosion->Effects[EFFECT_0].RadiusEntry ? explosion->Effects[EFFECT_0].CalcRadius() : 8.0f;
        std::list<Unit*> enemies = AscensionTinker::Nearby(me, radius);
        enemies.remove_if([player](Unit* enemy) { return !enemy->IsAlive() || !player->IsValidAttackTarget(enemy); });
        if (explosion->MaxAffectedTargets && enemies.size() > explosion->MaxAffectedTargets)
            enemies.resize(explosion->MaxAffectedTargets);
        int32 const amount = (_base ? _base : explosion->Effects[EFFECT_0].CalcValue()) + // 29 with the roll, or the Build rank's
            int32(player->GetTotalAttackPowerValue(BASE_ATTACK) * 0.2885f) +
            int32(std::max(0, player->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_FIRE)) * 0.15f);
        for (Unit* enemy : enemies)
            me->CastCustomSpell(enemy, 801982, &amount, nullptr, nullptr, true, nullptr, nullptr, _owner);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_done)
            return;
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 200;
        Player* player = ObjectAccessor::FindPlayer(_owner);
        Unit* target = ObjectAccessor::GetUnit(*me, _target);
        if (!player || !player->IsInMap(me) || !target || !target->IsAlive() || !player->IsValidAttackTarget(target))
        {
            _done = true;
            me->DespawnOrUnsummon();
            return;
        }
        if (!me->IsWithinDistInMap(target, 2.0f))
            return;
        _done = true;
        Explode(player);
        me->DespawnOrUnsummon(100ms);
    }
};

// 289201 is on while the factory stands; its proc rule (154) brings each damaging spell or ability here, at most
// once every 4 sec. Abilities whose damage arrives as a spell they trigger count too ("damaging spells and
// abilities"); the bombs' own explosions, cast in the player's name, do not. Bomb count: the tooltip's, 289201's second value less one (1 in
// our data; Ascension's text says "Spider Bombs").
class spell_wcme_spider_bomb_factory_bombs : public AuraScript
{
    PrepareAuraScript(spell_wcme_spider_bomb_factory_bombs);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return owner && owner->IsPlayer() && eventInfo.GetActor() == owner && target && target != owner &&
            damage && damage->GetDamage() && owner->IsValidAttackTarget(target) && spell && spell->Id != 801982;
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        Unit* target = eventInfo.GetActionTarget();
        WcmeSpiderBombFactory const* state = player->CustomData.Get<WcmeSpiderBombFactory>(WcmeSpiderBombFactoryKey);
        Creature* factory = state ? ObjectAccessor::GetCreature(*player, state->Factory) : nullptr;
        if (!factory || !factory->IsAlive() || !factory->IsInMap(player))
        {
            GetAura()->SetDuration(0);
            return;
        }
        SpellInfo const* bombs = sSpellMgr->GetSpellInfo(289201);
        int32 const count = std::clamp(bombs ? bombs->Effects[EFFECT_1].CalcValue() - 1 : 1, 1, 5);
        for (int32 n = 0; n < count; ++n)
        {
            Position position = factory->GetPosition();
            factory->MovePositionToFirstCollision(position, 1.5f, float(M_PI) * 2 * n / count);
            if (TempSummon* bomb = player->SummonCreature(289204, position, TEMPSUMMON_TIMED_DESPAWN, 15000))
                bomb->AI()->SetGUID(target->GetGUID(), 1);
        }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_spider_bomb_factory_bombs::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_spider_bomb_factory_bombs::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterCreatureAI(npc_wcme_spider_bomb_factory);`n    RegisterCreatureAI(npc_wcme_spider_bomb);`n    RegisterSpellScript(spell_wcme_spider_bomb_factory_bombs);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 1, group B (3 Dec 2026): General abilities and talents used by the website's example builds.
# Carnage Incarnate, Upheaval, Dragon Charge, Lava Sweep, Swashbuckler: Flurry of Blows, Time-bind, Synchronize,
# Hammer the Gap, Javelin, Living Lightning, Shield Strike, Fel Infused Weapon, Dragon Warrior, Thunder Hide, One
# With The Light and Wrath of the Plague. Each script is switched on by a row in
# sql/enchants/217-wave1-general-scripts.sql; the data half of each fix is in 215 and 216. James, 3 Dec 2026: do not
# leave any part of a tooltip out.
Write-Host "Patch: wave 1 group B (Carnage Incarnate, Upheaval, Dragon Charge, Lava Sweep, Time-bind, Synchronize and more)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
#include "CellImpl.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "Item.h"
#include <cstring>
#include <unordered_set>

// Wildcard (wave 1 B): small shared helpers for the scripts below.
static bool WcmeWave1HasAuraFrom(Unit const* unit, ObjectGuid caster, std::initializer_list<uint32> ids)
{
    for (uint32 id : ids)
        if (unit->HasAura(id, caster))
            return true;
    return false;
}

// Carnage Incarnate (276203): lasts twice as long when cast in Bear Form or Dire Bear Form (the forms its damage
// spell 276218 names). Its first effect is a placeholder; Ascension's code doubled the duration.
class spell_wcme_carnage_incarnate : public AuraScript
{
    PrepareAuraScript(spell_wcme_carnage_incarnate);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        uint8 const form = GetTarget()->GetShapeshiftForm();
        if (form != FORM_BEAR && form != FORM_DIREBEAR)
            return;
        Aura* aura = GetAura();
        aura->SetMaxDuration(aura->GetMaxDuration() * 2);
        aura->SetDuration(aura->GetMaxDuration());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_carnage_incarnate::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Upheaval (276116): deals its second value (125%) more damage while the off-hand weapon carries Rockbiter Weapon.
// The spell already hits with the off-hand weapon. Rockbiter is recognised by the temporary enchantment on the
// weapon: every enchantment any spell named Rockbiter Weapon applies (all ranks, stock and CoA), collected at load.
// Filled once at server start by wcme_wave1b_spell_data (below), as each spell loads; only read afterwards.
static std::unordered_set<uint32> WcmeRockbiterEnchants;

static bool WcmeIsRockbiterEnchant(uint32 enchant)
{
    return enchant && WcmeRockbiterEnchants.count(enchant);
}

class spell_wcme_upheaval : public SpellScript
{
    PrepareSpellScript(spell_wcme_upheaval);

    void HandleHit()
    {
        Player* player = GetCaster()->ToPlayer();
        int32 damage = GetHitDamage();
        if (!player || damage <= 0)
            return;
        Item* weapon = player->GetWeaponForAttack(OFF_ATTACK, true);
        if (!weapon || !WcmeIsRockbiterEnchant(weapon->GetEnchantmentId(TEMP_ENCHANTMENT_SLOT)))
            return;
        AddPct(damage, GetSpellInfo()->Effects[EFFECT_1].CalcValue(player));
        SetHitDamage(damage);
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_upheaval::HandleHit);
    }
};

// Lava Sweep (271579): with Flametongue on the main-hand weapon, the primary target takes the second value (25%)
// more. The core's Reborn script (spell_ascension_reborn_lava_sweep) does a different version of this spell, so it
// is not reused. Flametongue is found the way the core finds it: a Shaman Flametongue aura cast from that weapon.
// Named _flametongue because spell_wcme_lava_sweep is the enchant's aura script (mystic-enchants-scripts.patch, sql 034).
class spell_wcme_lava_sweep_flametongue : public SpellScript
{
    PrepareSpellScript(spell_wcme_lava_sweep_flametongue);

    static bool HasFlametongue(Player* player, Item const* weapon)
    {
        for (AuraEffect const* effect : player->GetAuraEffectsByType(SPELL_AURA_DUMMY))
        {
            SpellInfo const* info = effect->GetSpellInfo();
            if (info->SpellFamilyName == SPELLFAMILY_SHAMAN && (info->SpellFamilyFlags[0] & 0x200000) &&
                effect->GetBase()->GetCastItemGUID() == weapon->GetGUID())
                return true;
        }
        return false;
    }

    void HandleHit()
    {
        Player* player = GetCaster()->ToPlayer();
        int32 damage = GetHitDamage();
        if (!player || damage <= 0 || !GetHitUnit() || GetHitUnit() != GetExplTargetUnit())
            return;
        Item* weapon = player->GetWeaponForAttack(BASE_ATTACK, true);
        if (!weapon || !HasFlametongue(player, weapon))
            return;
        AddPct(damage, GetSpellInfo()->Effects[EFFECT_1].CalcValue(player));
        SetHitDamage(damage);
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_lava_sweep_flametongue::HandleHit);
    }
};

// Dragon Charge (271897): run forward at double speed (271903) for 2 sec or until you reach an enemy. Reaching one
// unleashes the fire cone (271902: Fire damage and a 60% slow) and ends the charge. Nothing cast either spell. The
// charge looks for an enemy in front of you within melee reach every 0.2 sec.
class spell_wcme_dragon_charge : public AuraScript
{
    PrepareAuraScript(spell_wcme_dragon_charge);

    bool _impacted = false;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->CastSpell(GetTarget(), 271903, true);
    }

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 200;
    }

    void Tick(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        if (_impacted)
            return;
        Unit* enemy = nullptr;
        Acore::NearestAttackableUnitInObjectRangeCheck check(owner, owner, 5.0f);
        Acore::UnitLastSearcher<Acore::NearestAttackableUnitInObjectRangeCheck> searcher(owner, enemy, check);
        Cell::VisitObjects(owner, searcher, 5.0f);
        if (!enemy || !owner->IsWithinMeleeRange(enemy) || !owner->HasInArc(float(M_PI) / 2, enemy))
            return;
        _impacted = true;
        owner->CastSpell(enemy, 271902, true);
        GetAura()->SetDuration(0);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(271903);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_dragon_charge::HandleApply, EFFECT_2, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_dragon_charge::CalcPeriod, EFFECT_2, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_dragon_charge::Tick, EFFECT_2, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_dragon_charge::HandleRemove, EFFECT_2, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Dragon Charge's cone (271902): 300% more damage (four times) to an enemy that is permanently immune to slows, read
// from its creature immunities (snare mechanic or the speed-reduction aura).
class spell_wcme_dragon_charge_cone : public SpellScript
{
    PrepareSpellScript(spell_wcme_dragon_charge_cone);

    void HandleHit()
    {
        Creature* creature = GetHitUnit() ? GetHitUnit()->ToCreature() : nullptr;
        int32 const damage = GetHitDamage();
        if (!creature || damage <= 0)
            return;
        CreatureImmunities const* immunities = sSpellMgr->GetCreatureImmunities(creature->GetCreatureTemplate()->CreatureImmunitiesId);
        if (!immunities)
            return;
        bool const immune = immunities->Mechanic[MECHANIC_SNARE] ||
            std::find(immunities->Aura.begin(), immunities->Aura.end(), SPELL_AURA_MOD_DECREASE_SPEED) != immunities->Aura.end();
        if (immune)
            SetHitDamage(int32(std::min<int64>(INT32_MAX, int64(damage) * 4)));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_dragon_charge_cone::HandleHit);
    }
};

// Swashbuckler: Flurry of Blows (281602): melee haste (281603, 30%) while Swashbuckling: a one-handed weapon in the
// main hand, nothing in the off hand, not shapeshifted (the same rule as the enchant scripts' WcmeSwashbuckling).
// Checked once a second; the haste goes when the condition or the talent goes.
class spell_wcme_flurry_of_blows : public AuraScript
{
    PrepareAuraScript(spell_wcme_flurry_of_blows);

    static bool Swashbuckling(Unit const* unit)
    {
        Player const* player = unit->ToPlayer();
        if (!player || player->GetShapeshiftForm() != FORM_NONE)
            return false;
        Item const* main = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
        uint32 const type = main ? main->GetTemplate()->InventoryType : 0;
        return (type == INVTYPE_WEAPON || type == INVTYPE_WEAPONMAINHAND) &&
            !player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
    }

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 1000;
    }

    void Tick(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        bool const on = Swashbuckling(owner);
        if (on && !owner->HasAura(281603))
            owner->AddAura(281603, owner);
        else if (!on)
            owner->RemoveAurasDueToSpell(281603);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(281603);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_flurry_of_blows::CalcPeriod, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_flurry_of_blows::Tick, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_flurry_of_blows::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Time-bind (276344, CoA 1576859) and Synchronize (276345, CoA 1576880): their energy cost (the second effect's
// value: 30 and 70) is paid only by a player who knows Temporal Distortion or Eternity (276361, 276362, or their CoA
// versions 1576907, 1576935).
// The data burned the energy on every cast, and a power burn also deals damage; the script drains it instead.
class spell_wcme_chrono_energy : public SpellScript
{
    PrepareSpellScript(spell_wcme_chrono_energy);

    bool _paid = false;

    void HandleEnergy(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (_paid)
            return;
        _paid = true;
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetMaxPower(POWER_ENERGY) == 0)
            return;
        if (!player->HasSpell(276361) && !player->HasSpell(276362) && !player->HasSpell(1576907) && !player->HasSpell(1576935))
            return;
        int32 const drain = GetSpellInfo()->Effects[EFFECT_1].CalcValue(player);
        player->ModifyPower(POWER_ENERGY, -std::min<int32>(drain, int32(player->GetPower(POWER_ENERGY))));
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_chrono_energy::HandleEnergy, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL_WITH_VALUE);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_chrono_energy::HandleEnergy, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL_WITH_VALUE);
    }
};

// Time-bind (276344, and its CoA copy 1576859 with the same effects): the bond counts the damage the ally takes while it lasts (wcme_wave1b_hooks keeps the total in
// the bond's own placeholder effect). When the bond runs its full time, Time-bound (276360) heals the second value
// (30%) of that damage back over its duration; its spell power coefficient is in sql 215. Only one ally at a time:
// the spell is made single-target in wcme_wave1b_spell_data.
class spell_wcme_time_bind_bond : public AuraScript
{
    PrepareAuraScript(spell_wcme_time_bind_bond);

    void HandleApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        const_cast<AuraEffect*>(aurEff)->SetAmount(0);
    }

    void HandleRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
            return;
        Unit* target = GetTarget();
        Unit* caster = GetCaster();
        int32 const taken = aurEff->GetForcedAmount();
        SpellInfo const* bound = sSpellMgr->GetSpellInfo(276360);
        if (!caster || !bound || !target->IsAlive() || taken <= 0)
            return;
        int64 const total = int64(taken) * GetSpellInfo()->Effects[EFFECT_1].CalcValue(caster) / 100;
        uint32 const ticks = std::max<uint32>(1, bound->GetMaxTicks());
        if (total > 0)
            caster->CastCustomSpell(276360, SPELLVALUE_BASE_POINT0, int32(std::max<int64>(1, total / ticks)), target, true);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_time_bind_bond::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_time_bind_bond::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Synchronize's heal (276350, and 1576881 from the CoA copy 1576880, same targets): heals only allies who carry your
// Aligned (276349, CoA 1576838), Time-bind bond (276344, 1576859) or Time-bound (276360).
class spell_wcme_synchronize_targets : public SpellScript
{
    PrepareSpellScript(spell_wcme_synchronize_targets);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        ObjectGuid const caster = GetCaster()->GetGUID();
        targets.remove_if([caster](WorldObject* object)
        {
            Unit* unit = object->ToUnit();
            return !unit || !WcmeWave1HasAuraFrom(unit, caster, { 276349, 1576838, 276344, 1576859, 276360 });
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_synchronize_targets::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
    }
};

// Synchronize's channel (276345, CoA 1576880, same effects): while it channels, every tick gives each of your Aligned
// buffs within 40 yards back the time the tick took, so their duration stands still. It heals every second, as its
// tooltip says (ability review batch 5, 16 Dec 2026); the client data ticks every 0.8 sec, 5 heals instead of 4.
class spell_wcme_synchronize_stall : public AuraScript
{
    PrepareAuraScript(spell_wcme_synchronize_stall);

    void TickEverySecond(AuraEffect const* /*aurEff*/, bool& /*isPeriodic*/, int32& amplitude)
    {
        amplitude = 1000;
    }

    void Stall(AuraEffect const* aurEff)
    {
        Unit* owner = GetTarget();
        std::list<Unit*> allies;
        Acore::AnyFriendlyUnitInObjectRangeCheck check(owner, owner, 40.0f);
        Acore::UnitListSearcher<Acore::AnyFriendlyUnitInObjectRangeCheck> searcher(owner, allies, check);
        Cell::VisitObjects(owner, searcher, 40.0f);
        int32 const step = std::max(0, aurEff->GetAmplitude());
        for (Unit* ally : allies)
            for (uint32 id : { 276349u, 1576838u })
                if (Aura* aligned = ally->GetAura(id, owner->GetGUID()))
                    aligned->SetDuration(std::min(aligned->GetMaxDuration(), aligned->GetDuration() + step));
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_synchronize_stall::TickEverySecond, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_synchronize_stall::Stall, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// Hammer the Gap (277019, 277053-277059): more damage for each Sunder Armor of yours on the target, 7% per stack at
// ranks 1-6 and 5% at ranks 7-8 (each rank's own tooltip). Its Devastate flag makes the core apply Sunder Armor first
// and add a flat bonus per stack from the third value, which here is the combo point (1): that flat point stays.
class spell_wcme_hammer_the_gap : public SpellScript
{
    PrepareSpellScript(spell_wcme_hammer_the_gap);

    void HandleHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        int32 damage = GetHitDamage();
        if (!target || damage <= 0)
            return;
        Aura const* sunder = target->GetAura(sSpellMgr->GetSpellTwinFor(58567, GetSpellInfo()->Id), caster->GetGUID());
        if (!sunder)
            return;
        int32 const perStack = GetSpellInfo()->GetRank() >= 7 ? 5 : 7;
        AddPct(damage, perStack * int32(sunder->GetStackAmount()));
        SetHitDamage(damage);
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_hammer_the_gap::HandleHit);
    }
};

// Living Lightning (271153, 271155-271161): after the heal, the lightning forks into the Chain Lightning strike of the
// same rank (271162, 271167-271173), which nothing cast. It strikes your current victim if it is within 30 yards of
// the healed ally, otherwise the nearest enemy in combat within 30 yards of that ally.
class spell_wcme_living_lightning_fork : public SpellScript
{
    PrepareSpellScript(spell_wcme_living_lightning_fork);

    static uint32 Strike(uint32 heal)
    {
        static constexpr std::array<std::pair<uint32, uint32>, 8> ranks = {{
            { 271153, 271162 }, { 271155, 271167 }, { 271156, 271168 }, { 271157, 271169 },
            { 271158, 271170 }, { 271159, 271171 }, { 271160, 271172 }, { 271161, 271173 } }};
        for (auto const& [from, to] : ranks)
            if (from == heal)
                return to;
        return 0;
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        uint32 const strike = Strike(GetSpellInfo()->Id);
        if (!strike)
            return;
        WorldObject* origin = GetExplTargetUnit() ? static_cast<WorldObject*>(GetExplTargetUnit()) : caster;
        Unit* enemy = caster->GetVictim();
        if (!enemy || !enemy->IsAlive() || !caster->IsValidAttackTarget(enemy) || !enemy->IsWithinDistInMap(origin, 30.0f))
        {
            enemy = nullptr;
            Acore::NearestAttackableUnitInObjectRangeCheck check(origin, caster, 30.0f);
            Acore::UnitLastSearcher<Acore::NearestAttackableUnitInObjectRangeCheck> searcher(caster, enemy, check);
            Cell::VisitObjects(origin, searcher, 30.0f);
            if (enemy && !enemy->IsInCombat())
                enemy = nullptr;
        }
        if (enemy)
            caster->CastSpell(enemy, strike, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_living_lightning_fork::HandleAfterCast);
    }
};

// Shield Strike (274264 and its 11 later ranks): a finishing move whose spell power and attack power part grows with
// the square of the combo points spent: points x points x a share of (spell power + attack power), as each rank's
// tooltip gives: 2.2% at rank 1 (274264), 1.6% at ranks 2-12. Gear spell power counts too: the core adds base spell
// power to every school, Physical included. The base and the per-point damage come from the data; the combo points are
// read before the core clears them at the end of the cast.
class spell_wcme_shield_strike : public SpellScript
{
    PrepareSpellScript(spell_wcme_shield_strike);

    void HandleHit()
    {
        Unit* caster = GetCaster();
        int32 const damage = GetHitDamage();
        uint8 const points = caster->GetComboPoints();
        if (damage <= 0 || !points)
            return;
        float const power = float(caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask())) +
            caster->GetTotalAttackPowerValue(BASE_ATTACK);
        float const share = GetSpellInfo()->Id == 274264 ? 0.022f : 0.016f;
        int64 const bonus = int64(float(points) * float(points) * share * std::max(0.0f, power));
        SetHitDamage(int32(std::min<int64>(INT32_MAX, damage + bonus)));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_shield_strike::HandleHit);
    }
};

// Fel Infused Weapon's hit (276075): 15% more (the value of 276082) while a single two-handed weapon is equipped:
// a two-hander in the main hand and nothing in the off hand. 276082's own modifier names no spell, so it never
// applied.
class spell_wcme_fel_infused_attack : public SpellScript
{
    PrepareSpellScript(spell_wcme_fel_infused_attack);

    void HandleHit()
    {
        Player* player = GetCaster()->ToPlayer();
        int32 damage = GetHitDamage();
        SpellInfo const* bonus = sSpellMgr->GetSpellInfo(276082);
        if (!player || !bonus || damage <= 0)
            return;
        Item const* main = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
        if (!main || main->GetTemplate()->InventoryType != INVTYPE_2HWEAPON ||
            player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND))
            return;
        AddPct(damage, bonus->Effects[EFFECT_0].CalcValue(player));
        SetHitDamage(damage);
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_fel_infused_attack::HandleHit);
    }
};

// Dragon Warrior (271907) on Dragon Roar (271895, 271912-271916): Dragon Fury (271896) is used up by the next Dragon
// Roar, which then stuns for 2 sec only if Dragon Fury was at its full 3 stacks. The data made every Dragon Roar cast
// the stun helper (271899 -> 271901) and never removed the buff. The stun (271901) is cast here instead.
class spell_wcme_dragon_warrior_roar : public SpellScript
{
    PrepareSpellScript(spell_wcme_dragon_warrior_roar);

    void PreventStun(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        Aura* fury = caster->GetAura(271896);
        if (!fury)
            return;
        if (fury->GetStackAmount() >= std::max<uint32>(1, fury->GetSpellInfo()->StackAmount))
            caster->CastSpell(caster, 271901, true);
        fury->Remove();
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_dragon_warrior_roar::PreventStun, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_dragon_warrior_roar::PreventStun, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        AfterCast += SpellCastFn(spell_wcme_dragon_warrior_roar::HandleAfterCast);
    }
};

// One With The Light (275358): its Holy strike (275359) comes only from Crusader Strike and Divine Storm. The proc
// row's Paladin mask (sql 215) also names Hammer of the Righteous (0x40000 in the second mask word), which a CoA
// Crusader Strike (975170) shares, so the mask cannot drop it: every Hammer of the Righteous (stock 53595 and the CoA
// copies, found at load into WcmeHammerOfTheRighteous: every spell whose name contains Hammer of the Righteous, so
// renamed copies such as 653595 count too) is turned away here by id or first rank.
static std::unordered_set<uint32> WcmeHammerOfTheRighteous;

class spell_wcme_one_with_the_light : public AuraScript
{
    PrepareAuraScript(spell_wcme_one_with_the_light);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        return !WcmeHammerOfTheRighteous.count(spell->Id) && !WcmeHammerOfTheRighteous.count(spell->GetFirstRankSpell()->Id);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_one_with_the_light::CheckProc);
    }
};

// Damage hooks for three of the fixes above. Each returns at its first check for everyone it does not concern.
// - Time-bind (276344 and its CoA copy 1576859): adds each hit the bound ally takes to the bond's running total.
// - Thunder Hide (277080 and its CoA copy 1578581, 11 ranks each): its damage reduction is only against creatures, as the tooltip
//   says. The core honours the "creatures only" marker only for one tuning aura, so against players and their pets
//   the reduction is taken back out here.
// - One With The Light (275358, through 275369): physical damage done is 30% lower against players and their pets,
//   not 15%.
class wcme_wave1b_hooks : public UnitScript
{
public:
    wcme_wave1b_hooks() : UnitScript("wcme_wave1b_hooks", true, { UNITHOOK_ON_DAMAGE, UNITHOOK_MODIFY_MELEE_DAMAGE,
        UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void OnDamage(Unit* /*attacker*/, Unit* victim, uint32& damage) override
    {
        if (!victim || !damage)
            return;
        for (uint32 id : { 276344u, 1576859u })
        {
            auto bonds = victim->GetAppliedAuras().equal_range(id);
            for (auto itr = bonds.first; itr != bonds.second; ++itr)
                if (AuraEffect* bond = itr->second->GetBase()->GetEffect(EFFECT_0))
                    bond->SetAmount(int32(std::min<int64>(INT32_MAX, int64(bond->GetForcedAmount()) + damage)));
        }
    }

    static int64 Scaled(int64 damage, Unit* target, Unit* attacker, bool physical)
    {
        if (!attacker->IsControlledByPlayer())
            return damage;
        for (AuraEffect const* effect : target->GetAuraEffectsByType(SPELL_AURA_MOD_DAMAGE_PERCENT_TAKEN))
        {
            uint32 const first = effect->GetSpellInfo()->GetFirstRankSpell()->Id;
            if ((first == 277080 || first == 1578581) && effect->GetAmount() < 0 && effect->GetAmount() > -100)
                damage = damage * 100 / (100 + effect->GetAmount());
        }
        if (physical && target->IsControlledByPlayer() && attacker->HasAura(275369))
            damage = damage * 70 / 85;
        return damage;
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        if (target && attacker && damage && target != attacker)
            damage = uint32(std::min<int64>(UINT32_MAX, Scaled(damage, target, attacker, true)));
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (target && attacker && damage > 0 && target != attacker)
            damage = int32(std::min<int64>(INT32_MAX, Scaled(damage, target, attacker,
                spellInfo && (spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_NORMAL))));
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        // The core calls this hook for heal-over-time ticks too (HandlePeriodicHealAurasTick): neither rule touches heals.
        if (spellInfo && (spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) || spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH)))
            return;
        if (target && attacker && damage && target != attacker)
            damage = uint32(std::min<int64>(UINT32_MAX, Scaled(damage, target, attacker,
                spellInfo && (spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_NORMAL))));
    }
};

// Spell data the tooltips need and the data lacks, set as the spells load.
// - Javelin (274278) is armor-piercing.
// - Time-bind (276344, CoA 1576859) is on one ally at a time: a new bond replaces the old one.
// - Shadow Artillery (276816, 276859-276864) takes its attack power part from ranged attack power, as its tooltip
//   says; the core otherwise uses melee attack power for a magic spell. The coefficients are in sql 215.
// - Upheaval's Rockbiter enchantments and One With The Light's Hammer of the Righteous spells are collected here, at
//   load, so no map thread walks the spell store.
class wcme_wave1b_spell_data : public GlobalScript
{
public:
    wcme_wave1b_spell_data() : GlobalScript("wcme_wave1b_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == 274278)
            info->AttributesCu |= SPELL_ATTR0_CU_IGNORE_ARMOR;
        if (info->Id == 276344 || info->Id == 1576859)
            info->AttributesEx5 |= SPELL_ATTR5_LIMIT_N;
        if (info->Id == 276816 || (info->Id >= 276859 && info->Id <= 276864))
            info->UseRangedAttackPowerForDamage = true;
        char const* name = info->SpellName[0];
        if (!name || !name[0])
            return;
        if (std::strstr(name, "Hammer of the Righteous"))
            WcmeHammerOfTheRighteous.insert(info->Id);
        else if (std::strcmp(name, "Rockbiter Weapon") == 0)
            for (SpellEffectInfo const& effect : info->Effects)
                if (effect.Effect == SPELL_EFFECT_ENCHANT_ITEM_TEMPORARY && effect.MiscValue > 0)
                    WcmeRockbiterEnchants.insert(uint32(effect.MiscValue));
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_carnage_incarnate);`n    RegisterSpellScript(spell_wcme_upheaval);`n    RegisterSpellScript(spell_wcme_lava_sweep_flametongue);`n    RegisterSpellScript(spell_wcme_dragon_charge);`n    RegisterSpellScript(spell_wcme_dragon_charge_cone);`n    RegisterSpellScript(spell_wcme_flurry_of_blows);`n    RegisterSpellScript(spell_wcme_chrono_energy);`n    RegisterSpellScript(spell_wcme_time_bind_bond);`n    RegisterSpellScript(spell_wcme_synchronize_targets);`n    RegisterSpellScript(spell_wcme_synchronize_stall);`n    RegisterSpellScript(spell_wcme_hammer_the_gap);`n    RegisterSpellScript(spell_wcme_living_lightning_fork);`n    RegisterSpellScript(spell_wcme_shield_strike);`n    RegisterSpellScript(spell_wcme_fel_infused_attack);`n    RegisterSpellScript(spell_wcme_dragon_warrior_roar);`n    RegisterSpellScript(spell_wcme_one_with_the_light);`n    new wcme_wave1b_hooks();`n    new wcme_wave1b_spell_data();`n")
Set-Content $file $text -NoNewline
}

# Wrath of the Plague (284744): its third effect lets periodic damage crit, with no spell named, so every Druid-family
# periodic spell could crit for its holder (Moonfire, Insect Swarm, Rake, Rip). The tooltip gives that only to its own
# disease, Wrath of the Plague (284745), which has no class flags a mask could name (every Druid flag is taken), so
# the aura is limited to it here.
Write-Host "Patch: Wrath of the Plague lets only its own disease crit"
& {
$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "                if ((*itr)->IsAffectedOnSpell(GetSpellInfo()))`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: the periodic crit aura check in AuraEffect::CalcPeriodicCritChance was not found exactly once in $file" }
$text = $text.Replace($anchor, "                if ((*itr)->IsAffectedOnSpell(GetSpellInfo()) && ((*itr)->GetId() != 284744 || GetId() == 284745)) // Wildcard: Wrath of the Plague (patch 55)`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 1, group D (3 Dec 2026): abilities and talents used by the website's example builds
# docs/audits/ability-ledger.csv rows for each. James: fix every clause the tooltip promises; tooltip first. Data halves
# and script bindings are in sql/enchants/221-wave1-d-ability-data.sql and 222-wave1-d-script-bindings.sql. Core edits:
#   Haunt: the heal when it ends is capped at 20% of the warlock's maximum health.
#   Chimera Shot: the Serpent Sting part deals 90% of the sting's total damage (the core had 40%).
#   Windfury Weapon: the extra attack power comes from the highest rank the shaman knows (stock always read rank 1's 46)
#     and is turned into damage at 14 attack power per point of DPS, times weapon speed, as stock 3.3.5 does.
#   Exorcism: always a critical strike on Undead and Demons for the CoA ranks too (the core tested only category 19).
#   Shockwave: the two halves it triggers (846968, Seismic 846969) deal their attack-power damage (the core read it only
#     for 46968 itself), and so does the Reborn copy (1146968); a script lets only one half fire (see the class below).
#   Devastate: 80% of its weapon percentage while a two-handed weapon is in the main hand (Devastate's ids only).
#   Rend: its bleed can critically strike while one two-handed weapon is wielded (nothing in the off hand; Rend's ids only).
# Scripts (AscensionAdventurerCache.cpp): Invocation, Shield of Righteousness's heal, Mind Flay's slow, the Shockwave gate, Poison Mastery,
# and one damage hook for Runic Focus rank 5, Brain Freeze / Cool Down and Dire Bear Form in PvP.
Write-Host "Patch: fix wave 1 D (Haunt cap, Chimera Shot 90%, Windfury AP, Exorcism crits, Shockwave, Devastate, Rend crits, Invocation, Mind Flay slow, Poison Mastery and more)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}
$spells = 'core/src/server/scripts/Spells'
$game = 'core/src/server/game'

$haunt = "            int32 amount = aurEff->GetAmount();`n            uint32 const heal = sSpellMgr->GetSpellTwinSource(GetId()) != GetId() ? SPELL_WARLOCK_HAUNT_HEAL_REBORN :`n"
Edit-Core "$spells/spell_warlock.cpp" $haunt ($haunt.Replace("GetAmount();`n", "GetAmount();`n            // Wildcard (patch 55): the tooltip caps the heal at 20% of the warlock's maximum health.`n            amount = std::min<int32>(amount, int32(caster->CountPctFromMaxHealth(20)));`n")) 'the heal amount in spell_warl_haunt_aura::HandleRemove'

Edit-Core "$spells/spell_hunter.cpp" "                        ApplyPct(basePoint, TickCount * 40);`n" `
    "                        ApplyPct(basePoint, TickCount * 90); // Wildcard (patch 55): 90% as the tooltip says (stock 40%)`n" `
    'the Serpent Sting share in spell_hun_chimera_shot'

Edit-Core "$spells/spell_shaman.cpp" @'
        SpellInfo const* windfurySpellInfo = sSpellMgr->GetSpellInfo(SPELL_SHAMAN_WINDFURY_WEAPON_R1);
        int32 bonus = windfurySpellInfo ? windfurySpellInfo->Effects[EFFECT_1].CalcValue(player) : 0;
        bonus = int32(bonus * player->GetAttackTime(mainHand ? BASE_ATTACK : OFF_ATTACK) / 1000.f);
'@ @'
        // Wildcard (patch 55): the extra attack power comes from the highest Windfury Weapon rank the shaman knows
        // (stock always read rank 1: 46), and is turned into damage as stock 3.3.5 does: 14 attack power per point of
        // DPS, times the weapon's speed. Every rank applies the same passive (33757), so the rank is read from the
        // spellbook, not from the proc aura.
        SpellInfo const* windfurySpellInfo = sSpellMgr->GetSpellInfo(SPELL_SHAMAN_WINDFURY_WEAPON_R1);
        for (SpellInfo const* rank = windfurySpellInfo ? windfurySpellInfo->GetNextRankSpell() : nullptr; rank;
            rank = rank->GetNextRankSpell())
            if (player->HasSpell(rank->Id))
                windfurySpellInfo = rank;
        int32 bonus = windfurySpellInfo ? std::max(0, windfurySpellInfo->Effects[EFFECT_1].CalcValue(player)) : 0;
        bonus = int32(bonus / 14.0f * player->GetAttackTime(mainHand ? BASE_ATTACK : OFF_ATTACK) / 1000.f);
'@ 'the extra attack power in spell_sha_windfury_weapon::HandleProc'

Edit-Core "$game/Entities/Unit/Unit.cpp" "                            else if (spellProto->GetCategory() == 19)`n" `
    "                            else if (spellProto->GetCategory() == 19 || spellProto->GetFirstRankSpell()->Id == 879) // Wildcard (patch 55): CoA ranks are category 1246`n" `
    'the Exorcism check in Unit::SpellTakenCritChance'

Edit-Core "$game/Spells/SpellEffects.cpp" "                    else if (m_spellInfo->Id == 46968)`n" `
    "                    else if (m_spellInfo->Id == 46968 || m_spellInfo->Id == 846968 || m_spellInfo->Id == 846969 ||`n                        m_spellInfo->Id == 1146968) // Wildcard (patch 55): the halves it triggers, and the Reborn copy`n" `
    'the Shockwave attack power branch in Spell::EffectSchoolDMG'

Edit-Core "$game/Spells/SpellEffects.cpp" "    weaponDamagePercentMod *= m_scriptWeaponDamageMultiplier;`n" @'
    weaponDamagePercentMod *= m_scriptWeaponDamageMultiplier;

    // Wildcard (patch 55): Devastate deals 80% of its weapon percentage while a two-handed weapon is in the main hand.
    // Named by id (stock ranks, CoA's ranks 2-5, the Reborn copies): other spells share its class flag.
    auto const wcmeIsDevastate = [](uint32 id)
    {
        for (uint32 devastate : { 20243u, 302035u, 302036u, 302037u, 302038u, 30016u, 30022u, 47497u, 47498u, 830016u,
            1120243u, 1130016u, 1130022u, 1147497u, 1147498u, 1220243u })
            if (id == devastate)
                return true;
        return false;
    };
    if (m_spellInfo->SpellFamilyName == SPELLFAMILY_WARRIOR &&
        (wcmeIsDevastate(m_spellInfo->Id) || wcmeIsDevastate(m_spellInfo->GetFirstRankSpell()->Id)))
        if (Player* player = m_caster->ToPlayer())
            if (Item* weapon = player->GetWeaponForAttack(BASE_ATTACK, true))
                if (weapon->GetTemplate()->InventoryType == INVTYPE_2HWEAPON)
                    weaponDamagePercentMod *= 0.8f;

'@ 'the weapon damage multiplier in Spell::EffectWeaponDmg'

$rupture = "                // Rupture - since 3.3.3 can crit`n                case SPELLFAMILY_ROGUE:`n"
Edit-Core "$game/Spells/Auras/SpellAuraEffects.cpp" $rupture (@'
                // Wildcard (patch 55): Rend can crit while one two-handed weapon is wielded (nothing in the off hand).
                // Named by id (stock ranks and the Reborn copies): other spells share Rend's class flag.
                case SPELLFAMILY_WARRIOR:
                {
                    bool rend = false;
                    for (uint32 id : { GetSpellInfo()->Id, GetSpellInfo()->GetFirstRankSpell()->Id })
                        for (uint32 rendId : { 772u, 6546u, 6547u, 6548u, 11572u, 11573u, 11574u, 25208u, 46845u, 47465u,
                            1100772u, 1106546u, 1106547u, 1106548u, 1111572u, 1111573u, 1111574u, 1125208u, 1146845u, 1147465u })
                            if (id == rendId)
                                rend = true;
                    if (rend)
                        if (Item* weapon = modOwner->GetWeaponForAttack(BASE_ATTACK, true))
                            if (weapon->GetTemplate()->InventoryType == INVTYPE_2HWEAPON &&
                                !modOwner->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND))
                                critChance = modOwner->SpellDoneCritChance(nullptr, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(), BASE_ATTACK, true);
                    break;
                }

'@ + $rupture) 'the Rupture case in AuraEffect::CalcPeriodicCritChance'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
#include "AscensionWildcard.h"
// Wildcard: Invocation (986067), the Mana-forged Barrier channel. Its data has the pushback and stun immunity and the
// damage pulse; the rest sat in 886067, which nothing applied: 35% less damage taken, and a record of the damage taken.
// While the channel lasts the mage has 886067; when it ends, 30% (886067's second amount) of the damage recorded comes
// back as mana over Invoked Power's 10 seconds (986068, one share a second). Bound in sql/enchants/222.
class spell_wcme_invocation : public AuraScript
{
    PrepareAuraScript(spell_wcme_invocation);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* target = GetTarget())
            if (sSpellMgr->GetSpellInfo(886067))
                target->AddAura(886067, target);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* target = GetTarget())
            target->RemoveAurasDueToSpell(886067);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_invocation::HandleApply, EFFECT_0, SPELL_AURA_REDUCE_PUSHBACK, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_invocation::HandleRemove, EFFECT_0, SPELL_AURA_REDUCE_PUSHBACK, AURA_EFFECT_HANDLE_REAL);
    }
};

// 886067's record: every hit taken while it is up (its proc rule is in sql/enchants/221) adds the damage; when it goes,
// the mana comes back through 986068.
class spell_wcme_invocation_record : public AuraScript
{
    PrepareAuraScript(spell_wcme_invocation_record);

    uint64 _recorded = 0;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return damage && damage->GetDamage() > 0;
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        if (DamageInfo* damage = eventInfo.GetDamageInfo())
            _recorded += damage->GetDamage();
    }

    void HandleRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        SpellInfo const* power = sSpellMgr->GetSpellInfo(986068);
        uint64 const recorded = _recorded;
        _recorded = 0;
        if (!target || !target->IsInWorld() || !target->IsAlive() || !power || !recorded || aurEff->GetAmount() <= 0)
            return;
        int32 const amplitude = std::max<int32>(1, int32(power->Effects[EFFECT_0].Amplitude));
        int32 const ticks = std::max<int32>(1, power->GetMaxDuration() / amplitude);
        int32 perTick = int32(std::min<uint64>(recorded * uint64(aurEff->GetAmount()) / 100 / uint64(ticks), 0x7FFFFFFF));
        if (perTick > 0)
            target->CastCustomSpell(target, 986068, &perTick, nullptr, nullptr, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_invocation_record::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_invocation_record::HandleProc, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_invocation_record::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Wildcard: Shield of Righteousness (53600, the version whose text promises it) also heals the paladin "based on spell
// damage"; its first effect is a placeholder with no handler. The tooltip gives no number: half of the paladin's Holy
// spell power, an educated guess listed for James. Only when the strike lands (the damage effect's hit handler runs
// only on a hit), once per cast. Bound in sql/enchants/222.
class spell_wcme_shield_of_righteousness_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_shield_of_righteousness_heal);

    bool _healed = false;

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (_healed || !caster || !caster->IsAlive() || !GetHitUnit() || GetHitUnit() == caster)
            return;
        _healed = true;
        uint32 const heal = uint32(std::max<int32>(0, caster->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_HOLY)) / 2);
        if (!heal)
            return;
        HealInfo healInfo(caster, caster, heal, GetSpellInfo(), SPELL_SCHOOL_MASK_HOLY);
        caster->HealBySpell(healInfo);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_shield_of_righteousness_heal::HandleHit, EFFECT_1, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Wildcard: Mind Flay (15407, 17311-17314, 18807, 25387, 48155, 48156) slows its target by 50% (Mind Flay Slow 815408),
// which nothing applied. The slow goes on with the channel's aura on the target (effect 0) and comes off with it, so
// it lasts exactly as long as the channel. A plain aura link would also slow the priest: Mind Flay puts an aura on the
// caster too. Bound in sql/enchants/222 to every copy whose text promises the slow and whose data lacks it: the 9 stock
// ranks, CoA's 984536, 1367311-1398156 and 1581166-1581174, and 992851 and 255776 (the last ones are in no advancement
// entry or enchant we found, so binding them only closes the gap). The Reborn ranks (1115407 and the rest), 1215407 and
// 1465407-1498156 already slow with their own second effect and are not bound; the ASC dungeon copies are creature spells.
class spell_wcme_mind_flay_slow : public AuraScript
{
    PrepareAuraScript(spell_wcme_mind_flay_slow);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (caster && target && caster != target && sSpellMgr->GetSpellInfo(815408))
            caster->AddAura(815408, target);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* target = GetTarget())
            target->RemoveAura(815408, GetCasterGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_mind_flay_slow::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_mind_flay_slow::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Wildcard: Shockwave (46968) triggers both of its halves every time: 846968 (the plain wave) and 846969 (Seismic
// Shockwave: wider, a 4 second stun). Only one should fire: the Seismic one when the warrior has 3 stacks of Seismic
// Shockwave (talent buff 282303, enchant buff 1582590) or of Tooth and Nail (84452), or the Nail buff (954628), whose
// texts all describe that empowered wave; the plain one otherwise. Decided once per cast. Bound in sql/enchants/222.
class spell_wcme_shockwave_gate : public SpellScript
{
    PrepareSpellScript(spell_wcme_shockwave_gate);

    int8 _empowered = -1;

    bool Empowered()
    {
        if (_empowered < 0)
        {
            _empowered = 0;
            if (Unit* caster = GetCaster())
            {
                if (caster->HasAura(954628))
                    _empowered = 1;
                for (uint32 buff : { 282303u, 1582590u, 84452u })
                    if (Aura const* aura = caster->GetAura(buff))
                        if (aura->GetStackAmount() >= 3)
                            _empowered = 1;
            }
        }
        return _empowered == 1;
    }

    void HandlePlain(SpellEffIndex effIndex)
    {
        if (Empowered())
            PreventHitDefaultEffect(effIndex);
    }

    void HandleSeismic(SpellEffIndex effIndex)
    {
        if (!Empowered())
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        // 46968 targets the caster, so the trigger runs at launch; the target hooks are kept for safety.
        OnEffectLaunch += SpellEffectFn(spell_wcme_shockwave_gate::HandlePlain, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunch += SpellEffectFn(spell_wcme_shockwave_gate::HandleSeismic, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_shockwave_gate::HandlePlain, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_shockwave_gate::HandleSeismic, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// Wildcard: Poison Mastery (2842, the Wildcard pool entry 42435). Its text promises that the essential rogue poisons
// unlock by themselves, at no extra cost, once the character reaches their requirement. Ascension did that through its
// character advancement data, which on this realm unlocks nothing. Here a Wildcard hero (class 10) who knows 2842 learns
// each essential poison at the level its spell data gives. Each poison this grants is marked in a character setting,
// and only marked poisons are ever taken away: when 2842 is no longer known or the level is below a poison's
// requirement (unlearnt, a card reset, prestige; checked at login, level change and on learning or forgetting 2842).
// A poison the player has from anywhere else is never marked, or loses its mark:
// - learnt by any other path (a card, a trainer, a GM): the learn hook clears the mark unless this sync is the learner;
// - held as a card in any specialization (the Wildcard advancement entry whose ranks include the poison): checked
//   at login and again just before any removal, because buying a card for a poison already known learns nothing and so
//   fires no hook.
// The setting's name starts with "core." because the core saves only those settings while optional player settings are
// off (the default). Other classes are left alone: 2842 is also the stock rogue's Poisons skill.
static constexpr std::array<std::pair<uint32, uint8>, 6> WcmeEssentialPoisons = { {
    { 208679, 16 },  // Instant Poison
    { 203408, 20 },  // Crippling Poison
    { 205761, 24 },  // Mind-numbing Poison
    { 202823, 30 },  // Deadly Poison
    { 2013219, 32 }, // Wound Poison
    { 26785, 60 },   // Anesthetic Poison
} };
static std::string const WcmePoisonMasterySetting = "core.wcme.poison_mastery";
static thread_local bool WcmePoisonMasteryLearning = false; // true only while this sync calls learnSpell

static bool WcmePoisonMarked(Player const* player, uint32 index)
{
    PlayerSettingVector const* marks = player->FindPlayerSettings(WcmePoisonMasterySetting);
    return marks && index < marks->size() && (*marks)[index].value;
}

// Does a Wildcard card the character holds, in any specialization, teach this spell? Every specialization's cards are
// the character settings "core.wildcard" and "core.wildcard.specN" (AscensionWildcard::Slots(player, spec)); the core
// loads all "core." settings at login whatever the player-settings option says, so inactive specializations are in
// memory too.
static bool WcmePoisonFromCard(Player const* player, uint32 spell)
{
    std::vector<uint32> held;
    for (uint32 spec = 0; spec < AscensionWildcard::SPECIALIZATION_COUNT; ++spec)
        for (AscensionWildcard::Slot const& slot : AscensionWildcard::Slots(player, spec))
            if (slot.EntryId)
                held.push_back(slot.EntryId);
    if (held.empty())
        return false;
    for (AscensionWildcard::Entry const& entry : AscensionWildcard::LoadedTables().Entries)
        if (std::find(held.begin(), held.end(), entry.EntryId) != held.end() &&
            std::find(entry.RankSpells.begin(), entry.RankSpells.end(), spell) != entry.RankSpells.end())
            return true;
    return false;
}

static void WcmeSyncPoisonMastery(Player* player, bool checkCards)
{
    if (!player)
        return;
    bool const holds = player->getClass() == CLASS_HERO && player->HasSpell(2842);
    if (!holds && !player->FindPlayerSettings(WcmePoisonMasterySetting)) // the usual case: nothing read or written
        return;
    for (uint32 i = 0; i < WcmeEssentialPoisons.size(); ++i)
    {
        auto const& [spell, level] = WcmeEssentialPoisons[i];
        bool granted = WcmePoisonMarked(player, i);
        // A marked poison the player also holds as a card is theirs: drop the mark (at login, and before removing).
        bool const wanted = holds && player->GetLevel() >= level;
        if (granted && (checkCards || !wanted) && WcmePoisonFromCard(player, spell))
        {
            player->UpdatePlayerSetting(WcmePoisonMasterySetting, i, 0);
            granted = false;
        }
        if (wanted)
        {
            if (!player->HasSpell(spell) && sSpellMgr->GetSpellInfo(spell))
            {
                WcmePoisonMasteryLearning = true;
                player->learnSpell(spell);
                WcmePoisonMasteryLearning = false;
                if (player->HasSpell(spell)) // marked only when the learn really took
                    player->UpdatePlayerSetting(WcmePoisonMasterySetting, i, 1);
            }
        }
        else if (granted)
        {
            if (player->HasSpell(spell))
                player->removeSpell(spell, SPEC_MASK_ALL, false);
            player->UpdatePlayerSetting(WcmePoisonMasterySetting, i, 0);
        }
    }
}

class wcme_poison_mastery : public PlayerScript
{
public:
    wcme_poison_mastery() : PlayerScript("wcme_poison_mastery",
        { PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LEVEL_CHANGED, PLAYERHOOK_ON_LEARN_SPELL, PLAYERHOOK_ON_FORGOT_SPELL }) { }

    void OnPlayerLogin(Player* player) override { WcmeSyncPoisonMastery(player, true); }

    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override { WcmeSyncPoisonMastery(player, false); }

    void OnPlayerLearnSpell(Player* player, uint32 spellId) override
    {
        if (spellId == 2842)
        {
            WcmeSyncPoisonMastery(player, false);
            return;
        }
        if (WcmePoisonMasteryLearning || !player)
            return;
        // Learnt by another path: the poison is the player's own now, never ours to take back.
        for (uint32 i = 0; i < WcmeEssentialPoisons.size(); ++i)
            if (WcmeEssentialPoisons[i].first == spellId && WcmePoisonMarked(player, i))
                player->UpdatePlayerSetting(WcmePoisonMasterySetting, i, 0);
    }

    void OnPlayerForgotSpell(Player* player, uint32 spellId) override
    {
        if (spellId == 2842)
            WcmeSyncPoisonMastery(player, false);
    }
};

// Wildcard: three damage rules the core's data cannot express, in one hook on every hit. Each entry point first
// returns on cheap tests (a form, an aura-type list, a spell family) so the usual hit costs a few field reads.
// - Runic Focus rank 5 (61762): aura 276 (more damage done to targets with a mechanic), which the core never reads:
//   4% more damage to targets with a disease (mechanic 22). Any aura 276 counts, for the schools in its misc value B.
// - Brain Freeze (44546, 44548, 44549) and the enchant Cool Down (982031): class script 982031, which nothing read:
//   Arcane Missiles and Frostbolt (whichever the effect names) deal 2/4/6% more to a target with the mage's Fireball
//   damage over time on it. Direct hits only.
// - Dire Bear Form (9634, and Reborn 1109634: both shift to form 8, FORM_DIREBEAR): 15% more damage taken from players
//   and their pets (the tooltip's PvP clause).
class wcme_wave1d_damage : public UnitScript
{
public:
    wcme_wave1d_damage() : UnitScript("wcme_wave1d_damage", true,
        { UNITHOOK_MODIFY_MELEE_DAMAGE, UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    static float Multiplier(Unit* target, Unit* attacker, SpellInfo const* spellInfo, bool bear, bool mechanic, bool brainFreeze)
    {
        float mod = 1.0f;
        if (mechanic)
        {
            uint32 const school = spellInfo ? uint32(spellInfo->GetSchoolMask()) : uint32(SPELL_SCHOOL_MASK_NORMAL);
            for (AuraEffect const* aurEff : attacker->GetAuraEffectsByType(SPELL_AURA_MOD_DAMAGE_DONE_FOR_MECHANIC))
            {
                int32 const mech = aurEff->GetMiscValue();
                if (mech > 0 && mech < MAX_MECHANIC && aurEff->GetAmount() &&
                    (uint32(aurEff->GetMiscValueB()) & school) && target->HasAuraWithMechanic(1ULL << mech))
                    AddPct(mod, aurEff->GetAmount());
            }
        }
        if (brainFreeze)
            for (AuraEffect const* aurEff : attacker->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS))
                if (aurEff->GetMiscValue() == 982031 && aurEff->GetAmount() > 0 && aurEff->IsAffectedOnSpell(spellInfo) &&
                    target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_MAGE, 0x1, 0, 0, attacker->GetGUID()))
                    AddPct(mod, aurEff->GetAmount());
        if (bear && target->IsCharmedOwnedByPlayerOrPlayer() && attacker->IsCharmedOwnedByPlayerOrPlayer() &&
            !attacker->IsFriendlyTo(target))
            mod *= 1.15f;
        return mod;
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        if (!damage || !target || !attacker || target == attacker)
            return;
        bool const bear = target->GetShapeshiftForm() == FORM_DIREBEAR;
        bool const mechanic = attacker->HasAuraType(SPELL_AURA_MOD_DAMAGE_DONE_FOR_MECHANIC);
        if (!bear && !mechanic)
            return;
        float const m = Multiplier(target, attacker, nullptr, bear, mechanic, false);
        if (m != 1.0f)
            damage = uint32(damage * m);
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !target || !attacker || target == attacker)
            return;
        bool const bear = target->GetShapeshiftForm() == FORM_DIREBEAR;
        bool const mechanic = attacker->HasAuraType(SPELL_AURA_MOD_DAMAGE_DONE_FOR_MECHANIC);
        bool const brainFreeze = spellInfo && spellInfo->SpellFamilyName == SPELLFAMILY_MAGE &&
            attacker->HasAuraType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS);
        if (!bear && !mechanic && !brainFreeze)
            return;
        float const m = Multiplier(target, attacker, spellInfo, bear, mechanic, brainFreeze);
        if (m != 1.0f)
            damage = int32(damage * m);
    }

    // The core calls this hook for heal-over-time ticks too (HandlePeriodicHealAurasTick): skip them first, with the same
    // test as wcme_wave1b_hooks, so neither damage hook can touch a heal.
    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (spellInfo && (spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) || spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH)))
            return;
        if (!damage || !target || !attacker || target == attacker)
            return;
        bool const bear = target->GetShapeshiftForm() == FORM_DIREBEAR;
        bool const mechanic = attacker->HasAuraType(SPELL_AURA_MOD_DAMAGE_DONE_FOR_MECHANIC);
        if (!bear && !mechanic)
            return;
        float const m = Multiplier(target, attacker, spellInfo, bear, mechanic, false);
        if (m != 1.0f)
            damage = uint32(damage * m);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_invocation);`n    RegisterSpellScript(spell_wcme_invocation_record);`n    RegisterSpellScript(spell_wcme_shield_of_righteousness_heal);`n    RegisterSpellScript(spell_wcme_shockwave_gate);`n    RegisterSpellScript(spell_wcme_mind_flay_slow);`n    new wcme_poison_mastery();`n    new wcme_wave1d_damage();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 1, group A (3 Dec 2026; docs/audits/ability-ledger.csv, abilities and talents of the website's example
# builds): Evoker, Grove Ranger, Slice and Ice, Beacon of Shadow, Devour Mind, Disembowel and Serpent Venom scaling,
# Align, Dragon Roar's stun, Holy Ascension's Ascended, Wind Rager and Booming Thunder against monsters, Lightning
# Blade, Disembowel's Mutilate bonus, Deconstruct with a two-hander, Vampire Lord, Focused Burst (Piercing Shots and
# its 10% loss per hit), Serpent Form's attack power and Shadow Infusion's self-copy. sql/enchants/213-wave1a-scripts.sql
# binds the spell scripts and gives the procs their rows; the three hook classes need no rows. Each part's comment
# says what it does.
Write-Host "Patch: fix wave 1 group A (Evoker, Grove Ranger, Slice and Ice, Beacon of Shadow, Vampire Lord and others)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 1, group A (3 Dec 2026; abilities and talents of the website's example builds, docs/audits/
// ability-ledger.csv). sql/enchants/213-wave1a-scripts.sql binds the spell scripts; the hooks need no rows.
#include "AllSpellScript.h"
#include "Item.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "SpellMgr.h"
#include "UnitScript.h"
#include <cstring>
#include <deque>
#include <mutex>
#include <unordered_map>

namespace WcmeW1a
{
constexpr uint32 EVOKER_TALENT = 271706;       // Evoker: chance (effect 1) and how many casts it remembers (effect 2)
constexpr uint32 ARCANE_EVOKED = 271710;
constexpr uint32 FROST_EVOKED = 271712;
constexpr uint32 FIRE_EVOKED = 271713;
constexpr uint32 EVOKER_BUFF = 271714;
constexpr uint32 MISSILE_BARRAGE = 44401;
constexpr uint32 BRAIN_FREEZE = 57761;
constexpr uint32 GROVE_RANGER_BUFF = 276891;
constexpr uint32 GROVE_RANGER_HELPER = 276930;
constexpr uint32 HOLY_ASCENSION = 273252;
constexpr uint32 ASCENDED = 273269;
constexpr uint32 VOLCANIC_TEMPEST = 274835;
constexpr uint32 BOOMING_THUNDER_BUFF = 272586;
constexpr uint32 LIGHTNING_BLADE_DEBUFF = 275049;
constexpr uint32 VAMPIRE_LORD = 276963;
constexpr uint32 VAMPIRIC_ESSENCE = 276953;
constexpr uint32 VAMPIRE_SEAR_HEAL = 276955;
constexpr uint32 BEACON_OF_SHADOW = 276960;
constexpr uint32 BEACON_HEAL = 276950;
constexpr uint32 SHADOW_MEND_HEAL = 276996;
constexpr uint32 PIERCING_SHOTS_DOT = 63468;
constexpr uint32 DRAGON_FURY = 271896;
constexpr uint32 DRAGON_FURY_ENCHANT = 954253;
constexpr uint32 SERPENT_FORM = 275656;
constexpr uint32 SERPENT_FORM_COA = 1575377;     // CoA's copy, same tooltip
constexpr uint32 SERPENT_FORM_ENCHANT = 982401;  // the Mystic Enchant's Cat Form look-alike (982400); its text names no attack power
constexpr uint32 SHADOW_INFUSION_DEBUFF = 285945;
constexpr uint32 FOCUSED_BURST = 284079;
constexpr uint32 FOCUSED_BURST_MISSILE = 284084;

std::mutex Lock;                                                    // the maps below are shared by map threads
std::unordered_map<ObjectGuid, ObjectGuid> Beacon;                  // priest -> their Beacon of Shadow ally
std::unordered_map<ObjectGuid, std::deque<uint32>> EvokedCasts;     // mage -> casts that used Missile Barrage or Brain Freeze
std::unordered_map<ObjectGuid, TimePoint> SearReady;                // priest -> when Mind Sear may next spend Essence
struct BurstHits { TimePoint Start; uint8 Hits = 0; };
std::unordered_map<ObjectGuid, BurstHits> FocusedBurstHits;         // hunter -> hits of the current Focused Burst

bool Named(SpellInfo const* spell, char const* name)
{
    return spell && spell->SpellName[0] && std::strcmp(spell->SpellName[0], name) == 0;
}

// Adds stacks to an aura on the unit itself (up to the aura's own limit).
void AddStacks(Unit* unit, uint32 spellId, uint8 stacks)
{
    if (Aura* aura = unit->GetAura(spellId))
        aura->ModStackAmount(stacks);
    else if (Aura* added = unit->AddAura(spellId, unit); added && stacks > 1)
        added->SetStackAmount(std::min<uint32>(stacks, std::max<uint32>(1, added->GetSpellInfo()->StackAmount)));
}

bool KnowsAny(Player const* player, std::initializer_list<uint32> spells)
{
    for (uint32 spell : spells)
        if (player->HasSpell(spell) || player->HasAura(spell))
            return true;
    return false;
}

// Beacon of Shadow: heals the priest's Beacon ally (within 60 yards) for the Beacon heal's base amount plus 4% of
// the priest's Shadow spell power, as the tooltip gives it.
void HealBeacon(Unit* priest)
{
    ObjectGuid ally;
    {
        std::lock_guard<std::mutex> guard(Lock);
        auto const itr = Beacon.find(priest->GetGUID());
        if (itr == Beacon.end())
            return;
        ally = itr->second;
    }
    Unit* target = ObjectAccessor::GetUnit(*priest, ally);
    SpellInfo const* info = sSpellMgr->GetSpellInfo(BEACON_HEAL);
    if (!info || !target || !target->IsAlive() || !target->IsInMap(priest) || target->GetDistance(priest) > 60.0f ||
        !target->HasAura(BEACON_OF_SHADOW, priest->GetGUID()))
        return;
    int32 const base = std::max(0, info->Effects[EFFECT_0].CalcValue(priest));
    uint32 amount = uint32(base + 0.04004f * std::max(0, priest->SpellBaseHealingBonusDone(SPELL_SCHOOL_MASK_SHADOW)));
    amount = target->SpellHealingBonusTaken(priest, info, amount, HEAL);
    if (!amount)
        return;
    HealInfo heal(priest, target, amount, info, info->GetSchoolMask());
    priest->HealBySpell(heal);
}

// Evoker: plays back the remembered casts at the player's target, in the order they were cast, a fifth of a second
// apart. Fireball and Frostfire Bolt are cast again (triggered: no cost, no cast time). Arcane Missiles' missiles
// need the channel's own target, so each missile of the channel is dealt as its own hit instead.
void ReplayEvokedCasts(Player* player, Unit* fallback)
{
    std::deque<uint32> casts;
    {
        std::lock_guard<std::mutex> guard(Lock);
        auto const itr = EvokedCasts.find(player->GetGUID());
        if (itr == EvokedCasts.end() || itr->second.empty())
            return;
        casts.swap(itr->second);
    }
    Unit* target = player->GetSelectedUnit();
    if (!target || !player->IsValidAttackTarget(target))
        target = fallback;
    if (!target || !player->IsValidAttackTarget(target))
        return;
    ObjectGuid const victimGuid = target->GetGUID();
    uint32 delay = 200;
    for (uint32 spellId : casts)
    {
        SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId);
        if (!info)
            continue;
        uint32 missile = 0;
        uint32 count = 1;
        for (SpellEffectInfo const& effect : info->Effects)
            if (effect.ApplyAuraName == SPELL_AURA_PERIODIC_TRIGGER_SPELL && effect.TriggerSpell && effect.Amplitude)
            {
                missile = effect.TriggerSpell;
                count = uint32(std::max<int32>(1, info->GetMaxDuration() / int32(effect.Amplitude)));
                break;
            }
        for (uint32 n = 0; n < count; ++n, delay += 200)
            player->m_Events.AddEventAtOffset([player, victimGuid, spellId, missile]()
            {
                Unit* victim = ObjectAccessor::GetUnit(*player, victimGuid);
                if (!victim || !victim->IsAlive() || !player->IsValidAttackTarget(victim))
                    return;
                if (!missile)
                {
                    player->CastSpell(victim, spellId, true);
                    return;
                }
                SpellInfo const* hit = sSpellMgr->GetSpellInfo(missile);
                if (!hit)
                    return;
                uint32 damage = uint32(std::max(0, hit->Effects[EFFECT_0].CalcValue(player)));
                damage = player->SpellDamageBonusDone(victim, hit, damage, SPELL_DIRECT_DAMAGE, EFFECT_0);
                damage = victim->SpellDamageBonusTaken(player, hit, damage, SPELL_DIRECT_DAMAGE);
                SpellNonMeleeDamage log(player, victim, hit, hit->GetSchoolMask());
                player->CalculateSpellDamageTaken(&log, int32(damage), hit);
                player->SendSpellNonMeleeDamageLog(&log);
                player->DealSpellDamage(&log, false);
            }, Milliseconds(delay));
    }
}
}

// Evoker (talent 271706), part 1: Frost Evoked (271712) gives an Evoker stack (271714) on each Frostbolt cast
// (spell_proc row in sql 213). Each stack gained rolls the talent's chance (15%) to play back the remembered casts.
class spell_wcme_w1a_frost_evoked : public AuraScript
{
    PrepareAuraScript(spell_wcme_w1a_frost_evoked);

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Aura const* before = owner->GetAura(WcmeW1a::EVOKER_BUFF);
        uint8 const had = before ? before->GetStackAmount() : 0;
        owner->CastSpell(owner, WcmeW1a::EVOKER_BUFF, true);
        Aura const* after = owner->GetAura(WcmeW1a::EVOKER_BUFF);
        if (!after || after->GetStackAmount() <= had)
            return;
        Player* player = owner->ToPlayer();
        AuraEffect const* talent = owner->GetAuraEffect(WcmeW1a::EVOKER_TALENT, EFFECT_1);
        if (player && talent && roll_chance_i(talent->GetAmount()))
            WcmeW1a::ReplayEvokedCasts(player, eventInfo.GetActionTarget());
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_w1a_frost_evoked::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Grove Ranger (talent 276890): its buff (276891, up to 2 stacks) brings its helper (276930: Healing Touch heals more
// and hits one more target, Healing Touch and Regrowth cost less) with the same number of stacks, and both go when
// the buff goes. The hooks below use the buff up on Wild Growth, Healing Touch or Regrowth.
class spell_wcme_w1a_grove_ranger : public AuraScript
{
    PrepareAuraScript(spell_wcme_w1a_grove_ranger);

    void Sync(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        uint8 const stacks = GetStackAmount();
        Aura* helper = owner->GetAura(WcmeW1a::GROVE_RANGER_HELPER);
        if (!helper)
            helper = owner->AddAura(WcmeW1a::GROVE_RANGER_HELPER, owner);
        if (helper && helper->GetStackAmount() != stacks)
            helper->SetStackAmount(stacks);
    }

    void Remove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeW1a::GROVE_RANGER_HELPER);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_w1a_grove_ranger::Sync, EFFECT_0, SPELL_AURA_ADD_FLAT_MODIFIER,
            AURA_EFFECT_HANDLE_CHANGE_AMOUNT_MASK);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_w1a_grove_ranger::Remove, EFFECT_0, SPELL_AURA_ADD_FLAT_MODIFIER,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Slice and Ice (274120): while it lasts, critical Sinister Strikes and Eviscerates cast Ice Lance (984432) at the
// target if you know Ice Lance. (Your own Ice Lance criticals restoring energy is in the spell hooks below, so the proc
// row can name the two rogue strikes only.)
class spell_wcme_w1a_slice_and_ice : public AuraScript
{
    PrepareAuraScript(spell_wcme_w1a_slice_and_ice);

    static constexpr uint32 ICE_LANCE = 984432;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Player const* player = GetTarget()->ToPlayer();
        if (!spell || !player || !eventInfo.GetActionTarget() || !(eventInfo.GetHitMask() & PROC_HIT_CRITICAL))
            return false;
        // The proc row's class flags also match other rogue strikes and finishers that share them (Disembowel, Pistol
        // Shot, Thrust, Panache, Stab, Knightly, Talon and Slaying Strike, Sinister Intent, Dark Intent, Sinister Flurry,
        // the elemental Strikes and Finishes), so the two abilities are picked by exact name: every rank and copy whose
        // class flags the proc row accepts (2572050 has none, so it never reaches here).
        return spell->SpellFamilyName == SPELLFAMILY_ROGUE &&
            (WcmeW1a::Named(spell, "Sinister Strike") || WcmeW1a::Named(spell, "Eviscerate")) &&
            WcmeW1a::KnowsAny(player, { 30455, 30483, 30484, 300908, 300909, 42913, 42914, 1130455, 1130456, 1130457,
                1142913, 1142914, 1142915, 1142916 });
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(eventInfo.GetActionTarget(), ICE_LANCE, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w1a_slice_and_ice::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_w1a_slice_and_ice::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Medicinal Sting's heal (276921): the tooltip heals one ally near the stung target, so of the allies in range only
// the one with the lowest health (by percent) is healed. Its data row (sql 212) allows one target.
class spell_wcme_w1a_medicinal_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_w1a_medicinal_heal);

    void PickOne(std::list<WorldObject*>& targets)
    {
        Unit* lowest = nullptr;
        for (WorldObject* object : targets)
            if (Unit* unit = object->ToUnit(); unit && unit->IsAlive() &&
                (!lowest || unit->GetHealthPct() < lowest->GetHealthPct()))
                lowest = unit;
        targets.clear();
        if (lowest)
            targets.push_back(lowest);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_w1a_medicinal_heal::PickOne, EFFECT_0, TARGET_UNIT_DEST_AREA_ALLY);
    }
};

// Beacon of Shadow (276960): cannot be cast on yourself, and only one ally at a time is your Beacon. The heals it
// gives are in the hooks below (Mind Flay damage, Shadow Mend heals on others).
class spell_wcme_w1a_beacon_of_shadow : public SpellScript
{
    PrepareSpellScript(spell_wcme_w1a_beacon_of_shadow);

    SpellCastResult CheckCast()
    {
        Unit* target = GetExplTargetUnit();
        return target && target != GetCaster() ? SPELL_CAST_OK : SPELL_FAILED_BAD_TARGETS;
    }

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || target == caster)
            return;
        ObjectGuid previous;
        {
            std::lock_guard<std::mutex> guard(WcmeW1a::Lock);
            ObjectGuid& slot = WcmeW1a::Beacon[caster->GetGUID()];
            previous = slot;
            slot = target->GetGUID();
        }
        if (previous && previous != target->GetGUID())
            if (Unit* old = ObjectAccessor::GetUnit(*caster, previous))
                old->RemoveAurasDueToSpell(WcmeW1a::BEACON_OF_SHADOW, caster->GetGUID());
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_w1a_beacon_of_shadow::CheckCast);
        AfterHit += SpellHitFn(spell_wcme_w1a_beacon_of_shadow::HandleAfterHit);
    }
};

// Devour Mind (285133 ranks): each half-second tick of the channel casts 285134, whose placeholder now adds its value
// (2 sec) to your Devour Mind disease (287860 ranks) on the target.
class spell_wcme_w1a_devour_mind_extend : public SpellScript
{
    PrepareSpellScript(spell_wcme_w1a_devour_mind_extend);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetOriginalCaster() ? GetOriginalCaster() : GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        for (AuraEffect* effect : target->GetAuraEffectsByType(SPELL_AURA_PERIODIC_LEECH))
            if (effect->GetCasterGUID() == caster->GetGUID() && WcmeW1a::Named(effect->GetSpellInfo(), "Devour Mind"))
            {
                Aura* aura = effect->GetBase();
                int32 const duration = aura->GetDuration() + GetEffectValue();
                if (duration > aura->GetMaxDuration())
                    aura->SetMaxDuration(duration);
                aura->SetDuration(duration);
                break;
            }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_w1a_devour_mind_extend::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// Disembowel (273872 ranks) and Serpent Venom (275658 ranks): the attack power and spell power part of each tick, which
// the data lacks. Disembowel: 0.54% of (attack power + spell power) times combo points squared; Serpent Venom: 1.536%
// of it per combo point. Worked out when the finisher lands, while the combo points are still there (as Rip does).
class spell_wcme_w1a_combo_dot : public AuraScript
{
    PrepareAuraScript(spell_wcme_w1a_combo_dot);

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint8 const points = caster->GetComboPoints();
        if (!points)
            return;
        float const power = caster->GetTotalAttackPowerValue(BASE_ATTACK) +
            float(std::max(0, caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask())));
        float const perPoint = WcmeW1a::Named(GetSpellInfo(), "Disembowel") ? 0.0054f * points : 0.01536f;
        amount += int32(power * perPoint * points);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_w1a_combo_dot::CalcAmount, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE);
    }
};

// Align (276343 and its copies): the energy drain (276351) only when you know Temporal Distortion or Eternity, as the
// tooltip says; and aligning an ally with your Time-bound on them gives one more Temporal Distortion stack (276346)
// when you have the Temporal Distortion talent (the action table in sql 007 gives the first).
class spell_wcme_w1a_align : public SpellScript
{
    PrepareSpellScript(spell_wcme_w1a_align);

    void HandleDrain(SpellEffIndex effIndex)
    {
        Player const* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !WcmeW1a::KnowsAny(player, { 276361, 276362, 276347, 1576907, 1576911, 1576935, 986166, 986167 }))
            PreventHitDefaultEffect(effIndex);
    }

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !caster->HasAura(276361))
            return;
        if (target->HasAura(276360, caster->GetGUID()) || target->HasAura(986161, caster->GetGUID()))
            caster->CastSpell(caster, 276346, true);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_w1a_align::HandleDrain, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL_WITH_VALUE);
        AfterHit += SpellHitFn(spell_wcme_w1a_align::HandleAfterHit);
    }
};

// Dragon Roar's hidden stun helper (271899): it stunned every time; Dragon Warrior's Dragon Fury (271896, or the
// enchant's 954253) says the stun comes only at its 3 stacks, and the roar uses the stacks up (half a second later, so
// the roar's own damage still gets their bonus). Ownership with fix wave 1 group B: B's spell_wcme_dragon_warrior_roar
// (bound to Dragon Roar 271895 and 271912-271916) stops those ranks from casting 271899 at all and casts the stun
// itself at 3 stacks, so this gate never runs for them. It covers the other copy that casts 271899 (993053, an
// enchant's Dragon Roar). Without B's change it also runs for those ranks: then they stun at 3 stacks of either the
// talent's Dragon Fury or the Dragon Warrior enchant's (954253), and use up the stacks that gave the stun; a roar
// with fewer than 3 stacks still uses up the talent's Dragon Fury (its tooltip ties it to the next Dragon Roar).
class spell_wcme_w1a_dragon_roar_stun : public SpellScript
{
    PrepareSpellScript(spell_wcme_w1a_dragon_roar_stun);

    bool _decided = false;
    bool _stun = false;

    // The stun (271901) is an area spell around the caster, so the core casts it in the launch step with no target;
    // both launch hooks are registered (as group B's Dragon Warrior script does) and the choice is made once.
    void HandleStun(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        if (!_decided)
        {
            _decided = true;
            uint32 used = 0;
            if (caster->GetAuraCount(WcmeW1a::DRAGON_FURY) >= 3)
                used = WcmeW1a::DRAGON_FURY;
            else if (caster->GetAuraCount(WcmeW1a::DRAGON_FURY_ENCHANT) >= 3)
                used = WcmeW1a::DRAGON_FURY_ENCHANT;
            _stun = used != 0;
            // The stacks that gave the stun are used up; Dragon Warrior's own stacks go with any roar (its "next Dragon
            // Roar"). Half a second later, so the roar's own damage still gets their bonus.
            uint32 const spent = used ? used : (caster->HasAura(WcmeW1a::DRAGON_FURY) ? WcmeW1a::DRAGON_FURY : 0);
            if (spent)
                caster->m_Events.AddEventAtOffset([caster, spent]() { caster->RemoveAurasDueToSpell(spent); }, 500ms);
        }
        if (!_stun)
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_w1a_dragon_roar_stun::HandleStun, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w1a_dragon_roar_stun::HandleStun, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// Serpent Form (275656): it puts you in cat form, and the core's attack power formula for cat form is the druid's
// (twice Strength, plus Agility, plus the feral weapon bonus) for classes that count as druids for stats. A Wildcard
// Hero (class 10) matches no class in that formula and keeps its own base, which is its stat path's (the Hero stat
// paths section at the end of this script; 0 on Path of Intelligence or Healing). The tooltip gives the form's own
// bonus: your level plus 25% of Agility. The level part comes from Cat Form's passive (3025), which the core applies
// for any cat-form shapeshift, Serpent Form included; this hook adds the 25% of Agility, and the Hero Cat Form hook
// (fix wave 1 C) stands aside while Serpent Form is on so it is not added twice. While Serpent Form is on, a druid-like
// class keeps only its out-of-form base (twice Strength). CoA's copy (1575377) has the same tooltip and is treated the
// same. The Mystic Enchant's form (982401) replaces Cat Form and its text names no attack power, so it keeps Cat Form's
// rule: the core's cat form formula stays, and only a Hero gets the 25% of Agility (what the Hero Cat Form hook gives in
// Cat Form). The aura script, bound to all three in sql/enchants/224-serpent-form-copies.sql (275656 in
// 213), makes the server work attack power out again when the form starts and ends.
class spell_wcme_w1a_serpent_form : public AuraScript
{
    PrepareAuraScript(spell_wcme_w1a_serpent_form);

    void Refresh(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            player->UpdateAttackPowerAndDamage(false);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_w1a_serpent_form::Refresh, EFFECT_0, SPELL_AURA_MOD_SHAPESHIFT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_w1a_serpent_form::Refresh, EFFECT_0, SPELL_AURA_MOD_SHAPESHIFT, AURA_EFFECT_HANDLE_REAL);
    }
};

class wcme_w1a_player_hooks : public PlayerScript
{
public:
    wcme_w1a_player_hooks() : PlayerScript("wcme_w1a_player_hooks", { PLAYERHOOK_ON_AFTER_UPDATE_ATTACK_POWER_AND_DAMAGE,
        PLAYERHOOK_ON_LOGOUT }) { }

    // The four per-player maps of this section forget a player who logs out.
    void OnPlayerLogout(Player* player) override
    {
        if (!player)
            return;
        ObjectGuid const guid = player->GetGUID();
        std::lock_guard<std::mutex> guard(WcmeW1a::Lock);
        WcmeW1a::Beacon.erase(guid);
        WcmeW1a::EvokedCasts.erase(guid);
        WcmeW1a::SearReady.erase(guid);
        WcmeW1a::FocusedBurstHits.erase(guid);
    }

    void OnPlayerAfterUpdateAttackPowerAndDamage(Player* player, float& /*level*/, float& baseAttackPower, float& attackPowerMod,
        float& /*attackPowerMultiplier*/, bool ranged) override
    {
        if (ranged || !player || player->GetShapeshiftForm() != FORM_CAT)
            return;
        bool const tooltipForm = player->HasAura(WcmeW1a::SERPENT_FORM) || player->HasAura(WcmeW1a::SERPENT_FORM_COA);
        if (!tooltipForm && !player->HasAura(WcmeW1a::SERPENT_FORM_ENCHANT))
            return;
        if (!tooltipForm && player->getClass() != CLASS_HERO)
            return;
        if (tooltipForm && player->IsClass(CLASS_DRUID, CLASS_CONTEXT_STATS))
            baseAttackPower = std::max(0.0f, player->GetStat(STAT_STRENGTH) * 2.0f - 20.0f) *
                player->GetPctModifierValue(UNIT_MOD_ATTACK_POWER, BASE_PCT);
        // The level part is Cat Form's passive (3025), already counted.
        attackPowerMod += player->GetStat(STAT_AGILITY) * 0.25f;
    }
};

// Spell hooks:
// - Evoker: remembers your last casts (up to the talent's 10) of Arcane Missiles that used Missile Barrage and of
//   Fireball or Frostfire Bolt that used Brain Freeze, for Frost Evoked to play back.
// - Grove Ranger: Wild Growth, Healing Touch or Regrowth uses up the buff (and its helper), once the spell has done its
//   work.
// - Holy Ascension (273252): an instant Smite grants Ascended (273269).
// - Wind Rager: casting Lava Lash uses up every Volcanic Tempest stack (274835), as its tooltip says; its bonus against
//   monsters is in the unit hooks.
// - Slice and Ice (274120): your own critical Ice Lance restores energy (274128).
// - Focused Burst (284079 and its missile 284084): a critical hit sets off Piercing Shots, if you have it, as the
//   core's own Piercing Shots script does for Aimed Shot (Focused Burst has no class flags for its proc row to match).
class wcme_w1a_spell_hooks : public AllSpellScript
{
public:
    wcme_w1a_spell_hooks() : AllSpellScript("wcme_w1a_spell_hooks", { ALLSPELLHOOK_ON_PREPARE, ALLSPELLHOOK_ON_CAST,
        ALLSPELLHOOK_ON_HIT_RESULT }) { }

    void OnSpellPrepare(Spell* spell, Unit* caster, SpellInfo const* info) override
    {
        if (!spell || !caster || !info || !caster->IsPlayer() || info->SpellFamilyName != SPELLFAMILY_MAGE ||
            spell->IsTriggered())
            return;
        AuraEffect const* talent = caster->GetAuraEffect(WcmeW1a::EVOKER_TALENT, EFFECT_2);
        if (!talent)
            return;
        bool const used = (WcmeW1a::Named(info, "Arcane Missiles") && caster->HasAura(WcmeW1a::MISSILE_BARRAGE)) ||
            ((WcmeW1a::Named(info, "Fireball") || WcmeW1a::Named(info, "Frostfire Bolt")) && caster->HasAura(WcmeW1a::BRAIN_FREEZE));
        if (!used)
            return;
        std::size_t const keep = std::size_t(std::clamp(talent->GetAmount(), 1, 30));
        std::lock_guard<std::mutex> guard(WcmeW1a::Lock);
        std::deque<uint32>& casts = WcmeW1a::EvokedCasts[caster->GetGUID()];
        casts.push_back(info->Id);
        while (casts.size() > keep)
            casts.pop_front();
    }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info || !caster->IsPlayer())
            return;
        flag96 const& flags = info->SpellFamilyFlags;
        if (info->SpellFamilyName == SPELLFAMILY_DRUID && ((flags[0] & 0x60) || (flags[1] & 0x4000000)) &&
            caster->HasAura(WcmeW1a::GROVE_RANGER_BUFF))
            caster->RemoveAurasDueToSpell(WcmeW1a::GROVE_RANGER_BUFF);
        else if (info->SpellFamilyName == SPELLFAMILY_PRIEST && (flags[0] & 0x80) && spell->GetCastTime() <= 0 &&
            caster->HasAura(WcmeW1a::HOLY_ASCENSION))
            caster->CastSpell(caster, WcmeW1a::ASCENDED, true);
        else if (info->SpellFamilyName == SPELLFAMILY_SHAMAN && (flags[2] & 0x4) && caster->HasAura(WcmeW1a::VOLCANIC_TEMPEST))
            caster->RemoveAurasDueToSpell(WcmeW1a::VOLCANIC_TEMPEST);
    }

    void OnSpellHitResult(Spell* spell, Unit* target, uint8 missInfo, uint32 damage, uint32 /*healing*/, bool critical) override
    {
        if (!spell || !target || !critical || !damage || missInfo != SPELL_MISS_NONE)
            return;
        SpellInfo const* info = spell->GetSpellInfo();
        Unit* caster = spell->GetCaster();
        if (!caster || !caster->IsPlayer())
            return;
        // Slice and Ice: your own (not triggered) critical Ice Lance restores energy over 8 sec (Winter's Vitality).
        if (info->SpellFamilyName == SPELLFAMILY_MAGE && (info->SpellFamilyFlags[0] & 0x20000) && info->Id != 984432 &&
            !spell->IsTriggered() && caster->HasAura(274120))
        {
            caster->CastSpell(caster, 274128, true);
            return;
        }
        uint32 const id = info->Id;
        if (id != WcmeW1a::FOCUSED_BURST && id != WcmeW1a::FOCUSED_BURST_MISSILE)
            return;
        AuraEffect const* piercing = nullptr;
        for (uint32 rank : { 53234u, 53237u, 53238u, 1153234u, 1153237u, 1153238u, 953234u, 953237u, 953238u, 1253234u, 1253237u, 1253238u })
            if ((piercing = caster->GetAuraEffect(rank, EFFECT_0)))
                break;
        SpellInfo const* dot = sSpellMgr->GetSpellInfo(WcmeW1a::PIERCING_SHOTS_DOT);
        if (!piercing || !dot || dot->GetMaxTicks() <= 0)
            return;
        int32 const perTick = int32(CalculatePct(int64(damage), piercing->GetAmount()) / dot->GetMaxTicks());
        if (perTick > 0)
            target->CastDelayedSpellWithPeriodicAmount(caster, WcmeW1a::PIERCING_SHOTS_DOT, SPELL_AURA_PERIODIC_DAMAGE, perTick);
    }
};

// Unit hooks:
// - Booming Thunder (272586) and Wind Rager's Volcanic Tempest (274835): their "against monsters" bonus (spell modifier
//   type 38, which the core ignores) on Earth Shock and Lava Lash when the target is not a player or a player's pet.
// - Lightning Blade (275049): its Thunder Clap bonus is +100% against monsters and +40% against players; the core
//   applied both everywhere. The one that does not fit the target is taken back out.
// - Disembowel: Mutilate deals 20% more to a target bleeding from your Disembowel (Mutilate's own bonus for poisons).
// - Deconstruct: 80% of its weapon damage with a two-handed weapon.
// - Vampire Lord (276963): each tick of a Shadow damage-over-time spell of yours gives a stack of Vampiric Essence
//   (276953), Mind Flay ticks two; each Shadow Mend heal on someone else gives one. Each Mind Sear tick (once per tick,
//   not per enemy hit) with 3 or more stacks casts its group heal (276955), which spends the 3 stacks itself.
// - Beacon of Shadow: each Mind Flay tick and each Shadow Mend heal on someone else heals your Beacon ally.
// - Evoker: Arcane Evoked or Fire Evoked used up (not expired) gives a stack of Frost Evoked (271712).
// - Focused Burst: each later hit of one burst deals 10% less.
// - Shadow Infusion: no copy of its debuff on yourself.
class wcme_w1a_unit_hooks : public UnitScript
{
public:
    wcme_w1a_unit_hooks() : UnitScript("wcme_w1a_unit_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN,
        UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK, UNITHOOK_MODIFY_HEAL_RECEIVED, UNITHOOK_ON_AURA_APPLY,
        UNITHOOK_ON_AURA_REMOVE }) { }

    // Shadow Infusion: the core's rule casts the debuff when you cast Death and Decay, a spell aimed at the ground, so
    // it landed on you. A copy on yourself from yourself is taken off at once; the enemies hit get theirs from rule 201
    // (sql 212).
    void OnAuraApply(Unit* unit, Aura* aura) override
    {
        if (!unit || !aura || aura->GetId() != WcmeW1a::SHADOW_INFUSION_DEBUFF || aura->GetCasterGUID() != unit->GetGUID())
            return;
        unit->m_Events.AddEventAtOffset([unit]()
        {
            unit->RemoveAurasDueToSpell(WcmeW1a::SHADOW_INFUSION_DEBUFF, unit->GetGUID());
        }, 1ms);
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spell) override
    {
        if (!target || !attacker || !spell || damage <= 0 || target == attacker || !attacker->IsPlayer())
            return;
        int64 value = damage;
        if (spell->Id == WcmeW1a::FOCUSED_BURST || spell->Id == WcmeW1a::FOCUSED_BURST_MISSILE)
        {
            // Focused Burst: each hit of one burst deals 10% less than the one before (100%, 90%, 80%), as its missile
            // helper's text says. A burst is the cast's own hit and the missiles that follow within 2 sec.
            TimePoint const now = GameTime::Now();
            uint8 earlier = 0;
            {
                std::lock_guard<std::mutex> guard(WcmeW1a::Lock);
                WcmeW1a::BurstHits& burst = WcmeW1a::FocusedBurstHits[attacker->GetGUID()];
                if (spell->Id == WcmeW1a::FOCUSED_BURST || now - burst.Start > 2s)
                {
                    burst.Start = now;
                    burst.Hits = 0;
                }
                earlier = burst.Hits++;
            }
            value = value * std::max(0, 100 - 10 * int32(earlier)) / 100;
        }
        else if (spell->SpellFamilyName == SPELLFAMILY_SHAMAN && !target->IsControlledByPlayer())
        {
            for (AuraEffect const* effect : attacker->GetAuraEffectsByType(SPELL_AURA_ADD_PCT_MODIFIER))
                if ((effect->GetId() == WcmeW1a::BOOMING_THUNDER_BUFF || effect->GetId() == WcmeW1a::VOLCANIC_TEMPEST) &&
                    effect->GetMiscValue() == 38 && effect->IsAffectedOnSpell(spell))
                    value = value * (100 + effect->GetAmount()) / 100;
        }
        else if (spell->SpellFamilyName == SPELLFAMILY_WARRIOR)
        {
            if (Aura const* blade = target->GetAura(WcmeW1a::LIGHTNING_BLADE_DEBUFF, attacker->GetGUID()))
            {
                AuraEffect const* monsters = blade->GetEffect(EFFECT_0);
                AuraEffect const* players = blade->GetEffect(EFFECT_1);
                if (monsters && players && monsters->IsAffectedOnSpell(spell))
                    value = value * 100 / (100 + (target->IsControlledByPlayer() ? monsters : players)->GetAmount());
            }
            if (WcmeW1a::Named(spell, "Deconstruct"))
                if (Item const* weapon = attacker->ToPlayer()->GetWeaponForAttack(BASE_ATTACK, true))
                    if (weapon->GetTemplate()->InventoryType == INVTYPE_2HWEAPON)
                        value = value * 80 / 100;
        }
        else if (spell->SpellFamilyName == SPELLFAMILY_ROGUE && (spell->SpellFamilyFlags[1] & 0x6) && WcmeW1a::Named(spell, "Mutilate"))
        {
            for (AuraEffect const* dot : target->GetAuraEffectsByType(SPELL_AURA_PERIODIC_DAMAGE))
                if (dot->GetCasterGUID() == attacker->GetGUID() && WcmeW1a::Named(dot->GetSpellInfo(), "Disembowel"))
                {
                    value = value * 120 / 100;
                    break;
                }
        }
        else if (spell->SpellFamilyName == SPELLFAMILY_PRIEST && WcmeW1a::Named(spell, "Mind Sear") && attacker->HasAura(WcmeW1a::VAMPIRE_LORD))
        {
            Aura const* essence = attacker->GetAura(WcmeW1a::VAMPIRIC_ESSENCE);
            if (essence && essence->GetStackAmount() >= 3)
            {
                TimePoint const now = GameTime::Now();
                bool ready = false;
                {
                    std::lock_guard<std::mutex> guard(WcmeW1a::Lock);
                    TimePoint& next = WcmeW1a::SearReady[attacker->GetGUID()];
                    if (now >= next)
                    {
                        next = now + 500ms;
                        ready = true;
                    }
                }
                if (ready)
                    attacker->CastSpell(attacker, WcmeW1a::VAMPIRE_SEAR_HEAL, true);
            }
        }
        damage = int32(std::clamp<int64>(value, 0, INT32_MAX));
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spell) override
    {
        if (!target || !attacker || !spell || !damage || target == attacker || !attacker->IsPlayer() ||
            spell->SpellFamilyName != SPELLFAMILY_PRIEST || !(spell->GetSchoolMask() & SPELL_SCHOOL_MASK_SHADOW) ||
            spell->HasAura(SPELL_AURA_PERIODIC_HEAL) || spell->HasAura(SPELL_AURA_OBS_MOD_HEALTH))
            return; // the core also calls this hook for heal ticks; the tooltip counts damage ticks only
        bool const flay = WcmeW1a::Named(spell, "Mind Flay");
        if (attacker->HasAura(WcmeW1a::VAMPIRE_LORD))
            WcmeW1a::AddStacks(attacker, WcmeW1a::VAMPIRIC_ESSENCE, flay ? 2 : 1);
        if (flay)
            WcmeW1a::HealBeacon(attacker);
    }

    // The core passes (healer, target) for a direct heal (Unit::HealBySpell) and (target, healer) for a periodic one.
    // Shadow Mend's heal (276996, the heal every rank of the Shadow Mend 276995 the two tooltips mean casts) is a direct
    // heal cast by the priest, so the first unit is the healer. Other spells named Shadow Mend do not count.
    void ModifyHealReceived(Unit* healer, Unit* target, uint32& heal, SpellInfo const* spell) override
    {
        if (!healer || !target || !heal || healer == target || !spell || spell->Id != WcmeW1a::SHADOW_MEND_HEAL)
            return;
        if (!healer->IsPlayer())
            return;
        if (healer->HasAura(WcmeW1a::VAMPIRE_LORD))
            WcmeW1a::AddStacks(healer, WcmeW1a::VAMPIRIC_ESSENCE, 1);
        WcmeW1a::HealBeacon(healer);
    }

    void OnAuraRemove(Unit* unit, AuraApplication* aurApp, AuraRemoveMode mode) override
    {
        if (!unit || !aurApp || mode != AURA_REMOVE_BY_DEFAULT)
            return;
        uint32 const id = aurApp->GetBase()->GetId();
        if ((id == WcmeW1a::ARCANE_EVOKED || id == WcmeW1a::FIRE_EVOKED) && unit->HasAura(WcmeW1a::EVOKER_TALENT))
            unit->m_Events.AddEventAtOffset([unit]() { WcmeW1a::AddStacks(unit, WcmeW1a::FROST_EVOKED, 1); }, 1ms);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w1a_frost_evoked);`n    RegisterSpellScript(spell_wcme_w1a_grove_ranger);`n    RegisterSpellScript(spell_wcme_w1a_slice_and_ice);`n    RegisterSpellScript(spell_wcme_w1a_beacon_of_shadow);`n    RegisterSpellScript(spell_wcme_w1a_devour_mind_extend);`n    RegisterSpellScript(spell_wcme_w1a_combo_dot);`n    RegisterSpellScript(spell_wcme_w1a_align);`n    RegisterSpellScript(spell_wcme_w1a_dragon_roar_stun);`n    RegisterSpellScript(spell_wcme_w1a_serpent_form);`n    RegisterSpellScript(spell_wcme_w1a_medicinal_heal);`n    new wcme_w1a_spell_hooks();`n    new wcme_w1a_unit_hooks();`n    new wcme_w1a_player_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 1, group C (3 Dec 2026): class abilities and talents the website's example builds use. James, 3 Dec
# 2026: fix every clause the tooltip promises. The data half and the list of every fix is in
# sql/enchants/218-wave1-c-ability-data.sql; the script bindings for this section are in
# sql/enchants/219-wave1-c-ability-scripts.sql. Each edit below says which tooltip clause it adds.
Write-Host "Patch: fix wave 1 C (Chain Heal party jumps, Execute, Sinister Strike, Hemorrhage, Aimed Shot, Missile Barrage once per cast, CoA Beacon of Light, Ironfur, Cat Form)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

# Chain Heal: cast on a member of the caster's party or raid, the heal jumps only to other members (the stock target
# check lets it jump to any friendly player). Only Chain Heal's copies (Shaman family flag 0x100) follow the rule.
$anchor = "    tempTargets.remove(target);`n"
Edit-Core 'core/src/server/game/Spells/Spell.cpp' $anchor ($anchor + @'
    // Wildcard (patch 55, Chain Heal): cast on a party or raid member, the heal jumps only to party or raid members.
    if (isChainHeal && m_spellInfo->SpellFamilyName == SPELLFAMILY_SHAMAN && (m_spellInfo->SpellFamilyFlags[0] & 0x100))
        if (Unit* wcmeCaster = m_caster->ToUnit())
            if (Player* wcmeOwner = wcmeCaster->GetCharmerOrOwnerPlayerOrPlayerItself())
                if (wcmeOwner->GetGroup())
                    if (Unit* wcmeFirst = target->ToUnit())
                        if (wcmeFirst->IsInRaidWith(wcmeCaster))
                            tempTargets.remove_if([wcmeCaster](WorldObject* object)
                            {
                                Unit* unit = object->ToUnit();
                                return !unit || !unit->IsInRaidWith(wcmeCaster);
                            });

'@) 'the start of the chain target search in Spell::SearchChainTargets'

# Execute: the tooltip's damage is the base plus 30% of attack power plus spell power (the stock script adds 20% of
# attack power only). Spell power is the highest of the caster's magic schools, as the client shows $SP. The rage
# conversion is unchanged.
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$anchor = "// -5308 - Execute`n"
Edit-Core $file $anchor (@'
// Wildcard (patch 55): the spell power in Execute's tooltip formula, the highest of the magic schools.
static float WcmeExecuteSpellPower(Unit* caster)
{
    int32 best = 0;
    for (uint8 school = SPELL_SCHOOL_HOLY; school < MAX_SPELL_SCHOOL; ++school)
        best = std::max(best, caster->SpellBaseDamageBonusDone(SpellSchoolMask(1 << school)));
    return float(best);
}

'@ + $anchor) 'the Execute script heading in spell_warrior.cpp'
$anchor = "rageUsed * spellInfo->Effects[effIndex].DamageMultiplier + caster->GetTotalAttackPowerValue(BASE_ATTACK) * 0.2f);"
Edit-Core $file $anchor "rageUsed * spellInfo->Effects[effIndex].DamageMultiplier + (caster->GetTotalAttackPowerValue(BASE_ATTACK) + WcmeExecuteSpellPower(caster)) * 0.3f); // Wildcard (patch 55): tooltip formula" 'the Execute damage formula in spell_warr_execute'

# Weapon strikes (Spell::EffectWeaponDmg):
# - Sinister Strike: 85% of weapon damage with a two-handed weapon (the flat bonus is not cut).
# - Hemorrhage: 175% of its weapon damage with a dagger (stock: +50%) and 85% with a two-hander.
# - Aimed Shot ranks 2-9 and Flamebound Shot: the tooltip's 20% of ranged attack power, which weapon shots never got.
# Only the copies whose tooltip has the clause are listed (read from our client spell data, 3 Dec 2026).
# Ability review batch 37 (20 Dec 2026): the Wildcard Strike copies (Aether, Void, Cinder, Rime, Volt Strike
# 903000-903059, Dawn Strike 907894-907905) take Sinister Strike's two-hander cut (65% -> 55%), and the Wildcard Spike
# copies (Flame, Ices, Volt, Dusk, Dawn, Mana Spike 913306-913341) take Hemorrhage's dagger and two-hander factors.
$file = 'core/src/server/game/Spells/SpellEffects.cpp'
$anchor = "    bool normalized = false;`n"
Edit-Core $file $anchor ($anchor + @'
    // Wildcard (patch 55, fix wave 1 C): tooltip clauses the stock formula lacks.
    float wcmeWeaponOnlyPct = 100.0f;
    bool wcmeNoDaggerBonus = false;
    if (Player* wcmePlayer = m_caster->ToPlayer())
    {
        static std::array<uint32, 18> const wcmeSinisterStrike = { 1752, 1757, 1758, 1759, 1760, 8621, 11293, 11294,
            26861, 26862, 48637, 48638, 365069, 992875, 992876, 1402258, 1411794, 2572050 };
        static std::array<uint32, 6> const wcmeHemorrhage = { 16511, 16512, 17347, 17348, 26864, 48660 };
        static std::array<uint32, 19> const wcmeAimedShot = { 20900, 20901, 20902, 20903, 20904, 27065, 49049, 49050,
            901705, 911705, 904780, 904781, 904782, 904783, 904784, 904785, 904786, 904787, 904788 };
        auto const wcmeListed = [id = m_spellInfo->Id](auto const& list)
        {
            for (uint32 listed : list)
                if (listed == id)
                    return true;
            return false;
        };
        Item const* wcmeMainHand = wcmePlayer->GetWeaponForAttack(BASE_ATTACK, true);
        bool const wcmeTwoHander = wcmeMainHand && wcmeMainHand->GetTemplate()->InventoryType == INVTYPE_2HWEAPON;
        uint32 const wcmeId = m_spellInfo->Id;
        bool const wcmeStrikeCopy = (wcmeId >= 903000 && wcmeId <= 903059) || (wcmeId >= 907894 && wcmeId <= 907905);
        bool const wcmeSpikeCopy = wcmeId >= 913306 && wcmeId <= 913341;
        if (wcmeListed(wcmeSinisterStrike) || wcmeStrikeCopy)
        {
            if (wcmeTwoHander)
                wcmeWeaponOnlyPct = 85.0f;
        }
        else if (wcmeListed(wcmeHemorrhage) || wcmeSpikeCopy)
        {
            wcmeNoDaggerBonus = true;
            Item const* wcmeWeapon = wcmePlayer->GetWeaponForAttack(m_attackType, true);
            if (wcmeWeapon && wcmeWeapon->GetTemplate()->SubClass == ITEM_SUBCLASS_WEAPON_DAGGER)
                wcmeWeaponOnlyPct = 175.0f;
            else if (wcmeTwoHander)
                wcmeWeaponOnlyPct = 85.0f;
        }
        else if (wcmeListed(wcmeAimedShot))
            spell_bonus += int32(m_caster->GetTotalAttackPowerValue(RANGED_ATTACK) * 0.2f);
    }

'@) 'the start of the spell modifiers in Spell::EffectWeaponDmg'
$anchor = "                            if (item->GetTemplate()->SubClass == ITEM_SUBCLASS_WEAPON_DAGGER)`n                                AddPct(totalDamagePercentMod, 50.0f);`n"
Edit-Core $file $anchor ("                            if (!wcmeNoDaggerBonus && item->GetTemplate()->SubClass == ITEM_SUBCLASS_WEAPON_DAGGER) // Wildcard (patch 55): not Hemorrhage`n                                AddPct(totalDamagePercentMod, 50.0f);`n") 'the dagger bonus of Fan of Knives, Hemorrhage and Ghostly Strike in Spell::EffectWeaponDmg'
$anchor = "    weaponDamagePercentMod *= m_scriptWeaponDamageMultiplier;`n"
Edit-Core $file $anchor ($anchor + @'
    if (wcmeWeaponOnlyPct != 100.0f)
        ApplyPct(weaponDamage, wcmeWeaponOnlyPct); // Wildcard (patch 55): the weapon part only, before flat bonuses

'@) 'the script weapon multiplier in Spell::EffectWeaponDmg'

# Missile Barrage: one roll per cast, as the tooltip means. The proc rows in sql/enchants/218 (the talent's -44404 and
# file 142's Fire and Frost companions 854480-854482) fire on the cast, not on each target hit, so Arcane Explosion on
# five enemies rolls once. The shared check below keeps "direct damage that hits": the spell must have a direct damage
# effect and at least one enemy target must be hit (the core works out hits before the cast event). A spell that is
# Arcane and Fire or Frost (Spellfrost Bolt) rolls only on the Arcane row: the companion skips anything with Arcane in
# its school. The talent rolls the rank's own chance (the stock "Arcane Blast always, everything else half" rule is
# removed; the Arcane Thunder check above it stays). Arcane Missiles never procs it. The core binds the same script to
# the CoA copy (-1144404, ranks 1144404, 1154486, 1154488), whose tooltip names Arcane Blast at the full chance and
# Arcane Barrage, Fireball, Frostbolt and Frostfire Bolt at half: its row in sql/enchants/218 keeps the core's family
# filter on the cast, and the check below keeps the half rule for those three ids only.
$file = 'core/src/server/scripts/Spells/spell_mage.cpp'
$anchor = "// -44404 - Missile Barrage`nclass spell_mage_missile_barrage : public AuraScript`n"
Edit-Core $file $anchor (@'
// Wildcard (patch 55, fix wave 1 C): Missile Barrage's per-cast check, for the talent and its Fire and Frost companions.
// True on the cast event of a spell with a direct damage effect that hits at least one target other than the caster;
// never for Arcane Missiles.
static bool WcmeMissileBarrageCastHits(ProcEventInfo& eventInfo)
{
    SpellInfo const* spellInfo = eventInfo.GetSpellInfo();
    Spell const* spell = eventInfo.GetProcSpell();
    if (!spellInfo || !spell || !(eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST))
        return false;
    if (spellInfo->SpellFamilyName == SPELLFAMILY_MAGE && (spellInfo->SpellFamilyFlags[0] & 0x800))
        return false;
    bool direct = false;
    for (SpellEffectInfo const& effect : spellInfo->GetEffects())
    {
        switch (effect.Effect)
        {
            case SPELL_EFFECT_SCHOOL_DAMAGE:
            case SPELL_EFFECT_WEAPON_DAMAGE:
            case SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL:
            case SPELL_EFFECT_NORMALIZED_WEAPON_DMG:
            case SPELL_EFFECT_WEAPON_PERCENT_DAMAGE:
                direct = true;
                break;
            default:
                break;
        }
    }
    if (!direct)
        return false;
    Unit const* actor = eventInfo.GetActor();
    for (TargetInfo const& target : *spell->GetUniqueTargetInfo())
        if (target.missCondition == SPELL_MISS_NONE && (!actor || target.targetGUID != actor->GetGUID()))
            return true;
    return false;
}

// Wildcard (patch 55, fix wave 1 C): Missile Barrage's Fire and Frost companions (854480-854482, file 142), bound in
// sql/enchants/219 next to the action-table script. Once per cast; spells with Arcane in their school roll on the
// talent's own row instead, so a two-school spell never rolls twice.
class spell_wcme_missile_barrage_companion : public AuraScript
{
    PrepareAuraScript(spell_wcme_missile_barrage_companion);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return !(eventInfo.GetSchoolMask() & SPELL_SCHOOL_MASK_ARCANE) && WcmeMissileBarrageCastHits(eventInfo);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_missile_barrage_companion::CheckProc);
    }
};

'@ + $anchor) 'the Missile Barrage script heading in spell_mage.cpp'
$anchor = @'
        // Arcane Blast - full proc chance (100%)
        // Arcane Blast spell family flags: 0x20000000
        if (spellInfo->SpellFamilyFlags[0] & 0x20000000)
            return true;

        // Other spells - 50% proc chance
        return roll_chance_i(50);

'@
Edit-Core $file $anchor @'
        // Wildcard (patch 55): one roll per cast of a direct damage spell that hits, at the talent's own chance.
        if (!WcmeMissileBarrageCastHits(eventInfo))
            return false;
        // The CoA copy (1144404, 1154486, 1154488) keeps its own tooltip's rule: Arcane Blast at the full chance, its
        // other named spells (Arcane Barrage, Fireball, Frostbolt, Frostfire Bolt) at half.
        switch (GetId())
        {
            case 1144404:
            case 1154486:
            case 1154488:
                return (spellInfo->SpellFamilyFlags[0] & 0x20000000) || roll_chance_i(50);
            default:
                return true;
        }

'@ 'the Arcane Blast rule in spell_mage_missile_barrage'
$anchor = "    RegisterSpellScript(spell_mage_missile_barrage);`n"
Edit-Core $file $anchor ($anchor + "    RegisterSpellScript(spell_wcme_missile_barrage_companion); // Wildcard (patch 55, fix wave 1 C)`n") 'the Missile Barrage registration in AddSC_mage_spell_scripts'

# Beacon of Light, CoA copy (1567798): its helper Light's Beacon (1567799, the same layout as 53651) never copied a
# heal, because it had no proc row and no script. sql/enchants/218 gives it 53651's proc row and sql/enchants/219 binds
# the core's Light's Beacon script to it. That script looks for the stock Beacon (53563, or its 1153563 copy) on both
# the healed ally and the Beacon; for 1567799 it now looks for 1567798. The copy share is the Beacon's own 40%, passed
# to the helper by the linked aura, as 1567798's tooltip says.
$file = 'core/src/server/scripts/Spells/spell_paladin.cpp'
$anchor = "    PrepareAuraScript(spell_pal_light_s_beacon);`n"
Edit-Core $file $anchor ($anchor + @'

    // Wildcard (patch 55, fix wave 1 C): the Beacon this helper belongs to; the CoA Beacon of Light (1567798) has its
    // own helper, 1567799.
    uint32 WcmeBeaconAura() const { return GetId() == 1567799 ? 1567798 : SPELL_PALADIN_BEACON_OF_LIGHT_AURA; }
'@) 'the Light''s Beacon script heading in spell_paladin.cpp'
$anchor = "        if (GetTarget()->HasAura(SPELL_PALADIN_BEACON_OF_LIGHT_AURA, eventInfo.GetActor()->GetGUID()))`n            return false;`n"
Edit-Core $file $anchor "        if (GetTarget()->HasAura(WcmeBeaconAura(), eventInfo.GetActor()->GetGUID())) // Wildcard (patch 55)`n            return false;`n" 'the no-double-heal check in spell_pal_light_s_beacon'
$anchor = "        if (!beaconTarget || !beaconTarget->HasAura(SPELL_PALADIN_BEACON_OF_LIGHT_AURA, eventInfo.GetActor()->GetGUID()))`n"
Edit-Core $file $anchor "        if (!beaconTarget || !beaconTarget->HasAura(WcmeBeaconAura(), eventInfo.GetActor()->GetGUID())) // Wildcard (patch 55)`n" 'the Beacon check in spell_pal_light_s_beacon'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Ironfur (760100, fix wave 1 C). The tooltip: a base 4% damage reduction plus 4% more per active
// application, each application with its own duration. The core turns the press into one more stack of 760101 with a
// shared timer and never applies the base 4% (760120). This casts 760120 and one of the three application timers
// (760102-760104, "ironfur 1-3"; each lasts as long as an application and triggers 760101), and keeps 760101's stacks
// equal to the timers still running. With all three running, the one closest to ending is renewed.
namespace WcmeIronfur
{
    constexpr uint32 STACKS = 760101;
    constexpr uint32 BASE = 760120;
    constexpr uint32 TIMERS[] = { 760102, 760103, 760104 };

    uint8 CountTimers(Unit const* unit, uint32 ignore)
    {
        uint8 count = 0;
        for (uint32 timer : TIMERS)
            if (timer != ignore && unit->HasAura(timer, unit->GetGUID()))
                ++count;
        return count;
    }
}

class spell_wcme_ironfur : public SpellScript
{
    PrepareSpellScript(spell_wcme_ironfur);

    void HandleLaunch(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint32 pick = 0;
        int32 least = 0x7FFFFFFF;
        for (uint32 timer : WcmeIronfur::TIMERS)
        {
            Aura const* running = caster->GetAura(timer, caster->GetGUID());
            if (!running)
            {
                pick = timer;
                break;
            }
            if (running->GetDuration() < least)
            {
                least = running->GetDuration();
                pick = timer;
            }
        }
        caster->CastSpell(caster, WcmeIronfur::BASE, true);
        caster->CastSpell(caster, pick, true);
        if (Aura* stacks = caster->GetAura(WcmeIronfur::STACKS, caster->GetGUID()))
            if (uint8 const count = WcmeIronfur::CountTimers(caster, 0))
                stacks->SetStackAmount(count);
    }

    void PreventTargetTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_ironfur::HandleLaunch, EFFECT_0, SPELL_EFFECT_ANY);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_ironfur::PreventTargetTrigger, EFFECT_0, SPELL_EFFECT_ANY);
    }
};

class spell_wcme_ironfur_timer : public AuraScript
{
    PrepareAuraScript(spell_wcme_ironfur_timer);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        uint8 const left = WcmeIronfur::CountTimers(target, GetId());
        if (!left)
        {
            target->RemoveAurasDueToSpell(WcmeIronfur::STACKS, target->GetGUID());
            target->RemoveAurasDueToSpell(WcmeIronfur::BASE, target->GetGUID());
        }
        else if (Aura* stacks = target->GetAura(WcmeIronfur::STACKS, target->GetGUID()))
            stacks->SetStackAmount(left);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_ironfur_timer::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Wildcard: Cat Form (768, fix wave 1 C). The tooltip gives attack power equal to the level plus 25% of Agility. The
// level part comes from Cat Form's passive (3025); a Wildcard Hero's attack power formula has no Cat Form term (its
// stat path's base, from the Hero stat paths section, is kept as it is), so the 25% of Agility is added here, in Cat
// Form only and for Heroes only (a Druid's own formula already counts Agility). Serpent Form (275656, CoA's 1575377 and
// the Mystic Enchant's 982401) is also cat form and its hook adds the 25% of Agility (fix wave 1 A), so this one stands
// aside while any of the three is on.
class wcme_cat_form_agility : public PlayerScript
{
public:
    wcme_cat_form_agility() : PlayerScript("wcme_cat_form_agility", { PLAYERHOOK_ON_AFTER_UPDATE_ATTACK_POWER_AND_DAMAGE }) { }

    void OnPlayerAfterUpdateAttackPowerAndDamage(Player* player, float& /*level*/, float& /*base*/, float& attPowerMod,
        float& /*multiplier*/, bool ranged) override
    {
        if (ranged || !player || player->getClass() != CLASS_HERO || player->GetShapeshiftForm() != FORM_CAT ||
            player->HasAura(275656) || player->HasAura(1575377) || player->HasAura(982401))
            return;
        attPowerMod += player->GetStat(STAT_AGILITY) * 0.25f;
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_ironfur);`n    RegisterSpellScript(spell_wcme_ironfur_timer);`n    new wcme_cat_form_agility();`n")
Set-Content $file $text -NoNewline
}

# ---- Wildcard Hero stat paths (3 Dec 2026). A Wildcard Hero is class 10, and the core's attack power formula has no
# branch for class 10, so a Hero's melee attack power from Strength and Agility was 0 and ranged was Agility - 10 on
# every path. The path tooltips promise more. What this section adds, per path spell (the five in PRIMARY_STAT_PATHS,
# AscensionWildcard.h):
# - Path of Strength (84864): melee attack power level*3 + Strength*2 - 20 (the Warrior and Paladin formula), ranged
#   level + Agility - 10 (Warrior), and 10% of Strength as parry rating (Forceful Deflection, 49410, is 10% in CoA's
#   Spell.dbc).
# - Path of Agility (84865): melee level*2 + Strength + Agility - 20 (Rogue, Hunter, Shaman), ranged level*2 +
#   Agility - 10 (Hunter).
# - Path of Duality (129243): the core already gives attack power equal to the higher of Strength or Agility (its
#   helpers 820056/820057, AscensionWildcardReconstruction.cpp), so no base is added. The core's +75% spell power and
#   its rule that a spell cast leaves the swing timer alone were written for 820054, which nothing applies; they now
#   also count 129243. Intellect adds melee and ranged critical strike chance at the rate it gives spell crit, and Agility adds
#   spell crit at the rate it gives melee crit.
# - Path of Intelligence and Path of Healing: unchanged (the core does their spell power parts).
# - A chosen path wins over the starter Duality: every Hero learns 129243 from the starting kit and kept it after
#   choosing another path, so both stacked. Duality is now removed when the Hero holds another path and its active
#   specialization's stored path is not Duality (on learning a path and at login), and given back to a Hero left with
#   no path and none stored. This removes a saved spell from existing characters.
# The tooltips give no ratios; the per-class formulas are copied from the stock classes. The paths' aura text speaks of
# one extra attack power per point, which is what the stock formulas give over a caster's one per Strength. The bonus Strength,
# Agility, Intellect, Spirit, spell power and healing have no number anywhere; a 5% placeholder (James, 3 Dec 2026) is
# in the "Path bonus" part below. Agility's critical strike damage is still open. No SQL.
Write-Host "Patch: Wildcard Hero stat paths (attack power, parry, Path of Duality spell power, crits and swing timer; a chosen path replaces the starter Duality; 5% placeholder path bonus)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

# Stat changes: a Hero's path conversions follow the stat they read (Strength -> parry rating; Intellect -> melee crit
# and Agility -> spell crit on Path of Duality). The stock code updates neither on its own.
$file = 'core/src/server/game/Entities/Unit/StatSystem.cpp'
$anchor = "bool Player::UpdateStats(Stats stat)`n{`n"
Edit-Core $file $anchor (@'
// Wildcard (patch 55, Hero stat paths): critical strike chance per point of a stat, as GetMeleeCritFromAgility and
// GetSpellCritFromIntellect work it out for the player's class and level.
static float WcmeHeroCritPerPoint(Player const* player, bool spell)
{
    uint8 const level = std::min<uint8>(player->GetLevel(), GT_MAX_LEVEL);
    uint32 const pclass = player->getClass();
    if (spell)
    {
        GtChanceToSpellCritBaseEntry const* base = sGtChanceToSpellCritBaseStore.LookupEntry(pclass - 1);
        GtChanceToSpellCritEntry const* ratio = sGtChanceToSpellCritStore.LookupEntry((pclass - 1) * GT_MAX_LEVEL + level - 1);
        if (!base || !ratio)
            return 0.0f;
        ClassicPlusStats::StatCurve crit{ base->base, ratio->ratio };
        if (sWorld->getBoolConfig(CONFIG_CLASSIC_PLUS_STAT_FORMULAS))
            crit = ClassicPlusStats::SpellCrit(pclass, level, crit);
        return crit.PerPoint * 100.0f;
    }
    GtChanceToMeleeCritBaseEntry const* base = sGtChanceToMeleeCritBaseStore.LookupEntry(pclass - 1);
    GtChanceToMeleeCritEntry const* ratio = sGtChanceToMeleeCritStore.LookupEntry((pclass - 1) * GT_MAX_LEVEL + level - 1);
    if (!base || !ratio)
        return 0.0f;
    ClassicPlusStats::StatCurve crit{ base->base, ClassicPlusStats::CorrectedClientMeleeCritRatio(pclass, level, ratio->ratio) };
    if (sWorld->getBoolConfig(CONFIG_CLASSIC_PLUS_STAT_FORMULAS))
        crit = ClassicPlusStats::MeleeCrit(pclass, level, crit);
    return crit.PerPoint * 100.0f;
}

// Path of Duality (129243): Intellect adds melee and ranged crit at the rate it gives spell crit (spell = false), and
// Agility adds spell crit at the rate it gives melee crit (spell = true).
static float WcmeHeroDualityCrit(Player const* player, bool spell)
{
    if (player->getClass() != CLASS_HERO || !player->HasAura(129243))
        return 0.0f;
    return spell ? player->GetStat(STAT_AGILITY) * WcmeHeroCritPerPoint(player, false) :
        player->GetStat(STAT_INTELLECT) * WcmeHeroCritPerPoint(player, true);
}

'@ + $anchor) 'the start of Player::UpdateStats'

$anchor = "    float value = GetTotalStatValue(stat, GetAscensionStatFromStatBonus(*this, stat));`n`n    SetStat(stat, int32(value));`n"
Edit-Core $file $anchor ($anchor + @'

    // Wildcard (patch 55, Hero stat paths): the path conversions that read this stat.
    if (getClass() == CLASS_HERO)
    {
        if (stat == STAT_STRENGTH && HasAura(84864))
            UpdateRating(CR_PARRY);
        else if (stat == STAT_INTELLECT && HasAura(129243))
            UpdateAllCritPercentages();
        else if (stat == STAT_AGILITY && HasAura(129243))
            UpdateAllSpellCritChances();
    }
'@) 'the stat store in Player::UpdateStats'

$anchor = "void Player::UpdateAllCritPercentages()`n{`n    float value = GetMeleeCritFromAgility();`n"
Edit-Core $file $anchor ($anchor + "    value += WcmeHeroDualityCrit(this, false); // Wildcard (patch 55): Path of Duality, Intellect`n") 'the Agility crit in Player::UpdateAllCritPercentages'

$anchor = "    crit += GetSpellCritFromIntellect();`n"
Edit-Core $file $anchor ($anchor + "    crit += WcmeHeroDualityCrit(this, true); // Wildcard (patch 55): Path of Duality, Agility`n") 'the Intellect crit in Player::UpdateSpellCritChance'

# Path of Strength: Strength also raises parry. 10% of Strength as parry rating, the rate of
# Forceful Deflection (49410) in CoA's data. A Hero still parries only if it knows Parry, as for any class.
$file = 'core/src/server/game/Entities/Player/PlayerUpdates.cpp'
$anchor = "    if (amount < 0)`n        amount = 0;`n    SetUInt32Value(static_cast<uint16>(PLAYER_FIELD_COMBAT_RATING_1)"
Edit-Core $file $anchor (@'
    // Wildcard (patch 55): Path of Strength (84864) gives a Hero 10% of Strength as parry rating.
    if (cr == CR_PARRY && getClass() == CLASS_HERO && HasAura(84864))
        amount += int32(CalculatePct(GetStat(STAT_STRENGTH), 10));
'@ + "`n" + $anchor) 'the rating total in Player::UpdateRating'

# Path of Duality: the core's +75% spell power (and healing power) from items and effects, and its rule that a spell
# cast leaves the swing timer alone, test 820054 (Path of Duality: Stat Buff), which no spell or row applies. The
# path spell itself now counts too.
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$anchor = "        else if (HasAura(820054))`n            DoneAdvertisedBenefit = "
Edit-Core $file $anchor "        else if (HasAura(820054) || HasAura(129243)) // Wildcard (patch 55): Path of Duality`n            DoneAdvertisedBenefit = " 'the Path of Duality spell power bonus in Unit::SpellBaseDamageBonusDone'
$anchor = "        else if (HasAura(820054))`n            AdvertisedBenefit = "
Edit-Core $file $anchor "        else if (HasAura(820054) || HasAura(129243)) // Wildcard (patch 55): Path of Duality`n            AdvertisedBenefit = " 'the Path of Duality healing bonus in Unit::SpellBaseHealingBonusDone'

$file = 'core/src/server/game/Spells/Spell.cpp'
$anchor = 'resetAttackTimers && m_caster->HasAura(820054) &&'
Edit-Core $file $anchor 'resetAttackTimers && (m_caster->HasAura(820054) || m_caster->HasAura(129243)) &&' 'the Path of Duality swing timer rule in Spell::_cast'

$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$anchor = 'if ((GetId() == 84866 || GetId() == 820054) && target->IsPlayer() &&'
Edit-Core $file $anchor 'if ((GetId() == 84866 || GetId() == 820054 || GetId() == 129243) && target->IsPlayer() &&' 'the spell power refresh in AuraEffect::HandleAuraDummy'

# Path bonus (James 2026-12-03: 5% placeholder bonus; no hard number exists). The path tooltips promise a "bonus"
# stat and give no number. A Wildcard Hero (class 10) holding a path gets, while it holds it:
# - Path of Strength (84864): +5% Strength. Path of Agility (84865): +5% Agility.
# - Path of Intelligence (84866): +5% Intellect, +5% Spirit, +5% spell power (damage and healing).
# - Path of Healing (84867): +5% Intellect, +5% Spirit, +5% healing done.
# - Path of Duality (129243): nothing; its tooltip names no bonus stat.
# No data spell is used: every passive in Spell.dbc that carries only the needed 5% aura is also a talent, racial,
# item or spellbook spell (Talent.dbc, SkillLineAbility.dbc), so a Hero could hold it already; linking it would merge
# with that copy (no stacking) and strip it when the path goes. Instead:
# - Stats: the core works out a stat's total percent from the auras (137) in one place; the path factor is multiplied
#   into that product there, and WcmeHeroRefreshPathStats recomputes it when the path changes (wcme_hero_stat_paths'
#   Refresh, called on learning or forgetting a path, at login, and when the starter Duality is removed or given back).
#   The value is always set from scratch, so it cannot be applied twice.
# - Spell power: after Path of Intelligence's "spell power from items and effects is doubled", so the order is
#   (everything counted) x2, then x1.05: the 5% is 5% of the final figure (2.1x), never 5% that is then doubled.
# - Healing done: multiplied in with the healing done percent auras (136), at the three places the core uses them, so
#   it follows exactly the stock aura's path (direct heals, heals over time per tick, Swiftmend).
$file = 'core/src/server/game/Entities/Unit/Unit.h'
$anchor = "class Unit : public WorldObject`n{`n"
Edit-Core $file $anchor (@'
// Wildcard (patch 55, Hero path bonus): see Unit.cpp.
class Unit;
float WcmeHeroPathStatFactor(Unit const* unit, uint8 stat);
void WcmeHeroRefreshPathStats(Unit* unit);
float WcmeHeroHealingDoneFactor(Unit const* unit);

'@ + $anchor) 'the class Unit declaration in Unit.h'

$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$anchor = "void Unit::UpdateStatBuffMod(Stats stat)`n{`n"
Edit-Core $file $anchor (@'
// Wildcard (patch 55, Hero path bonus; James 2026-12-03: 5% placeholder, the tooltips give no number). The factor a
// Wildcard Hero's path puts on a stat's total percent: 1.05 for the path's stats while the Hero holds it, else 1.
float WcmeHeroPathStatFactor(Unit const* unit, uint8 stat)
{
    Player const* player = unit ? unit->ToPlayer() : nullptr;
    if (!player || player->getClass() != CLASS_HERO)
        return 1.0f;
    switch (stat)
    {
        case STAT_STRENGTH:
            return player->HasAura(84864) ? 1.05f : 1.0f;
        case STAT_AGILITY:
            return player->HasAura(84865) ? 1.05f : 1.0f;
        case STAT_INTELLECT:
        case STAT_SPIRIT:
            return (player->HasAura(84866) || player->HasAura(84867)) ? 1.05f : 1.0f;
        default:
            return 1.0f;
    }
}

// Sets each stat's total percent again from the auras and the path factor, as AuraEffect::HandleModTotalPercentStat
// does (the path spells are dummy auras, so a path change recomputes nothing by itself).
void WcmeHeroRefreshPathStats(Unit* unit)
{
    if (!unit)
        return;
    for (uint8 i = STAT_STRENGTH; i < MAX_STATS; ++i)
    {
        if (i == STAT_STAMINA)
            continue;
        int32 const stat = i;
        float const amount = unit->GetTotalAuraMultiplier(SPELL_AURA_MOD_TOTAL_STAT_PERCENTAGE, [stat](AuraEffect const* aurEff)
        {
            return aurEff->GetMiscValue() == stat || aurEff->GetMiscValue() == -1;
        }) * WcmeHeroPathStatFactor(unit, i);
        UnitMods const unitMod = UnitMods(UNIT_MOD_STAT_START + i);
        if (unit->GetPctModifierValue(unitMod, TOTAL_PCT) == amount)
            continue;
        unit->SetStatPctModifier(unitMod, TOTAL_PCT, amount);
        unit->UpdateStatBuffMod(Stats(i));
    }
}

// Path of Healing (84867): +5% healing done for a Wildcard Hero, applied wherever the healing done percent auras are.
float WcmeHeroHealingDoneFactor(Unit const* unit)
{
    Player const* player = unit ? unit->ToPlayer() : nullptr;
    return (player && player->getClass() == CLASS_HERO && player->HasAura(84867)) ? 1.05f : 1.0f;
}

'@ + $anchor) 'the start of Unit::UpdateStatBuffMod'
$anchor = "        if (aurEff->GetMiscValue() == -1 || aurEff->GetMiscValue() == stat)`n            return true;`n        return false;`n    });`n`n    modPos *= factor;`n"
Edit-Core $file $anchor $anchor.Replace("    modPos *= factor;`n", "    factor *= WcmeHeroPathStatFactor(this, uint8(stat)); // Wildcard (patch 55): Hero path bonus, shown as bonus stat`n    modPos *= factor;`n") 'the stat percent factor in Unit::UpdateStatBuffMod'

$anchor = "        if (HasAura(84866))`n            DoneAdvertisedBenefit = int32(std::clamp<int64>(int64(DoneAdvertisedBenefit) * 2,`n                std::numeric_limits<int32>::min(), std::numeric_limits<int32>::max()));`n"
Edit-Core $file $anchor (@'
        if (HasAura(84866))
        {
            DoneAdvertisedBenefit = int32(std::clamp<int64>(int64(DoneAdvertisedBenefit) * 2,
                std::numeric_limits<int32>::min(), std::numeric_limits<int32>::max()));
            // Wildcard (patch 55, Hero path bonus): +5% spell power for a Hero, after the doubling (2.1x in all).
            if (getClass() == CLASS_HERO)
                DoneAdvertisedBenefit = int32(std::clamp<int64>(int64(DoneAdvertisedBenefit) * 105 / 100,
                    std::numeric_limits<int32>::min(), std::numeric_limits<int32>::max()));
        }

'@.TrimEnd("`n") + "`n") 'the Path of Intelligence doubling in Unit::SpellBaseDamageBonusDone'

$anchor = "        if (HasAura(84866))`n            AdvertisedBenefit = int32(std::clamp<int64>(int64(AdvertisedBenefit) * 2,`n                std::numeric_limits<int32>::min(), std::numeric_limits<int32>::max()));`n"
Edit-Core $file $anchor (@'
        if (HasAura(84866))
        {
            AdvertisedBenefit = int32(std::clamp<int64>(int64(AdvertisedBenefit) * 2,
                std::numeric_limits<int32>::min(), std::numeric_limits<int32>::max()));
            // Wildcard (patch 55, Hero path bonus): +5% spell power for a Hero, after the doubling (2.1x in all).
            if (getClass() == CLASS_HERO)
                AdvertisedBenefit = int32(std::clamp<int64>(int64(AdvertisedBenefit) * 105 / 100,
                    std::numeric_limits<int32>::min(), std::numeric_limits<int32>::max()));
        }

'@.TrimEnd("`n") + "`n") 'the Path of Intelligence doubling in Unit::SpellBaseHealingBonusDone'

$anchor = "        DoneTotalMod *= GetTotalAuraMultiplier(SPELL_AURA_MOD_HEALING_DONE_PERCENT);`n"
Edit-Core $file $anchor "        DoneTotalMod *= GetTotalAuraMultiplier(SPELL_AURA_MOD_HEALING_DONE_PERCENT) * WcmeHeroHealingDoneFactor(this); // Wildcard (patch 55): Path of Healing`n" 'the healing done percent in Unit::SpellPctHealingModsDone'

$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$anchor = "            damage = int32(float(damage) * caster->GetTotalAuraMultiplier(SPELL_AURA_MOD_HEALING_DONE_PERCENT));`n"
Edit-Core $file $anchor "            damage = int32(float(damage) * caster->GetTotalAuraMultiplier(SPELL_AURA_MOD_HEALING_DONE_PERCENT) *`n                WcmeHeroHealingDoneFactor(caster)); // Wildcard (patch 55): Path of Healing`n" 'the healing done percent in the periodic heal tick'
$anchor = "                return (aurEff->GetMiscValue() == i || aurEff->GetMiscValue() == -1);`n            });`n"
Edit-Core $file $anchor ($anchor + "            amount *= WcmeHeroPathStatFactor(target, uint8(i)); // Wildcard (patch 55): Hero path bonus`n") 'the stat percent product in AuraEffect::HandleModTotalPercentStat'

$file = 'core/src/server/game/Spells/SpellEffects.cpp'
$anchor = "                tickheal = int32(float(tickheal) * auraCaster->GetTotalAuraMultiplier(SPELL_AURA_MOD_HEALING_DONE_PERCENT));`n"
Edit-Core $file $anchor "                tickheal = int32(float(tickheal) * auraCaster->GetTotalAuraMultiplier(SPELL_AURA_MOD_HEALING_DONE_PERCENT) *`n                    WcmeHeroHealingDoneFactor(auraCaster)); // Wildcard (patch 55): Path of Healing`n" 'the healing done percent in Swiftmend'

# Attack power by path, and a fresh count when the path changes (the path spells are dummy auras, so learning or
# forgetting one updates nothing by itself).
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Hero stat paths (patch 55). A Hero (class 10) matches no class in Player::UpdateAttackPowerAndDamage, so its
// melee base stays whatever the Before hook sets, and its ranged base is the default Agility - 10, set after the hook
// (so the ranged base is replaced in the After hook). Path of Strength uses the Warrior formulas, Path of Agility the
// Rogue melee and Hunter ranged ones. Path of Duality's attack power comes from the core's own helpers (820056/820057),
// and Path of Intelligence and Path of Healing keep the caster-like base. Bots hold paths too; every hook returns on the
// class test first.
// Starter Duality: every new Hero learns Path of Duality (129243) from the starting kit while its stored path stays 0, so
// picking another path later left both spells (the core removes only the stored path's spell), and Duality's attack
// power, spell power and crits stacked on the chosen path. A chosen path now wins: when a Hero holds Strength,
// Agility, Intelligence or Healing and its active specialization's stored path is not Duality (18149), 129243 is
// removed, as the core's own path swap removes the old path. Checked when a path is learned (a choice, an archetype
// build or a specialization swap) and at login (characters that already hold both). Heroes who chose Duality, and
// Heroes who have not chosen (no other path), keep it; a Hero left with no path while its active specialization has
// none stored (at once on a swap from a Strength, Agility, Intelligence or Healing specialization;
// at the next login after a swap from a Duality specialization or a prestige) gets the starter
// Duality back, as a new Hero has it. Removing 129243 also removes
// its attack power helpers (820056/820057, by its aura script) and its weapon bonus spells (the core's forget hook).
class wcme_hero_stat_paths : public PlayerScript
{
public:
    wcme_hero_stat_paths() : PlayerScript("wcme_hero_stat_paths", { PLAYERHOOK_ON_BEFORE_UPDATE_ATTACK_POWER_AND_DAMAGE,
        PLAYERHOOK_ON_AFTER_UPDATE_ATTACK_POWER_AND_DAMAGE, PLAYERHOOK_ON_LEARN_SPELL, PLAYERHOOK_ON_FORGOT_SPELL,
        PLAYERHOOK_ON_LOGIN }) { }

    static constexpr uint32 STRENGTH_PATH = 84864;
    static constexpr uint32 AGILITY_PATH = 84865;
    static constexpr uint32 INTELLECT_PATH = 84866;
    static constexpr uint32 HEALING_PATH = 84867;
    static constexpr uint32 DUALITY_PATH = 129243;
    static constexpr uint32 DUALITY_ENTRY = 18149;  // PRIMARY_STAT_PATHS: Path of Duality's stored value

    void OnPlayerBeforeUpdateAttackPowerAndDamage(Player* player, float& level, float& val2, bool ranged) override
    {
        if (ranged || !player || player->getClass() != CLASS_HERO)
            return;
        if (player->HasAura(STRENGTH_PATH))
            val2 = std::max(0.0f, level * 3.0f + player->GetStat(STAT_STRENGTH) * 2.0f - 20.0f);
        else if (player->HasAura(AGILITY_PATH))
            val2 = std::max(0.0f, level * 2.0f + player->GetStat(STAT_STRENGTH) + player->GetStat(STAT_AGILITY) - 20.0f);
    }

    void OnPlayerAfterUpdateAttackPowerAndDamage(Player* player, float& level, float& baseAttackPower, float& /*attackPowerMod*/,
        float& /*attackPowerMultiplier*/, bool ranged) override
    {
        if (!ranged || !player || player->getClass() != CLASS_HERO)
            return;
        float base = 0.0f;
        if (player->HasAura(STRENGTH_PATH))
            base = level + player->GetStat(STAT_AGILITY) - 10.0f;
        else if (player->HasAura(AGILITY_PATH))
            base = level * 2.0f + player->GetStat(STAT_AGILITY) - 10.0f;
        else
            return;
        baseAttackPower = std::max(0.0f, base) * player->GetPctModifierValue(UNIT_MOD_ATTACK_POWER_RANGED, BASE_PCT);
    }

    void OnPlayerLearnSpell(Player* player, uint32 spellId) override
    {
        if (!player || player->getClass() != CLASS_HERO || !IsPath(spellId))
            return;
        if (spellId != DUALITY_PATH)
            DropStarterDuality(player);
        Refresh(player);
    }

    void OnPlayerForgotSpell(Player* player, uint32 spellId) override
    {
        if (!player || player->getClass() != CLASS_HERO || !IsPath(spellId))
            return;
        // A swap to a specialization with no stored path leaves the Hero with none: the starter Duality comes back. Not
        // when Duality itself is being forgotten: re-learning it inside its own forget hook would be undone by the core's
        // "removed" packet that follows; the login check gives it back instead.
        if (spellId != DUALITY_PATH)
            RestoreStarterDuality(player);
        Refresh(player);
    }

    // Login: a Hero that holds both loses the starter Duality; one left with no path and none stored (after a prestige,
    // which forgets the path) gets it back.
    void OnPlayerLogin(Player* player) override
    {
        if (!player || player->getClass() != CLASS_HERO)
            return;
        DropStarterDuality(player);
        RestoreStarterDuality(player);
        Refresh(player);  // the path bonus (stat percents are not saved)
    }

private:
    static bool IsPath(uint32 spellId)
    {
        return spellId == STRENGTH_PATH || spellId == AGILITY_PATH || spellId == INTELLECT_PATH || spellId == HEALING_PATH ||
            spellId == DUALITY_PATH;
    }

    static bool HoldsOtherPath(Player const* player)
    {
        return player->HasSpell(STRENGTH_PATH) || player->HasSpell(AGILITY_PATH) || player->HasSpell(INTELLECT_PATH) ||
            player->HasSpell(HEALING_PATH);
    }

    // The stored path is read for the active specialization, as the core's own path swap does.
    static void DropStarterDuality(Player* player)
    {
        if (player->HasSpell(DUALITY_PATH) && HoldsOtherPath(player) && AscensionWildcard::PrimaryStat(player) != DUALITY_ENTRY)
            player->removeSpell(DUALITY_PATH, SPEC_MASK_ALL, false);
    }

    static void RestoreStarterDuality(Player* player)
    {
        if (!player->HasSpell(DUALITY_PATH) && !HoldsOtherPath(player) && !AscensionWildcard::PrimaryStat(player) &&
            AscensionWildcard::IsWildcardHero(player))  // the Heroes the starting kit is for
            player->learnSpell(DUALITY_PATH);
    }

    static void Refresh(Player* player)
    {
        WcmeHeroRefreshPathStats(player);  // the path bonus, first: the stats feed the rest
        player->UpdateAttackPowerAndDamage(false);
        player->UpdateAttackPowerAndDamage(true);
        player->UpdateRating(CR_PARRY);
        player->UpdateAllCritPercentages();
        player->UpdateAllSpellCritChances();
        player->UpdateSpellDamageAndHealingBonus();
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_hero_stat_paths();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, batch 02 (4 Dec 2026; docs/audits/ability-ledger.csv rows 37242, 42436, 137864 and 138314): Taste of
# Success's damage bonus, Tracking Mastery, Wind Gate and its Evacuate, Build: Spider Bomb, Xorothian Sigil's party
# cast. The data half and the list of every fix is in sql/enchants/228-wave2-02-ability-data.sql;
# sql/enchants/229-wave2-02-scripts.sql binds the spell scripts; the player hooks need no rows. Each part's comment
# says which tooltip clause it adds.
Write-Host "Patch: fix wave 2 batch 02 (Taste of Success damage, Tracking Mastery, Wind Gate and Evacuate, Build: Spider Bomb, Xorothian Sigil)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
if (-not $text.Contains("struct npc_wcme_spider_bomb ")) { throw "Patch 55's Spider Bomb Factory section did not run: npc_wcme_spider_bomb is missing" }
$class = @'
// Wildcard: fix wave 2, batch 02 (4 Dec 2026). sql/enchants/229-wave2-02-scripts.sql binds the spell scripts; the
// player hooks need no rows.
#include "DynamicObject.h"
#include "MotionMaster.h"
#include "MovementTypedefs.h"
#include "Player.h"
#include "PlayerScript.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include <array>
#include <utility>

namespace WcmeW2b02
{
constexpr uint32 TASTE_OF_SUCCESS = 282170;
constexpr uint32 WIND_GATE = 280125;
constexpr uint32 WIND_GATE_EVACUATE = 280126;
constexpr uint32 WIND_GATE_PULL = 280127;     // its jump speed (misc value) and range
constexpr uint32 TRACKING_MASTERY = 801494;
constexpr uint32 SPIDER_BOMB = 289204;        // the bomb of the Spider Bomb Factory section (npc_wcme_spider_bomb)
constexpr uint32 XOROTHIAN_SIGIL_BUFF = 302555; // the class sigil buff; the core removes it by this id after a deflect

// The stock Track spells and the level each needs (their own base level in our client data).
constexpr std::array<std::pair<uint32, uint8>, 8> TRACKS = {{ {1494, 1}, {19883, 10}, {19884, 18}, {19885, 24},
    {19880, 26}, {19878, 32}, {19882, 40}, {19879, 50} }};

// Wind Gate's tooltip lets its owner cast Wind Gate: Evacuate, which no pool card teaches: whoever knows Wind Gate
// learns Evacuate. Only adds: a player who later loses Wind Gate keeps Evacuate, which then has no gate to work with
// (removing saved spells by rule is a hard stop). The core's own Wind Gate (504401) is the Stormbringer class's.
void TeachEvacuate(Player* player)
{
    if (player->HasSpell(WIND_GATE) && !player->HasSpell(WIND_GATE_EVACUATE))
        player->learnSpell(WIND_GATE_EVACUATE);
}

// Tracking Mastery: CoA's draft-mode wording of its tooltip (the one that fits Wildcard's draft) teaches every listed
// Track spell when the player reaches its level. Its other wording (gained from any Track spell, unlocks at class
// points) belongs to CoA's class-point system, which Wildcard does not use.
void GrantTracks(Player* player)
{
    if (!player->HasSpell(TRACKING_MASTERY))
        return;
    uint8 const level = player->GetLevel();
    for (auto const& [spell, required] : TRACKS)
        if (level >= required && !player->HasSpell(spell))
            player->learnSpell(spell);
}
}

// Taste of Success (282170): Victory Rush deals 30% more damage to monsters and 10% more to players. The talent's own
// modifier uses a type our core does not have (it was ignored). Bound to the three Victory Rush copies; runs on hit,
// after the core's own Victory Rush script has added its spell power part.
class spell_wcme_taste_of_success : public SpellScript
{
    PrepareSpellScript(spell_wcme_taste_of_success);

    void HandleHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || GetHitDamage() <= 0 || !caster->HasAura(WcmeW2b02::TASTE_OF_SUCCESS))
            return;
        bool const player = target->GetCharmerOrOwnerPlayerOrPlayerItself() != nullptr;
        SetHitDamage(int32(GetHitDamage() * (player ? 1.10f : 1.30f)));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_taste_of_success::HandleHit);
    }
};

// Wind Gate (280125): the gate is the spell's own ground effect (its summon of a creature no data holds is removed in
// file 228). One gate per player: a new cast takes the old one away.
class spell_wcme_wind_gate : public SpellScript
{
    PrepareSpellScript(spell_wcme_wind_gate);

    void RemoveOldGate()
    {
        if (Unit* caster = GetCaster())
            while (caster->RemoveDynObject(WcmeW2b02::WIND_GATE)) { }
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_wind_gate::RemoveOldGate);
    }
};

// Wind Gate: Evacuate (280126): pulls a party or raid member (not yourself) to your gate, the way the pull spell
// 280127 would from the gate's spot (the same jump speed and range, measured from the gate, in its line of sight).
// The cast fails with no gate or a target out of its reach.
class spell_wcme_wind_gate_evacuate : public SpellScript
{
    PrepareSpellScript(spell_wcme_wind_gate_evacuate);

    static DynamicObject* Gate(Unit* caster, Unit* target)
    {
        SpellInfo const* pull = sSpellMgr->GetSpellInfo(WcmeW2b02::WIND_GATE_PULL);
        if (!caster || !target || target == caster || !pull || !target->IsAlive() || !target->IsInWorld() ||
            target->IsInFlight() || target->GetVehicle() || target->GetTransport() || !target->IsInRaidWith(caster))
            return nullptr;
        if (Player* ally = target->ToPlayer(); ally && ally->IsBeingTeleported())
            return nullptr;
        DynamicObject* gate = caster->GetDynObject(WcmeW2b02::WIND_GATE);
        if (!gate || !gate->IsInWorld() || gate->GetMap() != target->GetMap() || !gate->IsWithinLOSInMap(target) ||
            !gate->IsWithinDistInMap(target, pull->GetMaxRange(true)))
            return nullptr;
        return gate;
    }

    SpellCastResult CheckGate()
    {
        return Gate(GetCaster(), GetExplTargetUnit()) ? SPELL_CAST_OK : SPELL_FAILED_BAD_TARGETS;
    }

    void Pull(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* target = GetHitUnit();
        DynamicObject* gate = Gate(GetCaster(), target);
        SpellInfo const* pull = sSpellMgr->GetSpellInfo(WcmeW2b02::WIND_GATE_PULL);
        if (!gate || !pull)
            return;
        int32 const speed = pull->Effects[EFFECT_0].MiscValue;
        float const speedXY = speed > 0 ? speed * 0.1f : 30.0f;
        float const speedZ = target->GetDistance(gate) / speedXY * 0.5f * Movement::gravity;
        target->GetMotionMaster()->MoveJump(gate->GetPositionX(), gate->GetPositionY(), gate->GetPositionZ() + 1.0f,
            speedXY, speedZ);
        if (Player* ally = target->ToPlayer())
            sScriptMgr->AnticheatSetUnderACKmount(ally);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_wind_gate_evacuate::CheckGate);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_wind_gate_evacuate::Pull, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// Xorothian Sigil (280380): effect 0 is a dummy on each party member within 20 yd (file 228); each one gets the class
// sigil buff, cast by the caster on that ally, as the core does for the Knight of Xoroth copy (801061). A trigger
// effect would not do: the buff targets its own caster, so it would land on the caster only.
class spell_wcme_xorothian_sigil : public SpellScript
{
    PrepareSpellScript(spell_wcme_xorothian_sigil);

    void Sigil(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* ally = GetHitUnit();
        if (!caster || !ally)
            return;
        caster->CastSpell(ally, WcmeW2b02::XOROTHIAN_SIGIL_BUFF, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_xorothian_sigil::Sigil, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// Build: Spider Bomb (289180, 289300-289302): sends a Spider Bomb at your target, which runs to it and detonates. The
// spell's effect only named Ascension's code. The bomb is the Spider Bomb Factory section's (creature 289204, made in
// file 154), whose explosion uses this tooltip's own formula (base + 28.85% of attack power + 15% of Fire spell power).
class spell_wcme_build_spider_bomb : public SpellScript
{
    PrepareSpellScript(spell_wcme_build_spider_bomb);

    void Build(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Unit* target = GetExplTargetUnit();
        if (!player || !target || !player->IsValidAttackTarget(target))
            return;
        Position position = player->GetPosition();
        player->MovePositionToFirstCollision(position, 1.5f, 0.0f);
        if (TempSummon* bomb = player->SummonCreature(WcmeW2b02::SPIDER_BOMB, position, TEMPSUMMON_TIMED_DESPAWN, 15000))
            if (bomb->AI())
            {
                if (int32 const base = RankBase(player); base > 0)
                    bomb->AI()->SetData(2, uint32(base));
                bomb->AI()->SetGUID(target->GetGUID(), 1);
            }
    }

    // Each rank's tooltip names its own explosion spell's base (60, 120, 220, 400), not the CoA explosion's 29.
    int32 RankBase(Player* player)
    {
        uint32 explosion = 0;
        switch (GetSpellInfo()->Id)
        {
            case 289180: explosion = 289181; break;
            case 289300: explosion = 289306; break;
            case 289301: explosion = 289307; break;
            case 289302: explosion = 289308; break;
            default: return 0;
        }
        SpellInfo const* info = sSpellMgr->GetSpellInfo(explosion);
        return info ? info->Effects[EFFECT_0].CalcValue(player) : 0;
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_wcme_build_spider_bomb::Build, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// Wind Gate teaches Evacuate, and Tracking Mastery hands out the Track spells. Login, level-up and learning a spell
// only: nothing on the world tick. Both only add spells.
class wcme_w2b02_player_hooks : public PlayerScript
{
public:
    wcme_w2b02_player_hooks() : PlayerScript("wcme_w2b02_player_hooks", { PLAYERHOOK_ON_LOGIN,
        PLAYERHOOK_ON_LEVEL_CHANGED, PLAYERHOOK_ON_LEARN_SPELL }) { }

    void OnPlayerLogin(Player* player) override
    {
        WcmeW2b02::TeachEvacuate(player);
        WcmeW2b02::GrantTracks(player);
    }

    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        WcmeW2b02::GrantTracks(player);
    }

    void OnPlayerLearnSpell(Player* player, uint32 spellId) override
    {
        if (spellId == WcmeW2b02::WIND_GATE)
            WcmeW2b02::TeachEvacuate(player);
        else if (spellId == WcmeW2b02::TRACKING_MASTERY)
            WcmeW2b02::GrantTracks(player);
    }

};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_taste_of_success);`n    RegisterSpellScript(spell_wcme_wind_gate);`n    RegisterSpellScript(spell_wcme_wind_gate_evacuate);`n    RegisterSpellScript(spell_wcme_build_spider_bomb);`n    RegisterSpellScript(spell_wcme_xorothian_sigil);`n    new wcme_w2b02_player_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, batch 01 (4 Dec 2026; docs/audits/ability-ledger.csv): General talents that did nothing. James:
# broken to working, ballpark balance, every clause of the tooltip. sql/enchants/225-wave2-01-data.sql gives the
# procs their rows and sql/enchants/226-wave2-01-scripts.sql binds the scripts; the hook class needs no rows.
# - Madness of the Old Gods (272960): every Tentacle of the Old Gods summon (every summon spell of that name: the
#   General talent's, the enchants', the CoA Void Herald's) gives Madness of the Old Gods (272952, +5% damage).
# - Electrified Grasp (273059, CoA 1571514): Stormbringer's Lightning Blast (273057, CoA 1571492) lays its slowing
#   ground (273060 / 1571494) only for a holder of Electrified Grasp. It slowed for everyone before; the Stormbringer
#   tooltips make the slow depend on Electrified Grasp.
# - Goldrinn's Guile (275743, CoA 1575540): finishing moves have the talent's chance per combo point (5%, 20% in a
#   Worgen Form; the data's per-combo-point values) to give the buff (275755 / CoA 1575542). Vampiric Touch cast
#   with the General buff deals its 75% more (the data gives it to Mind Blast only).
# - Goremaw's Bite (277924): damaging Rogue finishers have 3% per combo point to give Goremaw's Bite (277923). The
#   next damaging Rogue finisher uses it up: the Shadow lash (277925, its data's proc) and the 5 combo points
#   (277926) on the target a tenth of a second later, after the finisher has spent its own. The data's helper for
#   those points (277927) puts them on the player, so it is not used.
# - Swashbuckling Duelist (276668, 276667, CoA 1577694 and 1577714): Sinister Strike while Swashbuckling (one
#   one-handed weapon, empty off hand, not shapeshifted) gives Swashbuckling Duelist (997054 / CoA 1577715); the
#   next Mongoose Bite while Swashbuckling uses it up and fires its data's Pirate's Flurry.
# - I Have The High Ground (281319, CoA 1579560), Duck Hunting (281358, CoA 1579726) and Spectre (281505, CoA
#   1580157): the talents' own percentages, each stacking with the Mystic Enchant of the same name (James: all-damage
#   talents stack). The "additional strike" of the first two is added to the hit itself (same total).
Write-Host "Patch: fix wave 2 batch 01 (Madness of the Old Gods, Electrified Grasp, Goldrinn's Guile, Goremaw's Bite, Swashbuckling Duelist, High Ground, Duck Hunting, Spectre)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, batch 01 (4 Dec 2026). sql/enchants/226-wave2-01-scripts.sql binds the scripts and
// 225-wave2-01-data.sql gives the procs their rows; the hook class needs no rows.
namespace WcmeW2b01
{
static bool Named(SpellInfo const* spell, char const* name)
{
    return spell && spell->SpellName[0] && std::strcmp(spell->SpellName[0], name) == 0;
}

// One one-handed weapon, an empty off-hand slot, not shapeshifted: as WcmeSwashbuckling in WcmeEnchantScripts.cpp.
static bool Swashbuckling(Unit const* unit)
{
    Player const* player = unit ? unit->ToPlayer() : nullptr;
    if (!player || player->GetShapeshiftForm() != FORM_NONE)
        return false;
    Item const* main = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
    uint32 const type = main ? main->GetTemplate()->InventoryType : 0;
    return (type == INVTYPE_WEAPON || type == INVTYPE_WEAPONMAINHAND) &&
        !player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
}

// A Rogue finishing move that deals damage, directly or over time.
static bool DamagingRogueFinisher(SpellInfo const* spell)
{
    if (!spell || spell->SpellFamilyName != SPELLFAMILY_ROGUE || !spell->NeedsComboPoints())
        return false;
    for (SpellEffectInfo const& effect : spell->Effects)
        if (effect.Effect == SPELL_EFFECT_SCHOOL_DAMAGE || effect.Effect == SPELL_EFFECT_WEAPON_DAMAGE ||
            effect.Effect == SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL || effect.Effect == SPELL_EFFECT_WEAPON_PERCENT_DAMAGE ||
            effect.Effect == SPELL_EFFECT_NORMALIZED_WEAPON_DMG || effect.ApplyAuraName == SPELL_AURA_PERIODIC_DAMAGE)
            return true;
    return false;
}

// Any spell named Worgen Form that changes the player's shape (the General ability and its copies).
static bool InWorgenForm(Unit const* unit)
{
    for (AuraEffect const* effect : unit->GetAuraEffectsByType(SPELL_AURA_MOD_SHAPESHIFT))
        if (Named(effect->GetSpellInfo(), "Worgen Form"))
            return true;
    return false;
}

static int32 AmountOf(Unit const* unit, uint32 spellId)
{
    AuraEffect const* effect = unit->GetAuraEffect(spellId, EFFECT_0);
    return effect ? effect->GetAmount() : 0;
}
}

// Madness of the Old Gods (272960): summoning a Tentacle of the Old Gods gives 272952. Bound to every summon spell of
// a Tentacle (sql 226); the core's Whispers of the Old Gods rule may give the same buff, which only refreshes it.
class spell_wcme_madness_old_gods_summon : public SpellScript
{
    PrepareSpellScript(spell_wcme_madness_old_gods_summon);

    void HandleAfterCast()
    {
        if (Unit* caster = GetCaster())
            if (caster->HasAura(272960))
                caster->CastSpell(caster, 272952, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_madness_old_gods_summon::HandleAfterCast);
    }
};

// Electrified Grasp (273059, CoA 1571514): Lightning Blast's third effect (the slowing ground) needs it.
class spell_wcme_electrified_grasp_gate : public SpellScript
{
    PrepareSpellScript(spell_wcme_electrified_grasp_gate);

    void Gate(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        if (!caster || !(caster->HasAura(273059) || caster->HasAura(1571514)))
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_electrified_grasp_gate::Gate, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_electrified_grasp_gate::Gate, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// Goldrinn's Guile talent (275743, CoA 1575540): a finishing move rolls the first effect's chance per combo point
// (the second effect's in a Worgen Form) and gives the buff. Proc row: cast phase, while the points are still held.
class spell_wcme_goldrinns_guile_talent : public AuraScript
{
    PrepareAuraScript(spell_wcme_goldrinns_guile_talent);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* actor = eventInfo.GetActor();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!actor || !spell || !spell->NeedsComboPoints())
            return false;
        uint8 const points = actor->GetComboPoints();
        if (!points)
            return false;
        SpellEffIndex const index = WcmeW2b01::InWorgenForm(actor) ? EFFECT_1 : EFFECT_0;
        return roll_chance_f(GetSpellInfo()->Effects[index].PointsPerComboPoint * points);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), GetId() == 1575540 ? 1575542 : 275755, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_goldrinns_guile_talent::CheckProc);
        OnProc += AuraProcFn(spell_wcme_goldrinns_guile_talent::HandleProc);
    }
};

// Goldrinn's Guile buff (275755): its data's proc (2 combo points and 40 energy, 275754) runs as normal; a Vampiric
// Touch it empowers also deals the third effect's 75% more, which the data gives to Mind Blast only. The proc row is
// on the hit, after Vampiric Touch's aura is on the target.
class spell_wcme_goldrinns_guile_buff : public AuraScript
{
    PrepareAuraScript(spell_wcme_goldrinns_guile_buff);

    void HandleProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* actor = eventInfo.GetActor();
        Unit* target = eventInfo.GetActionTarget();
        if (!spell || !actor || !target || spell->SpellFamilyName != SPELLFAMILY_PRIEST ||
            !WcmeW2b01::Named(spell, "Vampiric Touch"))
            return;
        Aura* touch = target->GetAura(spell->Id, actor->GetGUID());
        if (!touch)
            return;
        int32 const bonus = GetSpellInfo()->Effects[EFFECT_2].CalcValue();
        for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
            if (AuraEffect* effect = touch->GetEffect(i))
                if (effect->GetAuraType() == SPELL_AURA_PERIODIC_DAMAGE)
                    effect->ChangeAmount(effect->GetAmount() * (100 + bonus) / 100);
    }

    void Register() override
    {
        OnProc += AuraProcFn(spell_wcme_goldrinns_guile_buff::HandleProc);
    }
};

// Goremaw's Bite talent (277924): a damaging Rogue finisher rolls 3% per combo point (the first effect's per-point
// value) and gives 277923. Proc row: hit phase, where the points are still held and the new buff cannot be used up
// by the finisher that gave it.
class spell_wcme_goremaws_bite_talent : public AuraScript
{
    PrepareAuraScript(spell_wcme_goremaws_bite_talent);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* actor = eventInfo.GetActor();
        if (!actor || !WcmeW2b01::DamagingRogueFinisher(eventInfo.GetSpellInfo()))
            return false;
        uint8 const points = actor->GetComboPoints();
        return points && roll_chance_f(GetSpellInfo()->Effects[EFFECT_0].PointsPerComboPoint * points);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), 277923, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_goremaws_bite_talent::CheckProc);
        OnProc += AuraProcFn(spell_wcme_goremaws_bite_talent::HandleProc);
    }
};

// Goremaw's Bite buff (277923): used up (one charge, sql 225) by the next damaging Rogue finisher. The first effect's
// data proc casts the Shadow lash; the combo points (277926's amount) go on the target 100 ms later, once the
// finisher has spent its own.
class spell_wcme_goremaws_bite_buff : public AuraScript
{
    PrepareAuraScript(spell_wcme_goremaws_bite_buff);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return eventInfo.GetActionTarget() && WcmeW2b01::DamagingRogueFinisher(eventInfo.GetSpellInfo());
    }

    void HandlePoints(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* actor = eventInfo.GetActor();
        Unit* target = eventInfo.GetActionTarget();
        SpellInfo const* gain = sSpellMgr->GetSpellInfo(277926);
        if (!actor || !target || !gain)
            return;
        int8 const points = int8(gain->Effects[EFFECT_0].CalcValue());
        ObjectGuid const guid = target->GetGUID();
        actor->m_Events.AddEventAtOffset([actor, guid, points]()
        {
            if (Unit* victim = ObjectAccessor::GetUnit(*actor, guid))
                if (victim->IsAlive())
                    actor->AddComboPoints(victim, points);
        }, 100ms);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_goremaws_bite_buff::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_goremaws_bite_buff::HandlePoints, EFFECT_1, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Swashbuckling Duelist talents (276668 and 276667; CoA 1577694 and 1577714): Sinister Strike while Swashbuckling
// gives the buff (997054; CoA 1577715).
class spell_wcme_swashbuckling_duelist : public AuraScript
{
    PrepareAuraScript(spell_wcme_swashbuckling_duelist);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return WcmeW2b01::Named(eventInfo.GetSpellInfo(), "Sinister Strike") && WcmeW2b01::Swashbuckling(eventInfo.GetActor());
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        uint32 const buff = (GetId() == 1577694 || GetId() == 1577714) ? 1577715 : 997054;
        GetTarget()->CastSpell(GetTarget(), buff, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_swashbuckling_duelist::CheckProc);
        OnProc += AuraProcFn(spell_wcme_swashbuckling_duelist::HandleProc);
    }
};

// Swashbuckling Duelist buff (997054, CoA 1577715): the next Mongoose Bite while Swashbuckling uses it up (one charge,
// sql 225); its data's proc fires Pirate's Flurry.
class spell_wcme_swashbuckling_duelist_buff : public AuraScript
{
    PrepareAuraScript(spell_wcme_swashbuckling_duelist_buff);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return WcmeW2b01::Named(eventInfo.GetSpellInfo(), "Mongoose Bite") && WcmeW2b01::Swashbuckling(eventInfo.GetActor());
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_swashbuckling_duelist_buff::CheckProc);
    }
};

// I Have The High Ground (281319, CoA 1579560): more damage on direct hits (abilities and auto attacks) while more
// than 5 yards above the target. Duck Hunting (281358, CoA 1579726): more damage from abilities and Auto Shot on a
// target more than 5 yards above you, and such a hit removes the target's Slow Fall. Spectre (281505, CoA 1580157):
// more periodic damage while stealthed. Each uses its own aura's amount and stacks with the Mystic Enchant of the
// same name. Players only; every check after that is a lookup by spell id.
class wcme_wave2_b01_hooks : public UnitScript
{
public:
    wcme_wave2_b01_hooks() : UnitScript("wcme_wave2_b01_hooks", true, { UNITHOOK_MODIFY_MELEE_DAMAGE,
        UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    static int32 HighGroundPct(Unit const* target, Unit const* attacker)
    {
        if (attacker->GetPositionZ() <= target->GetPositionZ() + 5.0f)
            return 0;
        return WcmeW2b01::AmountOf(attacker, 281319) + WcmeW2b01::AmountOf(attacker, 1579560);
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        if (!target || !attacker || !damage || target == attacker || !attacker->IsPlayer())
            return;
        if (int32 const pct = HighGroundPct(target, attacker))
            damage = uint32(std::min<int64>(UINT32_MAX, int64(damage) * (100 + pct) / 100));
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* /*spellInfo*/) override
    {
        if (!target || !attacker || damage <= 0 || target == attacker || !attacker->IsPlayer())
            return;
        int32 pct = HighGroundPct(target, attacker);
        if (target->GetPositionZ() > attacker->GetPositionZ() + 5.0f)
        {
            int32 const duck = WcmeW2b01::AmountOf(attacker, 281358) + WcmeW2b01::AmountOf(attacker, 1579726);
            if (duck)
            {
                pct += duck;
                if (target->HasAuraType(SPELL_AURA_FEATHER_FALL))
                {
                    ObjectGuid const guid = target->GetGUID();
                    attacker->m_Events.AddEventAtOffset([attacker, guid]()
                    {
                        if (Unit* victim = ObjectAccessor::GetUnit(*attacker, guid))
                        {
                            // Slow Fall and other cast feather falls only: a passive one (an item or racial) would
                            // stay gone until relog (patch review, 4 Dec).
                            std::vector<uint32> spells;
                            for (AuraEffect const* eff : victim->GetAuraEffectsByType(SPELL_AURA_FEATHER_FALL))
                                if (!eff->GetSpellInfo()->IsPassive())
                                    spells.push_back(eff->GetId());
                            for (uint32 id : spells)
                                victim->RemoveAurasDueToSpell(id);
                        }
                    }, 1ms);
                }
            }
        }
        if (pct)
            damage = int32(std::min<int64>(INT32_MAX, int64(damage) * (100 + pct) / 100));
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!target || !attacker || !damage || target == attacker || !attacker->IsPlayer() || !attacker->HasStealthAura())
            return;
        // The core calls this hook for heal-over-time ticks too: Spectre is damage only.
        if (spellInfo && (spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) || spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH)))
            return;
        if (int32 const pct = WcmeW2b01::AmountOf(attacker, 281505) + WcmeW2b01::AmountOf(attacker, 1580157))
            damage = uint32(std::min<int64>(UINT32_MAX, int64(damage) * (100 + pct) / 100));
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_madness_old_gods_summon);`n    RegisterSpellScript(spell_wcme_electrified_grasp_gate);`n    RegisterSpellScript(spell_wcme_goldrinns_guile_talent);`n    RegisterSpellScript(spell_wcme_goldrinns_guile_buff);`n    RegisterSpellScript(spell_wcme_goremaws_bite_talent);`n    RegisterSpellScript(spell_wcme_goremaws_bite_buff);`n    RegisterSpellScript(spell_wcme_swashbuckling_duelist);`n    RegisterSpellScript(spell_wcme_swashbuckling_duelist_buff);`n    new wcme_wave2_b01_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 03 (6 Dec 2026; docs/audits/ability-ledger.csv): the parts of four entries that data batch 03
# (sql/enchants/239-241) could not reach. sql/enchants/242-wave2-code-03-scripts.sql binds the scripts; the hook class
# needs no rows.
# - Twilight Eruption (998840): its data and its helper's (998843) stay as shipped (James, 7 Dec). Mind Blast or Haunt
#   damage (the core's rule) cuts Lava Burst's cooldown (998844) instead of casting the helper; a script on Lava Burst
#   extends every rank and copy of your own Vampiric Touch and Unstable Affliction on the target by the helper's second
#   value (1 sec).
# - Felblade (276067; CoA 984168 and its ranks, 1576328): casting any Chaos Bolt or Fel Cleave finishes the cooldown of
#   every Felblade copy you have (James, 6 Dec: the CoA copy's own 4 sec design may be overridden).
# - Sharpened Blade (272359; the enchant's 1570440, CoA Deadly Bite's 983798): the next Savage Blade deals the buff's
#   percentages more per stack, one against monsters and one against players or their pets (modifier kinds the core
#   ignores), and uses it up. The enchant's buff uses the General talent's monster number, which its tooltip names (its
#   own data says 40%), and its own player number; CoA Deadly Bite's keeps its own 40%, which its tooltip names. Holding
#   two, the larger one counts.
# - Demonic Influence (272728; the Mystic Enchant's 1570974): each time it gives the pet its buff (only in Metamorphosis,
#   the rules in 239 and 242), your other demons (summoned demons and Wild Imps) get the same buff.
Write-Host "Patch: fix wave 2 code batch 03 (Twilight Eruption, Felblade, Sharpened Blade, Demonic Influence)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 03 (6 Dec 2026). sql/enchants/242-wave2-code-03-scripts.sql binds the scripts; the
// hook class needs no rows.
namespace WcmeW2c03
{
static bool Named(SpellInfo const* spell, char const* name)
{
    return spell && spell->SpellName[0] && std::strcmp(spell->SpellName[0], name) == 0;
}

static constexpr std::array<uint32, 7> Felblades = { 276067, 984168, 984187, 984188, 984189, 984190, 1576328 };
static constexpr std::array<uint32, 3> SharpenedBlades = { 272359, 983798, 1570440 };
static constexpr uint32 GeneralSharpenedBlade = 272359;
static constexpr uint32 EnchantSharpenedBlade = 1570440;
static constexpr int32 SpellModDamageVsMonsters = 38;
static constexpr int32 SpellModDamageVsPlayers = 36;
static constexpr uint32 TwilightEruption = 998840;
static constexpr uint32 TwilightEruptionHelper = 998843;
static constexpr uint32 TwilightEruptionCooldownCut = 998844;
}

// Twilight Eruption (998840), whose own data and its helper 998843's stay as shipped. Bound next to the core's rule
// script, whose Mind Blast and Haunt rule decides whether the effect procs: the proc cuts Lava Burst's cooldown (998844)
// in place of the helper the data names, which would set the target's Vampiric Touch to one second.
class spell_wcme_twilight_eruption_cut : public AuraScript
{
    PrepareAuraScript(spell_wcme_twilight_eruption_cut);

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        if (owner)
            owner->CastSpell(owner, WcmeW2c03::TwilightEruptionCooldownCut, true, nullptr, aurEff);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_twilight_eruption_cut::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Lava Burst (every rank a player can learn): when its caster has Twilight Eruption and it deals damage, the caster's
// own Vampiric Touch and Unstable Affliction (any rank or copy that deals damage over time) on the target last longer by
// the helper 998843's second value (1 sec).
class spell_wcme_twilight_eruption_extend : public SpellScript
{
    PrepareSpellScript(spell_wcme_twilight_eruption_extend);

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        SpellInfo const* helper = sSpellMgr->GetSpellInfo(WcmeW2c03::TwilightEruptionHelper);
        if (!caster || !target || !helper || GetHitDamage() <= 0 || !caster->HasAura(WcmeW2c03::TwilightEruption))
            return;
        int32 const ms = helper->Effects[EFFECT_1].CalcValue(caster);
        if (ms <= 0)
            return;
        for (auto const& [id, application] : target->GetAppliedAuras())
        {
            Aura* aura = application->GetBase();
            SpellInfo const* info = aura->GetSpellInfo();
            if (aura->GetCasterGUID() != caster->GetGUID() || aura->GetDuration() <= 0 ||
                !(WcmeW2c03::Named(info, "Vampiric Touch") || WcmeW2c03::Named(info, "Unstable Affliction")) ||
                !(info->HasAura(SPELL_AURA_PERIODIC_DAMAGE) || info->HasAura(SPELL_AURA_PERIODIC_LEECH)))
                continue;
            int32 const duration = int32(std::min<int64>(INT32_MAX, int64(aura->GetDuration()) + ms));
            if (duration > aura->GetMaxDuration())
                aura->SetMaxDuration(duration);
            aura->SetDuration(duration);
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_twilight_eruption_extend::HandleAfterHit);
    }
};

// Felblade: bound to every Chaos Bolt and Fel Cleave a player can cast (sql 242); the cast finishes the cooldown of
// each Felblade copy the player has.
class spell_wcme_felblade_reset : public SpellScript
{
    PrepareSpellScript(spell_wcme_felblade_reset);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;
        for (uint32 felblade : WcmeW2c03::Felblades)
            if (player->HasSpellCooldown(felblade))
                player->RemoveSpellCooldown(felblade, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_felblade_reset::HandleAfterCast);
    }
};

// Demonic Influence (272728, and the Mystic Enchant's 1570974): bound next to the core's rule script, whose Metamorphosis
// rule decides whether the effect procs at all. When it does, the pet's buff (the effect's trigger spell) also goes on
// every other demon you control (summoned demons and Wild Imps), or is renewed there.
class spell_wcme_demonic_influence_imps : public AuraScript
{
    PrepareAuraScript(spell_wcme_demonic_influence_imps);

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        Unit* owner = GetTarget();
        uint32 const buff = aurEff->GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell;
        if (!owner || !buff)
            return;
        for (Unit* minion : owner->m_Controlled)
        {
            if (!minion || !minion->IsAlive() || minion->GetTypeId() != TYPEID_UNIT ||
                minion->GetCreatureType() != CREATURE_TYPE_DEMON)
                continue;
            if (Aura* aura = minion->GetAura(buff, owner->GetGUID()))
                aura->RefreshDuration();
            else
                owner->AddAura(buff, minion);
        }
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_demonic_influence_imps::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Sharpened Blade (272359; 983798 and 1570440 are the same buff for CoA's Deadly Bite and the enchant): the next Savage
// Blade deals the buff's percentage modifier of kind 38 more against a monster, or of kind 36 against a player or a
// player's pet (the core ignores both kinds), per stack, and uses the buff up. The enchant's buff takes the General
// buff's monster number, as its tooltip does, and keeps its own player number; with two buffs up the larger counts. Players only, Hunter spells
// with Savage Blade's family flag only; the aura lookups and the name come after those.
class wcme_wave2_c03_hooks : public UnitScript
{
public:
    wcme_wave2_c03_hooks() : UnitScript("wcme_wave2_c03_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (!target || !attacker || !spellInfo || damage <= 0 || target == attacker || !attacker->IsPlayer() ||
            spellInfo->SpellFamilyName != SPELLFAMILY_HUNTER || !(spellInfo->SpellFamilyFlags[0] & 0x80000))
            return;
        int32 const kind = target->GetCharmerOrOwnerPlayerOrPlayerItself() ? WcmeW2c03::SpellModDamageVsPlayers :
            WcmeW2c03::SpellModDamageVsMonsters;
        int32 pct = 0;
        bool used = false;
        for (uint32 buff : WcmeW2c03::SharpenedBlades)
        {
            Aura* aura = attacker->GetAura(buff);
            if (!aura || !WcmeW2c03::Named(spellInfo, "Savage Blade"))
                continue;
            SpellInfo const* numbers = buff == WcmeW2c03::EnchantSharpenedBlade && kind == WcmeW2c03::SpellModDamageVsMonsters ?
                sSpellMgr->GetSpellInfo(WcmeW2c03::GeneralSharpenedBlade) : aura->GetSpellInfo();
            if (numbers)
                for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
                    if (numbers->Effects[i].ApplyAuraName == SPELL_AURA_ADD_PCT_MODIFIER && numbers->Effects[i].MiscValue == kind)
                        pct = std::max(pct, numbers->Effects[i].CalcValue(attacker) * int32(aura->GetStackAmount()));
            used = true;
        }
        if (!used)
            return;
        for (uint32 buff : WcmeW2c03::SharpenedBlades)
            attacker->RemoveAurasDueToSpell(buff);
        if (pct > 0)
            damage = int32(std::min<int64>(INT32_MAX, int64(damage) * (100 + pct) / 100));
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_twilight_eruption_cut);`n    RegisterSpellScript(spell_wcme_twilight_eruption_extend);`n    RegisterSpellScript(spell_wcme_felblade_reset);`n    RegisterSpellScript(spell_wcme_demonic_influence_imps);`n    new wcme_wave2_c03_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 05 (7 Dec 2026; James's answers on data batch 05): the buffs of Coldstrike Marksmanship
# (277500, holds 6 charges) and I'm a Fan of Knives (277613, max 3 charges) gain one charge each time they proc, up to
# their tooltip's maximum, instead of a recast setting the buff back to one charge. sql/enchants/248-wave2-data-05-scripts.sql
# binds it.
Write-Host "Patch: fix wave 2 code batch 05 (charge stacking)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 05 (7 Dec 2026). A charge buff bound here gains one charge per application, up to
// its tooltip's maximum; the proc row's single charge is only the first application's.
namespace WcmeW2c05
{
static uint8 MostCharges(uint32 spellId)
{
    switch (spellId)
    {
        case 277500: return 6;
        case 277613: return 3;
        default: return 1;
    }
}
}

class spell_wcme_charge_stack : public SpellScript
{
    PrepareSpellScript(spell_wcme_charge_stack);

    uint8 _before = 0;

    void HandleBeforeHit(SpellMissInfo missInfo)
    {
        Unit* target = GetHitUnit();
        Aura* aura = target && missInfo == SPELL_MISS_NONE ? target->GetAura(GetSpellInfo()->Id) : nullptr;
        _before = aura ? aura->GetCharges() : 0;
    }

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        Aura* aura = target ? target->GetAura(GetSpellInfo()->Id) : nullptr;
        uint8 const most = WcmeW2c05::MostCharges(GetSpellInfo()->Id);
        if (!aura || !_before)
            return;
        aura->SetCharges(uint8(std::min<uint32>(most, uint32(_before) + 1u)));
    }

    void Register() override
    {
        BeforeHit += BeforeSpellHitFn(spell_wcme_charge_stack::HandleBeforeHit);
        AfterHit += SpellHitFn(spell_wcme_charge_stack::HandleAfterHit);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_charge_stack);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 08 (7 Dec 2026; James's decisions of 7 Dec): sql/enchants/255-wave2-code-08.sql binds the
# scripts and holds the data they need.
# - Elemental Immolate (274734 and its ranks): the tooltip's spell power and attack power shares, times the square of the
#   combo points, except that 1 point counts as 2 (half of what 2 points give). File 255 sets its table coefficients to 0.
# - Stealth (1784) and Mass Invisibility (760052): using them removes your own invulnerabilities.
# - Guardian Spirit (the core's spell_pri_guardian_spirit): the save stops at most 15% of the target's maximum health of
#   the killing blow; a blow that would still kill leaves the spirit in place.
# - Duelist (281341): Taunt on a player plants a dueling flag (281342) where they stand; leaving 15 yards of it slows
#   them (Cowardice, 128) until the flag ends.
# - Air Elemental Totem: the greater air elemental (300183) casts Lightning Bolt (20824) every 3 sec (its row in the
#   core's table of summoned effects) and Chain Lightning (12058) at most every 9 sec.
Write-Host "Patch: fix wave 2 code batch 08 (Elemental Immolate, Stealth, Guardian Spirit, Duelist, Air Elemental Totem)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$guardian = @'
        if (dmgInfo.GetDamage() < target->GetHealth())
            return;

        int32 healAmount = int32(target->CountPctFromMaxHealth(healPct));
        // remove the aura now, we don't want 40% healing bonus
        Remove(AURA_REMOVE_BY_ENEMY_SPELL);
        target->CastCustomSpell(target, SPELL_PRIEST_GUARDIAN_SPIRIT_HEAL, &healAmount, nullptr, nullptr, true);
        absorbAmount = dmgInfo.GetDamage();
'@
Edit-Core 'core/src/server/scripts/Spells/spell_priest.cpp' $guardian (@'
        if (dmgInfo.GetDamage() < target->GetHealth())
            return;

        // Wildcard (patch 55): the tooltip caps the save at 15% of the target's maximum health; the rest of the blow
        // lands after the spirit's heal, and only a blow that would still kill refuses the save. The heal ignores
        // healing modifiers (James, 7 Dec), so Mortal Strike and the like cannot shrink it.
        uint32 const healAmount = target->CountPctFromMaxHealth(healPct);
        uint32 const saved = std::min<uint32>(dmgInfo.GetDamage(), target->CountPctFromMaxHealth(15));
        uint32 const healed = std::min<uint32>(target->GetMaxHealth(), target->GetHealth() + healAmount);
        if (dmgInfo.GetDamage() - saved >= healed)
            return;

        Remove(AURA_REMOVE_BY_ENEMY_SPELL);
        if (SpellInfo const* heal = sSpellMgr->GetSpellInfo(SPELL_PRIEST_GUARDIAN_SPIRIT_HEAL))
        {
            HealInfo healInfo(target, target, healAmount, heal, heal->GetSchoolMask());
            healInfo.SetEffectiveHeal(uint32(Unit::DealHeal(target, target, healAmount)));
            target->SendHealSpellLog(healInfo);
        }
        absorbAmount = saved;
'@) 'the killing-blow save in spell_pri_guardian_spirit::Absorb'

Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' "    Timed(32987, 300183, Behaviour::Attack, 0, 0),`n" `
    "    Timed(32987, 300183, Behaviour::Attack, 20824, 3000), // Wildcard: patch 55`n" `
    'the Greater Air Elemental row (32987, 300183)'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 08 (7 Dec 2026, James's decisions). sql/enchants/255-wave2-code-08.sql binds the
// scripts.
namespace WcmeW2c08
{
static constexpr uint32 Cowardice = 128;
static constexpr float DuelingFlagYards = 15.0f;
static constexpr uint32 DuelistTalent = 281341;
static constexpr uint32 DuelingFlag = 281342;
static constexpr uint32 GreaterAirElemental = 300183;
static constexpr uint32 ElementalChainLightning = 12058;
static constexpr uint32 ElementalChainLightningMs = 9000;

// The tooltip's combo point factor (points squared), except that 1 point counts as 2: half of what 2 points give.
static float ImmolateUnits(Unit* caster)
{
    uint32 const points = std::min<uint32>(caster->GetComboPoints(), 5);
    return points == 1 ? 2.0f : float(points * points);
}

static int32 ImmolateBonus(Unit* caster, SpellInfo const* spell, float spellPowerShare, float attackPowerShare)
{
    float const spellPower = float(caster->SpellBaseDamageBonusDone(spell->GetSchoolMask()));
    float const attackPower = caster->GetTotalAttackPowerValue(BASE_ATTACK);
    return int32(ImmolateUnits(caster) * (spellPower * spellPowerShare + attackPower * attackPowerShare));
}
}

// Elemental Immolate, the hit: 0.9% spell power and 0.6% attack power per unit, before the usual damage modifiers.
class spell_wcme_elemental_immolate_hit : public SpellScript
{
    PrepareSpellScript(spell_wcme_elemental_immolate_hit);

    void HandleLaunchTarget(SpellEffIndex /*effIndex*/)
    {
        if (Unit* caster = GetCaster())
            SetEffectValue(GetEffectValue() + WcmeW2c08::ImmolateBonus(caster, GetSpellInfo(), 0.009f, 0.006f));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_elemental_immolate_hit::HandleLaunchTarget, EFFECT_1,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Elemental Immolate, each tick: 0.45% spell power and 0.3% attack power per unit.
class spell_wcme_elemental_immolate_tick : public AuraScript
{
    PrepareAuraScript(spell_wcme_elemental_immolate_tick);

    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        if (Unit* caster = GetCaster())
        {
            canBeRecalculated = false;
            amount += WcmeW2c08::ImmolateBonus(caster, GetSpellInfo(), 0.0045f, 0.003f);
        }
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_elemental_immolate_tick::CalculateAmount, EFFECT_0,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};

// Stealth and Mass Invisibility: using them removes the caster's invulnerabilities.
class spell_wcme_strip_invulnerability : public SpellScript
{
    PrepareSpellScript(spell_wcme_strip_invulnerability);

    void HandleCast()
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasWithMechanic((1ULL << MECHANIC_IMMUNE_SHIELD) | (1ULL << MECHANIC_INVULNERABILITY));
    }

    void Register() override
    {
        OnCast += SpellCastFn(spell_wcme_strip_invulnerability::HandleCast);
    }
};

// Taunt (every copy a player can learn): with Duelist, taunting a player plants the dueling flag on them.
class spell_wcme_duelist_taunt : public SpellScript
{
    PrepareSpellScript(spell_wcme_duelist_taunt);

    void HandleAfterHit()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (caster && target && target->IsPlayer() && caster->HasAura(WcmeW2c08::DuelistTalent))
            caster->CastSpell(target, WcmeW2c08::DuelingFlag, true);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_duelist_taunt::HandleAfterHit);
    }
};

// The dueling flag (281342): the flag stands where the target was. Once the target is more than 15 yards from it, the
// taunter's Cowardice slows them until the flag ends (a refreshed flag carries the slow with it; a snare immunity at the
// moment they leave only delays it).
class spell_wcme_dueling_flag : public AuraScript
{
    PrepareAuraScript(spell_wcme_dueling_flag);

    Position _flag;
    uint32 _mapId = 0;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _flag = GetTarget()->GetPosition();
        _mapId = GetTarget()->GetMapId();
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Unit* target = GetTarget();
        Unit* caster = GetCaster();
        if (!caster || target->GetMapId() != _mapId)
            return;
        Aura* slow = target->GetAura(WcmeW2c08::Cowardice, caster->GetGUID());
        if (!slow && target->GetExactDist2d(_flag.GetPositionX(), _flag.GetPositionY()) <= WcmeW2c08::DuelingFlagYards)
            return;
        bool const fresh = !slow;
        if (fresh)
            slow = caster->AddAura(WcmeW2c08::Cowardice, target);
        if (slow && (fresh || slow->GetDuration() + 500 < GetDuration()))
        {
            slow->SetMaxDuration(GetDuration());
            slow->SetDuration(GetDuration());
        }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeW2c08::Cowardice, GetCasterGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_dueling_flag::HandleApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_dueling_flag::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_dueling_flag::HandleRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Lightning Bolt (20824), the greater air elemental's attack: at most every 9 sec it also casts Chain Lightning at the
// same target, for its owner like the bolt. Other creatures' bolts are untouched.
class spell_wcme_air_elemental_bolt : public SpellScript
{
    PrepareSpellScript(spell_wcme_air_elemental_bolt);

    void HandleAfterCast()
    {
        Creature* elemental = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        Unit* target = GetExplTargetUnit();
        if (!elemental || elemental->GetEntry() != WcmeW2c08::GreaterAirElemental || !target ||
            elemental->HasSpellCooldown(WcmeW2c08::ElementalChainLightning))
            return;
        elemental->AddSpellCooldown(WcmeW2c08::ElementalChainLightning, 0, WcmeW2c08::ElementalChainLightningMs);
        Unit* owner = GetOriginalCaster();
        elemental->CastSpell(target, WcmeW2c08::ElementalChainLightning, true, nullptr, nullptr,
            owner ? owner->GetGUID() : ObjectGuid::Empty);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_air_elemental_bolt::HandleAfterCast);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_elemental_immolate_hit);`n    RegisterSpellScript(spell_wcme_elemental_immolate_tick);`n    RegisterSpellScript(spell_wcme_strip_invulnerability);`n    RegisterSpellScript(spell_wcme_duelist_taunt);`n    RegisterSpellScript(spell_wcme_dueling_flag);`n    RegisterSpellScript(spell_wcme_air_elemental_bolt);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 12 (9 Dec 2026; the code parts data batches 8-11 left out): sql/enchants/266-wave2-code-12.sql
# binds the scripts.
# - Fear Ward (6346, Reborn 1106346): only a spell with a mechanic the ward stops (fear, horror, turn) uses it up.
# - Freezing Blood (284205): a Cold Blood used up by Mutilate now casts Cold Blood's "consumed" buff (530920) as its tooltip
#   says, which also grants Freezing Blood through its rule.
# - Poised Reinforcement (280416): blocks below 20% health count even when they stop all the damage.
# - Blessed Hands (rank 3, 853661): your heals on a target of your Hand spell heal 15% more while the Hand is up.
# - Mending Tide (272657): each Mending Tides heal (272661) applies Mending Chains (272660); the one-target limit is the
#   spell's own (single-target attribute in the client data).
# - Divine Infusion (286266, copies 955143 and 1590838): the buffed target knocks up enemy players around it.
# - Faerie Blink (282949, 1583151, 92426): each target hit by its volley cuts its cooldown by 2 sec (3 sec, monsters only,
#   for the stock 92426).
# - Ancient of Lore and Ancient of War (281260, 805105, 281261): party members who get the form's aura get Ancient Weariness
#   (281263, 10 min), and Weariness from another caster's form keeps them out of the aura.
# - Avatar (886380, stock 86380): run speed is fixed at the aura's 80%.
Write-Host "Patch: fix wave 2 code batch 12 (Fear Ward, Freezing Blood, Poised Reinforcement, Blessed Hands, Mending Tide, Divine Infusion, Faerie Blink, Ancient forms, Avatar)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$mutilate = @'
        if (!script || !script->WasUsedByMutilate())
            return;

        cb->Remove();
    }
'@
Edit-Core 'core/src/server/scripts/Spells/spell_rogue.cpp' $mutilate (@'
        if (!script || !script->WasUsedByMutilate())
            return;

        cb->Remove();
        caster->CastSpell(caster, 530920, true); // Wildcard (patch 55): Cold Blood's "consumed" buff, as on any other use
    }
'@) 'the Cold Blood removal in spell_rog_mutilate::HandleAfterCast'

$brand = "        speed = std::min(speed, 1.0f); // Crusader's Brand caps running at normal speed.`n"
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $brand ($brand + @'

    // Wildcard (patch 55): Avatar fixes run speed at its own value; nothing raises or lowers it.
    if (mtype == MOVE_RUN && IsPlayer() && !IsMounted())
        for (AuraEffect const* fixed : GetAuraEffectsByType(SPELL_AURA_MOD_MINIMUM_SPEED))
            if (fixed->GetId() == 886380 || fixed->GetId() == 86380)
            {
                speed = float(fixed->GetAmount()) / 100.0f;
                break;
            }

'@) 'the end of Unit::UpdateSpeed (Crusader''s Brand cap)'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 12 (9 Dec 2026). sql/enchants/266-wave2-code-12.sql binds the scripts.
namespace WcmeW2c12
{
static constexpr uint32 BlessedHandsCapstone = 853661;
static constexpr uint32 BlessedHandsPct = 15;
static constexpr uint32 MendingChains = 272660;
static constexpr uint32 AncientWeariness = 281263;

static bool HasOwnHand(Unit* target, ObjectGuid paladin)
{
    for (auto const& [id, app] : target->GetAppliedAuras())
    {
        Aura const* aura = app->GetBase();
        if (aura->GetCasterGUID() == paladin && aura->GetSpellInfo()->GetSpellSpecific() == SPELL_SPECIFIC_HAND)
            return true;
    }
    return false;
}

static bool BlessedHandsApplies(Unit* healer, Unit* target)
{
    return healer->IsPlayer() && healer->HasAura(BlessedHandsCapstone) && HasOwnHand(target, healer->GetGUID());
}

static uint32 DivineInfusionKnockUp(uint32 buff)
{
    switch (buff)
    {
        case 286266: return 286268;
        case 955143: return 955145;
        case 1590838: return 1590840;
        default: return 0;
    }
}
}

// Fear Ward: only a spell the ward stops by mechanic takes its charge, not any harmful spell the target is immune to.
class spell_wcme_w2c12_fear_ward : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c12_fear_ward);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        uint64 warded = 0;
        for (SpellEffectInfo const& effect : GetSpellInfo()->Effects)
            if (effect.ApplyAuraName == SPELL_AURA_MECHANIC_IMMUNITY && effect.MiscValue > 0 && effect.MiscValue < 64)
                warded |= 1ULL << effect.MiscValue;
        return (spell->GetAllEffectsMechanicMask() & warded) != 0;
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w2c12_fear_ward::CheckProc);
    }
};

// Poised Reinforcement (280416): a block while below 20% health, full blocks included, grants the block value buff.
class spell_wcme_w2c12_poised_reinforcement : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c12_poised_reinforcement);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return (eventInfo.GetHitMask() & (PROC_HIT_BLOCK | PROC_HIT_FULL_BLOCK)) && GetTarget()->HealthBelowPct(20);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w2c12_poised_reinforcement::CheckProc);
    }
};

// Mending Tides heal (272661): every unit it heals gets the shaman's Mending Chains.
class spell_wcme_w2c12_mending_tides_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c12_mending_tides_heal);

    void HandleHeal(SpellEffIndex /*effIndex*/)
    {
        Unit* shaman = GetOriginalCaster() ? GetOriginalCaster() : GetCaster();
        if (Unit* target = GetHitUnit(); shaman && target)
            shaman->AddAura(WcmeW2c12::MendingChains, target);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_w2c12_mending_tides_heal::HandleHeal, EFFECT_0,
            SPELL_EFFECT_HEAL);
    }
};

// Divine Infusion (every learnable copy): when the buff lands, its target casts the knock-up around itself.
class spell_wcme_w2c12_divine_infusion : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c12_divine_infusion);

    void HandleApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (uint32 const knockUp = WcmeW2c12::DivineInfusionKnockUp(GetId()))
            GetTarget()->CastSpell(GetTarget(), knockUp, true, nullptr, aurEff, GetCasterGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_w2c12_divine_infusion::HandleApply, EFFECT_0,
            SPELL_AURA_MOD_DAMAGE_PERCENT_TAKEN, AURA_EFFECT_HANDLE_REAL);
    }
};

// Divine Infusion knock-up: players only, as the tooltip says.
class spell_wcme_w2c12_divine_infusion_knockup : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c12_divine_infusion_knockup);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer(); });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(
            spell_wcme_w2c12_divine_infusion_knockup::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// Faerie Volley: each target hit cuts the cooldown of the Faerie Blink that cast it.
class spell_wcme_w2c12_faerie_volley : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c12_faerie_volley);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Player* caster = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        switch (GetSpellInfo()->Id)
        {
            case 282952: caster->ModifySpellCooldown(282949, -2000); break;
            case 1583154: caster->ModifySpellCooldown(1583151, -2000); break;
            case 92429:
                if (!target->IsCharmedOwnedByPlayerOrPlayer())
                    caster->ModifySpellCooldown(92426, -3000);
                break;
            default: break;
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_w2c12_faerie_volley::HandleHit, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Ancient of Lore / Ancient of War: the form's party aura brands the members it reaches with Ancient Weariness, and a
// member branded by another caster's form does not get it. The caster is neither branded nor kept out.
class spell_wcme_w2c12_ancient_form : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c12_ancient_form);

    bool CheckAreaTarget(Unit* target)
    {
        if (target == GetUnitOwner())
            return true;
        auto const [begin, end] = target->GetAppliedAuras().equal_range(WcmeW2c12::AncientWeariness);
        return std::none_of(begin, end, [this](auto const& entry)
            { return entry.second->GetBase()->GetCasterGUID() != GetCasterGUID(); });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* caster = GetCaster();
        if (caster && GetTarget() != caster)
            caster->AddAura(WcmeW2c12::AncientWeariness, GetTarget());
    }

    void Register() override
    {
        DoCheckAreaTarget += AuraCheckAreaTargetFn(spell_wcme_w2c12_ancient_form::CheckAreaTarget);
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_w2c12_ancient_form::HandleApply, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Blessed Hands capstone. The core passes (healer, target) for a direct heal and (target, healer) for a heal tick; a
// tick is announced first through ModifyPeriodicDamageAurasTick with the same units and heal variable.
class wcme_w2c12_unit_hooks : public UnitScript
{
public:
    wcme_w2c12_unit_hooks() : UnitScript("wcme_w2c12_unit_hooks", true,
        { UNITHOOK_MODIFY_HEAL_RECEIVED, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        _lastTick = { target, attacker, spellInfo, &damage };
    }

    void ModifyHealReceived(Unit* first, Unit* second, uint32& heal, SpellInfo const* spellInfo) override
    {
        if (!heal || !first || !second || first == second)
            return;
        bool const tick = _lastTick.amount == &heal && _lastTick.spell == spellInfo && _lastTick.target == first &&
            _lastTick.healer == second;
        _lastTick = {};
        Unit* healer = tick ? second : first;
        Unit* target = tick ? first : second;
        if (WcmeW2c12::BlessedHandsApplies(healer, target))
            heal = uint32(std::min<uint64>(UINT32_MAX, uint64(heal) * (100 + WcmeW2c12::BlessedHandsPct) / 100));
    }

private:
    struct Tick
    {
        Unit const* target = nullptr;
        Unit const* healer = nullptr;
        SpellInfo const* spell = nullptr;
        uint32 const* amount = nullptr;
    };
    static thread_local Tick _lastTick;
};
thread_local wcme_w2c12_unit_hooks::Tick wcme_w2c12_unit_hooks::_lastTick;

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c12_fear_ward);`n    RegisterSpellScript(spell_wcme_w2c12_poised_reinforcement);`n    RegisterSpellScript(spell_wcme_w2c12_mending_tides_heal);`n    RegisterSpellScript(spell_wcme_w2c12_divine_infusion);`n    RegisterSpellScript(spell_wcme_w2c12_divine_infusion_knockup);`n    RegisterSpellScript(spell_wcme_w2c12_faerie_volley);`n    RegisterSpellScript(spell_wcme_w2c12_ancient_form);`n    new wcme_w2c12_unit_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 13 (9 Dec 2026; the code parts data batch 13 left out): sql/enchants/271-wave2-code-13.sql
# binds the scripts.
# - Armor of Faith (282208): your Greater Heal or Flash Heal on an ally with Weakened Soul gives them Armor of Faith (282209,
#   the client's own buff); the next damage they take heals them for 35% of that heal, 10% when a player dealt the damage.
# - Mass Killing Spree (283140): each Killing Spree hit (57841, CoA 1157841) also deals weapon damage (helper 1190030, the hit
#   without its off-hand follow-up) to up to 5 other enemies within 10 yards of the target, nearest first.
# - Critical Cycles (283770): periodic Nature damage while Solar Eclipse is up and periodic Arcane damage while Lunar Eclipse is
#   up deal the percentage of 283772 / 283773 more.
# - Frostflame Shock! (272446): a Frostflame Shock cast while the Brain Freeze helper (272448) is held uses up Brain Freeze.
# - Forked Lightning (37118, aura 1579747): each second the fork hits the target and one other enemy within 10 yards of it,
#   and only while such an enemy is there.
Write-Host "Patch: fix wave 2 code batch 13 (Armor of Faith, Mass Killing Spree, Critical Cycles, Frostflame Shock!, Forked Lightning)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 13 (9 Dec 2026). sql/enchants/271-wave2-code-13.sql binds the scripts.
namespace WcmeW2c13
{
static constexpr uint32 ArmorOfFaith = 282208;
static constexpr uint32 ArmorOfFaithBuff = 282209;
static constexpr uint32 ArmorOfFaithPct = 35;
static constexpr uint32 ArmorOfFaithPlayerPct = 10;
static constexpr uint32 PriestGreaterOrFlashHeal = 0x1800;
static constexpr std::array<uint32, 3> WeakenedSoul = { 6788, 1106788, 1585529 };
static constexpr uint32 MassKillingSpree = 283140;
static constexpr uint32 MassKillingSpreeHit = 1190030;
static constexpr std::size_t MassKillingSpreeTargets = 5;
static constexpr float MassKillingSpreeYards = 10.0f;
static constexpr uint32 CriticalCycles = 283770;
static constexpr uint32 CriticalCyclesSolar = 283772;
static constexpr uint32 CriticalCyclesLunar = 283773;
static constexpr std::array<uint32, 2> SolarEclipse = { 48517, 1148517 };
static constexpr std::array<uint32, 2> LunarEclipse = { 48518, 1148518 };
static constexpr uint32 FrostflameBrainFreeze = 272448;
static constexpr std::array<uint32, 6> BrainFreeze = { 57761, 1157761, 1257761, 1579137, 1579163, 301119 };
static constexpr uint32 ForkedLightningDamage = 1579748;
static constexpr float ForkedLightningYards = 10.0f;

template <std::size_t N>
static bool HasAnyAura(Unit const* unit, std::array<uint32, N> const& ids)
{
    return std::any_of(ids.begin(), ids.end(), [unit](uint32 id) { return unit->HasAura(id); });
}

static std::list<Unit*> OtherEnemiesNear(Unit* center, Unit* caster, float yards)
{
    std::list<Unit*> units;
    Acore::AnyUnfriendlyUnitInObjectRangeCheck check(center, caster, yards);
    Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(center, units, check);
    Cell::VisitObjects(center, searcher, yards);
    units.remove_if([center, caster](Unit* unit)
        { return unit == center || !caster->IsValidAttackTarget(unit) || !center->IsWithinLOSInMap(unit); });
    return units;
}

static bool IsArmorOfFaithHeal(SpellInfo const* spell)
{
    return spell->SpellFamilyName == SPELLFAMILY_PRIEST && (spell->SpellFamilyFlags[0] & PriestGreaterOrFlashHeal) &&
        spell->HasEffect(SPELL_EFFECT_HEAL) && !spell->HasAura(SPELL_AURA_PERIODIC_HEAL);
}

static bool IsPeriodicDamage(SpellInfo const* spell)
{
    return (spell->HasAura(SPELL_AURA_PERIODIC_DAMAGE) || spell->HasAura(SPELL_AURA_PERIODIC_DAMAGE_PERCENT) ||
        spell->HasAura(SPELL_AURA_PERIODIC_LEECH)) && !spell->HasAura(SPELL_AURA_PERIODIC_HEAL);
}

static uint32 CriticalCyclesPct(Unit const* caster, SpellInfo const* spell)
{
    uint32 helper = 0;
    if ((spell->GetSchoolMask() & SPELL_SCHOOL_MASK_NATURE) && HasAnyAura(caster, SolarEclipse))
        helper = CriticalCyclesSolar;
    else if ((spell->GetSchoolMask() & SPELL_SCHOOL_MASK_ARCANE) && HasAnyAura(caster, LunarEclipse))
        helper = CriticalCyclesLunar;
    if (!helper || !caster->HasAura(CriticalCycles))
        return 0;
    SpellInfo const* info = sSpellMgr->GetSpellInfo(helper);
    return info ? uint32(std::max(info->Effects[EFFECT_0].CalcValue(), 0)) : 0;
}
}

// Armor of Faith buff (282209): its first damage taken heals the holder for a share of the heal it stored.
class spell_wcme_w2c13_armor_of_faith : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c13_armor_of_faith);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        return damage && damage->GetDamage() > 0;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* target = GetTarget();
        Unit* attacker = eventInfo.GetActor();
        bool const byPlayer = attacker && attacker->GetCharmerOrOwnerPlayerOrPlayerItself();
        uint32 const heal = CalculatePct(uint32(std::max(aurEff->GetAmount(), 0)),
            byPlayer ? WcmeW2c13::ArmorOfFaithPlayerPct : WcmeW2c13::ArmorOfFaithPct);
        if (!heal || !target->IsAlive())
            return;
        Unit* healer = GetCaster() ? GetCaster() : target;
        HealInfo healInfo(healer, target, heal, GetSpellInfo(), GetSpellInfo()->GetSchoolMask());
        healer->HealBySpell(healInfo);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w2c13_armor_of_faith::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_w2c13_armor_of_faith::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Killing Spree hit (57841, 1157841): with Mass Killing Spree, the helper hit lands on up to 5 other enemies near the target.
class spell_wcme_w2c13_mass_killing_spree : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c13_mass_killing_spree);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* rogue = GetCaster();
        Unit* target = GetHitUnit();
        if (!rogue || !target || GetSpellInfo()->Id == WcmeW2c13::MassKillingSpreeHit ||
            !rogue->HasAura(WcmeW2c13::MassKillingSpree))
            return;
        std::list<Unit*> others = WcmeW2c13::OtherEnemiesNear(target, rogue, WcmeW2c13::MassKillingSpreeYards);
        others.sort(Acore::ObjectDistanceOrderPred(target));
        if (others.size() > WcmeW2c13::MassKillingSpreeTargets)
            others.resize(WcmeW2c13::MassKillingSpreeTargets);
        for (Unit* enemy : others)
            rogue->CastSpell(enemy, WcmeW2c13::MassKillingSpreeHit, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_w2c13_mass_killing_spree::HandleHit, EFFECT_0,
            SPELL_EFFECT_NORMALIZED_WEAPON_DMG);
    }
};

// Frostflame Shock: a cast made free by the Brain Freeze helper uses up one Brain Freeze; the aura link then drops the helper.
class spell_wcme_w2c13_frostflame_shock : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c13_frostflame_shock);

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (!caster || !caster->HasAura(WcmeW2c13::FrostflameBrainFreeze))
            return;
        for (uint32 id : WcmeW2c13::BrainFreeze)
            if (Aura* buff = caster->GetAura(id))
            {
                if (buff->IsUsingCharges())
                    buff->DropCharge();
                else
                    buff->Remove();
                return;
            }
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_w2c13_frostflame_shock::HandleAfterCast);
    }
};

// Forked Lightning fork (1579747): each tick strikes the target and one other enemy near it, and nothing when it stands alone.
class spell_wcme_w2c13_forked_lightning : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c13_forked_lightning);

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        Unit* shaman = GetCaster();
        Unit* target = GetTarget();
        if (!shaman)
            return;
        std::list<Unit*> nearby = WcmeW2c13::OtherEnemiesNear(target, shaman, WcmeW2c13::ForkedLightningYards);
        if (nearby.empty())
            return;
        Unit* fork = Acore::Containers::SelectRandomContainerElement(nearby);
        shaman->CastSpell(target, WcmeW2c13::ForkedLightningDamage, true, nullptr, aurEff);
        shaman->CastSpell(fork, WcmeW2c13::ForkedLightningDamage, true, nullptr, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_w2c13_forked_lightning::HandlePeriodic, EFFECT_0,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// Armor of Faith grant (a direct heal passes healer, target) and Critical Cycles (a damage tick passes target, caster).
class wcme_w2c13_unit_hooks : public UnitScript
{
public:
    wcme_w2c13_unit_hooks() : UnitScript("wcme_w2c13_unit_hooks", true,
        { UNITHOOK_MODIFY_HEAL_RECEIVED, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void ModifyPeriodicDamageAurasTick(Unit* /*target*/, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!damage || !attacker || !spellInfo || !WcmeW2c13::IsPeriodicDamage(spellInfo))
            return;
        if (uint32 const pct = WcmeW2c13::CriticalCyclesPct(attacker, spellInfo))
            damage = uint32(std::min<uint64>(UINT32_MAX, uint64(damage) * (100 + pct) / 100));
    }

    void ModifyHealReceived(Unit* healer, Unit* target, uint32& heal, SpellInfo const* spellInfo) override
    {
        if (!heal || !healer || !target || !spellInfo || !WcmeW2c13::IsArmorOfFaithHeal(spellInfo) ||
            !healer->HasAura(WcmeW2c13::ArmorOfFaith) || !WcmeW2c13::HasAnyAura(target, WcmeW2c13::WeakenedSoul) ||
            !healer->IsFriendlyTo(target))
            return;
        if (Aura* armor = healer->AddAura(WcmeW2c13::ArmorOfFaithBuff, target))
            if (AuraEffect* stored = armor->GetEffect(EFFECT_0))
                stored->SetAmount(int32(std::min<uint32>(heal, uint32(INT32_MAX))));
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c13_armor_of_faith);`n    RegisterSpellScript(spell_wcme_w2c13_mass_killing_spree);`n    RegisterSpellScript(spell_wcme_w2c13_frostflame_shock);`n    RegisterSpellScript(spell_wcme_w2c13_forked_lightning);`n    new wcme_w2c13_unit_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 14 (9 Dec 2026; the code parts data batch 14 left out): sql/enchants/274-wave2-code-14.sql
# binds the scripts and holds the Engaging Shots rules.
# - Doomhammer's Fury (36484): Molten Mana (271587) restores mana equal to the percentage of attack power in the first effect
#   of 417701, as its tooltip says (40 when the server has no 417701).
# - Engaging Shots (36536): the Mystic Enchant proc rules learn two conditions, target_player (a player or something a player
#   controls) and target_not_player, so the Disengage cut is 1 sec against monsters (272139) and 0.5 sec against players
#   (272144).
# - Deathbringer (36607, Reborn copy 1571534): area and multi-target spells no longer trigger the extra Shadow damage.
Write-Host "Patch: fix wave 2 code batch 14 (Molten Mana, Engaging Shots player cut, Deathbringer single target)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$procs = 'core/src/server/coa/AscensionMysticEnchantProcs.cpp'
Edit-Core $procs "        TargetOutOfCombat`n    };`n" "        TargetOutOfCombat,`n        TargetPlayer,`n        TargetNotPlayer`n    };`n" 'the Condition::Kind enum'
$outOfCombat = @'
    if (text == "target_out_of_combat")
    {
        condition.What = Condition::Kind::TargetOutOfCombat;
        return condition;
    }
'@
Edit-Core $procs $outOfCombat ($outOfCombat + @'
    // Wildcard (patch 55): rules that differ against players (Engaging Shots).
    if (text == "target_player" || text == "target_not_player")
    {
        condition.What = text == "target_player" ? Condition::Kind::TargetPlayer : Condition::Kind::TargetNotPlayer;
        return condition;
    }
'@) 'the target_out_of_combat case in ParseCondition'
$holdsOutOfCombat = "        case Condition::Kind::TargetOutOfCombat:`n            return target && !target->IsInCombat();`n"
Edit-Core $procs $holdsOutOfCombat ($holdsOutOfCombat + @'
        case Condition::Kind::TargetPlayer:
            return target && target->IsControlledByPlayer();
        case Condition::Kind::TargetNotPlayer:
            return !target || !target->IsControlledByPlayer();
'@) 'the TargetOutOfCombat case in Holds'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 14 (9 Dec 2026). sql/enchants/274-wave2-code-14.sql binds the scripts.
namespace WcmeW2c14
{
static constexpr uint32 MoltenManaSource = 417701;
static constexpr int32 MoltenManaFallbackPct = 40;

static int32 MoltenManaPct()
{
    SpellInfo const* source = sSpellMgr->GetSpellInfo(MoltenManaSource);
    return source ? source->Effects[EFFECT_0].CalcValue() : MoltenManaFallbackPct;
}

static bool TargetsOneEnemy(SpellInfo const* spellInfo)
{
    if (spellInfo->IsAffectingArea())
        return false;
    for (SpellEffectInfo const& effect : spellInfo->Effects)
        if (effect.IsEffect() && effect.ChainTarget > 1)
            return false;
    return true;
}

static bool HitsOneEnemy(Spell const* spell, Unit const* caster)
{
    if (!spell)
        return true;
    std::list<TargetInfo> const* targets = spell->GetUniqueTargetInfo();
    return std::count_if(targets->begin(), targets->end(),
        [caster](TargetInfo const& target) { return target.targetGUID != caster->GetGUID(); }) <= 1;
}
}

// Molten Mana: mana equal to a share of attack power (417701's first effect).
class spell_wcme_w2c14_molten_mana : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c14_molten_mana);

    void HandleEnergize(SpellEffIndex /*effIndex*/)
    {
        if (Unit* caster = GetCaster())
            SetEffectValue(int32(CalculatePct(caster->GetTotalAttackPowerValue(BASE_ATTACK), WcmeW2c14::MoltenManaPct())));
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_w2c14_molten_mana::HandleEnergize, EFFECT_0,
            SPELL_EFFECT_ENERGIZE);
    }
};

// Deathbringer: single-target spells and abilities only.
class spell_wcme_w2c14_deathbringer : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c14_deathbringer);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* actor = eventInfo.GetActor();
        return spell && actor && WcmeW2c14::TargetsOneEnemy(spell) &&
            WcmeW2c14::HitsOneEnemy(eventInfo.GetProcSpell(), actor);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w2c14_deathbringer::CheckProc);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c14_molten_mana);`n    RegisterSpellScript(spell_wcme_w2c14_deathbringer);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 15 (9 Dec 2026; the code parts data batch 15 left out): sql/enchants/277-wave2-code-15.sql
# binds the Everlasting Fire script and holds its proc row.
# - Agonizing Coil (37018, talent 277904): Death Coil (warlock family flag 0x80000, every rank of the 6789 chain)
#   deals 25% more damage to players, on top of the 200% modifier in sql/enchants/276-wave2-data-15-spells.sql.
#   Death Coil is a health leech, so the caster's heal grows with it, as the tooltip's share of damage dealt says.
# - Everlasting Fire (37149, 281571): only Crusader Strike, Divine Storm, Exorcism, Hammer of Wrath and the Judgement casts
#   (stock and CoA) add to Holy Fire, once per Judgement (the cast, not the judgement damage spell it triggers).
# - Consuming Flames (37235, 282113, and the Mystic Enchant copies 81519 and 1582064): stock Ignite (12654) ignores caster
#   modifiers, so its damage over time takes the percentage in 282113's third effect (15) where it is cast, once whichever
#   copies are held; CoA Ignite (1112654) takes file 276's modifiers instead.
Write-Host "Patch: fix wave 2 code batch 15 (Agonizing Coil against players, Everlasting Fire abilities, Consuming Flames Ignite)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$twinAnchor = "        spellId = sSpellMgr->GetSpellTwinFor(spellId, twin);`n    AuraEffect* aurEff = nullptr;`n"
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $twinAnchor ("        spellId = sSpellMgr->GetSpellTwinFor(spellId, twin);`n" + @'
    // Wildcard (patch 55): Consuming Flames raises stock Ignite, which ignores caster modifiers.
    if (spellId == 12654 && (caster->HasAura(282113) || caster->HasAura(81519) || caster->HasAura(1582064)))
        if (SpellInfo const* consumingFlames = sSpellMgr->GetSpellInfo(282113))
            AddPct(addAmount, consumingFlames->Effects[EFFECT_2].CalcValue());
    AuraEffect* aurEff = nullptr;

'@) 'the twin choice in CastDelayedSpellWithPeriodicAmount'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 15 (9 Dec 2026). sql/enchants/277-wave2-code-15.sql binds the Everlasting Fire script.
// Agonizing Coil: Death Coil deals 25% more damage to players.
class wcme_w2c15_unit_hooks : public UnitScript
{
public:
    wcme_w2c15_unit_hooks() : UnitScript("wcme_w2c15_unit_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !target || !attacker || !spellInfo || !target->IsPlayer() ||
            spellInfo->SpellFamilyName != SPELLFAMILY_WARLOCK || !(spellInfo->SpellFamilyFlags[0] & 0x80000) ||
            !attacker->HasAura(277904))
            return;
        damage = int32(std::min<int64>(INT32_MAX, int64(damage) * 125 / 100));
    }
};

// Everlasting Fire: only the five abilities its tooltip names, and a Judgement once (its cast).
class spell_wcme_w2c15_everlasting_fire : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c15_everlasting_fire);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return false;
        switch (spell->GetFirstRankSpell()->Id)
        {
            case 35395: case 1135395:
            case 53385: case 54762: case 54763: case 54764: case 54765: case 54766: case 54767: case 1153385:
            case 879: case 1100879:
            case 24275: case 1124275:
            case 20271: case 53408: case 53407: case 1120271: case 1153408: case 1153407:
                return true;
            default:
                return false;
        }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w2c15_everlasting_fire::CheckProc);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_w2c15_unit_hooks();`n    RegisterSpellScript(spell_wcme_w2c15_everlasting_fire);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 16 (9 Dec 2026; the code parts data batch 16 left out): sql/enchants/280-wave2-code-16.sql
# binds the scripts and holds Megafrost's coefficient rows.
# - Blood Rain (37266, debuff 282341): the damage-taken increase counts for the caster's bleeds of every class (any spell
#   with the bleed mechanic on the spell or an effect), not only Rend, which its warrior class mask named.
# - Megafrost (37543, 284822-284827): each combo point spent adds 0.0325 of spell power and 0.0195 of attack power to
#   the damage; file 280's rows switch off the Spell.dbc coefficient.
# - Temporal Rift (37534, 284758-284767) and Arcane Explosion (Temporal Rift) (982612-982621): rank n explodes with
#   its own explosion 982623 + n - 1, as each rank's text says, not always the rank 1 explosion.
# - Screams of the Past (37511, 284547 and 284549-284551): the caster's own Psychic Trauma (284553) neither wears down
#   nor breaks the fear; other damage still does.
# - Unstable Evocation (37475, Mystic Enchant 979715): while its holder channels Evocation (12051, CoA 1112051) they
#   hold 1190061 (immune to silence and interrupts); it goes when the channel ends.
Write-Host "Patch: fix wave 2 code batch 16 (Blood Rain bleeds, Megafrost combo scaling, Temporal Rift ranks, Screams of the Past fear, Unstable Evocation immunity)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$familyAnchor = "    // Check family name and EffectClassMask`n    if (!spell->IsAffected(m_spellInfo->SpellFamilyName, m_spellInfo->Effects[m_effIndex].SpellClassMask))`n"
Edit-Core 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp' $familyAnchor (@'
    // Wildcard (patch 55): Blood Rain's debuff raises the caster's bleeds of every class, not only Rend.
    if (m_spellInfo->Id == 282341 && GetAuraType() == SPELL_AURA_MOD_DAMAGE_FROM_CASTER)
        return (spell->GetAllEffectsMechanicMask() & (1ULL << MECHANIC_BLEED)) != 0;

'@ + $familyAnchor) 'the family mask test in AuraEffect::IsAffectedOnSpell'

foreach ($rank in 1..9) {
    foreach ($first in @(284758, 982612)) {
        $row = "    Ranked($($first + $rank), 840039, Behaviour::Expire, $(956020 + $rank), "
        Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' ($row + "982623),`n") ($row + "$(982623 + $rank)),`n") "Temporal Rift rank $($rank + 1) ($($first + $rank)) in the summoned effects table"
    }
}

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 16 (9 Dec 2026). sql/enchants/280-wave2-code-16.sql binds these scripts.
// Megafrost: each combo point spent adds 0.0325 of spell power and 0.0195 of attack power.
class spell_wcme_w2c16_megafrost : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c16_megafrost);

    void AddComboScaling(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint8 const points = caster->GetComboPoints();
        if (!points)
            return;
        float const perPoint = 0.0325f * float(caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask())) +
            0.0195f * caster->GetTotalAttackPowerValue(BASE_ATTACK);
        if (perPoint > 0.0f)
            SetEffectValue(GetEffectValue() + int32(perPoint * points));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w2c16_megafrost::AddComboScaling, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Screams of the Past: the caster's own Psychic Trauma does not wear down or break the fear.
class spell_wcme_w2c16_screams_of_the_past : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c16_screams_of_the_past);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* actor = eventInfo.GetActor();
        return !spell || spell->Id != 284553 || !actor || actor->GetGUID() != GetCasterGUID();
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_w2c16_screams_of_the_past::CheckProc);
    }
};

// Unstable Evocation (Mystic Enchant 979715): immune to silence and interrupts while channeling Evocation.
class spell_wcme_w2c16_unstable_evocation : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c16_unstable_evocation);

    void GrantImmunity(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (target && target->HasAura(979715))
            target->CastSpell(target, 1190061, true);
    }

    void EndImmunity(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* target = GetTarget())
            target->RemoveAurasDueToSpell(1190061, target->GetGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_w2c16_unstable_evocation::GrantImmunity, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_w2c16_unstable_evocation::EndImmunity, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c16_megafrost);`n    RegisterSpellScript(spell_wcme_w2c16_screams_of_the_past);`n    RegisterSpellScript(spell_wcme_w2c16_unstable_evocation);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 17 (9 Dec 2026; the code parts data batch 17 left out): sql/enchants/283-wave2-code-17.sql
# binds the scripts and holds Mayhem's coefficient rows.
# - Mayhem (37563, 285018 and 285020-285024; twin 982941-982946; Reborn 1588745-1588750, all with the same text): each
#   combo point spent adds 0.1495 of spell power and 0.097175 of attack power; file 283's rows switch off the Spell.dbc
#   coefficient.
# - Vampiric Bite (37659, 285759 and 285761-285765; Reborn 1590429-1590433): its periodic damage can critically strike,
#   as each rank's text says, with no condition.
# - Tectonic Shockwave (37603, damage spell 285340; twins 983636 and 1589596): each enemy hit grants the caster one stack
#   of its Tectonic Echo (285344, 983637, 1589597).
Write-Host "Patch: fix wave 2 code batch 17 (Mayhem combo scaling, Vampiric Bite periodic crit, Tectonic Shockwave echo per enemy hit)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$critAnchor = "            switch (GetSpellInfo()->SpellFamilyName)`n            {`n                // Wildcard (patch 55): Rend can crit"
Edit-Core 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp' $critAnchor ((@'
            // Wildcard (patch 55): Vampiric Bite's periodic damage can crit (its ranks and the Reborn copies).
            switch (GetId())
            {
                case 285759: case 285761: case 285762: case 285763: case 285764: case 285765:
                case 1590429: case 1590430: case 1590431: case 1590432: case 1590433:
                    critChance = modOwner->SpellDoneCritChance(nullptr, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(), BASE_ATTACK, true);
                    break;
                default:
                    break;
            }

'@) + $critAnchor) 'the family switch (after the Rend case was added) in AuraEffect::CalcPeriodicCritChance'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 17 (9 Dec 2026). sql/enchants/283-wave2-code-17.sql binds these scripts.
// Mayhem: each combo point spent adds 0.1495 of spell power and 0.097175 of attack power.
class spell_wcme_w2c17_mayhem : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c17_mayhem);

    void AddComboScaling(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint8 const points = caster->GetComboPoints();
        if (!points)
            return;
        float const perPoint = 0.1495f * float(caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask())) +
            0.097175f * caster->GetTotalAttackPowerValue(BASE_ATTACK);
        if (perPoint > 0.0f)
            SetEffectValue(GetEffectValue() + int32(perPoint * points));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w2c17_mayhem::AddComboScaling, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Tectonic Shockwave: each enemy hit grants the caster one stack of Tectonic Echo.
class spell_wcme_w2c17_tectonic_shockwave : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c17_tectonic_shockwave);

    void GrantEcho(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster || !GetHitUnit())
            return;
        uint32 echo = 0;
        switch (GetSpellInfo()->Id)
        {
            case 285340: echo = 285344; break;
            case 983636: echo = 983637; break;
            case 1589596: echo = 1589597; break;
            default: return;
        }
        caster->CastSpell(caster, echo, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_w2c17_tectonic_shockwave::GrantEcho, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c17_mayhem);`n    RegisterSpellScript(spell_wcme_w2c17_tectonic_shockwave);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 22 (10 Dec 2026; the code parts data batch 22 left out): sql/enchants/294-wave2-code-22.sql
# binds the Ember Touch script.
# - Rocket Launcher (138310, damage spell 289146) and Snapseed (138333, 289330-289336): the attack power share of their
#   spell_bonus_data rows (sql/enchants/292-wave2-data-22.sql) reads ranged attack power, as their tooltips say; the core
#   otherwise reads melee attack power for them.
# - Ember Touch (138340, 289415-289423): the heal adds half the caster's Spirit, before healing bonuses and crit.
# - Cold Blood (40421, 14177): its damage helper 530921 (+20%, sql/enchants/293-wave2-data-22-spells.sql) gives 10% against
#   players, as the tooltip says: a direct hit on a player by a spell in the helper's mask is scaled by 110/120.
Write-Host "Patch: fix wave 2 code batch 22 (Rocket Launcher and Snapseed ranged attack power, Ember Touch Spirit, Cold Blood against players)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 22 (10 Dec 2026). sql/enchants/294-wave2-code-22.sql binds the Ember Touch script.
// Rocket Launcher's damage spell and Snapseed's ranks take their attack power share from ranged attack power.
class wcme_w2c22_spell_data : public GlobalScript
{
public:
    wcme_w2c22_spell_data() : GlobalScript("wcme_w2c22_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == 289146 || (info->Id >= 289330 && info->Id <= 289336))
            info->UseRangedAttackPowerForDamage = true;
    }
};

// Cold Blood: its damage helper 530921 gives 10% (not its 20%) against players.
class wcme_w2c22_unit_hooks : public UnitScript
{
public:
    wcme_w2c22_unit_hooks() : UnitScript("wcme_w2c22_unit_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !target || !attacker || !spellInfo || !target->IsPlayer())
            return;
        AuraEffect const* helper = attacker->GetAuraEffect(530921, EFFECT_1);
        if (!helper || helper->GetAmount() <= 10 || !helper->IsAffectedOnSpell(spellInfo))
            return;
        damage = int32(std::min<int64>(INT32_MAX, int64(damage) * 110 / (100 + helper->GetAmount())));
    }
};

// Ember Touch: the heal adds half the caster's Spirit.
class spell_wcme_w2c22_ember_touch : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c22_ember_touch);

    void AddSpirit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        float const spirit = 0.5f * caster->GetStat(STAT_SPIRIT);
        if (spirit > 0.0f)
            SetEffectValue(GetEffectValue() + int32(spirit));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_w2c22_ember_touch::AddSpirit, EFFECT_0, SPELL_EFFECT_HEAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_w2c22_spell_data();`n    new wcme_w2c22_unit_hooks();`n    RegisterSpellScript(spell_wcme_w2c22_ember_touch);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 23 (10 Dec 2026; the code parts data batch 23 left out). No SQL file: the Improved Blessing
# of Might script is already bound (core SQL, -20042) and the other two parts are core edits.
# - Intensity (40541, 17106-17108): its mana gains (817080, 835358, 835359) give 10/20/30% of base mana, as the text
#   says, not 10/20/30 mana. CoA's copy (1117106-1117108) gives rage through its own spells and is unchanged.
# - Divine Fury (40584, 18530, 18531, 18533-18535): the damage taken increase on the caster's Holy Fire (14914,
#   15261-15267, 25384, 48134, 48135) counts for all the caster's damage of its schools, auto attacks included, not
#   only priest spells. CoA's Holy Fire copies (1114914 and its ranks) have no such debuff.
# - Improved Blessing of Might (40641, 20042, 20045): each rank casts the Shared Might helpers its own trigger fields
#   name (rank 2: 1190073 and 1190074, sql/enchants/296-wave2-data-23-spells.sql), not always rank 1's; a target keeps
#   only one rank's helper.
Write-Host "Patch: fix wave 2 code batch 23 (Intensity base mana, Divine Fury for all damage, Improved Blessing of Might rank 2)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$glyph = "        case 68082:                                         // Glyph of Seal of Command`n"
Edit-Core 'core/src/server/game/Spells/SpellEffects.cpp' $glyph ("        case 817080: case 835358: case 835359:              // Wildcard (patch 55): Intensity`n" + $glyph) 'the base mana percent energize case in Spell::EffectEnergize'
$powerGate = "SPELLFAMILY_POTION`n            && !m_spellInfo->HasAttribute(SPELL_ATTR7_ONLY_IN_SPELLBOOK_UNTIL_LEARNED))`n"
Edit-Core 'core/src/server/game/Spells/SpellEffects.cpp' $powerGate ("SPELLFAMILY_POTION`n            && !m_spellInfo->HasAttribute(SPELL_ATTR7_ONLY_IN_SPELLBOOK_UNTIL_LEARNED)`n            && m_spellInfo->Id != 817080 && m_spellInfo->Id != 835358 && m_spellInfo->Id != 835359)`n") 'the power type gate in Spell::EffectEnergize (Intensity gives mana in Bear Form)'

$holyFireIds = @(14914, 15261, 15262, 15263, 15264, 15265, 15266, 15267, 25384, 48134, 48135)
$holyFireLine1 = ($holyFireIds[0..5] | ForEach-Object { "case $($_):" }) -join ' '
$holyFireLine2 = ($holyFireIds[6..10] | ForEach-Object { "case $($_):" }) -join ' '

$familyAnchor = "    // Check family name and EffectClassMask`n    if (!spell->IsAffected(m_spellInfo->SpellFamilyName, m_spellInfo->Effects[m_effIndex].SpellClassMask))`n"
Edit-Core 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp' $familyAnchor (@"
    // Wildcard (patch 55): Holy Fire's debuff (Divine Fury) raises all the caster's damage of its schools.
    if (GetAuraType() == SPELL_AURA_MOD_DAMAGE_FROM_CASTER)
        switch (m_spellInfo->Id)
        {
            $holyFireLine1
            $holyFireLine2
                return true;
            default:
                break;
        }

"@ + $familyAnchor) 'the family mask test in AuraEffect::IsAffectedOnSpell'

$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
$melee = "            return WildcardIsStampedeMark(aurEff) && WildcardStampedeMarkCounts(aurEff, attacker) &&`n                (aurEff->GetMiscValue() & damageSchoolMask);`n"
Edit-Core $unit $melee (@"
            if (!(aurEff->GetMiscValue() & damageSchoolMask))
                return false;
            if (WildcardIsStampedeMark(aurEff))
                return WildcardStampedeMarkCounts(aurEff, attacker);
            // Wildcard (patch 55): Holy Fire's debuff (Divine Fury) counts for the caster's auto attacks too.
            switch (aurEff->GetId())
            {
                $holyFireLine1
                $holyFireLine2
                    return attacker && attacker->GetGUID() == aurEff->GetCasterGUID();
                default:
                    return false;
            }

"@) 'the auto attack damage-from-caster check (patch 28) in Unit::MeleeDamageBonusTaken'

$paladin = 'core/src/server/coa/AscensionHeroPaladin.cpp'
$handlers = @'
    void HandleAlly(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* paladin = GetTarget();
        Unit* ally = eventInfo.GetProcTarget();
        if (Unit* previous = ObjectAccessor::GetUnit(*paladin, _ally))
            if (previous != ally)
                previous->RemoveAurasDueToSpell(SharedMightAlly, paladin->GetGUID());
        _ally = ally->GetGUID();
        paladin->CastSpell(ally, SharedMightAlly, true, nullptr, aurEff);
    }

    void HandleSelf(AuraEffect const* aurEff, ProcEventInfo&)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), SharedMightSelf, true, nullptr, aurEff);
    }

'@
Edit-Core $paladin $handlers @'
    // Wildcard (patch 55): each rank casts the helper its own trigger field names (rank 2: 1190073 ally,
    // 1190074 self); a target keeps only one rank's helper.
    static constexpr uint32 SharedMightAllyRankTwo = 1190073;
    static constexpr uint32 SharedMightSelfRankTwo = 1190074;

    void GiveSharedMight(Unit* target, AuraEffect const* aurEff, uint32 rankOne, uint32 rankTwo)
    {
        Unit* paladin = GetTarget();
        uint32 shared = aurEff->GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell;
        if (!shared)
            shared = rankOne;
        for (uint32 spell : { rankOne, rankTwo })
            if (spell != shared)
                target->RemoveAurasDueToSpell(spell, paladin->GetGUID());
        paladin->CastSpell(target, shared, true, nullptr, aurEff);
    }

    void HandleAlly(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* paladin = GetTarget();
        Unit* ally = eventInfo.GetProcTarget();
        if (Unit* previous = ObjectAccessor::GetUnit(*paladin, _ally))
            if (previous != ally)
            {
                previous->RemoveAurasDueToSpell(SharedMightAlly, paladin->GetGUID());
                previous->RemoveAurasDueToSpell(SharedMightAllyRankTwo, paladin->GetGUID());
            }
        _ally = ally->GetGUID();
        GiveSharedMight(ally, aurEff, SharedMightAlly, SharedMightAllyRankTwo);
    }

    void HandleSelf(AuraEffect const* aurEff, ProcEventInfo&)
    {
        PreventDefaultAction();
        GiveSharedMight(GetTarget(), aurEff, SharedMightSelf, SharedMightSelfRankTwo);
    }

'@ 'the Shared Might handlers in aura_hero_paladin_improved_blessing_of_might'
}

# ---- Fix wave 2, code batch 24 (10 Dec 2026; the code part data batch 24 left out): sql/enchants/299-wave2-code-24.sql
# binds the script.
# - Shadow Embrace (40793, talent ranks 32385, 32387, 32392-32394): each tick of Drain Life (689 and its ranks to 47857;
#   CoA copy 1100689 and its ranks) and Drain Soul (1120 and its ranks to 47855; CoA copy 1101120 and its ranks) applies
#   the caster's rank debuff (32386, 32388-32391; stacks to 3 from its own row), as the tooltip says. The debuff lands at
#   the start of the tick, so that tick already counts it. CoA's Shadow Embrace (1132385 and its ranks) names only
#   Shadow Bolt and Haunt and is not covered.
Write-Host "Patch: fix wave 2 code batch 24 (Shadow Embrace from Drain Life and Drain Soul ticks)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 24 (10 Dec 2026). sql/enchants/299-wave2-code-24.sql binds it to Drain Life and
// Drain Soul (stock and CoA chains). Each tick applies the caster's Shadow Embrace rank debuff to the target.
class spell_wcme_w2c24_shadow_embrace_drain : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c24_shadow_embrace_drain);

    void ApplyShadowEmbrace(AuraEffect const* /*aurEff*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (!caster || !target || !target->IsAlive() || target->IsImmunedToDamage(caster, GetSpellInfo()))
            return;
        static constexpr std::array<std::pair<uint32, uint32>, 5> ranks = { {
            { 32394, 32391 }, { 32393, 32390 }, { 32392, 32389 }, { 32387, 32388 }, { 32385, 32386 } } };
        for (auto const& [talent, debuff] : ranks)
            if (AuraEffect const* rank = caster->GetAuraEffect(talent, EFFECT_0))
            {
                caster->CastSpell(target, debuff, true, nullptr, rank);
                return;
            }
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_w2c24_shadow_embrace_drain::ApplyShadowEmbrace, EFFECT_ALL,
            SPELL_AURA_ANY);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c24_shadow_embrace_drain);`n")
Set-Content $file $text -NoNewline
}

# ---- Fix wave 2, code batch 26 (10 Dec 2026; the code parts data batch 26 left out): sql/enchants/305-wave2-code-26.sql
# binds the scripts and makes the creatures 43283 and 280522 (with the summoned effects script) and 280165.
# - Bear Attack (37122; talent 281383, enchants 81126 and 1579836): the three bears of each summon (281384, 81127,
#   1579837; creature 43283, a Brown Bear copy) fight the caster's target, and their melee damage follows the caster's
#   level like the core's other level-damage summons.
# - Gravebound Champion (138230, 280520): the champion (creature 280522, a copy of the Necromancer's 500482) is summoned
#   as a guardian of the caster's level and holds 280521, which sends half the damage its owner takes to it.
# - Sun Gate (137869, 280155): leaves the Sun Cleric's gate (creature 50331) and blinks the caster forward, removing
#   roots; allies use the gate as they do the Sun Cleric's (802161).
# - Harvesting Grounds (138229, 280695): an enemy leaving the ground is jumped back to its centre, as the Reaper's copy
#   (705413) does; the summon of the creature 280696, which never existed, is skipped.
# - Falcon's Call (137870, 280160) needs no code: its falcon per enemy works once file 305 makes creature 280165.
Write-Host "Patch: fix wave 2 code batch 26 (Bear Attack bears, Gravebound Champion, Sun Gate, Harvesting Grounds pull-back)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$fungarian = "    Timed(1580417, 43286, Behaviour::Attack, 0, 0, 1580397),`n"
Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' $fungarian ($fungarian + @'
    Timed(281384, 43283, Behaviour::Attack, 0, 0), // Wildcard: patch 55, Bear Attack
    Timed(81127, 43283, Behaviour::Attack, 0, 0), // Wildcard: patch 55, Bear Attack
    Timed(1579837, 43283, Behaviour::Attack, 0, 0), // Wildcard: patch 55, Bear Attack
    Timed(280520, 280522, Behaviour::Attack, 0, 0, 280521), // Wildcard: patch 55, Gravebound Champion

'@) 'the Fungarian row (1580417, 43286) in the summoned effects table'

$levelDamage = "constexpr std::array<uint32, 3> AscensionLevelDamageSummons = {`n"
Edit-Core 'core/src/server/game/Entities/Pet/AscensionLevelDamageSummons.h' $levelDamage (@'
constexpr std::array<uint32, 5> AscensionLevelDamageSummons = {
    43283, // Wildcard (patch 55): Bear Attack's bears
    280522, // Wildcard (patch 55): Gravebound Champion

'@) 'the level-damage summon list'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: fix wave 2, code batch 26 (10 Dec 2026). sql/enchants/305-wave2-code-26.sql binds these scripts.
#include "AscensionSunCleric.h"
#include "DBCStores.h"
#include "DynamicObject.h"
#include "Map.h"
#include "MotionMaster.h"

class spell_wcme_w2c26_sun_gate : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c26_sun_gate);

    void OpenGate(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr)
            AscensionSunCleric::SunGate(player);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_wcme_w2c26_sun_gate::OpenGate, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// The champion is summoned with the ally guardian properties (61), so it takes its owner's level and stats.
class spell_wcme_w2c26_gravebound_champion : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c26_gravebound_champion);

    void SummonChampion(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        WorldLocation const* destination = GetHitDest();
        SummonPropertiesEntry const* guardian = sSummonPropertiesStore.LookupEntry(61);
        if (!caster || !destination || !guardian)
            return;
        PreventHitDefaultEffect(effIndex);
        int32 duration = GetSpellInfo()->GetDuration();
        if (Player* modOwner = caster->GetSpellModOwner())
            modOwner->ApplySpellMod(GetSpellInfo()->Id, SPELLMOD_DURATION, duration);
        caster->GetMap()->SummonCreature(uint32(GetSpellInfo()->Effects[effIndex].MiscValue), *destination, guardian,
            uint32(std::max<int32>(duration, 0)), caster, GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_wcme_w2c26_gravebound_champion::SummonChampion, EFFECT_0,
            SPELL_EFFECT_SUMMON);
    }
};

class spell_wcme_w2c26_harvesting_grounds : public SpellScript
{
    PrepareSpellScript(spell_wcme_w2c26_harvesting_grounds);

    void SkipMissingCreature(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_wcme_w2c26_harvesting_grounds::SkipMissingCreature, EFFECT_1,
            SPELL_EFFECT_SUMMON);
    }
};

// The pull-back of the Reaper's Harvesting Grounds (aura_ascension_reaper_harvesting_grounds), for the general copy.
class spell_wcme_w2c26_harvesting_grounds_aura : public AuraScript
{
    PrepareAuraScript(spell_wcme_w2c26_harvesting_grounds_aura);

    void PullBack(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Aura* aura = GetAura();
        Unit* target = GetTarget();
        Unit* caster = GetCaster();
        if (aura->GetType() != DYNOBJ_AURA_TYPE || aura->IsRemoved() || aura->GetDuration() <= 0 || !target ||
            !target->IsAlive() || !caster || caster->IsFriendlyTo(target) || target->IsImmuneToForcedMovement())
            return;
        DynamicObject* ground = aura->GetDynobjOwner();
        if (!ground || !ground->IsInWorld() || !ground->IsInMap(target) || !ground->InSamePhase(target) ||
            ground->IsWithinDistInMap(target, ground->GetRadius()))
            return;
        target->GetMotionMaster()->MoveJump(ground->GetPositionX(), ground->GetPositionY(), ground->GetPositionZ(),
            20.0f, 5.0f);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_w2c26_harvesting_grounds_aura::PullBack, EFFECT_0,
            SPELL_AURA_MOD_MELEE_RANGED_HASTE, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_w2c26_sun_gate);`n" +
    "    RegisterSpellScript(spell_wcme_w2c26_gravebound_champion);`n" +
    "    RegisterSpellAndAuraScriptPair(spell_wcme_w2c26_harvesting_grounds, spell_wcme_w2c26_harvesting_grounds_aura);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 3 (14 Dec 2026; phase 1 re-read of the wave 1 fixes). No SQL file: both are global hooks.
# - Dark Intent (275493): after a critical strike it casts its crit hit (275496), whose own text says it always
#   critically strikes; it rolled normal spell crit instead.
# - Booming Thunder, Mystic Enchant copy (965305): its Earth Shock buff (965306) gives its damage bonus through
#   spell modifier types 38 (against monsters) and 36 (against players), which the core ignores. Same idea as wave 1
#   group A's hook for the talent's buff (272586), with the players' value too. The Earth Shock that takes the bonus
#   uses the buff up: only its crit damage part is a modifier the core spends, so a shock that did not crit left it
#   on. It is removed a moment later, after that same hit has had its crit damage part.
# - Arcane Gunslinger, Legendary (978227): sql/enchants/318 gives its Arcane Shelling buff (978629) from Arcane Shot.
#   The buff's bonuses are modifier types 38 and 36 too, and its own class mask names only Arcane Barrage; the hook
#   gives Arcane Barrage and Arcane Shot its per-stack values and Arcane Bullet those of 978872, which the text names.
#   Its Agility clause (James 14 Dec 2026, Physical part at 25% of each hit): on the Path of Agility (84865), an
#   Arcane Missiles cast under Missile Barrage (44401 or a CoA copy) gets helper 1190086 (sql/enchants/318): its channel and missile
#   interval are 40% shorter than Missile Barrage's own, and while the helper lasts each missile hit adds 25% of its
#   damage as Physical (helper 1190087) and takes 3 seconds off every Arcane Bullet cooldown.
Write-Host "Patch: ability review batch 3 (Dark Intent crit hit, Booming Thunder enchant copy's Earth Shock bonus, Legendary Arcane Gunslinger)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: ability review batch 3 (14 Dec 2026). Global hooks; no bindings.
class wcme_rb3_dark_intent_crit : public AllSpellScript
{
public:
    wcme_rb3_dark_intent_crit() : AllSpellScript("wcme_rb3_dark_intent_crit", { ALLSPELLHOOK_ON_CALCULATED_TARGET }) { }

    void OnSpellCalculatedTarget(Spell* spell, Unit* /*target*/, TargetInfo& targetInfo) override
    {
        if (spell && spell->GetSpellInfo()->Id == 275496)
            targetInfo.crit = true;
    }
};

class wcme_rb3_booming_thunder_enchant : public UnitScript
{
public:
    wcme_rb3_booming_thunder_enchant() : UnitScript("wcme_rb3_booming_thunder_enchant", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spell) override
    {
        if (!target || !attacker || !spell || damage <= 0 || spell->SpellFamilyName != SPELLFAMILY_SHAMAN)
            return;
        Aura const* buff = attacker->GetAura(965306);
        if (!buff)
            return;
        AuraEffect const* bonus = buff->GetEffect(target->IsControlledByPlayer() ? EFFECT_1 : EFFECT_0);
        if (!bonus || !bonus->IsAffectedOnSpell(spell))
            return;
        damage = damage * (100 + bonus->GetAmount()) / 100;
        attacker->m_Events.AddEventAtOffset([attacker]()
        {
            attacker->RemoveAurasDueToSpell(965306);
        }, 1ms);
    }
};

class wcme_rb3_arcane_shelling_legendary : public UnitScript
{
public:
    wcme_rb3_arcane_shelling_legendary() : UnitScript("wcme_rb3_arcane_shelling_legendary", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spell) override
    {
        if (!target || !attacker || !spell || damage <= 0)
            return;
        std::string_view const name = spell->SpellName[LOCALE_enUS] ? spell->SpellName[LOCALE_enUS] : "";
        bool const barrage = spell->SpellFamilyName == SPELLFAMILY_MAGE && (spell->SpellFamilyFlags[1] & 0x8000) &&
            name == "Arcane Barrage";
        bool const arcaneShot = spell->SpellFamilyName == SPELLFAMILY_HUNTER && (spell->SpellFamilyFlags[0] & 0x800) &&
            name == "Arcane Shot";
        bool const bullet = spell->SpellFamilyName == SPELLFAMILY_HUNTER && (spell->SpellFamilyFlags[0] & 0x20000) &&
            name == "Arcane Bullet";
        if (!barrage && !arcaneShot && !bullet)
            return;
        Aura const* buff = attacker->GetAura(978629);
        SpellInfo const* values = bullet ? sSpellMgr->GetSpellInfo(978872) : sSpellMgr->GetSpellInfo(978629);
        if (!buff || !values)
            return;
        int32 const perStack = values->Effects[target->IsControlledByPlayer() ? EFFECT_1 : EFFECT_0].CalcValue();
        damage = damage * (100 + perStack * int32(buff->GetStackAmount())) / 100;
    }
};

class wcme_rb3_arcane_gunslinger_channel : public AllSpellScript
{
public:
    wcme_rb3_arcane_gunslinger_channel() : AllSpellScript("wcme_rb3_arcane_gunslinger_channel",
        { ALLSPELLHOOK_ON_PREPARE }) { }

    void OnSpellPrepare(Spell* /*spell*/, Unit* caster, SpellInfo const* info) override
    {
        if (!info || !caster || !caster->IsPlayer() || info->SpellFamilyName != SPELLFAMILY_MAGE ||
            !(info->SpellFamilyFlags[0] & 0x800) || !info->IsChanneled())
            return;
        caster->RemoveAurasDueToSpell(1190086);
        if (!caster->HasAura(978227) || !caster->HasAura(84865))
            return;
        SpellInfo const* barrage = nullptr;
        for (uint32 buff : { 44401u, 1144401u, 1244401u })
            if (caster->HasAura(buff))
                barrage = sSpellMgr->GetSpellInfo(buff);
        if (!barrage)
            return;
        int32 const channel = std::max(0, info->GetDuration() + barrage->Effects[EFFECT_0].CalcValue());
        int32 interval = 0;
        for (SpellEffectInfo const& effect : info->Effects)
            if (effect.IsAura(SPELL_AURA_PERIODIC_TRIGGER_SPELL))
                interval = std::max(0, int32(effect.Amplitude) + barrage->Effects[EFFECT_1].CalcValue());
        int32 channelCut = -channel * 40 / 100;
        int32 intervalCut = -interval * 40 / 100;
        caster->CastCustomSpell(caster, 1190086, &channelCut, &intervalCut, nullptr, true);
    }
};

class wcme_rb3_arcane_gunslinger_missiles : public UnitScript
{
public:
    wcme_rb3_arcane_gunslinger_missiles() : UnitScript("wcme_rb3_arcane_gunslinger_missiles", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spell) override
    {
        if (!target || !attacker || !spell || damage <= 0 || spell->SpellFamilyName != SPELLFAMILY_MAGE ||
            !(spell->SpellFamilyFlags[0] & 0x200000) || !attacker->HasAura(1190086))
            return;
        Player* player = attacker->ToPlayer();
        if (!player)
            return;
        int32 const physical = std::max(1, damage * 25 / 100);
        ObjectGuid const victim = target->GetGUID();
        attacker->m_Events.AddEventAtOffset([attacker, victim, physical]()
        {
            Unit* struck = ObjectAccessor::GetUnit(*attacker, victim);
            int32 amount = physical;
            if (struck && struck->IsAlive())
                attacker->CastCustomSpell(struck, 1190087, &amount, nullptr, nullptr, true);
        }, 1ms);
        std::vector<uint32> bullets;
        for (auto const& [id, cooldown] : player->GetSpellCooldownMap())
        {
            SpellInfo const* cooling = sSpellMgr->GetSpellInfo(id);
            if (cooling && cooling->SpellName[LOCALE_enUS] &&
                std::string_view(cooling->SpellName[LOCALE_enUS]) == "Arcane Bullet")
                bullets.push_back(id);
        }
        for (uint32 id : bullets)
            player->ModifySpellCooldown(id, -3000);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_rb3_dark_intent_crit();`n    new wcme_rb3_booming_thunder_enchant();`n    new wcme_rb3_arcane_shelling_legendary();`n    new wcme_rb3_arcane_gunslinger_channel();`n    new wcme_rb3_arcane_gunslinger_missiles();`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 4 (15 Dec 2026; phase 1 re-read of the wave 1 fixes).
# - Eldritch Weapon (270032): its mana restore (Eldritch Effusion, 270043) says it restores a percent of your missing
#   mana; the core's percent energize always uses the maximum. Spell script spell_wcme_missing_mana_pct, bound in
#   sql/enchants/319 to 270043 and the two other Eldritch Effusion restores that promise missing mana (1566938,
#   983708). Other spells with the same data flag, stock Soul Leech among them, keep the core's rule.
# - Grove Ranger (276890): its buff (276891) adds 2 Wild Growth targets per stack (modifier type 23), but the core's
#   Wild Growth script sets a fixed 5 targets (6 with the glyph). The buff's amount, and that of the Reborn enchant's
#   stacks (997542, 1 per stack), is added to that limit; both are still up while Wild Growth picks its targets (they
#   go on the cast hook and the cast proc afterwards). The CoA enchant copy's stacks (1578221) are left out: nothing
#   removes them on use yet.
Write-Host "Patch: ability review batch 4 (Eldritch Weapon missing mana, Grove Ranger Wild Growth targets)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: ability review batch 4 (15 Dec 2026). Bound in sql/enchants/319.
class spell_wcme_missing_mana_pct : public SpellScript
{
    PrepareSpellScript(spell_wcme_missing_mana_pct);

    void HandleEnergize(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* target = GetHitUnit();
        int32 const misc = GetSpellInfo()->Effects[effIndex].MiscValue;
        if (!target || !target->IsAlive() || misc < 0 || misc >= int32(MAX_POWERS))
            return;
        Powers const power = Powers(misc);
        if (target->IsPlayer() && !target->CanReceivePowerFromSpell(power))
            return;
        uint32 const maxPower = target->GetMaxPower(power);
        uint32 const current = target->GetPower(power);
        if (current >= maxPower)
            return;
        uint32 const gain = CalculatePct(maxPower - current, GetEffectValue());
        if (gain)
            GetCaster()->EnergizeBySpell(target, GetSpellInfo()->Id, gain, power);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_missing_mana_pct::HandleEnergize, EFFECT_0,
            SPELL_EFFECT_ENERGIZE_PCT);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_missing_mana_pct);`n")
Set-Content $file $text -NoNewline

$file = 'core/src/server/scripts/Spells/spell_druid.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$limit = "        uint32 const maxTargets = GetCaster()->HasAuraOrTwin(SPELL_DRUID_GLYPH_OF_WILD_GROWTH) ? 6 : 5;`n"
if (([regex]::Matches($text, [regex]::Escape($limit))).Count -ne 1) { throw "Core changed: spell_druid.cpp has no single Wild Growth target limit" }
$grove = @'
        uint32 maxTargets = GetCaster()->HasAuraOrTwin(SPELL_DRUID_GLYPH_OF_WILD_GROWTH) ? 6 : 5;
        // Wildcard: Grove Ranger's stacks (talent 276891, Reborn enchant 997542) add their Wild Growth targets.
        for (uint32 grove : { 276891u, 997542u })
            if (AuraEffect const* stacks = GetCaster()->GetAuraEffect(grove, EFFECT_0))
                maxTargets += uint32(std::max(0, stacks->GetAmount()));
'@
$text = $text.Replace($limit, $grove.Replace("`r`n", "`n") + "`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 8 (16 Dec 2026; phase 1 re-read of the wave 2 batch 1 fixes, #407).
# - Whispers of the Old Gods: the summon script (spell_wcme_old_gods_madness, file 020) is bound to 272951, which is
#   the summon of the plain Whispers talent (272950) as well as of the Legendary (965445, linked to it as a twin). So
#   every Whispers talent holder also got the Legendary's Madness (965471, +8% Magic damage). It is now cast only for a
#   holder of the Legendary; the Void Herald summon (1571328) is unchanged. File 323 turns off the core rule that gave
#   the talent's Madness (272952) without the Madness talent.
# - Companions (Smoldering, Glacial, Voltaic, Adumbral and the rest: talents, CoA copies and enchants, all on
#   spell_wcme_companion): with two held, each one set the pet's school on its own 1 sec tick, so hits flipped between
#   schools, and dropping one reset the pet to physical while the other was still held. Now only the first held in the
#   script's list sets the school and shows its visual; dropping it hands over to the next at once.
Write-Host "Patch: ability review batch 8 (Legendary Madness only for the Legendary, one Companion school at a time)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        if (Unit* caster = GetCaster())
            caster->CastSpell(caster, GetSpellInfo()->Id == 1571328 ? 1571329 : 965471, true);
'@, @'
        Unit* caster = GetCaster();
        uint32 const summon = GetSpellInfo()->Id;
        // Wildcard (patch 55): 272951 is also the Whispers talent's summon; only the Legendary (965445) gives its Madness.
        if (caster && (summon == 1571328 || caster->HasAura(965445)))
            caster->CastSpell(caster, summon == 1571328 ? 1571329 : 965471, true);
'@, 'the Legendary Madness cast in spell_wcme_old_gods_madness')
$edits += ,@(@'
        return GetSpellInfo()->Effects[EFFECT_0].TriggerSpell;
    }
'@, @'
        return GetSpellInfo()->Effects[EFFECT_0].TriggerSpell;
    }

    // Wildcard (patch 55): with several Companions held, only the first of this list sets the school and shows.
    static constexpr std::array<uint32, 15> COMPANIONS = { 81418, 81419, 81420, 81421, 81422, 281958, 281963, 281968,
        281973, 281978, 1581425, 1581445, 1581465, 1581485, 1581505 };

    AuraEffect const* FirstCompanion(bool otherThanThis) const
    {
        for (uint32 id : COMPANIONS)
            if (AuraEffect const* companion = GetTarget()->GetAuraEffect(id, EFFECT_0))
                if (!otherThanThis || companion->GetBase() != GetAura())
                    return companion;
        return nullptr;
    }

    static uint32 VisualOf(AuraEffect const* companion)
    {
        return companion->GetSpellInfo()->Effects[EFFECT_0].TriggerSpell;
    }
'@, 'the visual helper in spell_wcme_companion')
$edits += ,@(@'
    void Tick(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (Creature* pet = HunterPet())
        {
            pet->SetMeleeDamageSchool(SpellSchools(aurEff->GetMiscValue()));
'@, @'
    void Tick(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        AuraEffect const* first = FirstCompanion(false);
        if (first && first->GetBase() != GetAura())
            return;
        if (Creature* pet = HunterPet())
        {
            for (uint32 id : COMPANIONS)
                if (SpellInfo const* other = sSpellMgr->GetSpellInfo(id))
                    if (other->Effects[EFFECT_0].TriggerSpell != Visual())
                        pet->RemoveAurasDueToSpell(other->Effects[EFFECT_0].TriggerSpell);
            pet->SetMeleeDamageSchool(SpellSchools(aurEff->GetMiscValue()));
'@, 'the school tick in spell_wcme_companion')
$edits += ,@(@'
    void Remove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Creature* pet = HunterPet())
        {
            pet->SetMeleeDamageSchool(pet->ToPet()
'@, @'
    void Remove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (AuraEffect const* next = FirstCompanion(true))
        {
            if (Creature* pet = HunterPet())
            {
                pet->SetMeleeDamageSchool(SpellSchools(next->GetMiscValue()));
                if (VisualOf(next) != Visual())
                    pet->RemoveAurasDueToSpell(Visual());
                if (!pet->HasAura(VisualOf(next)))
                    pet->AddAura(VisualOf(next), pet);
            }
            return;
        }
        if (Creature* pet = HunterPet())
        {
            pet->SetMeleeDamageSchool(pet->ToPet()
'@, 'the school reset in spell_wcme_companion::Remove')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 11 (16 Dec 2026; phase 1 re-read of the wave 2 fixes in #410). Bound in sql/enchants/328.
# - Demonic Synergy (283397): its pet buff (283399) targets the summoned demon only. When it lands there, every other
#   living demon under the warlock's control (Wild Imps) gets the same buff, each with its own charge
#   (spell_wcme_demonic_synergy_share). With no summoned demon the buff has no target and nobody gets it.
# - Arcane Arrows (284901): each Arcane Missiles hit cast the buff (284903) again, which refreshed it to its full 10
#   charges. Each cast now adds one charge to what was there, up to the maximum (spell_wcme_arcane_arrows_charge).
# - Savage Defense: the shield (62606, from 62600 and the talent ranks 277401/277402) has no value in the client data,
#   so the stock script (25% of attack power) absorbed nothing. It now absorbs 3% of maximum health plus the talent's
#   share of attack power (8%) from each physical hit; the shield's 3 charges (file 328) end it, or the first hit from a
#   player or a player's pet. A Savage Defense triggered by a crit against either starts 862601 (8 sec), during which
#   crits against them do not trigger it (spell_wcme_savage_defense_pvp). The Reborn shield (1162606) keeps the stock rule.
Write-Host "Patch: ability review batch 11 (Demonic Synergy on Wild Imps, Arcane Arrows charges, Savage Defense shield)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    RegisterSpellScript(spell_wcme_finisher_combo);`n"
$loader = "void AddSC_WcmeEnchantScripts()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single: $($anchor.Split("`n")[0])" }
}
$classes = @'
// Wildcard: ability review batch 11 (16 Dec 2026). Bound in sql/enchants/328.
class spell_wcme_demonic_synergy_share : public SpellScript
{
    PrepareSpellScript(spell_wcme_demonic_synergy_share);

    void ShareWithDemons()
    {
        Unit* caster = GetCaster();
        Unit* demon = GetHitUnit();
        if (!caster || !demon)
            return;
        for (Unit* minion : caster->m_Controlled)
            if (minion && minion != demon && minion->IsAlive() && minion->GetTypeId() == TYPEID_UNIT &&
                minion->GetCreatureType() == CREATURE_TYPE_DEMON)
                caster->AddAura(GetSpellInfo()->Id, minion);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_demonic_synergy_share::ShareWithDemons);
    }
};

class spell_wcme_arcane_arrows_charge : public SpellScript
{
    PrepareSpellScript(spell_wcme_arcane_arrows_charge);

    uint8 _chargesBefore = 0;

    Aura* Buff()
    {
        Unit* target = GetHitUnit();
        Unit* caster = GetCaster();
        return target && caster ? target->GetAura(GetSpellInfo()->Id, caster->GetGUID()) : nullptr;
    }

    void RememberCharges(SpellMissInfo /*missInfo*/)
    {
        Aura const* buff = Buff();
        _chargesBefore = buff ? buff->GetCharges() : 0;
    }

    void AddOneCharge()
    {
        if (Aura* buff = Buff())
            buff->SetCharges(std::min<uint8>(buff->CalcMaxCharges(), _chargesBefore + 1));
    }

    void Register() override
    {
        BeforeHit += BeforeSpellHitFn(spell_wcme_arcane_arrows_charge::RememberCharges);
        AfterHit += SpellHitFn(spell_wcme_arcane_arrows_charge::AddOneCharge);
    }
};

class spell_wcme_savage_defense_pvp : public AuraScript
{
    PrepareAuraScript(spell_wcme_savage_defense_pvp);

    static constexpr uint32 PLAYER_COOLDOWN = 862601;

    static bool AgainstPlayer(ProcEventInfo const& eventInfo)
    {
        Unit const* victim = eventInfo.GetActionTarget();
        return victim && victim->GetCharmerOrOwnerPlayerOrPlayerItself();
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return !AgainstPlayer(eventInfo) || !GetTarget()->HasAura(PLAYER_COOLDOWN);
    }

    void StartPlayerCooldown(ProcEventInfo& eventInfo)
    {
        if (AgainstPlayer(eventInfo))
            GetTarget()->CastSpell(GetTarget(), PLAYER_COOLDOWN, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_savage_defense_pvp::CheckProc);
        AfterProc += AuraProcFn(spell_wcme_savage_defense_pvp::StartPlayerCooldown);
    }
};

'@
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_demonic_synergy_share);`n" +
    "    RegisterSpellScript(spell_wcme_arcane_arrows_charge);`n    RegisterSpellScript(spell_wcme_savage_defense_pvp);`n")
Set-Content $file $text -NoNewline

$file = 'core/src/server/scripts/Spells/spell_druid.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$absorb = @'
    void Absorb(AuraEffect* aurEff, DamageInfo& /*dmgInfo*/, uint32& absorbAmount)
    {
        absorbAmount = uint32(CalculatePct(GetTarget()->GetTotalAttackPowerValue(BASE_ATTACK), absorbPct));
        aurEff->SetAmount(0);
    }
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($absorb))).Count -ne 1) { throw "Core changed: spell_druid.cpp has no single Savage Defense Absorb" }
$wildcard = @'
    void Absorb(AuraEffect* aurEff, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* target = GetTarget();
        // Wildcard (patch 55): 62606 has no value of its own. Per the talent: 3% of maximum health plus the talent's
        // share of attack power from each of the shield's charges (file 328), one hit from a player or a player's pet.
        if (GetId() == 62606)
        {
            int32 healthPct = 0;
            int32 attackPowerPct = 0;
            for (uint32 source : { 277402u, 277401u, 62600u })
                if (Aura const* talent = target->GetAura(source))
                {
                    attackPowerPct = talent->GetSpellInfo()->Effects[EFFECT_0].CalcValue(target);
                    healthPct = talent->GetSpellInfo()->Effects[EFFECT_1].CalcValue(target);
                    break;
                }
            absorbAmount = uint32(CalculatePct(target->GetMaxHealth(), std::max(0, healthPct)) +
                CalculatePct(target->GetTotalAttackPowerValue(BASE_ATTACK), std::max(0, attackPowerPct)));
            if (dmgInfo.GetAttacker() && dmgInfo.GetAttacker()->GetCharmerOrOwnerPlayerOrPlayerItself())
                aurEff->SetAmount(0);
            return;
        }
        absorbAmount = uint32(CalculatePct(target->GetTotalAttackPowerValue(BASE_ATTACK), absorbPct));
        aurEff->SetAmount(0);
    }
'@
$text = $text.Replace($absorb, $wildcard.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 12 (16 Dec 2026; the last #410 rows, then the first priority-1 code rows).
# - Adrenaline Junkie (285279, the Uncommon talent; the Epic 1589466 was already on this script): finishers have 4% per
#   combo point (the talent's own number) to take 6 sec off Adrenaline Rush (stock and CoA, by name). Bound in
#   sql/enchants/329, with its spell_proc row.
# - Celestial Bane (57849/57850/57851): its two bonuses were read by nothing. Nature damage, direct and periodic, against
#   a target with your Insect Swarm gains the rank's percent; Arcane spells against a target with your Moonfire gain
#   the same percent of crit chance. Added to the Warcraft Reborn condition hooks (they test the talent first, then
#   walk the target's auras).
# - Aether Mangle (939000-939009, Mystic Enchant 850068): like Storm Mangle, the rank spell is only a book entry and the
#   Cat and Bear spells (939020+, 939040+) come from the core's entry-spell table, which had no Aether rows, so they
#   were never taught. Rows added (patch 43 keeps its copy of the table in step).
Write-Host "Patch: ability review batch 12 (Adrenaline Junkie, Celestial Bane, Aether Mangle teaching)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        if (!roll_chance_i((GetId() == 979080 || GetId() == 983475 ? 10 : 20) * points))
'@, @'
        if (!roll_chance_i((GetId() == 285279 ? 4 : GetId() == 979080 || GetId() == 983475 ? 10 : 20) * points))
'@, 'the chance per combo point in spell_wcme_finisher_combo')
$edits += ,@(@'
            case 1589466:
                WcmeCutCooldownByName(owner, "Adrenaline Rush", 12000);
                break;
'@, @'
            case 1589466:
                WcmeCutCooldownByName(owner, "Adrenaline Rush", 12000);
                break;
            case 285279:
                WcmeCutCooldownByName(owner, "Adrenaline Rush", 6000);
                break;
'@, 'the Adrenaline Junkie case in spell_wcme_finisher_combo')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline

$file = 'core/src/server/coa/AscensionWarcraftRebornConditions.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    constexpr std::array<uint32, 3> IMPROVED_INSECT_SWARM = { 1157849, 1157850, 1157851 };
'@, @'
    constexpr std::array<uint32, 3> IMPROVED_INSECT_SWARM = { 1157849, 1157850, 1157851 };
    constexpr std::array<uint32, 3> CELESTIAL_BANE = { 57851, 57850, 57849 };
'@, 'Improved Insect Swarm ranks')
$edits += ,@(@'
    flag96 const INSECT_SWARM_FLAGS(0x00200000, 0, 0);
'@, @'
    flag96 const INSECT_SWARM_FLAGS(0x00200000, 0, 0);
    flag96 const MOONFIRE_FLAGS(0x00000002, 0, 0);
'@, 'Insect Swarm flags')
$edits += ,@(@'
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }
'@, @'
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    static int32 CelestialBaneVersus(Unit const* target, Unit const* attacker, SpellInfo const* spellInfo)
    {
        if (!(spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_NATURE))
            return 0;
        int32 const bane = RankAmount(attacker, CELESTIAL_BANE, EFFECT_0);
        return bane && HasOwnAura(target, attacker, SPELLFAMILY_DRUID, INSECT_SWARM_FLAGS) ? bane : 0;
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!target || !attacker || !spellInfo || !damage || !attacker->IsPlayer() || target == attacker ||
            spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL))
            return;
        if (int32 const pct = CelestialBaneVersus(target, attacker, spellInfo))
            AddPct(damage, pct);
    }
'@, 'damage hook list')
$edits += ,@(@'
            pct += RankAmount(attacker, IMPROVED_INSECT_SWARM, EFFECT_0);

        if (pct)
'@, @'
            pct += RankAmount(attacker, IMPROVED_INSECT_SWARM, EFFECT_0);
        pct += CelestialBaneVersus(target, attacker, spellInfo);

        if (pct)
'@, 'Improved Insect Swarm damage bonus')
$edits += ,@(@'
            chance += float(RankAmount(caster, POINT_OF_NO_ESCAPE, EFFECT_0));
    }
'@, @'
            chance += float(RankAmount(caster, POINT_OF_NO_ESCAPE, EFFECT_0));
        if (caster && target && caster->IsPlayer() && (spell->GetSpellInfo()->GetSchoolMask() & SPELL_SCHOOL_MASK_ARCANE))
            if (int32 const bane = RankAmount(caster, CELESTIAL_BANE, EFFECT_1))
                if (HasOwnAura(target, caster, SPELLFAMILY_DRUID, MOONFIRE_FLAGS))
                    chance += float(bane);
    }
'@, 'Point of No Escape crit bonus')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionWarcraftRebornConditions.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline

$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$size = "constexpr std::array<EntrySpells, 31> ENTRY_SPELLS = { {`n"
$storm = "    { 850073, { 939300 } },`n"
foreach ($anchor in @($size, $storm)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionWildcard.cpp has no single: $($anchor.Trim())" }
}
$aether = "    { 850068, { 939000 } },`n"
foreach ($rank in 0..9) { $aether += "    { $(939000 + $rank), { $(939020 + $rank), $(939040 + $rank) } },`n" }
$text = $text.Replace($size, $size.Replace('31', '42'))
$text = $text.Replace($storm, $aether + $storm)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 13 (17 Dec 2026; priority-1 code rows: the Mangle and Spree copies). Bound in sql/enchants/330.
# - Dusk, Dawn, Flame and Frost Mangle (939060/939120/939180/939240, Mystic Enchants 850069-850072): like Aether Mangle
#   (batch 12), the rank spell is only a book entry and the Cat (+20) and Bear (+40) spells come from the core's
#   entry-spell table, which had no rows for them, so they were never taught. Rows added (patch 43's copy in step).
# - Flare, Storm, Void, Dawn and Aether Spree (913450/913456/913459/913462/913465): copies of Frost Spree with no script,
#   so they did nothing. The Frost Spree script now strikes with the spell after the one it runs for (each Spree's
#   Blitz, the next id), and file 330 binds it to the five copies. The cast's first strike now lands once, not once
#   per enemy in range (Frost Spree too), so a cast is 1 + 4 strikes as the tooltips say.
Write-Host "Patch: ability review batch 13 (Mangle copies teaching, Spree copies)"
& {
$file = 'core/src/server/coa/AscensionWildcard.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$size = "constexpr std::array<EntrySpells, 42> ENTRY_SPELLS = { {`n"
$storm = "    { 850073, { 939300 } },`n"
foreach ($anchor in @($size, $storm)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionWildcard.cpp has no single: $($anchor.Trim())" }
}
$rows = ''
foreach ($mangle in @(@(850069, 939060), @(850070, 939120), @(850071, 939180), @(850072, 939240))) {
    $rows += "    { $($mangle[0]), { $($mangle[1]) } },`n"
    foreach ($rank in 0..9) { $rows += "    { $($mangle[1] + $rank), { $($mangle[1] + 20 + $rank), $($mangle[1] + 40 + $rank) } },`n" }
}
$text = $text.Replace($size, $size.Replace('42', '86'))
$text = $text.Replace($storm, $rows + $storm)
Set-Content $file $text -NoNewline

$file = 'core/src/server/coa/AscensionWildcardFrostSpree.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$validate = @'
    bool Validate(SpellInfo const*) override
    {
        return ValidateSpellInfo({FrostBlitz});
    }
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($validate))).Count -ne 2) { throw "Core changed: AscensionWildcardFrostSpree.cpp has not exactly two Frost Blitz Validate blocks" }
$text = $text.Replace($validate, @'
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({spellInfo->Id + 1});
    }
'@.Replace("`r`n", "`n"))
$edits = @()
$edits += ,@(@'
void FrostSpreeAssault(Unit* caster, Unit* target)
'@, @'
void FrostSpreeAssault(Unit* caster, Unit* target, uint32 blitz)
'@, 'FrostSpreeAssault signature')
$edits += ,@(@'
    caster->CastSpell(target, FrostBlitz, true);
'@, @'
    caster->CastSpell(target, blitz, true);
'@, 'Frost Blitz cast')
$edits += ,@(@'
            FrostSpreeAssault(GetTarget(), target);
'@, @'
            FrostSpreeAssault(GetTarget(), target, GetId() + 1);
'@, 'periodic assault')
$edits += ,@(@'
    void HandleDummy(SpellEffIndex)
    {
        if (Unit* target = GetHitUnit())
            FrostSpreeAssault(GetCaster(), target);
    }
'@, @'
    void HandleDummy(SpellEffIndex)
    {
        Unit* target = GetHitUnit();
        if (!target || _assaulted)
            return;
        _assaulted = true;
        FrostSpreeAssault(GetCaster(), target, GetSpellInfo()->Id + 1);
    }

    bool _assaulted = false;
'@, 'first assault')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionWildcardFrostSpree.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 14 (17 Dec 2026; priority-1 code rows: the Execution and thirst copies). Bound in sql/enchants/331.
# - Burning, Frozen, Storming, Shadowy, Righteous and Arcane Execution (913060-913119, six chains of ten): copies of
#   Execute with no script, and their damage spells (913474-913479) were never cast. spell_warr_execute now casts each
#   chain's own damage spell at 65% of Execute's amount (the copies' tooltips), and file 331 binds the six chains.
# - Bloodthirst and its copies Flamethirst, Hailthirst, Stormthirst, Duskthirst, Dawnthirst, Manathirst (910300-910400):
#   each bleed of yours on the target adds 8% damage, up to 40% (the tooltips; read by nothing before). File 331 binds
#   the six copies, which had no script, so they hit for their raw percent as flat damage and never healed.
Write-Host "Patch: ability review batch 14 (Execution copies, thirst copies and Bloodthirst's bleed bonus)"
& {
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    return float(best);
}
// -5308 - Execute
'@, @'
    return float(best);
}

// Wildcard (patch 55): the Execution copies cast their own damage spell, one per chain.
static uint32 WcmeExecuteDamageSpell(SpellInfo const* spellInfo)
{
    uint32 const first = spellInfo->GetFirstRankSpell()->Id;
    if (first >= 913060 && first <= 913110 && (first - 913060) % 10 == 0)
        return 913474 + (first - 913060) / 10;
    return SPELL_WARRIOR_EXECUTE;
}

static int32 WcmeBloodthirstBleedPct(Unit* caster, Unit* target)
{
    int32 bleeds = 0;
    for (auto const& [id, app] : target->GetAppliedAuras())
        if (app->GetBase()->GetCasterGUID() == caster->GetGUID() &&
            (app->GetBase()->GetSpellInfo()->GetAllEffectsMechanicMask() & (1ULL << MECHANIC_BLEED)))
            ++bleeds;
    return std::min(bleeds, 5) * 8;
}
// -5308 - Execute
'@, 'the Execute spell power helper')
$edits += ,@(@'
                    caster->SendSpellMiss(target, SPELL_WARRIOR_EXECUTE, missInfo);
'@, @'
                    caster->SendSpellMiss(target, WcmeExecuteDamageSpell(GetSpellInfo()), missInfo);
'@, 'the Execute miss message')
$edits += ,@(@'
            caster->CastCustomSpell(target, SPELL_WARRIOR_EXECUTE, &bp, nullptr, nullptr, true, nullptr, nullptr, GetOriginalCaster()->GetGUID());
'@, @'
            uint32 const damageSpell = WcmeExecuteDamageSpell(spellInfo);
            if (damageSpell != SPELL_WARRIOR_EXECUTE)
                bp = CalculatePct(bp, 65);
            caster->CastCustomSpell(target, damageSpell, &bp, nullptr, nullptr, true, nullptr, nullptr, GetOriginalCaster()->GetGUID());
'@, 'the Execute damage cast')
$edits += ,@(@'
        ApplyPct(damage, GetCaster()->GetTotalAttackPowerValue(BASE_ATTACK));

        if (Unit* target = GetHitUnit())
        {
'@, @'
        ApplyPct(damage, GetCaster()->GetTotalAttackPowerValue(BASE_ATTACK));

        if (Unit* target = GetHitUnit())
        {
            AddPct(damage, WcmeBloodthirstBleedPct(GetCaster(), target));
'@, 'the Bloodthirst damage step')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_warrior.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 15 group A (17 Dec 2026; class-copy scripts the Wildcard ids lacked). Bound in sql/enchants/332.
# - Ancient of War (281261): the form now holds its own movement slow (281262, 50%) for the caster, as the class copy
#   504222 does with 504369. The slow is no longer saved with the character, so it cannot outlive the form.
# - Backtrack (280080): the mark records the enemy's spot and pulls it back there when it expires (the class copy's
#   aura_ascension_backtrack); the clone summon in effect 0 (its creature does not exist) is dropped as for 706973.
# - Bonds of Justice (280100): a Wildcard copy of the Starcaller tether (680705), whose script only runs for class 26.
#   Checked every 0.25 sec; at 10 yd or on expiry the target is pulled to you and hit by 280101.
# - Build: Firepot Drone (289190): the Tinker build script and drone AI now accept a Hero for this id. The drone's
#   bombs deal the tooltip's amount (base x Tinker level curve + 55% fire spell power + 17.5% ranged attack power).
# - Dimensional Divergence (281120): the swap script runs for a Hero on this id and uses its own slow and speed
#   (281122, 281123); the data teleports are dropped as for 802790.
Write-Host "Patch: ability review batch 15 group A (Ancient of War, Backtrack, Bonds of Justice, Firepot Drone, Dimensional Divergence)"
& {
$file = 'core/src/server/coa/AscensionPrimalistAncientWar.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    AncientMovement = 504369
};
'@, @'
    AncientMovement = 504369,
    WildcardAncientOfWar = 281261,
    WildcardAncientMovement = 281262
};
'@, 'the Ancient of War spell list')
$edits += ,@(@'
            info->Effects[EFFECT_1].ApplyAuraName = SPELL_AURA_ADD_PCT_MODIFIER;
    }
'@, @'
            info->Effects[EFFECT_1].ApplyAuraName = SPELL_AURA_ADD_PCT_MODIFIER;
        if (info->Id == WildcardAncientMovement)
        {
            info->AttributesCu &= ~SPELL_ATTR0_CU_FORCE_AURA_SAVING;
            info->AttributesCu |= SPELL_ATTR0_CU_AURA_CANNOT_BE_SAVED;
        }
    }
'@, 'the Ancient of War metadata hook')
$edits += ,@(@'
    bool Validate(SpellInfo const*) override { return ValidateSpellInfo({AncientMovement}); }

    void Apply(AuraEffect const* effect, AuraEffectHandleModes)
    {
        if (GetTarget() == GetCaster())
            GetTarget()->CastSpell(GetTarget(), AncientMovement, TRIGGERED_FULL_MASK, nullptr, effect);
    }

    void Remove(AuraEffect const*, AuraEffectHandleModes)
    {
        GetTarget()->RemoveAurasDueToSpell(AncientMovement, GetCasterGUID());
    }
'@, @'
    bool Validate(SpellInfo const*) override
    {
        return ValidateSpellInfo({AncientMovement, WildcardAncientMovement});
    }

    uint32 Movement() const { return GetId() == WildcardAncientOfWar ? WildcardAncientMovement : AncientMovement; }

    void Apply(AuraEffect const* effect, AuraEffectHandleModes)
    {
        if (GetTarget() == GetCaster())
            GetTarget()->CastSpell(GetTarget(), Movement(), TRIGGERED_FULL_MASK, nullptr, effect);
    }

    void Remove(AuraEffect const*, AuraEffectHandleModes)
    {
        GetTarget()->RemoveAurasDueToSpell(Movement(), GetCasterGUID());
    }
'@, 'the Ancient of War movement hooks')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionPrimalistAncientWar.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionChronomancerMovement.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    Backtrack = 706973,
'@, @'
    Backtrack = 706973,
    WildcardBacktrack = 280080,
'@, 'Backtrack spell id')
$edits += ,@(@'
        if (!info || info->SpellFamilyName != 28)
            return;
        if (info->Id == Backtrack)
'@, @'
        if (info && info->Id == WildcardBacktrack)
        {
            info->Effects[EFFECT_0].Effect = 0;
            info->_InitializeExplicitTargetMask();
        }
        if (!info || info->SpellFamilyName != 28)
            return;
        if (info->Id == Backtrack)
'@, 'Backtrack contract')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionChronomancerMovement.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionStarcallerContracts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "    if (!info || info->SpellFamilyName != 32)`n        return;`n    uint32 id = info->Id;`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionStarcallerContracts.cpp has no single Starcaller family check" }
$tether = @'
    if (info && info->Id == 280100)
    {
        info->Effects[EFFECT_0].ApplyAuraName = SPELL_AURA_PERIODIC_DUMMY;
        info->Effects[EFFECT_0].Amplitude = 250;
    }
'@
$text = $text.Replace($anchor, $tether.Replace("`r`n", "`n") + "`n" + $anchor)
Set-Content $file $text -NoNewline

$file = 'core/src/server/coa/AscensionStarcallerAuras.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    RegisterSpellScript(aura_ascension_starcaller_absorb);`n"
$loader = "}`nvoid AddSC_AscensionStarcallerAuras()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionStarcallerAuras.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): Bonds of Justice (280100) for any class; the Starcaller copy's script needs class 26.
class spell_wcme_bonds_of_justice : public AuraScript
{
    PrepareAuraScript(spell_wcme_bonds_of_justice);
    bool Validate(SpellInfo const*) override { return ValidateSpellInfo({280101}); }
    bool _pulled = false;
    void Pull()
    {
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (_pulled || !caster || !caster->IsAlive() || !target->IsAlive() || !caster->IsInMap(target))
            return;
        _pulled = true;
        Position destination = caster->GetNearPosition(2, 0);
        if (!target->IsImmunedToDamage(caster, GetSpellInfo()) && !target->HasUnitState(UNIT_STATE_ROOT) &&
            !target->IsImmuneToForcedMovement())
            target->GetMotionMaster()->MoveJump(destination.GetPositionX(), destination.GetPositionY(),
                                                destination.GetPositionZ(), 15, 8);
        caster->CastSpell(target, 280101, true);
    }
    void Tick(AuraEffect const*)
    {
        Unit* caster = GetCaster();
        if (caster && caster->GetDistance(GetTarget()) >= 10)
            Pull(), GetAura()->Remove();
    }
    void HandleRemove(AuraEffect const*, AuraEffectHandleModes)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_EXPIRE)
            Pull();
    }
    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_bonds_of_justice::Tick, EFFECT_0,
                                                 SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_bonds_of_justice::HandleRemove, EFFECT_0,
                                                SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_bonds_of_justice);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionTinkerAbilities.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        Player* player = Owner(GetCaster());
        if (!player)
            return;
        uint32 id = GetSpellInfo()->Id;
        auto type = GetSpellInfo()->Effects[index].Effect;
'@, @'
        Player* player = GetSpellInfo()->Id == 289190 ? GetCaster()->ToPlayer() : Owner(GetCaster());
        if (!player)
            return;
        uint32 id = GetSpellInfo()->Id;
        auto type = GetSpellInfo()->Effects[index].Effect;
'@, 'build owner check')
$edits += ,@(@'
            id == 500535 || id == 500600;
'@, @'
            id == 500535 || id == 500600 || id == 289190;
'@, 'build summon check')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionTinkerAbilities.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline

$file = 'core/src/server/coa/AscensionTinkerSummons.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    if (spell == 500600) entry = 226112;
'@, @'
    if (spell == 500600 || spell == 289190) entry = 226112;
'@, 'Firepot Drone entry')
$edits += ,@(@'
    if (spell == 500535 || spell == 802477 || spell == 500600)
        duration = 15000;
'@, @'
    if (spell == 500535 || spell == 802477 || spell == 500600 || spell == 289190)
        duration = 15000;
'@, 'Firepot Drone duration')
$edits += ,@(@'
        if (spell == 500600)
            position.Relocate(
'@, @'
        if (spell == 500600 || spell == 289190)
            position.Relocate(
'@, 'Firepot Drone height')
$edits += ,@(@'
        Player* player = Owner(summoner ? summoner->ToUnit() : nullptr);
        if (!player)
            return;
        owner = player->GetGUID();
'@, @'
        Player* player = Owner(summoner ? summoner->ToUnit() : nullptr);
        if (!player && summoner && me->GetEntry() == 226112)
            player = summoner->ToPlayer();
        if (!player)
            return;
        owner = player->GetGUID();
'@, 'device owner check')
$edits += ,@(@'
            Cast(me,enemy,id);
            if (id == 802477)
'@, @'
            if (id == 500601 && spell == 289190 && !Owner(player))
                WildcardFirepot(player,enemy);
            else
                Cast(me,enemy,id);
            if (id == 802477)
'@, 'device explosion cast')
$edits += ,@(@'
    void DropFirepot(Player* player)
    {
'@, @'
    void WildcardFirepot(Player* player, Unit* enemy)
    {
        float level = player->GetLevel();
        float curve = .0267291844060354f + .0048541098014737f * level + .0001859597762293f * level * level;
        int32 damage = int32(sSpellMgr->AssertSpellInfo(500601)->Effects[EFFECT_0].CalcValue(me) * curve +
            .55f * std::max(0,player->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_FIRE)) +
            .175f * player->GetTotalAttackPowerValue(RANGED_ATTACK));
        if (enemy->IsAlive())
            me->CastCustomSpell(enemy,500601,&damage,nullptr,nullptr,true,nullptr,nullptr,player->GetGUID());
    }
    void DropFirepot(Player* player)
    {
'@, 'firepot drop')
$edits += ,@(@'
        for (Unit* enemy : targets)
            Cast(me,enemy,500601);
'@, @'
        for (Unit* enemy : targets)
            if (spell == 289190 && !Owner(player))
                WildcardFirepot(player,enemy);
            else
                Cast(me,enemy,500601);
'@, 'firepot drop cast')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionTinkerSummons.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionChronomancerTalents.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    SPELL_DIVERGENCE_SPEED = 803703,
'@, @'
    SPELL_DIVERGENCE_SPEED = 803703,
    SPELL_WILDCARD_DIVERGENCE = 281120,
    SPELL_WILDCARD_DIVERGENCE_SLOW = 281122,
    SPELL_WILDCARD_DIVERGENCE_SPEED = 281123,
'@, 'Dimensional Divergence spell ids')
$edits += ,@(@'
bool CanSwapPlayers(Player* player, Player* target)
{
    if (!player || !target || player == target || !UsesAscensionClassMechanics(player, CLASS_CHRONOMANCER) ||
'@, @'
bool CanSwapPlayers(Player* player, Player* target, bool wildcard = false)
{
    if (!player || !target || player == target ||
        (!wildcard && !UsesAscensionClassMechanics(player, CLASS_CHRONOMANCER)) ||
'@, 'swap class check')
$edits += ,@(@'
        return ValidateSpellInfo({SPELL_DIVERGENCE_SLOW, SPELL_DIVERGENCE_SPEED});
    }

    SpellCastResult CheckSwap()
    {
        Unit* target = GetExplTargetUnit();
        return CanSwapPlayers(GetCaster()->ToPlayer(), target ? target->ToPlayer() : nullptr)
'@, @'
        return ValidateSpellInfo({SPELL_DIVERGENCE_SLOW, SPELL_DIVERGENCE_SPEED, SPELL_WILDCARD_DIVERGENCE_SLOW,
            SPELL_WILDCARD_DIVERGENCE_SPEED});
    }

    bool Wildcard() { return GetSpellInfo()->Id == SPELL_WILDCARD_DIVERGENCE; }

    SpellCastResult CheckSwap()
    {
        Unit* target = GetExplTargetUnit();
        return CanSwapPlayers(GetCaster()->ToPlayer(), target ? target->ToPlayer() : nullptr, Wildcard())
'@, 'Dimensional Divergence cast check')
$edits += ,@(@'
        if (!CanSwapPlayers(player, target))
            return;
'@, @'
        if (!CanSwapPlayers(player, target, Wildcard()))
            return;
'@, 'Dimensional Divergence swap check')
$edits += ,@(@'
            player->CastSpell(target, SPELL_DIVERGENCE_SLOW, true);
            if (target->HasAura(SPELL_DIVERGENCE_SLOW, player->GetGUID()))
                player->CastSpell(player, SPELL_DIVERGENCE_SPEED, true);
'@, @'
            uint32 const slow = Wildcard() ? SPELL_WILDCARD_DIVERGENCE_SLOW : SPELL_DIVERGENCE_SLOW;
            player->CastSpell(target, slow, true);
            if (target->HasAura(slow, player->GetGUID()))
                player->CastSpell(player, Wildcard() ? SPELL_WILDCARD_DIVERGENCE_SPEED : SPELL_DIVERGENCE_SPEED, true);
'@, 'Dimensional Divergence slow')
$edits += ,@(@'
void ApplyAscensionChronomancerTalentContracts(SpellInfo* info)
{
    if (info->SpellFamilyName != 28)
        return;
'@, @'
void ApplyAscensionChronomancerTalentContracts(SpellInfo* info)
{
    if (info->Id == SPELL_WILDCARD_DIVERGENCE)
    {
        info->Effects[EFFECT_1].Effect = 0;
        info->Effects[EFFECT_2].Effect = 0;
        info->_InitializeExplicitTargetMask();
    }
    if (info->SpellFamilyName != 28)
        return;
'@, 'Chronomancer talent contracts')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionChronomancerTalents.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 15 group B (17 Dec 2026; priority-1 code rows: Blood Drinker, Bloody Resets, Blunt Force
#      Trauma, Defiance, Desperation). Bound in sql/enchants/332 (group B part).
# - Blood Drinker (283624, the talent and Uncommon enchant): the Epic hook in wcme_epic_batch3_spells checked 965389
#   only. Bloodthirst now also spends Taste for Blood with 283624 and heals for 25% of attack power plus spell power.
# - Bloody Resets (276300): Hemorrhage and Ghostly Strike hits roll your Sword and Board talent's chance (10% a rank);
#   a success resets Shield Slam and gives the talent's buff (spell_wcme_bloody_resets).
# - Blunt Force Trauma (283508, Epic 958872): Damage Shield deals the bleed's per-stack bonus (283510 / 987149 effect 1,
#   read by nothing before) and 40% extra threat (the rulebook default; no amount in the data).
# - Defiance (280010): damage taken falls by 10% at full health to 40% near death instead of a flat 40%.
# - Desperation (282063): Bloodthirst strikes again for up to 45% of its damage by your missing health (33% on players).
Write-Host "Patch: ability review batch 15 group B (Blood Drinker, Bloody Resets, Blunt Force Trauma, Defiance, Desperation)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        if (caster->HasAura(965389) && WcmeNamed(info, "Bloodthirst") && !spell->IsTriggered())
'@, @'
        if (WcmeHasAnyAura(caster, { 965389, 283624 }) && WcmeNamed(info, "Bloodthirst") && !spell->IsTriggered())
'@, 'Blood Drinker check')
$edits += ,@(@'
                int32 const heal = int32(caster->CountPctFromMaxHealth(3) + caster->GetTotalAttackPowerValue(BASE_ATTACK) * 0.25f);
'@, @'
                float const attackPower = caster->GetTotalAttackPowerValue(BASE_ATTACK);
                int32 const heal = caster->HasAura(965389) ?
                    int32(caster->CountPctFromMaxHealth(3) + attackPower * 0.25f) :
                    int32((attackPower + float(caster->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_MAGIC))) * 0.25f);
'@, 'Blood Drinker heal')
$edits += ,@(@'
// Relentless (986052): Shield Slam awards 2 combo points and Shield Block 5 (on your target), Eviscerate has a 20% chance
'@, @'
// Wildcard (patch 55): Bloody Resets (276300): Hemorrhage and Ghostly Strike hits roll your Sword and Board talent's
// chance (10% a rank); a success resets Shield Slam (category 1209) and gives the talent's buff.
class spell_wcme_bloody_resets : public AuraScript
{
    PrepareAuraScript(spell_wcme_bloody_resets);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && GetTarget()->IsPlayer() && WcmeNamedAny(spell, { "Hemorrhage", "Ghostly Strike" });
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        uint32 talent = 0;
        for (uint32 id : { 46953u, 46952u, 46951u, 1146953u, 1146952u, 1146951u, 1246953u, 1246952u, 1246951u })
            if (player->HasSpell(id) && (!talent || id % 10 > talent % 10))
                talent = id;
        SpellInfo const* talentInfo = talent ? sSpellMgr->GetSpellInfo(talent) : nullptr;
        if (!talentInfo || !talentInfo->Effects[EFFECT_0].TriggerSpell || !roll_chance_i(int32(10 * (talent % 10))))
            return;
        player->RemoveCategoryCooldown(1209);
        player->CastSpell(player, talentInfo->Effects[EFFECT_0].TriggerSpell, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_bloody_resets::CheckProc);
        OnProc += AuraProcFn(spell_wcme_bloody_resets::HandleProc);
    }
};

// Relentless (986052): Shield Slam awards 2 combo points and Shield Block 5 (on your target), Eviscerate has a 20% chance
'@, 'Relentless header')
$edits += ,@(@'
    RegisterSpellScript(spell_wcme_relentless);
'@, @'
    RegisterSpellScript(spell_wcme_relentless);
    RegisterSpellScript(spell_wcme_bloody_resets);
'@, 'Relentless register line')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        int32 damage = CalculatePct(int32(GetTarget()->GetShieldBlockValue()), aurEff->GetAmount());
        GetTarget()->CastCustomSpell(SPELL_WARRIOR_DAMAGE_SHIELD_DAMAGE, SPELLVALUE_BASE_POINT0, damage, eventInfo.GetProcTarget(), true, nullptr, aurEff);
'@, @'
        int32 damage = CalculatePct(int32(GetTarget()->GetShieldBlockValue()), aurEff->GetAmount());
        // Wildcard (patch 55): Blunt Force Trauma's bleed adds its per-stack bonus, and the talent adds 40% threat.
        Unit* victim = eventInfo.GetProcTarget();
        bool const trauma = victim && (GetTarget()->HasAura(283508) || GetTarget()->HasAura(958872));
        if (trauma)
            for (uint32 bleed : { 283510u, 987149u })
                if (AuraEffect const* bonus = victim->GetAuraEffect(bleed, EFFECT_1, GetTarget()->GetGUID()))
                    AddPct(damage, bonus->GetAmount());
        GetTarget()->CastCustomSpell(SPELL_WARRIOR_DAMAGE_SHIELD_DAMAGE, SPELLVALUE_BASE_POINT0, damage, eventInfo.GetProcTarget(), true, nullptr, aurEff);
        if (trauma && victim->IsAlive() && victim->CanHaveThreatList())
            victim->GetThreatMgr().AddThreat(GetTarget(), float(damage) * 0.4f,
                sSpellMgr->GetSpellInfo(SPELL_WARRIOR_DAMAGE_SHIELD_DAMAGE));
'@, 'Damage Shield damage step')
$edits += ,@(@'
            damage = target->SpellDamageBonusTaken(GetCaster(), GetSpellInfo(), uint32(damage), SPELL_DIRECT_DAMAGE);
        }
        SetHitDamage(damage);
    }
'@, @'
            damage = target->SpellDamageBonusTaken(GetCaster(), GetSpellInfo(), uint32(damage), SPELL_DIRECT_DAMAGE);
            if (GetCaster()->HasAura(282063) && std::strcmp(GetSpellInfo()->SpellName[0], "Bloodthirst") == 0)
            {
                float const cap = target->IsCharmedOwnedByPlayerOrPlayer() ? 33.0f : 45.0f;
                _desperation = int32(float(damage) * cap * (100.0f - GetCaster()->GetHealthPct()) / 10000.0f);
            }
        }
        SetHitDamage(damage);
    }

    // Wildcard (patch 55): Desperation (282063) strikes again for up to 45% (33% on players) by missing health.
    void HandleDesperation()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (_desperation <= 0 || !target || !target->IsAlive())
            return;
        SpellNonMeleeDamage log(caster, target, GetSpellInfo(), GetSpellInfo()->GetSchoolMask());
        caster->CalculateSpellDamageTaken(&log, _desperation, GetSpellInfo());
        caster->SendSpellNonMeleeDamageLog(&log);
        caster->DealSpellDamage(&log, false);
        _desperation = 0;
    }
'@, 'Bloodthirst hit damage')
$edits += ,@(@'
        OnEffectHitTarget += SpellEffectFn(spell_warr_bloodthirst::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
'@, @'
        OnEffectHitTarget += SpellEffectFn(spell_warr_bloodthirst::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
        AfterHit += SpellHitFn(spell_warr_bloodthirst::HandleDesperation);
'@, 'Bloodthirst register')
$edits += ,@(@'
        OnEffectHit += SpellEffectFn(spell_warr_bloodthirst::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};
'@, @'
        OnEffectHit += SpellEffectFn(spell_warr_bloodthirst::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }

    int32 _desperation = 0;
};
'@, 'Bloodthirst class end')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_warrior.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    bool const fromPlayer = attacker && attacker->IsCharmedOwnedByPlayerOrPlayer();
    if (effect->GetId() == 887083 && effect->GetMiscValueB() == 2)
'@, @'
    bool const fromPlayer = attacker && attacker->IsCharmedOwnedByPlayerOrPlayer();
    if (effect->GetId() == 280010)   // Wildcard (patch 55): Defiance scales by health instead (below)
        return false;
    if (effect->GetId() == 887083 && effect->GetMiscValueB() == 2)
'@, 'damage-taken tuning filter')
$edits += ,@(@'
        return 0.2f + 0.5f * GetHealthPct() / 100.0f;
    return 1.0f;
}
'@, @'
        return 0.2f + 0.5f * GetHealthPct() / 100.0f;
    // Wildcard (patch 55): Defiance (280010) cuts damage taken by 10% at full health up to 40% near death.
    if (IsPlayer() && HasAura(280010))
        return 0.6f + 0.3f * GetHealthPct() / 100.0f;
    return 1.0f;
}
'@, 'health-based damage taken multiplier')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Unit.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 16 group C (17 Dec 2026; priority-1 code rows: Consumed By Shadows, Defile the Grove,
#      Elemental Surge of Light). Bound in sql/enchants/333.
# - Consumed By Shadows (talent 285859): its dummy was read by nothing. Leaving Stealth now puts you in Shadowform as
#   the Epic enchant copy (997217) already does: the same rule (Shadowform known, not dead, not shifted into another
#   form, not mounted, not stealthed again). The Epic copy's Shadow damage part is not given to the talent.
# - Defile the Grove (288828): your Druid periodic damage deals its amount (8%) more to a target standing in your own
#   Death and Decay (the target holds the area aura of your Death and Decay, any rank or copy).
# - Elemental Surge of Light (281315, Mystic Enchant twin 1579540): when a non-Holy spell triggers Surge of Light
#   (33150, 33154 -> 33151) the buffed Smite or Flash Heal may crit: the no-crit helper held with the buff (1190080,
#   file 297) is taken off. The latest trigger decides: a Holy trigger puts the helper back. New aura script
#   spell_wcme_elemental_surge_of_light on the Surge of Light talent chain.
Write-Host "Patch: ability review batch 16 group C (Consumed By Shadows, Defile the Grove, Elemental Surge of Light)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        if (unit->HasAura(997217) && info->SpellFamilyName == SPELLFAMILY_ROGUE && WcmeNamed(info, "Stealth") &&
'@, @'
        if (WcmeHasAnyAura(unit, { 997217, 285859 }) && info->SpellFamilyName == SPELLFAMILY_ROGUE &&
            WcmeNamed(info, "Stealth") &&
'@, 'Consumed By Shadows Stealth check')
$edits += ,@(@'
        if (attacker->HasAura(84471) && WcmeIsBleed(spellInfo))
'@, @'
        if (spellInfo->SpellFamilyName == SPELLFAMILY_DRUID)
            if (AuraEffect const* grove = attacker->GetAuraEffect(288828, EFFECT_0))
                for (auto const& [id, app] : target->GetAppliedAuras())
                {
                    Aura const* area = app->GetBase();
                    if (area->GetType() == DYNOBJ_AURA_TYPE && area->GetCasterGUID() == attacker->GetGUID() &&
                        WcmeNamed(area->GetSpellInfo(), "Death and Decay"))
                    {
                        AddPct(damage, grove->GetAmount());
                        break;
                    }
                }
        if (attacker->HasAura(84471) && WcmeIsBleed(spellInfo))
'@, 'Vampiric Embrace bleed tick check')
$edits += ,@(@'
// Snowblind (990055): teaches Ice Prism
'@, @'
// Wildcard (patch 55): Elemental Surge of Light (281315, 1579540): a non-Holy trigger lets the buffed spell crit.
class spell_wcme_elemental_surge_of_light : public AuraScript
{
    PrepareAuraScript(spell_wcme_elemental_surge_of_light);

    static constexpr uint32 SURGE = 33151;
    static constexpr uint32 NO_CRIT = 1190080;

    void AfterProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell || !owner->HasAura(SURGE) || !WcmeHasAnyAura(owner, { 281315, 1579540 }))
            return;
        if (!(spell->GetSchoolMask() & SPELL_SCHOOL_MASK_HOLY))
            owner->RemoveAurasDueToSpell(NO_CRIT);
        else if (!owner->HasAura(NO_CRIT))
            owner->AddAura(NO_CRIT, owner);
    }

    void Register() override
    {
        AfterEffectProc += AuraEffectProcFn(spell_wcme_elemental_surge_of_light::AfterProc, EFFECT_0,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Snowblind (990055): teaches Ice Prism
'@, 'Snowblind comment')
$edits += ,@(@'
    RegisterSpellScript(spell_wcme_snowblind);
'@, @'
    RegisterSpellScript(spell_wcme_snowblind);
    RegisterSpellScript(spell_wcme_elemental_surge_of_light);
'@, 'Snowblind register line')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 16 group D (17 Dec 2026; priority-1 code rows: Arcane Aiming, Critical Time, Dark Justicar,
#      Elemental Conviction, Fangs of Ashamane). Bound in sql/enchants/333.
# - Arcane Aiming (284138): a Clearcasting you use up (not the elemental kind) gives Arcane Aiming (284140). Its three
#   charges are spent by hunter shots (spell_wcme_arcane_aiming, cast-phase spell_proc row): each adds Arc Aim (284143,
#   1.8 per level + 1, plus 25% spell power and ranged attack power from spell_bonus_data) and restores 6% mana
#   (284142).
# - Critical Time (275398): Living Bomb explosions put Chain Reaction (275400, its own data) on every target they hit.
# - Dark Justicar (286224, Mystic Enchant copy 902162): a damaging Judgement or Scourge Strike on a target with 10
#   stacks of your Holy Vengeance, Blood Corruption or Ebon Corruption spends them for Justicar's Vengeance (286225,
#   58% spell power and attack power from spell_bonus_data) and 286226 (+10% damage).
# - Elemental Conviction (998850): while Unsealed (825958, the Improved Judgements capstone) is up, damaging Lightning
#   Bolt, Chain Lightning, Lava Burst and Elemental Blast trigger your Seal of Righteousness, Vengeance or Corruption as
#   the seal scripts in spell_paladin.cpp do.
# - Fangs of Ashamane (278665): every Feral finisher adds a Pride of Ashamane stack (278663); the 8th gives Fangs of
#   Ashamane (278666). Its 5 combo points, which the spell puts on yourself, are moved to your enemy.
Write-Host "Patch: ability review batch 16 group D (Arcane Aiming, Critical Time, Dark Justicar, Conviction, Fangs)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info)
            return;
        Unit* target = spell->m_targets.GetUnitTarget();
        Player* player = caster->ToPlayer();

        if (WcmeHasAnyAura(caster, { 81255, 281638 }) && WcmeNamed(info, "Power Word: Shield"))
'@, @'
    // Wildcard (patch 55): Elemental Conviction triggers the active seal as the seal scripts in spell_paladin.cpp do.
    static void TriggerSeal(Unit* caster, Unit* target)
    {
        uint32 sealId = 0;
        for (auto const& [id, app] : caster->GetAppliedAuras())
            if (app->GetBase()->GetCasterGUID() == caster->GetGUID() &&
                app->GetBase()->GetSpellInfo()->SpellFamilyName == SPELLFAMILY_PALADIN &&
                WcmeNamedAny(app->GetBase()->GetSpellInfo(),
                    { "Seal of Righteousness", "Seal of Vengeance", "Seal of Corruption" }))
            {
                sealId = id;
                break;
            }
        AuraEffect const* seal = sealId ? caster->GetAuraEffect(sealId, EFFECT_0) : nullptr;
        if (!seal || !target->IsAlive())
            return;
        if (WcmeNamed(seal->GetSpellInfo(), "Seal of Righteousness"))
        {
            int32 const holy = caster->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_HOLY) +
                target->SpellBaseDamageBonusTaken(SPELL_SCHOOL_MASK_HOLY);
            int32 const bp = std::max<int32>(0, int32((caster->GetTotalAttackPowerValue(BASE_ATTACK) * 0.022f +
                0.044f * holy) * caster->GetAttackTime(BASE_ATTACK) / 1000));
            caster->CastCustomSpell(sSpellMgr->GetSpellTwinFor(25742, sealId), SPELLVALUE_BASE_POINT0, bp, target, true,
                nullptr, seal);
            return;
        }
        bool const vengeance = WcmeNamed(seal->GetSpellInfo(), "Seal of Vengeance");
        if (AuraEffect const* dot = target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_PALADIN, 0, 0x800, 0,
            caster->GetGUID()))
        {
            uint32 const damageSpell = sSpellMgr->GetSpellTwinFor(vengeance ? 42463 : 53739, sealId);
            if (SpellInfo const* damageInfo = sSpellMgr->GetSpellInfo(damageSpell))
            {
                int32 const amount = damageInfo->Effects[EFFECT_0].CalcValue() * dot->GetBase()->GetStackAmount() /
                    std::max<int32>(1, dot->GetSpellInfo()->StackAmount);
                caster->CastCustomSpell(damageSpell, SPELLVALUE_BASE_POINT0, amount, target, true, nullptr, seal);
            }
        }
        caster->CastSpell(target, sSpellMgr->GetSpellTwinFor(vengeance ? 31803 : 53742, sealId), true, nullptr, seal);
    }

    // Wildcard (patch 55): Dark Justicar spends 10 stacks of the seal's damage over time effect.
    static void DarkJusticar(Unit* caster, Unit* target)
    {
        uint32 dotId = 0;
        for (auto const& [id, app] : target->GetAppliedAuras())
        {
            Aura const* dot = app->GetBase();
            if (dot->GetCasterGUID() == caster->GetGUID() && dot->GetStackAmount() >= 10 &&
                dot->GetSpellInfo()->SpellFamilyName == SPELLFAMILY_PALADIN &&
                WcmeNamedAny(dot->GetSpellInfo(), { "Holy Vengeance", "Blood Corruption", "Ebon Corruption" }))
            {
                dotId = id;
                break;
            }
        }
        if (!dotId)
            return;
        target->RemoveAurasDueToSpell(dotId, caster->GetGUID());
        caster->CastSpell(target, 286225, true);
        caster->CastSpell(caster, 286226, true);
    }

    static bool IsJudgementOrScourgeStrike(SpellInfo const* info)
    {
        if (info->SpellFamilyName == SPELLFAMILY_DEATHKNIGHT)
            return WcmeNamed(info, "Scourge Strike");
        return info->SpellFamilyName == SPELLFAMILY_PALADIN && info->SpellName[0] &&
            std::strncmp(info->SpellName[0], "Judgement", 9) == 0;
    }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info)
            return;
        Unit* target = spell->m_targets.GetUnitTarget();
        Player* player = caster->ToPlayer();

        if (player && caster->HasAura(278665) && info->SpellFamilyName == SPELLFAMILY_DRUID &&
            info->NeedsComboPoints() && !spell->IsTriggered())
        {
            WcmeAddStack(caster, 278663);
            Aura const* pride = caster->GetAura(278663);
            if (pride && pride->GetStackAmount() >= std::max<uint32>(1, pride->GetSpellInfo()->StackAmount))
            {
                caster->RemoveAurasDueToSpell(278663);
                caster->m_Events.AddEventAtOffset([caster]() { caster->CastSpell(caster, 278666, true); }, 1ms);
            }
        }

        if (player && info->Id == 278666)
        {
            Unit* enemy = caster->GetComboTarget();
            if (!enemy || enemy == caster)
                enemy = player->GetSelectedUnit();
            if (enemy && enemy != caster && caster->IsValidAttackTarget(enemy))
            {
                ObjectGuid const enemyGuid = enemy->GetGUID();
                caster->m_Events.AddEventAtOffset([caster, enemyGuid]()
                {
                    Unit* enemy = ObjectAccessor::GetUnit(*caster, enemyGuid);
                    if (enemy && enemy->IsAlive() && caster->GetComboTarget() == caster)
                        caster->AddComboPoints(enemy, caster->GetComboPoints());
                }, 1ms);
            }
        }

        if (WcmeHasAnyAura(caster, { 81255, 281638 }) && WcmeNamed(info, "Power Word: Shield"))
'@, 'the batch 5 cast hook')
$edits += ,@(@'
        SpellInfo const* info = spell->GetSpellInfo();

        if (caster->HasAura(271710) && info->SpellFamilyName == SPELLFAMILY_MAGE && damage &&
'@, @'
        SpellInfo const* info = spell->GetSpellInfo();

        if (damage && caster->HasAura(275398) && info->SpellFamilyName == SPELLFAMILY_MAGE &&
            (info->SpellFamilyFlags[1] & 0x10000) && WcmeNamed(info, "Living Bomb"))
            caster->CastSpell(target, 275400, true);

        if (damage && WcmeHasAnyAura(caster, { 286224, 902162 }) && IsJudgementOrScourgeStrike(info))
            DarkJusticar(caster, target);

        if (damage && caster->HasAura(998850) && caster->HasAura(825958) &&
            info->SpellFamilyName == SPELLFAMILY_SHAMAN &&
            WcmeNamedAny(info, { "Lightning Bolt", "Chain Lightning", "Lava Burst", "Elemental Blast" }))
            TriggerSeal(caster, target);

        if (caster->HasAura(271710) && info->SpellFamilyName == SPELLFAMILY_MAGE && damage &&
'@, 'the batch 5 hit hook')
$edits += ,@(@'
    }
};

// Epic batch 5, unit side:
'@, @'
    }
};

// Wildcard (patch 55): Arcane Aiming (284140): hunter shots spend its charges. Bound in sql/enchants/333.
class spell_wcme_arcane_aiming : public AuraScript
{
    PrepareAuraScript(spell_wcme_arcane_aiming);

    static constexpr uint32 ARC_AIM = 284143;
    static constexpr uint32 ARC_AIM_MANA = 284142;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && spell->Id != ARC_AIM && spell->SpellFamilyName == SPELLFAMILY_HUNTER &&
            spell->DmgClass == SPELL_DAMAGE_CLASS_RANGED && !spell->IsAutoRepeatRangedSpell();
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* hunter = GetTarget();
        Spell const* spell = eventInfo.GetProcSpell();
        Unit* target = spell ? spell->m_targets.GetUnitTarget() : eventInfo.GetActionTarget();
        SpellInfo const* arcAim = sSpellMgr->GetSpellInfo(ARC_AIM);
        if (arcAim && target && target != hunter && target->IsAlive() && hunter->IsValidAttackTarget(target))
        {
            int32 const level = std::clamp<int32>(hunter->GetLevel(), 1, 80);
            int32 const bp = int32(level * 1.8f - (level - 1) * arcAim->Effects[EFFECT_0].RealPointsPerLevel);
            hunter->CastCustomSpell(target, ARC_AIM, &bp, nullptr, nullptr, true);
        }
        hunter->CastSpell(hunter, ARC_AIM_MANA, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_arcane_aiming::CheckProc);
        OnProc += AuraProcFn(spell_wcme_arcane_aiming::HandleProc);
    }
};

// Epic batch 5, unit side:
'@, 'the end of the batch 5 spell side')
$edits += ,@(@'
        if ((id == 44401 || id == 57761) && unit->HasAura(271709) && WcmeConsumed(aurApp, mode))
'@, @'
        if (unit->HasAura(284138) && info->SpellFamilyName != SPELLFAMILY_SHAMAN && WcmeNamed(info, "Clearcasting") &&
            !info->HasAura(SPELL_AURA_MOD_DAMAGE_PERCENT_DONE) && WcmeConsumed(aurApp, mode))
            unit->m_Events.AddEventAtOffset([unit]() { unit->CastSpell(unit, 284140, true); }, 1ms);

        if ((id == 44401 || id == 57761) && unit->HasAura(271709) && WcmeConsumed(aurApp, mode))
'@, 'the batch 5 aura removal hook')
$edits += ,@(@'
    new wcme_epic_batch5_hooks();
'@, @'
    new wcme_epic_batch5_hooks();
    RegisterSpellScript(spell_wcme_arcane_aiming);
'@, 'the batch 5 registration')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 16 follow-up group X (17 Dec 2026; Improved Judgements capstone, Dark Justicar's cap,
#      Surge of Light rank 2). Bound in sql/enchants/333.
# - Improved Judgements capstone (25958 gives Unsealed, 825958, for 10 sec after a Judgement): Unsealed's own proc
#   effect had no flags and a fixed Seal of Command trigger, so it did nothing. Now a damaging non-triggered Holy spell
#   with a cast time, or a ranged ability (not auto-repeat shots), cast while Unsealed is up triggers the active seal on
#   each target it hits: Righteousness, Vengeance and Corruption as Elemental Conviction does, Fervor and Arcane Wrath
#   with their own damage formula, Ebon Vengeance its Ebon Corruption, and proc-trigger seals (Command, Light, Wisdom,
#   Justice) their own spell at the seal's own chance (per-minute rate from the main-hand speed). This also makes
#   Elemental Conviction (998850) reachable, as it needs Unsealed. File 333 binds the Judgement copies.
# - Dark Justicar (286224, Mystic Enchant copy 902162): at 10 stacks, a new Holy Vengeance, Blood Corruption or Ebon
#   Corruption from you is refused, so the capped damage over time effect is not refreshed and runs out unless a
#   Judgement or Scourge Strike spends it.
Write-Host "Patch: ability review batch 16 follow-up X (Unsealed triggers the seal, Dark Justicar cap)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    wcme_epic_batch5_spells() : AllSpellScript("wcme_epic_batch5_spells", { ALLSPELLHOOK_ON_CAST, ALLSPELLHOOK_ON_HIT_RESULT,
        ALLSPELLHOOK_ON_SUCCESSFUL_DISPEL }) { }
'@, @'
    wcme_epic_batch5_spells() : AllSpellScript("wcme_epic_batch5_spells", { ALLSPELLHOOK_ON_CAST, ALLSPELLHOOK_ON_HIT_RESULT,
        ALLSPELLHOOK_ON_SUCCESSFUL_DISPEL, ALLSPELLHOOK_ON_SPELL_CHECK_CAST }) { }
'@, 'the batch 5 spell hook list')
$edits += ,@(@'
    static bool IsJudgementOrScourgeStrike(SpellInfo const* info)
'@, @'
    // Wildcard (patch 55): Unsealed (825958, the Improved Judgements capstone) triggers whichever seal is active.
    static void UnsealedSeal(Unit* caster, Unit* target)
    {
        Aura* seal = nullptr;
        for (auto const& [id, app] : caster->GetAppliedAuras())
        {
            SpellInfo const* info = app->GetBase()->GetSpellInfo();
            if (app->GetBase()->GetCasterGUID() == caster->GetGUID() && info->SpellFamilyName == SPELLFAMILY_PALADIN &&
                !info->IsPassive() && info->SpellName[0] && std::strncmp(info->SpellName[0], "Seal of ", 8) == 0)
            {
                bool const elements = WcmeNamed(info, "Seal of Elements");
                if (!seal || !elements)
                    seal = app->GetBase();
                if (!elements)
                    break;
            }
        }
        if (!seal || !target->IsAlive())
            return;
        SpellInfo const* sealInfo = seal->GetSpellInfo();
        AuraEffect const* sealEffect = seal->GetEffect(EFFECT_0);
        if (WcmeNamedAny(sealInfo, { "Seal of Righteousness", "Seal of Vengeance", "Seal of Corruption" }))
        {
            TriggerSeal(caster, target);
            return;
        }
        bool const fervor = WcmeNamed(sealInfo, "Seal of Fervor");
        if (fervor || WcmeNamed(sealInfo, "Seal of Arcane Wrath"))
        {
            SpellSchoolMask const school = fervor ? SPELL_SCHOOL_MASK_FIRE : SPELL_SCHOOL_MASK_ARCANE;
            float const weaponSpeed = caster->GetAttackTime(BASE_ATTACK) / 1000.0f;
            int32 const amount = std::max<int32>(1, int32(1 + weaponSpeed * (0.0085f *
                caster->GetTotalAttackPowerValue(BASE_ATTACK) + 0.072f * caster->SpellBaseDamageBonusDone(school))));
            caster->CastCustomSpell(fervor ? 272085 : 277856, SPELLVALUE_BASE_POINT0, amount, target, true, nullptr,
                sealEffect);
            return;
        }
        if (WcmeNamed(sealInfo, "Seal of Ebon Vengeance"))
        {
            Aura const* corruption = target->GetAura(288848, caster->GetGUID());
            SpellInfo const* damageInfo = sSpellMgr->GetSpellInfo(288849);
            if (corruption && damageInfo &&
                corruption->GetStackAmount() >= std::max<uint8>(1, corruption->GetSpellInfo()->StackAmount))
                caster->CastCustomSpell(288849, SPELLVALUE_BASE_POINT0, damageInfo->Effects[EFFECT_0].CalcValue(),
                    target, true, nullptr, sealEffect);
            caster->CastSpell(target, 288848, true, nullptr, sealEffect);
            return;
        }
        for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
        {
            AuraEffect const* effect = seal->GetEffect(i);
            if (!effect || effect->GetAuraType() != SPELL_AURA_PROC_TRIGGER_SPELL || !sealInfo->Effects[i].TriggerSpell)
                continue;
            TimePoint const now = GameTime::SteadyNow();
            if (seal->IsProcOnCooldown(now))
                return;
            float chance = 100.0f;
            SpellProcEntry const* proc = sSpellMgr->GetSpellProcEntry(sealInfo->Id);
            if (proc)
                chance = proc->ProcsPerMinute > 0.0f ?
                    caster->GetPPMProcChance(caster->GetAttackTime(BASE_ATTACK), proc->ProcsPerMinute, sealInfo) :
                    proc->Chance;
            if (roll_chance_f(chance))
            {
                caster->CastCustomSpell(sealInfo->Effects[i].TriggerSpell, SPELLVALUE_MAX_TARGETS, 3, target, true,
                    nullptr, effect);
                if (proc && proc->Cooldown > Milliseconds::zero())
                    seal->AddProcCooldown(proc, now);
                else if (WcmeNamed(sealInfo, "Seal of Justice"))
                    seal->AddProcCooldown(now + Milliseconds(10000));
            }
            return;
        }
    }

    static bool UnsealedTriggers(Spell const* spell, SpellInfo const* info)
    {
        if (spell->IsTriggered() || info->IsAutoRepeatRangedSpell())
            return false;
        if (info->DmgClass == SPELL_DAMAGE_CLASS_RANGED)
            return true;
        return (info->SchoolMask & SPELL_SCHOOL_MASK_HOLY) &&
            (info->IsChanneled() || (info->CastTimeEntry && info->CastTimeEntry->CastTime > 0));
    }

    // Wildcard (patch 55): with Dark Justicar a damage over time effect at 10 stacks can't be refreshed.
    void OnSpellCheckCast(Spell* spell, bool /*strict*/, SpellCastResult& res) override
    {
        SpellInfo const* info = spell ? spell->GetSpellInfo() : nullptr;
        if (res != SPELL_CAST_OK || !info || info->SpellFamilyName != SPELLFAMILY_PALADIN ||
            !(info->SpellFamilyFlags[1] & 0x800))
            return;
        Unit* caster = spell->GetCaster();
        Unit* target = spell->m_targets.GetUnitTarget();
        if (!caster || !target || !WcmeHasAnyAura(caster, { 286224, 902162 }) ||
            !WcmeNamedAny(info, { "Holy Vengeance", "Blood Corruption", "Ebon Corruption" }))
            return;
        if (Aura const* dot = target->GetAura(info->Id, caster->GetGUID()); dot && dot->GetStackAmount() >= 10)
            res = SPELL_FAILED_DONT_REPORT;
    }

    static bool IsJudgementOrScourgeStrike(SpellInfo const* info)
'@, 'the Judgement or Scourge Strike helper')
$edits += ,@(@'
            WcmeNamedAny(info, { "Lightning Bolt", "Chain Lightning", "Lava Burst", "Elemental Blast" }))
            TriggerSeal(caster, target);
'@, @'
            WcmeNamedAny(info, { "Lightning Bolt", "Chain Lightning", "Lava Burst", "Elemental Blast" }))
            TriggerSeal(caster, target);

        if (damage && caster->HasAura(825958) && UnsealedTriggers(spell, info))
            UnsealedSeal(caster, target);
'@, 'the Elemental Conviction seal trigger')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 16 follow-up group Y (17 Dec 2026; closing the gaps the reviewers left in Defile the Grove,
#      Fangs of Ashamane, Arcane Aiming, Blunt Force Trauma and Build: Firepot Drone). Bound in sql/enchants/333.
# - Defile the Grove (288828): every Druid damage over time a Hero can have now counts, not only Druid-family spells:
#   chains whose first rank is Druid-family (Venom Belch ranks 2-8) and the DoTs Druid abilities put on with another
#   family (Reborn Pounce Bleed, Razorvine, Infected Blood, Charred Bite, Tainted Wound, Electrical Discharge, Blade
#   Vortex, Wrath of the Plague, and the Druid tree's Cataclysm). The aura check now runs first.
# - Fangs of Ashamane (278665): the 8th finisher's Fangs puts its 5 combo points on that finisher's target at once;
#   the 18% proc moves them to your hostile selection, else the unit you are attacking (bots that select nothing).
# - Arcane Aiming (284138): any Clearcasting except the elemental kind counts (Omen of Clarity's "Omen Clearcasting",
#   Lesser and Charged Clearcasting included), and only when it is used up: a charge spent by a spell (removed by
#   expiry with time left) or by a proc (no charges left). A Clearcasting removed with charges left no longer counts.
# - Blunt Force Trauma rank 2 (283509, Epic 958874): if held, Damage Shield applies the bleed itself (rank 2 has no
#   trigger of its own), so the bleed, its bonus per stack and the extra threat work on either rank.
# - Build: Firepot Drone (289190): 3 charges and a 10 sec recharge (its tooltip) when the client charge table has no
#   row for it; a client row still wins.
Write-Host "Patch: ability review batch 16 follow-up group Y (Defile, Fangs, Arcane Aiming, Blunt Force Trauma, Firepot)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
                caster->RemoveAurasDueToSpell(278663);
                caster->m_Events.AddEventAtOffset([caster]() { caster->CastSpell(caster, 278666, true); }, 1ms);
'@, @'
                caster->RemoveAurasDueToSpell(278663);
                ObjectGuid const enemyGuid = target && target != caster ? target->GetGUID() : ObjectGuid::Empty;
                caster->m_Events.AddEventAtOffset([caster, enemyGuid]()
                {
                    caster->CastSpell(caster, 278666, true);
                    Unit* enemy = enemyGuid ? ObjectAccessor::GetUnit(*caster, enemyGuid) : nullptr;
                    if (enemy && enemy->IsAlive() && caster->GetComboTarget() == caster &&
                        caster->IsValidAttackTarget(enemy))
                        caster->AddComboPoints(enemy, caster->GetComboPoints());
                }, 1ms);
'@, 'the Pride of Ashamane trigger')
$edits += ,@(@'
            Unit* enemy = caster->GetComboTarget();
            if (!enemy || enemy == caster)
                enemy = player->GetSelectedUnit();
            if (enemy && enemy != caster && caster->IsValidAttackTarget(enemy))
'@, @'
            Unit* enemy = player->GetSelectedUnit();
            if (!enemy || enemy == caster || !caster->IsValidAttackTarget(enemy))
                enemy = caster->GetVictim();
            if (enemy && enemy != caster && caster->IsValidAttackTarget(enemy))
'@, 'the Fangs of Ashamane combo point target')
$edits += ,@(@'
        return info->SpellFamilyName == SPELLFAMILY_HUNTER && WcmeNamed(info, "Deterrence") &&
            info->HasAura(SPELL_AURA_MOD_PARRY_PERCENT);
    }
'@, @'
        return info->SpellFamilyName == SPELLFAMILY_HUNTER && WcmeNamed(info, "Deterrence") &&
            info->HasAura(SPELL_AURA_MOD_PARRY_PERCENT);
    }

    static bool ArcaneAimingClearcasting(SpellInfo const* info)
    {
        char const* name = info->SpellName[0];
        std::size_t const length = name ? std::strlen(name) : 0;
        if (length < 12 || std::strcmp(name + length - 12, "Clearcasting") != 0 ||
            std::strncmp(name, "Elemental", 9) == 0)
            return false;
        return length > 12 ||
            (info->SpellFamilyName != SPELLFAMILY_SHAMAN && !info->HasAura(SPELL_AURA_MOD_DAMAGE_PERCENT_DONE));
    }

    static bool ClearcastingUsedUp(AuraApplication const* aurApp, AuraRemoveMode mode)
    {
        Aura const* aura = aurApp->GetBase();
        if (mode == AURA_REMOVE_BY_EXPIRE)
            return aura->GetDuration() > 0 || aura->GetMaxDuration() < 0;
        return mode == AURA_REMOVE_BY_DEFAULT && aura->IsUsingCharges() && !aura->GetCharges();
    }

    static bool DruidPeriodic(SpellInfo const* info)
    {
        static std::unordered_set<uint32> const druidAbilityDots = { 81400, 270355, 274371, 277083, 283283, 284564,
            285164, 285165, 285166, 285167, 285168, 285169, 285170, 286153, 286154, 286155, 286156, 286157, 286158,
            286159, 948487, 978567, 982450, 982682, 982683, 982684, 982685, 982686, 982687, 982688, 983978, 983979,
            984015, 984016, 984017, 984023, 986043, 1109007, 1109824, 1109826, 1127007, 1149804, 1567362, 1587588,
            1588028 };
        return info->SpellFamilyName == SPELLFAMILY_DRUID ||
            info->GetFirstRankSpell()->SpellFamilyName == SPELLFAMILY_DRUID || druidAbilityDots.contains(info->Id);
    }
'@, 'the Deterrence helper of wcme_epic_batch5_hooks')
$edits += ,@(@'
        if (unit->HasAura(284138) && info->SpellFamilyName != SPELLFAMILY_SHAMAN && WcmeNamed(info, "Clearcasting") &&
            !info->HasAura(SPELL_AURA_MOD_DAMAGE_PERCENT_DONE) && WcmeConsumed(aurApp, mode))
'@, @'
        if (unit->HasAura(284138) && ArcaneAimingClearcasting(info) && ClearcastingUsedUp(aurApp, mode))
'@, 'the Arcane Aiming Clearcasting check')
$edits += ,@(@'
        if (spellInfo->SpellFamilyName == SPELLFAMILY_DRUID)
            if (AuraEffect const* grove = attacker->GetAuraEffect(288828, EFFECT_0))
                for (auto const& [id, app] : target->GetAppliedAuras())
                {
                    Aura const* area = app->GetBase();
                    if (area->GetType() == DYNOBJ_AURA_TYPE && area->GetCasterGUID() == attacker->GetGUID() &&
                        WcmeNamed(area->GetSpellInfo(), "Death and Decay"))
                    {
                        AddPct(damage, grove->GetAmount());
                        break;
                    }
                }
'@, @'
        if (AuraEffect const* grove = attacker->GetAuraEffect(288828, EFFECT_0); grove && DruidPeriodic(spellInfo))
            for (auto const& [id, app] : target->GetAppliedAuras())
            {
                Aura const* area = app->GetBase();
                if (area->GetType() == DYNOBJ_AURA_TYPE && area->GetCasterGUID() == attacker->GetGUID() &&
                    WcmeNamed(area->GetSpellInfo(), "Death and Decay"))
                {
                    AddPct(damage, grove->GetAmount());
                    break;
                }
            }
'@, 'the Defile the Grove tick check')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        bool const trauma = victim && (GetTarget()->HasAura(283508) || GetTarget()->HasAura(958872));
'@, @'
        bool const rankOne = GetTarget()->HasAura(283508) || GetTarget()->HasAura(958872);
        bool const rankTwo = GetTarget()->HasAura(283509) || GetTarget()->HasAura(958874);
        bool const trauma = victim && (rankOne || rankTwo);
'@, 'the Blunt Force Trauma check in Damage Shield')
$edits += ,@(@'
        if (trauma && victim->IsAlive() && victim->CanHaveThreatList())
            victim->GetThreatMgr().AddThreat(GetTarget(), float(damage) * 0.4f,
                sSpellMgr->GetSpellInfo(SPELL_WARRIOR_DAMAGE_SHIELD_DAMAGE));
'@, @'
        if (trauma && victim->IsAlive() && victim->CanHaveThreatList())
            victim->GetThreatMgr().AddThreat(GetTarget(), float(damage) * 0.4f,
                sSpellMgr->GetSpellInfo(SPELL_WARRIOR_DAMAGE_SHIELD_DAMAGE));
        if (trauma && !rankOne && victim->IsAlive())
            GetTarget()->CastSpell(victim, GetTarget()->HasAura(958874) ? 987149 : 283510, true);
'@, 'the Blunt Force Trauma threat step in Damage Shield')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_warrior.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionClassMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    ApplyClientSpellCharges(spellInfo);
    AscensionTinker::ApplyBeaconChargePool(spellInfo);
'@.Replace("`r`n", "`n")
$replacement = @'
    ApplyClientSpellCharges(spellInfo);
    // Wildcard (patch 55): Build: Firepot Drone's 3 charges and 10 sec recharge when the client charge table lacks it.
    if (spellInfo->Id == 289190 && !spellInfo->MaxCharges)
    {
        spellInfo->MaxCharges = 3;
        spellInfo->ChargeRecoveryTime = 10000;
        spellInfo->ChargeRecoveryKey = 289190;
    }
    AscensionTinker::ApplyBeaconChargePool(spellInfo);
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionClassMechanics.cpp has no single client charge step" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 15 finish (17 Dec 2026; closing what batch 15 left: Ancient of Lore's slow reached party
# members and either Ancient form's end took the other's slow, a Tinker-subclass Hero's Firepot Drone used the class
# 45% spell power instead of the tooltip's 55%, Firepot Drone's charges had no client category, and the Epic
# Desperation (81503) did another enchant's effect). Bound in sql/enchants/334.
# - Ancient of Lore (281260) and Ancient of War (281261): the form script keeps the 50% slow (281262) on you only;
#   the slow stays while either Wildcard form is still up (file 263's aura link, which also slowed every party member in
#   reach, is gone).
# - Build: Firepot Drone (289190): every bomb and the explosion deal base x level curve + 55% fire spell power + 17.5%
#   ranged attack power, also for a Hero whose Tinker subclass makes the class scaling apply; 3 charges, one back every
#   10 sec, in client charge category 9003 (client-patch/custom_spells.py adds the same) so the button shows them.
# - Desperation, Epic enchant (81503): Bloodthirst deals up to 33% more damage by your missing health.
Write-Host "Patch: ability review batch 15 finish (Ancient forms' slow, Firepot Drone, Epic Desperation)"
& {
$file = 'core/src/server/coa/AscensionPrimalistAncientWar.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    WildcardAncientOfWar = 281261,
'@, @'
    WildcardAncientOfWar = 281261,
    WildcardAncientOfLore = 281260,
'@, 'Wildcard Ancient of War id')
$edits += ,@(@'
    uint32 Movement() const { return GetId() == WildcardAncientOfWar ? WildcardAncientMovement : AncientMovement; }
'@, @'
    uint32 Movement() const { return GetId() == AncientOfWar ? AncientMovement : WildcardAncientMovement; }

    uint32 OtherWildcardForm() const
    {
        return GetId() == WildcardAncientOfWar ? WildcardAncientOfLore :
            GetId() == WildcardAncientOfLore ? WildcardAncientOfWar : 0;
    }
'@, 'Ancient form movement choice')
$edits += ,@(@'
    void Remove(AuraEffect const*, AuraEffectHandleModes)
    {
        GetTarget()->RemoveAurasDueToSpell(Movement(), GetCasterGUID());
'@, @'
    void Remove(AuraEffect const*, AuraEffectHandleModes)
    {
        if (uint32 const other = OtherWildcardForm(); other && GetTarget()->HasAura(other, GetCasterGUID()))
            return;
        GetTarget()->RemoveAurasDueToSpell(Movement(), GetCasterGUID());
'@, 'Ancient form slow removal')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionPrimalistAncientWar.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionTinkerSummons.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
            if (id == 500601 && spell == 289190 && !Owner(player))
'@, @'
            if (id == 500601 && spell == 289190)
'@, 'Firepot Drone explosion branch')
$edits += ,@(@'
            if (spell == 289190 && !Owner(player))
'@, @'
            if (spell == 289190)
'@, 'Firepot Drone bomb branch')
$edits += ,@(@'
        int32 damage = int32(sSpellMgr->AssertSpellInfo(500601)->Effects[EFFECT_0].CalcValue(me) * curve +
            .55f * std::max(0,player->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_FIRE)) +
            .175f * player->GetTotalAttackPowerValue(RANGED_ATTACK));
        if (enemy->IsAlive())
            me->CastCustomSpell(enemy,500601,&damage,nullptr,nullptr,true,nullptr,nullptr,player->GetGUID());
'@, @'
        float const fire = float(std::max(0,player->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_FIRE)));
        SpellInfo const* bomb = sSpellMgr->AssertSpellInfo(500601);
        // Wildcard (patch 55): with Tinker mechanics the class scaling adds curve, 45% fire SP and 17.5% RAP itself.
        int32 damage = Owner(player) ? bomb->Effects[EFFECT_0].BasePoints + int32(.10f * fire / curve) :
            int32(bomb->Effects[EFFECT_0].CalcValue(me) * curve + .55f * fire +
                .175f * player->GetTotalAttackPowerValue(RANGED_ATTACK));
        if (enemy->IsAlive())
            me->CastCustomSpell(enemy,500601,&damage,nullptr,nullptr,true,nullptr,nullptr,
                Owner(player) ? ObjectGuid::Empty : player->GetGUID());
'@, 'Firepot Drone damage formula')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionTinkerSummons.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionClassMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    // Wildcard (patch 55): Build: Firepot Drone's 3 charges and 10 sec recharge when the client charge table lacks it.
    if (spellInfo->Id == 289190 && !spellInfo->MaxCharges)
    {
        spellInfo->MaxCharges = 3;
        spellInfo->ChargeRecoveryTime = 10000;
        spellInfo->ChargeRecoveryKey = 289190;
    }
'@.Replace("`r`n", "`n")
$replacement = @'
    // Wildcard (patch 55): Build: Firepot Drone's 3 charges, 10 sec recharge, client charge category 9003.
    if (spellInfo->Id == 289190)
    {
        spellInfo->MaxCharges = 3;
        spellInfo->ChargeRecoveryTime = 10000;
        spellInfo->ChargeRecoveryKey = 289190;
        spellInfo->ChargeCategoryId = 9003;
    }
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionClassMechanics.cpp has no single Firepot Drone charge step" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
            if (GetCaster()->HasAura(282063) && std::strcmp(GetSpellInfo()->SpellName[0], "Bloodthirst") == 0)
            {
'@.Replace("`r`n", "`n")
$replacement = @'
            // Wildcard (patch 55): Desperation, Epic enchant (81503): up to 33% more damage by missing health.
            if (GetCaster()->HasAura(81503) && std::strcmp(GetSpellInfo()->SpellName[0], "Bloodthirst") == 0)
                damage += int32(float(damage) * 33.0f * (100.0f - GetCaster()->GetHealthPct()) / 10000.0f);
            if (GetCaster()->HasAura(282063) && std::strcmp(GetSpellInfo()->SpellName[0], "Bloodthirst") == 0)
            {
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_warrior.cpp has no single Desperation check in Bloodthirst" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 17 group A (17 Dec 2026; Flame Nova, Forbidden Powers, Guardians of the Grove, Roots of
#      The Forest; Fury of the King is data only). Bound in the batch 17 data file.
# - Flame Nova (278040): Fire Nova (every rank, stock and Bronzebeard copy, through spell_sha_fire_nova) also explodes
#   (278042) at up to 4 enemies (the talent's target count) within 40 yards that carry your Flame Shock, nearest first,
#   for half of the Fire Nova rank's damage (base plus its spell power share; 278042's server row scales nothing).
# - Forbidden Technique's Shadow Dance (271999, script spell_wcme_shadow_trickster_dance): when it ends (not by death)
#   you teleport back to your Shadow (840031, the newest within 60 yards). With Forbidden Powers (271998) the Shadow is
#   then absorbed (despawned) and you gain Shadow Power (271983). The same happens when the Legendary kit's Forbidden
#   Dance (986233, Forbidden Technique 954326 / 954327) ends.
# - Shadow Power (271983, script spell_wcme_forbidden_shadow_power): each ranged ability that hits (not auto shots)
#   throws a Shadow Dagger (271987) at the target and takes 3 sec off Forbidden Technique (271988), 1 sec against
#   players (271989); with the Legendary kit (954326) also off its Forbidden Technique shot (954339 / 954344). One
#   dagger per cast, however many targets it hits.
# - Guardians of the Grove (270495, Mystic Enchant 81467): Force of Nature treants (1964, 1101964) are passive, have 66%
#   less health, and every 2 sec heal the most injured of you and your group below 90% health (40 yards, in sight)
#   with your known Druid healing spells (one entry per spell, its highest known rank; Tranquility excepted): spells
#   with a cooldown first
#   (the treant keeps the cooldown), then heal-over-time spells the ally lacks from that treant, then direct heals;
#   cast-time spells are cast with their cast time; in battlegrounds and arenas only instant ones. The Druid copy
#   (1567585) keeps its own Rejuvenation and Regrowth branch. With TIMBERRR (281462) these treants heal 20% less
#   (hidden healing-done aura 1190088 on each treant).
# - Roots of The Forest (282024, Mystic Enchant 81466): every second, a treant not already on such a target switches
#   to the nearest enemy within 40 yards that is in combat with you and held by Entangling Roots (any rank or copy, any
#   caster), unless that enemy is also under crowd control that damage breaks.
Write-Host "Patch: ability review batch 17 group A (Flame Nova, Forbidden Powers, Grove treants)"
& {
$file = 'core/src/server/scripts/Spells/spell_shaman.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
#include "GridNotifiers.h"
'@, @'
#include "CellImpl.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
'@, 'GridNotifiers include')
$edits += ,@(@'
// -1535 - Fire Nova
class spell_sha_fire_nova : public SpellScript
'@, @'
// Wildcard (patch 55): Flame Nova (278040): extra Fire Nova explosions at your Flame Shock targets, half damage.
static void WcmeFlameNova(Unit* caster, uint32 novaId)
{
    SpellInfo const* nova = sSpellMgr->GetSpellInfo(novaId);
    SpellInfo const* talent = sSpellMgr->GetSpellInfo(278040);
    if (!nova || !talent || !sSpellMgr->GetSpellInfo(278042))
        return;
    std::list<Unit*> enemies;
    Acore::AnyUnfriendlyUnitInObjectRangeCheck check(caster, caster, 40.0f);
    Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(caster, enemies, check);
    Cell::VisitObjects(caster, searcher, 40.0f);
    enemies.remove_if([caster](Unit* enemy)
    {
        return !caster->IsValidAttackTarget(enemy) ||
            !enemy->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_SHAMAN, 0x10000000, 0, 0, caster->GetGUID());
    });
    enemies.sort(Acore::ObjectDistanceOrderPred(caster));
    SpellBonusEntry const* bonus = sSpellMgr->GetSpellBonusData(novaId);
    if (!bonus)
        bonus = sSpellMgr->GetSpellBonusData(sSpellMgr->GetSpellTwinSource(novaId));
    float const coefficient = bonus ? bonus->direct_damage : nova->Effects[EFFECT_0].BonusMultiplier;
    float const power = float(std::max(0, caster->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_FIRE)));
    uint32 left = talent->MaxAffectedTargets ? talent->MaxAffectedTargets : 4;
    for (Unit* enemy : enemies)
    {
        if (!left--)
            break;
        int32 damage = int32((float(nova->Effects[EFFECT_0].CalcValue(caster)) + coefficient * power) / 2.0f);
        caster->CastCustomSpell(enemy, 278042, &damage, nullptr, nullptr, true);
    }
}

// -1535 - Fire Nova
class spell_sha_fire_nova : public SpellScript
'@, 'Fire Nova script header')
$edits += ,@(@'
            if (totem->IsTotem())
                caster->CastSpell(totem, sSpellMgr->GetSpellTwinFor(sSpellMgr->GetSpellWithRank(SPELL_SHAMAN_FIRE_NOVA_TRIGGERED_R1, rank), spellId), true);
'@, @'
            if (totem->IsTotem())
            {
                uint32 const nova = sSpellMgr->GetSpellTwinFor(
                    sSpellMgr->GetSpellWithRank(SPELL_SHAMAN_FIRE_NOVA_TRIGGERED_R1, rank), spellId);
                caster->CastSpell(totem, nova, true);
                if (caster->HasAura(278040))
                    WcmeFlameNova(caster, nova);
            }
'@, 'Fire Nova totem cast')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_shaman.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
void StartMinionBehaviour(Creature* minion, Player* owner)
{
    if (minion->GetEntry() == NPC_FORCE_OF_NATURE_TREANT && owner->HasAura(SPELL_GUARDIANS_OF_THE_GROVE))
'@, @'
// Wildcard (patch 55): Guardians of the Grove (270495, 81467) and Roots of The Forest (282024, 81466) on the Force of
// Nature treants (stock 1964, Bronzebeard 1101964).
constexpr std::array<uint32, 2> WILDCARD_TREANTS = { 1964, NPC_FORCE_OF_NATURE_TREANT };
constexpr std::array<uint32, 2> WILDCARD_GROVE = { 270495, 81467 };
constexpr std::array<uint32, 2> WILDCARD_ROOTS = { 282024, 81466 };
constexpr float WILDCARD_GROVE_HEALTH_PCT = -66.0f;
constexpr uint32 WILDCARD_TIMBERRR = 281462;
constexpr uint32 WILDCARD_TIMBERRR_GROVE_HEALING = 1190088;
constexpr float WILDCARD_ROOTS_RANGE = 40.0f;
constexpr Milliseconds WILDCARD_ROOTS_INTERVAL = 1s;
constexpr TriggerCastFlags WILDCARD_GROVE_CAST = TriggerCastFlags(TRIGGERED_IGNORE_GCD |
    TRIGGERED_IGNORE_SPELL_AND_CATEGORY_CD | TRIGGERED_IGNORE_POWER_AND_REAGENT_COST | TRIGGERED_IGNORE_CAST_ITEM |
    TRIGGERED_IGNORE_SHAPESHIFT | TRIGGERED_IGNORE_CASTER_AURASTATE | TRIGGERED_IGNORE_CASTER_MOUNTED_OR_ON_VEHICLE |
    TRIGGERED_IGNORE_CASTER_AURAS);

uint32 WildcardOwnedAura(Player const* owner, std::array<uint32, 2> const& auras)
{
    for (uint32 aura : auras)
        if (owner->HasAura(aura))
            return aura;
    return 0;
}

bool WildcardDirectHeal(SpellEffectInfo const& effect)
{
    return effect.IsEffect(SPELL_EFFECT_HEAL) || effect.IsEffect(SPELL_EFFECT_HEAL_PCT);
}

bool WildcardHotOnly(SpellInfo const* info)
{
    return std::none_of(info->Effects.begin(), info->Effects.end(), WildcardDirectHeal);
}

bool WildcardAllyHeal(SpellInfo const* info)
{
    if (info->SpellFamilyName != SPELLFAMILY_DRUID || info->IsPassive() ||
        std::string_view(info->SpellName[0]) == "Tranquility")
        return false;
    return std::any_of(info->Effects.begin(), info->Effects.end(), [](SpellEffectInfo const& effect)
    {
        return (WildcardDirectHeal(effect) || effect.IsAura(SPELL_AURA_PERIODIC_HEAL)) &&
            effect.TargetA.GetTarget() != TARGET_UNIT_CASTER;
    });
}

bool WildcardHasCooldown(SpellInfo const* info)
{
    return info->RecoveryTime || info->CategoryRecoveryTime;
}

uint8 WildcardHealRank(SpellInfo const* info)
{
    return sSpellMgr->GetSpellRank(sSpellMgr->GetSpellTwinSource(info->Id));
}

std::vector<uint32> WildcardGroveHeals(Player* owner)
{
    std::unordered_map<uint32, SpellInfo const*> chains;
    for (auto const& [id, spell] : owner->GetSpellMap())
    {
        if (spell->State == PLAYERSPELL_REMOVED || !spell->Active || !spell->IsInSpec(owner->GetActiveSpec()))
            continue;
        SpellInfo const* info = sSpellMgr->GetSpellInfo(id);
        if (!info || !WildcardAllyHeal(info))
            continue;
        SpellInfo const*& kept = chains[sSpellMgr->GetFirstSpellInChain(sSpellMgr->GetSpellTwinSource(id))];
        if (!kept || WildcardHealRank(info) > WildcardHealRank(kept) ||
            (WildcardHealRank(info) == WildcardHealRank(kept) && info->Id < kept->Id))
            kept = info;
    }
    std::vector<SpellInfo const*> heals;
    for (auto const& [chain, info] : chains)
        heals.push_back(info);
    auto order = [](SpellInfo const* info) { return WildcardHasCooldown(info) ? 0 : WildcardHotOnly(info) ? 1 : 2; };
    std::sort(heals.begin(), heals.end(), [&order](SpellInfo const* a, SpellInfo const* b)
    {
        return order(a) != order(b) ? order(a) < order(b) : a->Id < b->Id;
    });
    std::vector<uint32> ids;
    for (SpellInfo const* info : heals)
        ids.push_back(info->Id);
    return ids;
}

class WildcardGroveEvent final : public BasicEvent
{
public:
    WildcardGroveEvent(Creature* treant, uint32 enchant, std::vector<uint32> heals)
        : _treant(treant), _enchant(enchant), _heals(std::move(heals)) { }

    bool Execute(uint64, uint32) override
    {
        Player* owner = _treant->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (!_treant->IsAlive() || !owner || !owner->IsInMap(_treant) || !owner->HasAura(_enchant))
            return true;
        Heal(owner);
        _treant->m_Events.AddEventAtOffset(new WildcardGroveEvent(_treant, _enchant, std::move(_heals)),
            MINION_BEHAVIOUR_INTERVAL);
        return true;
    }

private:
    void Heal(Player* owner)
    {
        if (_treant->HasUnitState(UNIT_STATE_CASTING))
            return;
        std::vector<Unit*> const allies = InjuredAllies(_treant, owner, GUARDIANS_HEAL_BELOW_PCT);
        if (allies.empty())
            return;
        Unit* ally = allies.front();
        bool const instantOnly = _treant->GetMap()->IsBattlegroundOrArena();
        for (uint32 id : _heals)
        {
            SpellInfo const* info = sSpellMgr->GetSpellInfo(id);
            if (!info || _treant->HasSpellCooldown(id) ||
                (instantOnly && (info->CalcCastTime() || info->IsChanneled())) ||
                (WildcardHotOnly(info) && ally->HasAura(id, _treant->GetGUID())))
                continue;
            if (_treant->CastSpell(ally, info, WILDCARD_GROVE_CAST) != SPELL_CAST_OK)
                continue;
            if (WildcardHasCooldown(info))
                _treant->AddSpellCooldown(id, 0, 0);
            return;
        }
    }

    Creature* _treant;
    uint32 _enchant;
    std::vector<uint32> _heals;
};

bool WildcardEntangled(Unit const* unit)
{
    if (unit->HasBreakableByDamageCrowdControlAura())
        return false;
    Unit::AuraEffectList const& roots = unit->GetAuraEffectsByType(SPELL_AURA_MOD_ROOT);
    return std::any_of(roots.begin(), roots.end(), [](AuraEffect const* root)
    {
        return std::string_view(root->GetSpellInfo()->SpellName[0]) == "Entangling Roots";
    });
}

void TreantRootsPriority(Creature* treant, Player* owner)
{
    if (treant->HasReactState(REACT_PASSIVE) || !owner->IsInCombat() || treant->HasUnitState(UNIT_STATE_LOST_CONTROL))
        return;
    if (Unit* victim = treant->GetVictim(); victim && victim->IsAlive() && WildcardEntangled(victim))
        return;
    Unit* best = nullptr;
    auto consider = [treant, &best](Unit* enemy)
    {
        if (enemy && enemy->IsAlive() && treant->IsWithinDistInMap(enemy, WILDCARD_ROOTS_RANGE) &&
            treant->IsValidAttackTarget(enemy) && WildcardEntangled(enemy) &&
            (!best || treant->GetDistanceOrder(enemy, best)))
            best = enemy;
    };
    for (auto const& [guid, ref] : owner->GetCombatManager().GetPvECombatRefs())
        consider(ref->GetOther(owner));
    for (auto const& [guid, ref] : owner->GetCombatManager().GetPvPCombatRefs())
        consider(ref->GetOther(owner));
    if (best && treant->Attack(best, true))
        treant->GetMotionMaster()->MoveChase(best);
}

bool StartWildcardTreant(Creature* minion, Player* owner)
{
    if (std::find(WILDCARD_TREANTS.begin(), WILDCARD_TREANTS.end(), minion->GetEntry()) == WILDCARD_TREANTS.end())
        return false;
    if (uint32 const grove = WildcardOwnedAura(owner, WILDCARD_GROVE))
    {
        minion->SetReactState(REACT_PASSIVE);
        minion->AttackStop();
        minion->ApplyStatPctModifier(UNIT_MOD_HEALTH, TOTAL_PCT, WILDCARD_GROVE_HEALTH_PCT);
        minion->SetHealth(minion->GetMaxHealth());
        if (owner->HasAura(WILDCARD_TIMBERRR))
            minion->CastSpell(minion, WILDCARD_TIMBERRR_GROVE_HEALING, true);
        minion->m_Events.AddEventAtOffset(new WildcardGroveEvent(minion, grove, WildcardGroveHeals(owner)),
            MINION_FIRST_TICK);
        return true;
    }
    if (uint32 const roots = WildcardOwnedAura(owner, WILDCARD_ROOTS))
        minion->m_Events.AddEventAtOffset(new MinionBehaviourEvent(minion, roots, WILDCARD_ROOTS_INTERVAL,
            TreantRootsPriority), MINION_FIRST_TICK);
    return false;
}

void StartMinionBehaviour(Creature* minion, Player* owner)
{
    if (StartWildcardTreant(minion, owner))
        return;
    if (minion->GetEntry() == NPC_FORCE_OF_NATURE_TREANT && owner->HasAura(SPELL_GUARDIANS_OF_THE_GROVE))
'@, 'start of the minion behaviour')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
#include "Unit.h"
'@, @'
#include "Unit.h"
#include "WorldSession.h"
'@, 'Unit include')
$edits += ,@(@'
// Forbidden Dance (986233): Ambush costs 30 less energy while it lasts (954338). When it ends you teleport back to
'@, @'
// Wildcard (patch 55): Forbidden Powers (271998): when a Forbidden Technique Shadow Dance ends (271999, or the
// Legendary kit's Forbidden Dance 986233), absorb your Shadow (840031, the newest you summoned within 60 yards) and
// gain Shadow Power (271983).
static Creature* WcmeForbiddenShadow(Unit* owner)
{
    std::list<Creature*> shadows;
    owner->GetCreatureListWithEntryInGrid(shadows, 840031, 60.0f);
    Creature* newest = nullptr;
    for (Creature* shadow : shadows)
        if (shadow->IsSummon() && shadow->ToTempSummon()->GetSummonerGUID() == owner->GetGUID() &&
            (!newest || shadow->GetGUID().GetCounter() > newest->GetGUID().GetCounter()))
            newest = shadow;
    return newest;
}

static bool WcmeForbiddenDanceEndCounts(Unit* owner, AuraRemoveMode mode)
{
    if (!owner->IsInWorld() || !owner->IsAlive() || mode == AURA_REMOVE_BY_DEATH)
        return false;
    Player* player = owner->ToPlayer();
    return !player || !player->GetSession()->PlayerLogout();
}

static void WcmeForbiddenPowers(Unit* owner)
{
    if (!owner->HasAura(271998))
        return;
    if (Creature* shadow = WcmeForbiddenShadow(owner))
        shadow->DespawnOrUnsummon();
    owner->CastSpell(owner, 271983, true);
}

// Forbidden Dance (986233): Ambush costs 30 less energy while it lasts (954338). When it ends you teleport back to
'@, 'Forbidden Dance header')
$edits += ,@(@'
        auto spot = WcmeShadowSpot.find(owner->GetGUID());
        if (spot == WcmeShadowSpot.end())
            return;
        WorldLocation const back = spot->second;
        WcmeShadowSpot.erase(spot);
        if (owner->IsAlive() && back.GetMapId() == owner->GetMapId() && owner->GetExactDist(&back) <= 60.0f)
            owner->NearTeleportTo(back.GetPositionX(), back.GetPositionY(), back.GetPositionZ(), back.GetOrientation());
    }
'@, @'
        if (auto spot = WcmeShadowSpot.find(owner->GetGUID()); spot != WcmeShadowSpot.end())
        {
            WorldLocation const back = spot->second;
            WcmeShadowSpot.erase(spot);
            if (owner->IsAlive() && back.GetMapId() == owner->GetMapId() && owner->GetExactDist(&back) <= 60.0f)
                owner->NearTeleportTo(back.GetPositionX(), back.GetPositionY(), back.GetPositionZ(),
                    back.GetOrientation());
        }
        if (WcmeForbiddenDanceEndCounts(owner, GetTargetApplication()->GetRemoveMode()))
            WcmeForbiddenPowers(owner);
    }
'@, 'Forbidden Dance return')
$edits += ,@(@'
void AddSC_WcmeEnchantScripts()
{
'@, @'
// Wildcard (patch 55): Forbidden Technique's Shadow Dance (271999): back to your Shadow when it ends; Forbidden Powers
// (271998) absorbs the Shadow and grants Shadow Power (271983).
class spell_wcme_shadow_trickster_dance : public AuraScript
{
    PrepareAuraScript(spell_wcme_shadow_trickster_dance);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* owner = GetTarget();
        if (!WcmeForbiddenDanceEndCounts(owner, GetTargetApplication()->GetRemoveMode()))
            return;
        if (Creature* shadow = WcmeForbiddenShadow(owner))
            owner->NearTeleportTo(shadow->GetPositionX(), shadow->GetPositionY(), shadow->GetPositionZ(),
                shadow->GetOrientation());
        WcmeForbiddenPowers(owner);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_shadow_trickster_dance::HandleRemove, EFFECT_0,
            SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Wildcard (patch 55): Shadow Power (271983): ranged abilities throw a Shadow Dagger and cool Forbidden Technique.
class spell_wcme_forbidden_shadow_power : public AuraScript
{
    PrepareAuraScript(spell_wcme_forbidden_shadow_power);

    static constexpr uint32 SHADOW_DAGGER = 271987;
    static constexpr uint32 COOLDOWN = 271988;
    static constexpr uint32 COOLDOWN_PVP = 271989;
    static constexpr uint32 LEGENDARY_KIT = 954326;
    static constexpr uint32 LEGENDARY_COOLDOWN = 954339;
    static constexpr uint32 LEGENDARY_COOLDOWN_PVP = 954344;

    Spell const* _lastCast = nullptr;
    uint64 _lastCastMoment = 0;

    bool FirstHitOfCast(ProcEventInfo& eventInfo)
    {
        Spell const* cast = eventInfo.GetProcSpell();
        if (!cast)
            return true;
        uint64 const moment = cast->GetDelayStart() ? cast->GetDelayStart() : GameTime::GetGameTimeMS().count();
        if (cast == _lastCast && moment == _lastCastMoment)
            return false;
        _lastCast = cast;
        _lastCastMoment = moment;
        return true;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* target = eventInfo.GetActionTarget();
        return spell && target && target != GetTarget() && spell->Id != SHADOW_DAGGER &&
            spell->DmgClass == SPELL_DAMAGE_CLASS_RANGED && !spell->IsAutoRepeatRangedSpell() &&
            WcmeDealtDamage(eventInfo) && FirstHitOfCast(eventInfo);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        bool const versusPlayer = target->IsControlledByPlayer();
        owner->CastSpell(target, SHADOW_DAGGER, true);
        owner->CastSpell(owner, versusPlayer ? COOLDOWN_PVP : COOLDOWN, true);
        if (owner->HasAura(LEGENDARY_KIT))
            owner->CastSpell(owner, versusPlayer ? LEGENDARY_COOLDOWN_PVP : LEGENDARY_COOLDOWN, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_forbidden_shadow_power::CheckProc);
        OnProc += AuraProcFn(spell_wcme_forbidden_shadow_power::HandleProc);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_shadow_trickster_dance);
    RegisterSpellScript(spell_wcme_forbidden_shadow_power);
'@, 'script registration start')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 17 group B (17 Dec 2026; Hallucination, Healing Seeds, Icebound Ancestry, Kingsbane;
#      Instigator is data only). Bound in sql/enchants (batch 17 file).
# - Hallucination (280805): the Wildcard copy of the Cultist spell runs as the Cultist one does for any Hero: its
#   trigger spell is held back, your threat is wiped and 3 copies of you (840025) run off for 3 sec
#   (spell_wcme_hallucination). The copies' AI now also takes a Hero caster for this spell. The snare and root
#   removal is the spell's own immunity aura.
# - Healing Seeds (273425, enchant 1572015): a Healing Touch heal that is not critical plants Living Seed (48504) as
#   your best known Living Seed rank would on a critical heal: its chance and its percent of the heal. A Bronzebeard
#   rank (1148496-1148500) plants its own seed (1148504).
# - Icebound Ancestry (289275): converted like its class twin 705216 (armour ignored against Frozen targets), and the
#   conditional combat reader no longer asks for the Wildcard id's class family.
# - Kingsbane (277580, and the Epic enchant's 984683): the cast puts the ramp aura (277582, 984685) on you (spell link).
#   While your Kingsbane damage over time (277581, 984684) is on a target, each Deadly, Instant or Wound Poison you
#   apply to it adds a ramp stack (277583: 20%, 984686: 10%; 5% against players or their pets and totems) that raises
#   only Kingsbane damage.
Write-Host "Patch: ability review batch 17 group B (Hallucination, Healing Seeds, Icebound Ancestry, Kingsbane)"
& {
$file = 'core/src/server/coa/AscensionCultistAbilities.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
            spell_ascension_cultist_gaze_of_cthun_jump::SkipUnusableTargets, EFFECT_1, TARGET_UNIT_TARGET_ANY);
    }
};
}
void AddSC_AscensionCultistAbilities()
{
'@, @'
            spell_ascension_cultist_gaze_of_cthun_jump::SkipUnusableTargets, EFFECT_1, TARGET_UNIT_TARGET_ANY);
    }
};

// Wildcard (patch 55): Hallucination (280805): the Cultist Hallucination for any Hero: threat wipe and 3 running copies.
class spell_wcme_hallucination : public SpellScript
{
    PrepareSpellScript(spell_wcme_hallucination);

    static constexpr uint32 COPY_SPELL = 280807;

    void HoldCopySpell(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Hallucinate(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || GetHitUnit() != player)
            return;
        player->GetThreatMgr().RemoveMeFromThreatLists();
        uint32 const duration = sSpellMgr->AssertSpellInfo(COPY_SPELL)->GetDuration();
        for (uint32 n = 0; n < 3; ++n)
            Summon(player, 840000, player->GetNearPosition(2, float(n) * 2), duration, player->GetVictim(),
                GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_hallucination::HoldCopySpell, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_hallucination::HoldCopySpell, EFFECT_0,
            SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_hallucination::Hallucinate, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
    }
};
}
void AddSC_AscensionCultistAbilities()
{
'@, 'end of the script namespace')
$edits += ,@(@'
    RegisterSpellScript(spell_ascension_cultist_gaze_of_cthun_jump);
}
'@, @'
    RegisterSpellScript(spell_ascension_cultist_gaze_of_cthun_jump);
    RegisterSpellScript(spell_wcme_hallucination);
}
'@, 'Gaze of Cthun register line')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionCultistAbilities.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionCultistSummons.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
        Player* player = Owner(summoner ? summoner->ToUnit() : nullptr);
        if (!player)
            return;
        owner = player->GetGUID();
'@.Replace("`r`n", "`n")
$replacement = @'
        Player* player = Owner(summoner ? summoner->ToUnit() : nullptr);
        // Wildcard (patch 55): a Hero's Hallucination (280805) copies follow the caster as the Cultist's do.
        if (!player && summoner && me->GetEntry() == HallucinationEntry &&
            me->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 280805)
            player = summoner->ToPlayer();
        if (!player)
            return;
        owner = player->GetGUID();
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionCultistSummons.cpp has no single summon owner check" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionConditionalCombatData.h'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    { 705216, 18, 2, 112, 20002, 4, 99, 1, 21008, 4, 1, 1,
        { 4294967295u, 4294967295u, 4294967295u } },
    { 92115, 27, 2,
'@.Replace("`r`n", "`n")
$replacement = @'
    { 705216, 18, 2, 112, 20002, 4, 99, 1, 21008, 4, 1, 1,
        { 4294967295u, 4294967295u, 4294967295u } },
    // Wildcard (patch 55): Icebound Ancestry (289275), the Wildcard twin of 705216.
    { 289275, 18, 2, 112, 20002, 4, 99, 1, 21008, 4, 1, 1,
        { 4294967295u, 0u, 4294967295u } },
    { 92115, 27, 2,
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionConditionalCombatData.h has no single 705216 rule" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
        if (effect->GetSpellInfo()->SpellFamilyName != uint32(getClass()) + 6)
            return false;
'@.Replace("`r`n", "`n")
$replacement = @'
        // Wildcard (patch 55): Icebound Ancestry (289275) counts for a Hero of any class.
        if (effect->GetSpellInfo()->SpellFamilyName != uint32(getClass()) + 6 && effect->GetId() != 289275)
            return false;
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Unit.cpp has no single conditional combat class check" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
        OnProc += AuraProcFn(spell_wcme_overflow_stacks::HandleProc);
    }
};

// Astral Storm (832617): its data procs on every damaging spell
'@, @'
        OnProc += AuraProcFn(spell_wcme_overflow_stacks::HandleProc);
    }
};

// Wildcard (patch 55): Healing Seeds (273425, 1572015): a Healing Touch heal that is not critical plants Living Seed
// (48504, or 1148504 for the Bronzebeard ranks) as your best known Living Seed rank would on a critical heal: its
// chance and its percent of the heal.
class spell_wcme_healing_seeds : public AuraScript
{
    PrepareAuraScript(spell_wcme_healing_seeds);

    static constexpr uint32 SEED = 48504;
    static constexpr uint32 BRONZEBEARD_SEED = 1148504;
    static constexpr uint32 BRONZEBEARD_SEED_RANKS = 1100000;

    AuraEffect const* BestLivingSeed() const
    {
        AuraEffect const* best = nullptr;
        for (uint32 rank : { 48496u, 48499u, 48500u, 1148496u, 1148499u, 1148500u })
            if (AuraEffect const* seed = GetTarget()->GetAuraEffect(rank, EFFECT_0))
                if (!best || seed->GetSpellInfo()->ProcChance > best->GetSpellInfo()->ProcChance)
                    best = seed;
        return best;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo const* heal = eventInfo.GetHealInfo();
        return heal && heal->GetHeal() && eventInfo.GetActionTarget() && !(eventInfo.GetHitMask() & PROC_HIT_CRITICAL) &&
            !(eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK) && WcmeNamed(eventInfo.GetSpellInfo(), "Healing Touch");
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        AuraEffect const* seed = BestLivingSeed();
        if (!seed || !roll_chance_i(int32(seed->GetSpellInfo()->ProcChance)))
            return;
        uint32 const planted = seed->GetId() > BRONZEBEARD_SEED_RANKS ? BRONZEBEARD_SEED : SEED;
        GetTarget()->CastCustomSpell(planted, SPELLVALUE_BASE_POINT0,
            int32(CalculatePct(eventInfo.GetHealInfo()->GetHeal(), seed->GetAmount())), eventInfo.GetActionTarget(), true,
            nullptr, seed);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_healing_seeds::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_healing_seeds::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Wildcard (patch 55): Kingsbane (277580, Epic enchant copy 984683): while your Kingsbane damage over time (277581,
// 984684) is on a target, each Deadly, Instant or Wound Poison you apply to it adds a ramp stack (277583: 20%, 984686:
// 10%; 5% against players). The ramp aura (277582, 984685) comes with the cast.
class spell_wcme_kingsbane_ramp : public AuraScript
{
    PrepareAuraScript(spell_wcme_kingsbane_ramp);

    static constexpr uint32 RAMP = 277583;
    static constexpr uint32 EPIC_RAMP = 984686;

    bool Epic() const { return GetId() == 984685; }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* target = eventInfo.GetActionTarget();
        if (!spell || !spell->SpellName[0] || !target || target == GetTarget())
            return false;
        bool poison = false;
        for (char const* name : { "Deadly Poison", "Instant Poison", "Wound Poison" })
            poison = poison || std::strncmp(spell->SpellName[0], name, std::strlen(name)) == 0;
        return poison && target->HasAura(Epic() ? 984684 : 277581, GetTarget()->GetGUID());
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        bool const player = target->IsControlledByPlayer();
        if (Epic())
        {
            int32 const versusCreature = player ? 0 : 10;
            int32 const versusPlayer = player ? 5 : 0;
            owner->CastCustomSpell(target, EPIC_RAMP, &versusCreature, &versusPlayer, nullptr, true, nullptr, aurEff);
        }
        else if (player)
            owner->CastCustomSpell(RAMP, SPELLVALUE_BASE_POINT0, 5, target, true, nullptr, aurEff);
        else
            owner->CastSpell(target, RAMP, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_kingsbane_ramp::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_kingsbane_ramp::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Wildcard (patch 55): Kingsbane's ramp stacks (277583, 984686) have no class mask, so they raised every rogue spell:
// they now raise only Kingsbane (rogue family flag 0x800 in the third word, used by no other spell).
class wcme_kingsbane_ramp_data : public GlobalScript
{
public:
    wcme_kingsbane_ramp_data() : GlobalScript("wcme_kingsbane_ramp_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id != 277583 && info->Id != 984686)
            return;
        for (SpellEffectInfo& effect : info->Effects)
            if (effect.ApplyAuraName == SPELL_AURA_MOD_DAMAGE_FROM_CASTER)
                effect.SpellClassMask = flag96(0, 0, 0x800);
    }
};

// Astral Storm (832617): its data procs on every damaging spell
'@, 'Overflow class end')
$edits += ,@(@'
    RegisterSpellScript(spell_wcme_overflow_stacks);
    RegisterSpellScript(spell_wcme_astral_storm);
'@, @'
    RegisterSpellScript(spell_wcme_overflow_stacks);
    RegisterSpellScript(spell_wcme_healing_seeds);
    RegisterSpellScript(spell_wcme_kingsbane_ramp);
    new wcme_kingsbane_ramp_data();
    RegisterSpellScript(spell_wcme_astral_storm);
'@, 'Overflow register line')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 18 group C (17 Dec 2026; priority-1 code rows). Bound in the batch's sql/enchants file.
# - Lichplague (280500-280505): a Mystic Enchant bonus rule that lists its own enchant_spell among its spells is the
#   ability's own clause: it holds whenever one of its spells deals the damage, with no enchant aura. Lichplague's rule
#   (850110) lists 850110, so its +20% per disease of yours on the target works for every Hero who knows the ability,
#   not only with the enchant slotted; before this build the same row still serves enchant holders.
# - Massacre (283139) and its Epic copy (415001): each Killing Spree strike (57841, 1157841, and Mass Killing Spree's
#   helper 1190030, and the Blitz strikes of Flare, Frost, Storm, Void, Dawn and Aether Spree, 913451-913466) puts a
#   Massacre stack on the enemy hit: 3% more damage from you (283135 / Epic 415002), 1% on
#   players and their pets (283136 / Epic 415003); the talent's stack wins when both are held. A kill that gives
#   experience or honor cuts Killing Spree's cooldown by 10 sec (283134, once when both are held). The teleport's own
#   stack (57840 and its CoA twin 1157840, a flat 1% on everyone) is gone. The Epic also gets Mass Killing Spree's 5
#   extra targets.
# - Molded by Darkness (299190): a Haunt that deals damage gives 299191; while it lasts each tick of Corruption,
#   Unstable Affliction, Vampiric Touch or Shadow Word: Pain (any copy) deals 15% more per such effect of yours on that
#   tick's target. 299191's own spell modifier is a dummy now, so it does not count twice.
# - Poison Bomb (284169; copies 979114, 1586625): the throw puts 2 Deadly Poison stacks (1 for 1586625) on each enemy
#   in the blast, and each 2 sec fumes tick (284171, 979115, 1586626) adds one; the rank is the one already on the
#   enemy, else the highest the Hero's level allows.
# - Raging Riptide (278190): casting Healing Rain heals each friendly unit within 100 yards holding your Riptide with
#   278191 (now a single-target heal; its level-based amount as a positive number, counted once: its per-level part
#   is cleared at load and added in the script).
Write-Host "Patch: ability review batch 18 group C (Lichplague, Massacre, Molded by Darkness, Poison Bomb, Riptide)"
& {
$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
        if (!effect && !(rule.Amount && owner->HasAura(rule.Enchant)))
'@.Replace("`r`n", "`n")
$replacement = @'
        // Wildcard (patch 55): a rule listing its own enchant_spell is that ability's clause and needs no enchant aura.
        if (!effect && !(rule.Amount && (owner->HasAura(rule.Enchant) || rule.Spells.contains(rule.Enchant))))
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantBonus.cpp has no single enchant aura check" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionHeroRogue.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    void HandleMassacre(SpellEffIndex effIndex)
    {
        if (!GetCaster()->HasAura(MassacreEnchant))
            PreventHitDefaultEffect(effIndex);
    }
'@.Replace("`r`n", "`n")
$replacement = @'
    void HandleMassacre(SpellEffIndex effIndex)
    {
        // Wildcard (patch 55): Massacre stacks come from each Killing Spree strike (batch 18 group C).
        PreventHitDefaultEffect(effIndex);
    }
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionHeroRogue.cpp has no single Killing Spree Massacre handler" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
$massAnchor = @'
            !rogue->HasAura(WcmeW2c13::MassKillingSpree))
'@.Replace("`r`n", "`n")
$massReplacement = @'
            !(rogue->HasAura(WcmeW2c13::MassKillingSpree) || rogue->HasAura(415001)))
'@.Replace("`r`n", "`n")
foreach ($anchor in @($register, $loader, $massAnchor)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 18 group C (17 Dec 2026). Its sql/enchants file binds the kill script.
namespace WcmeB18C
{
static constexpr uint32 Massacre = 283139;
static constexpr uint32 MassacreEpic = 415001;
static constexpr uint32 MassacreStack = 283135;
static constexpr uint32 MassacreStackPlayers = 283136;
static constexpr uint32 MassacreEpicStack = 415002;
static constexpr uint32 MassacreEpicStackPlayers = 415003;
static constexpr uint32 MassacreCooldownCut = 283134;
static constexpr std::array<uint32, 9> KillingSpreeStrikes = { 57841, 1157841, 1190030, 913451, 913454, 913457,
    913460, 913463, 913466 };
static constexpr uint32 KillingSpreeTeleportTwin = 1157840;
static constexpr uint32 MoldedByDarkness = 299190;
static constexpr uint32 MoldedByDarknessBuff = 299191;
static constexpr uint32 MoldedByDarknessPct = 15;
static constexpr std::array<char const*, 4> MoldedDots = { "Corruption", "Unstable Affliction", "Vampiric Touch",
    "Shadow Word: Pain" };
static constexpr uint32 RagingRiptide = 278190;
static constexpr uint32 RagingRiptideHeal = 278191;
static constexpr float RagingRiptideYards = 100.0f;
static constexpr float RagingRiptidePerLevel = 11.5f;
static constexpr std::array<uint32, 9> DeadlyPoisonRanks = { 2818, 2819, 11353, 11354, 25349, 26968, 27187, 57969,
    57970 };

static bool Named(SpellInfo const* info, char const* name)
{
    return info->SpellName[0] && std::strcmp(info->SpellName[0], name) == 0;
}

static int MoldedDotIndex(SpellInfo const* info)
{
    if (!info->HasAura(SPELL_AURA_PERIODIC_DAMAGE))
        return -1;
    for (std::size_t index = 0; index < MoldedDots.size(); ++index)
        if (Named(info, MoldedDots[index]))
            return int(index);
    return -1;
}

static uint8 MoldedDotsOn(Unit const* target, ObjectGuid caster)
{
    std::array<bool, 4> present = {};
    for (auto const& [id, application] : target->GetAppliedAuras())
    {
        Aura const* aura = application->GetBase();
        if (aura->GetCasterGUID() != caster)
            continue;
        if (int const index = MoldedDotIndex(aura->GetSpellInfo()); index >= 0)
            present[index] = true;
    }
    return uint8(std::count(present.begin(), present.end(), true));
}

static void GrantMoldedByDarkness(Unit* caster)
{
    caster->RemoveAurasDueToSpell(MoldedByDarknessBuff);
    caster->AddAura(MoldedByDarknessBuff, caster);
}

static void ApplyMassacre(Unit* rogue, Unit* target)
{
    bool const talent = rogue->HasAura(Massacre);
    if (!talent && !rogue->HasAura(MassacreEpic))
        return;
    bool const player = target->GetCharmerOrOwnerPlayerOrPlayerItself() != nullptr;
    uint32 const stack = talent ? (player ? MassacreStackPlayers : MassacreStack) :
        (player ? MassacreEpicStackPlayers : MassacreEpicStack);
    rogue->CastSpell(target, stack, true);
}

static uint8 PoisonBombStacks(uint32 id)
{
    switch (id)
    {
        case 284169:
        case 979114:
            return 2;
        case 1586625:
        case 284171:
        case 979115:
        case 1586626:
            return 1;
        default:
            return 0;
    }
}

static void ApplyDeadlyPoison(Unit* caster, Unit* target, uint8 stacks)
{
    if (!target->IsAlive() || !caster->IsValidAttackTarget(target))
        return;
    uint32 rank = DeadlyPoisonRanks.front();
    if (AuraEffect const* poison = target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_ROGUE, 0x10000,
        0x80000, 0, caster->GetGUID()))
        rank = poison->GetId();
    else
        for (uint32 id : DeadlyPoisonRanks)
            if (SpellInfo const* info = sSpellMgr->GetSpellInfo(id); info && info->SpellLevel <= caster->GetLevel())
                rank = id;
    for (uint8 stack = 0; stack < stacks; ++stack)
        caster->CastSpell(target, rank, true);
}

static bool HasRiptideFrom(Unit const* ally, ObjectGuid caster)
{
    for (AuraEffect const* heal : ally->GetAuraEffectsByType(SPELL_AURA_PERIODIC_HEAL))
        if (heal->GetCasterGUID() == caster && heal->GetSpellInfo()->SpellFamilyName == SPELLFAMILY_SHAMAN &&
            Named(heal->GetSpellInfo(), "Riptide"))
            return true;
    return false;
}

// Wildcard (patch 55): 278191's per-level part is cleared at load, so the custom amount is cast as it is; the level
// part is added here once, and the amount is the tooltip's absolute value.
static int32 RagingRiptideAmount(SpellInfo const* heal, Unit const* shaman)
{
    SpellEffectInfo const& effect = heal->Effects[EFFECT_0];
    int32 const level = std::max<int32>(shaman->GetLevel(), heal->BaseLevel) -
        int32(std::max(heal->BaseLevel, heal->SpellLevel));
    return std::abs(effect.BasePoints + int32(effect.DieSides) + int32(level * RagingRiptidePerLevel));
}

static void RagingRiptideHeals(Unit* shaman)
{
    SpellInfo const* heal = sSpellMgr->GetSpellInfo(RagingRiptideHeal);
    if (!heal)
        return;
    std::list<Unit*> allies;
    Acore::AnyFriendlyUnitInObjectRangeCheck check(shaman, shaman, RagingRiptideYards);
    Acore::UnitListSearcher<Acore::AnyFriendlyUnitInObjectRangeCheck> searcher(shaman, allies, check);
    Cell::VisitObjects(shaman, searcher, RagingRiptideYards);
    int32 const amount = RagingRiptideAmount(heal, shaman);
    for (Unit* ally : allies)
        if (HasRiptideFrom(ally, shaman->GetGUID()))
            shaman->CastCustomSpell(ally, RagingRiptideHeal, &amount, nullptr, nullptr, true);
}
}

class wcme_b18c_spell_data : public GlobalScript
{
public:
    wcme_b18c_spell_data() : GlobalScript("wcme_b18c_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB18C::KillingSpreeTeleportTwin)
        {
            info->Effects[EFFECT_1].Effect = 0;
            info->Effects[EFFECT_2].Effect = 0;
        }
        if (info->Id == WcmeB18C::MoldedByDarknessBuff)
            info->Effects[EFFECT_0].ApplyAuraName = SPELL_AURA_DUMMY;
        if (info->Id == WcmeB18C::RagingRiptideHeal)
        {
            info->Effects[EFFECT_0].TargetA = SpellImplicitTargetInfo(TARGET_UNIT_TARGET_ALLY);
            info->Effects[EFFECT_0].RealPointsPerLevel = 0.0f;
        }
    }
};

class wcme_b18c_spell_hooks : public AllSpellScript
{
public:
    wcme_b18c_spell_hooks() : AllSpellScript("wcme_b18c_spell_hooks",
        { ALLSPELLHOOK_ON_CAST, ALLSPELLHOOK_ON_HIT_RESULT }) { }

    void OnSpellCast(Spell* /*spell*/, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (caster && info && info->SpellFamilyName == SPELLFAMILY_SHAMAN && caster->HasAura(WcmeB18C::RagingRiptide) &&
            WcmeB18C::Named(info, "Healing Rain"))
            WcmeB18C::RagingRiptideHeals(caster);
    }

    void OnSpellHitResult(Spell* spell, Unit* target, uint8 missInfo, uint32 damage, uint32 /*healing*/,
        bool /*critical*/) override
    {
        Unit* caster = spell ? spell->GetCaster() : nullptr;
        if (!caster || !target || caster == target || missInfo != SPELL_MISS_NONE)
            return;
        SpellInfo const* info = spell->GetSpellInfo();

        if (std::find(WcmeB18C::KillingSpreeStrikes.begin(), WcmeB18C::KillingSpreeStrikes.end(), info->Id) !=
            WcmeB18C::KillingSpreeStrikes.end() && target->IsAlive())
            WcmeB18C::ApplyMassacre(caster, target);

        if (uint8 const stacks = WcmeB18C::PoisonBombStacks(info->Id))
            WcmeB18C::ApplyDeadlyPoison(caster, target, stacks);

        if (damage && info->SpellFamilyName == SPELLFAMILY_WARLOCK && caster->HasAura(WcmeB18C::MoldedByDarkness) &&
            WcmeB18C::Named(info, "Haunt") && info->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE))
            WcmeB18C::GrantMoldedByDarkness(caster);
    }
};

class wcme_b18c_unit_hooks : public UnitScript
{
public:
    wcme_b18c_unit_hooks() : UnitScript("wcme_b18c_unit_hooks", true,
        { UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* info) override
    {
        if (!target || !attacker || !info || !damage || info->HasAura(SPELL_AURA_PERIODIC_HEAL) ||
            info->HasAura(SPELL_AURA_OBS_MOD_HEALTH))
            return;
        if (!attacker->HasAura(WcmeB18C::MoldedByDarknessBuff) || WcmeB18C::MoldedDotIndex(info) < 0)
            return;
        uint8 const dots = WcmeB18C::MoldedDotsOn(target, attacker->GetGUID());
        damage = uint32(uint64(damage) * (100 + WcmeB18C::MoldedByDarknessPct * dots) / 100);
    }
};

// Massacre (283139) and its Epic copy (415001): a kill that gives experience or honor cuts Killing Spree's cooldown.
class spell_wcme_b18c_massacre_kill : public AuraScript
{
    PrepareAuraScript(spell_wcme_b18c_massacre_kill);

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        return GetId() == WcmeB18C::Massacre || !GetTarget()->HasAura(WcmeB18C::Massacre);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), WcmeB18C::MassacreCooldownCut, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b18c_massacre_kill::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b18c_massacre_kill::HandleProc);
    }
};

'@
$text = $text.Replace($massAnchor, $massReplacement)
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b18c_spell_data();`n    new wcme_b18c_spell_hooks();`n" +
    "    new wcme_b18c_unit_hooks();`n    RegisterSpellScript(spell_wcme_b18c_massacre_kill);`n")
Set-Content $file $text -NoNewline
}


# ---- Ability review, batch 18 group D (17 Dec 2026; Gaze of Ysera, Ready for Mayhem, Reaping Gallows, Roll Back).
#      Bound in the batch 18 group D rows of sql/enchants (spell_proc and spell_script_names).
# - Gaze of Ysera (289438, also taught by Mystic Enchant 850214): the sleep lasts at most 8 sec on players, as the
#   class copy 806148 already did; the 289438 copy is family 0, so the family 30 test missed it.
# - Ready for Mayhem (285017, Mystic Enchant 1692997; Reborn copy 1588724): finishing moves have a 20% chance per combo
#   point to give the buff, through spell_wcme_finisher_combo: 285017 gives 285019 (next Soul Fire or Mayhem casts
#   2 sec faster), 1588724 gives its own tooltip's 1588725 (1 sec).
# - Reaping Gallows (278400, Mystic Enchant 1693492): Execute (every spell in the talent's class mask) deals 40% more
#   damage to targets at or below 35% health and 80% more at or below 10%.
# - Roll Back (280115): removes the newest harmful magic, curse, poison or disease effect on the ally; each cast adds a
#   stack of 280116 (+50% mana cost per stack, 5 sec), which now raises the cost of Roll Back only (its modifier is
#   family 0 with no mask, so it raised every spell's cost).
Write-Host "Patch: ability review batch 18 group D (Gaze of Ysera, Ready for Mayhem, Reaping Gallows, Roll Back)"
& {
$file = 'core/src/server/game/Spells/SpellMgr.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    if (spellproto->SpellFamilyName == 30 && spellproto->Id == 806148)
'@.Replace("`r`n", "`n")
$replacement = @'
    // Wildcard (patch 55): the Wildcard copy (289438) is family 0.
    if ((spellproto->SpellFamilyName == 30 && spellproto->Id == 806148) || spellproto->Id == 289438)
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: SpellMgr.cpp has no single Gaze of Ysera player limit" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
            case 983475:
                if (Aura* tankard = owner->GetAura(983476))
'@.Replace("`r`n", "`n")
$replacement = @'
            // Wildcard (patch 55): Ready for Mayhem and its Reborn copy give their own tooltip's buff.
            case 285017:
                owner->CastSpell(owner, 285019, true);
                break;
            case 1588724:
                owner->CastSpell(owner, 1588725, true);
                break;
            case 983475:
                if (Aura* tankard = owner->GetAura(983476))
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single Party Recuperation case in spell_wcme_finisher_combo" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
            case 5481: // Starfire Bonus
'@.Replace("`r`n", "`n")
$replacement = @'
            // Wildcard (patch 55): Reaping Gallows, Execute deals its amount more at or below 35% health, double at 10%.
            case 278400:
                if (!victim->HealthAbovePct(10))
                    AddPct(DoneTotalMod, (*i)->GetAmount() * 2);
                else if (!victim->HealthAbovePct(35))
                    AddPct(DoneTotalMod, (*i)->GetAmount());
                break;
            case 5481: // Starfire Bonus
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Unit.cpp has no single Starfire Bonus case in SpellPctDamageModsDone" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: ability review batch 18 group D (17 Dec 2026). sql/enchants binds these scripts.
// Roll Back (280115): removes the newest harmful magic, curse, poison or disease effect on the ally, then adds a stack
// of its cost buff (280116).
class spell_wcme_b18d_roll_back : public SpellScript
{
    PrepareSpellScript(spell_wcme_b18d_roll_back);

    void DispelNewest(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        uint32 const mask = (1u << DISPEL_MAGIC) | (1u << DISPEL_CURSE) | (1u << DISPEL_POISON) | (1u << DISPEL_DISEASE);
        DispelChargesList auras;
        target->GetDispellableAuraList(caster, mask, auras, GetSpellInfo());
        Aura* newest = nullptr;
        for (auto const& [aura, charges] : auras)
        {
            AuraApplication const* app = aura->GetApplicationOfTarget(target->GetGUID());
            if (app && !app->IsPositive() && (!newest || aura->GetApplySequence() > newest->GetApplySequence()))
                newest = aura;
        }
        if (!newest || !roll_chance_i(newest->CalcDispelChance(target, !target->IsFriendlyTo(caster))))
            return;
        target->RemoveAurasDueToSpellByDispel(newest->GetId(), GetSpellInfo()->Id, newest->GetCasterGUID(), caster, 1);
    }

    void AddCost()
    {
        Unit* caster = GetCaster();
        if (caster && !GetSpell()->IsTriggered())
            caster->CastSpell(caster, 280116, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b18d_roll_back::DispelNewest, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
        AfterCast += SpellCastFn(spell_wcme_b18d_roll_back::AddCost);
    }
};

// Roll Back's cost buff (280116): its family 0 modifier has no class mask; it raises the cost of Roll Back only.
class spell_wcme_b18d_roll_back_cost : public AuraScript
{
    PrepareAuraScript(spell_wcme_b18d_roll_back_cost);

    void OnlyRollBack(AuraEffect const* /*aurEff*/, SpellModifier*& spellMod)
    {
        if (spellMod)
            spellMod->targetSpellId = 280115;
    }

    void Register() override
    {
        DoEffectCalcSpellMod += AuraEffectCalcSpellModFn(spell_wcme_b18d_roll_back_cost::OnlyRollBack, EFFECT_0,
            SPELL_AURA_ADD_PCT_MODIFIER);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b18d_roll_back);`n    RegisterSpellScript(spell_wcme_b18d_roll_back_cost);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 19 group E (17 Dec 2026; priority-1 code rows). Bound in the batch 19 group E rows of
#      sql/enchants (spell_proc, spell_script_names, spell_bonus_data).
# - Runic Defense (288807, also Mystic Enchant 4292): a dodge, parry or block has a 15% chance (30% while any Bone
#   Shield copy is up) to turn one of your runes into a Death Rune for 288808's duration; a dodge or parry also gives 299193, so your
#   next Death Strike within it costs no runes (one use: 299193 now has one charge). Once every 6 sec (proc rule).
#   288808's own amount converts nothing, so its script converts one non-Death rune (a ready one first) and puts it
#   back when the aura ends.
# - Saber Slash (284511-284532): each combo point adds 12.6% of attack power and 12.6% of spell power (the highest
#   magic school, as the client shows) to the damage. The Rupture spread at 5 points is the Reborn twin's script
#   (spell_ascension_reborn_saber_slash), bound to the chain in SQL. The Reborn copy 1587522 (taught to Heroes by
#   enchants 852370 and 982348) adds 2.5 x level to the base (from level 0, in place of the core's level part) and,
#   per combo point, 2 x level, 1.2% of attack power and 0.6% of spell power; its spread is already the core's.
# - Sawed Off Barrel (282052; Epic enchant 81498): Multi-Shot knocks its primary target back (81499, the enchant's own
#   knockback) or, fired while falling or jumping, knocks you back away from the target. 282052's range modifier had
#   no class mask, so it cut the range of every Hunter spell; it now names Multi-Shot only (as 81498 already does).
# - Say Your Prayers (278530, also Mystic Enchant 1693507): a Prayer of Mending jump keeps its charge at the talent's
#   35% chance, and the heal of the last charge is 150% larger (the final heal, after bonuses, before the crit).
#   Covers every Prayer of Mending copy: they all go through the core's charge-with-value proc.
# - Shadow Word: Gore (285052-285063; also 983021-983032, taught by the Epic 983020, and the Reborn chain 1588841): the
#   bleed bonus worked out at the cast (8% per other bleed of yours on the target, up to 40%, for the whole duration),
#   which only 983021 had and only with the enchant, now holds for every rank of every chain. The bonus is kept on
#   each Gore aura (a dummy effect 1, given to every rank at load) instead of the old shared map. The sql/enchants rows
#   add the tooltip's 10.51% spell power and 9.9% attack power per tick for 285052-285063.
Write-Host "Patch: ability review batch 19 group E (Runic Defense, Saber Slash, Sawed Off Barrel, Say Your Prayers, Shadow Word: Gore)"
& {
$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
void AuraEffect::HandleRaidProcFromChargeWithValueAuraProc(AuraApplication* aurApp, ProcEventInfo& /*eventInfo*/)
{
'@, @'
// Wildcard (patch 55): Say Your Prayers (278530), a Prayer of Mending jump keeps its charge at effect 0's chance.
static constexpr uint32 WcmeSayYourPrayers = 278530;

static bool WcmeSayYourPrayersFreeJump(Unit const* priest)
{
    AuraEffect const* prayers = priest->GetAuraEffect(WcmeSayYourPrayers, EFFECT_0);
    return prayers && roll_chance_i(prayers->GetAmount());
}

void AuraEffect::HandleRaidProcFromChargeWithValueAuraProc(AuraApplication* aurApp, ProcEventInfo& /*eventInfo*/)
{
'@, 'Prayer of Mending charge-with-value handler')
$edits += ,@(@'
                if (Aura* aura = triggerTarget->GetAura(GetId(), GetCasterGUID()))
                    aura->SetCharges(jumps);
            }
        }
    }

    target->CastCustomSpell(target, SPELL_PRAYER_OF_MENDING_HEAL, &value, nullptr, nullptr, true, nullptr, this, GetCasterGUID());
}
'@, @'
                if (Aura* aura = triggerTarget->GetAura(GetId(), GetCasterGUID()))
                    aura->SetCharges(jumps + (WcmeSayYourPrayersFreeJump(caster) ? 1 : 0));
            }
        }
    }

    // Wildcard (patch 55): Say Your Prayers, the last charge's heal is effect 1's percent larger (read by the heal).
    int32 lastChargeBonus = 0;
    if (jumps <= 0)
        if (Unit* caster = GetCaster())
            if (AuraEffect const* prayers = caster->GetAuraEffect(WcmeSayYourPrayers, EFFECT_1))
                lastChargeBonus = prayers->GetAmount();
    target->CastCustomSpell(target, SPELL_PRAYER_OF_MENDING_HEAL, &value, lastChargeBonus ? &lastChargeBonus : nullptr,
        nullptr, true, nullptr, this, GetCasterGUID());
}
'@, 'Prayer of Mending jump and heal')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: SpellAuraEffects.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/scripts/Spells/spell_priest.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_pri_prayer_of_mending_heal::HandleHeal, EFFECT_0, SPELL_EFFECT_HEAL);
    }
'@.Replace("`r`n", "`n")
$replacement = @'
    // Wildcard (patch 55): Say Your Prayers passes the last charge's bonus percent as effect 1's value.
    void HandleLastCharge()
    {
        if (int32 const bonus = GetSpell()->GetSpellValue()->EffectBasePoints[EFFECT_1]; bonus > 0)
            SetHitHeal(GetHitHeal() + CalculatePct(GetHitHeal(), bonus));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_pri_prayer_of_mending_heal::HandleHeal, EFFECT_0, SPELL_EFFECT_HEAL);
        OnHit += SpellHitFn(spell_pri_prayer_of_mending_heal::HandleLastCharge);
    }
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_priest.cpp has no single Prayer of Mending heal Register" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
static std::map<std::pair<ObjectGuid, ObjectGuid>, int32> WcmeGoreBonus;              // (target, caster): bonus %

'@, @'

// Wildcard (patch 55): every rank of the Wildcard (285052), Epic-taught (983021) and Reborn (1588841) Gore chains.
// Each Gore aura keeps its own bleed bonus on effect 1 (spell_wcme_b19e_gore).
static bool WcmeIsGore(SpellInfo const* info)
{
    if (info->SpellFamilyName != SPELLFAMILY_PRIEST)
        return false;
    uint32 const first = info->GetFirstRankSpell()->Id;
    return first == 285052 || first == 983021 || first == 1588841;
}

'@, 'Shadow Word: Gore bonus map')
$edits += ,@(@'
        if (target && caster->HasAura(983020) && info->Id == 983021)
        {
            int32 bleeds = 0;
            for (auto const& [id, app] : target->GetAppliedAuras())
                if (id != 983021 && app->GetBase()->GetCasterGUID() == caster->GetGUID() && WcmeIsBleed(app->GetBase()->GetSpellInfo()))
                    ++bleeds;
            WcmeGoreBonus[{ target->GetGUID(), caster->GetGUID() }] = std::min(40, 8 * bleeds);
        }


'@, '', 'Shadow Word: Gore cast snapshot')
$edits += ,@(@'
        if (spellInfo->Id == 983021)
        {
            auto bonus = WcmeGoreBonus.find({ target->GetGUID(), attacker->GetGUID() });
            if (bonus != WcmeGoreBonus.end())
                value = value * (100 + bonus->second) / 100;
        }
'@, @'
        if (WcmeIsGore(spellInfo))
            if (AuraEffect const* bonus = target->GetAuraEffect(spellInfo->Id, EFFECT_1, attacker->GetGUID()))
                value = value * (100 + bonus->GetAmount()) / 100;
'@, 'Shadow Word: Gore tick bonus')
$edits += ,@(@'
void AddSC_WcmeEnchantScripts()
{
'@, @'
// Wildcard (patch 55): ability review batch 19 group E. Every Gore rank gets a dummy effect 1 on its target (some
// Epic-taught ranks have none), which holds that aura's bleed bonus.
class wcme_b19e_gore_data : public GlobalScript
{
public:
    wcme_b19e_gore_data() : GlobalScript("wcme_b19e_gore_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        bool const gore = (info->Id >= 285052 && info->Id <= 285063) || (info->Id >= 983021 && info->Id <= 983032) ||
            (info->Id >= 1588841 && info->Id <= 1588852);
        if (!gore || info->Effects[EFFECT_0].ApplyAuraName != SPELL_AURA_PERIODIC_DAMAGE)
            return;
        SpellEffectInfo& bonus = info->Effects[EFFECT_1];
        bonus.Effect = SPELL_EFFECT_APPLY_AURA;
        bonus.ApplyAuraName = SPELL_AURA_DUMMY;
        bonus.TargetA = info->Effects[EFFECT_0].TargetA;
        bonus.BasePoints = 0;
        bonus.DieSides = 0;
        bonus.RealPointsPerLevel = 0.0f;
        info->AttributesCu |= SPELL_ATTR0_CU_NEGATIVE_EFF1;
    }
};

// Shadow Word: Gore (-285052, -983021, -1588841): 8% per other bleed of the caster on the target (up to 40%), counted
// when the aura is applied or refreshed and kept for its duration; the periodic tick hook reads it.
class spell_wcme_b19e_gore : public AuraScript
{
    PrepareAuraScript(spell_wcme_b19e_gore);

    static constexpr int32 PerBleedPct = 8;
    static constexpr int32 MaxPct = 40;

    void SnapshotBleeds(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        amount = 0;
        Unit* target = GetUnitOwner();
        if (!target)
            return;
        ObjectGuid const caster = GetCasterGUID();
        int32 bleeds = 0;
        for (auto const& [id, app] : target->GetAppliedAuras())
        {
            SpellInfo const* other = app->GetBase()->GetSpellInfo();
            if (app->GetBase()->GetCasterGUID() == caster && !WcmeIsGore(other) && WcmeIsBleed(other))
                ++bleeds;
        }
        amount = std::min(MaxPct, PerBleedPct * bleeds);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b19e_gore::SnapshotBleeds, EFFECT_1, SPELL_AURA_DUMMY);
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_b19e_gore_data();
    RegisterSpellScript(spell_wcme_b19e_gore);
'@, 'loader')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 19 group E (17 Dec 2026). Its sql/enchants rows bind these scripts.
namespace WcmeB19E
{
static constexpr uint32 RunicDefenseRune = 288808;
static constexpr uint32 RunicDefenseDeathStrike = 299193;
static constexpr uint32 BoneShields[] = { 49222, 1149222, 1249222 };
static constexpr uint32 SawedOffBarrel = 282052;
static constexpr uint32 SawedOffBarrelEpic = 81498;
static constexpr uint32 SawedOffKnockback = 81499;
static constexpr uint32 MultiShotMask = 0x1000;
static constexpr float SaberSlashCoefficient = 0.126f;
static constexpr float RebornSaberSlashBasePerLevel = 2.5f;
static constexpr float RebornSaberSlashPointPerLevel = 2.0f;
static constexpr float RebornSaberSlashAttackPower = 0.012f;
static constexpr float RebornSaberSlashSpellPower = 0.006f;

static float HighestSpellPower(Unit* caster)
{
    int32 best = 0;
    for (uint8 school = SPELL_SCHOOL_HOLY; school < MAX_SPELL_SCHOOL; ++school)
        best = std::max(best, caster->SpellBaseDamageBonusDone(SpellSchoolMask(1 << school)));
    return float(best);
}

static void KnockSelfBack(Unit* hunter, Unit* target)
{
    SpellInfo const* knockback = sSpellMgr->GetSpellInfo(SawedOffKnockback);
    if (!knockback)
        return;
    SpellEffectInfo const& effect = knockback->Effects[EFFECT_1];
    hunter->KnockbackFrom(target->GetPositionX(), target->GetPositionY(), float(effect.MiscValue) * 0.1f,
        float(effect.CalcValue(hunter)) * 0.1f);
}

static bool HasBoneShield(Unit const* unit)
{
    return std::any_of(std::begin(BoneShields), std::end(BoneShields), [unit](uint32 id) { return unit->HasAura(id); });
}

static int32 CoreLevelPart(Unit const* caster, SpellInfo const* info, SpellEffectInfo const& effect)
{
    int32 level = int32(caster->GetLevel());
    if (info->MaxLevel > 0 && level > int32(info->MaxLevel))
        level = int32(info->MaxLevel);
    else if (level < int32(info->BaseLevel))
        level = int32(info->BaseLevel);
    return int32((level - int32(std::max(info->BaseLevel, info->SpellLevel))) * effect.RealPointsPerLevel);
}

static bool HasRunes(Player const* player)
{
    return player->getClass() == CLASS_HERO || player->getClass() == CLASS_DEATH_KNIGHT;
}
}

class wcme_b19e_spell_data : public GlobalScript
{
public:
    wcme_b19e_spell_data() : GlobalScript("wcme_b19e_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB19E::SawedOffBarrel)
            info->Effects[EFFECT_1].SpellClassMask = flag96(WcmeB19E::MultiShotMask, 0, 0);
        if (info->Id == WcmeB19E::RunicDefenseDeathStrike)
            info->ProcCharges = 1;
    }
};

class wcme_b19e_spell_hooks : public AllSpellScript
{
public:
    wcme_b19e_spell_hooks() : AllSpellScript("wcme_b19e_spell_hooks", { ALLSPELLHOOK_ON_CAST }) { }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info || info->SpellFamilyName != SPELLFAMILY_HUNTER ||
            !(info->SpellFamilyFlags[0] & WcmeB19E::MultiShotMask))
            return;
        if (!caster->HasAura(WcmeB19E::SawedOffBarrel) && !caster->HasAura(WcmeB19E::SawedOffBarrelEpic))
            return;
        Unit* target = spell->m_targets.GetUnitTarget();
        if (!target || target == caster || !target->IsAlive())
            return;
        if (caster->IsFalling())
            WcmeB19E::KnockSelfBack(caster, target);
        else
            caster->CastSpell(target, WcmeB19E::SawedOffKnockback, true);
    }
};

// Runic Defense (288807): dodge, parry or block; the rune chance doubles with Bone Shield, a dodge or parry also
// makes the next Death Strike free.
class spell_wcme_b19e_runic_defense : public AuraScript
{
    PrepareAuraScript(spell_wcme_b19e_runic_defense);

    static constexpr uint32 AvoidMask = PROC_HIT_DODGE | PROC_HIT_PARRY;

    int32 RuneChance() const
    {
        int32 const chance = GetSpellInfo()->Effects[EFFECT_0].CalcValue();
        return WcmeB19E::HasBoneShield(GetTarget()) ? chance * 2 : chance;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        if (eventInfo.GetHitMask() & AvoidMask)
            return true;
        return (eventInfo.GetHitMask() & PROC_HIT_BLOCK) && roll_chance_i(RuneChance());
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* target = GetTarget();
        bool const avoided = eventInfo.GetHitMask() & AvoidMask;
        if (!avoided || roll_chance_i(RuneChance()))
            target->CastSpell(target, WcmeB19E::RunicDefenseRune, true);
        if (avoided)
            target->CastSpell(target, WcmeB19E::RunicDefenseDeathStrike, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b19e_runic_defense::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b19e_runic_defense::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Runic Defense's rune (288808): its own amount converts nothing; one non-Death rune (a ready one first) becomes a
// Death Rune while it lasts.
class spell_wcme_b19e_runic_defense_rune : public AuraScript
{
    PrepareAuraScript(spell_wcme_b19e_runic_defense_rune);

    void Convert(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !WcmeB19E::HasRunes(player) || !player->IsClass(CLASS_DEATH_KNIGHT, CLASS_CONTEXT_ABILITY))
            return;
        int8 pick = -1;
        for (uint8 index = 0; index < MAX_RUNES; ++index)
        {
            if (player->GetCurrentRune(index) == RUNE_DEATH)
                continue;
            if (!player->GetRuneCooldown(index))
            {
                pick = int8(index);
                break;
            }
            if (pick < 0)
                pick = int8(index);
        }
        if (pick >= 0)
            player->AddRuneByAuraEffect(uint8(pick), RUNE_DEATH, aurEff);
    }

    void Restore(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer(); player && WcmeB19E::HasRunes(player))
            player->RemoveRunesByAuraEffect(aurEff);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b19e_runic_defense_rune::Convert, EFFECT_0,
            SPELL_AURA_CONVERT_RUNE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b19e_runic_defense_rune::Restore, EFFECT_0,
            SPELL_AURA_CONVERT_RUNE, AURA_EFFECT_HANDLE_REAL);
    }
};

// Saber Slash (284511 chain): each combo point adds 12.6% of attack power and of spell power.
class spell_wcme_b19e_saber_slash : public SpellScript
{
    PrepareSpellScript(spell_wcme_b19e_saber_slash);

    void AddPower(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        uint8 const points = caster ? caster->GetComboPoints() : 0;
        if (!points)
            return;
        float const power = caster->GetTotalAttackPowerValue(BASE_ATTACK) + WcmeB19E::HighestSpellPower(caster);
        SetEffectValue(GetEffectValue() + int32(power * WcmeB19E::SaberSlashCoefficient * points));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b19e_saber_slash::AddPower, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// Saber Slash, Reborn copy (1587522): 2.5 x level on top of the base (counted from level 0, in place of the core's own
// level part), and per combo point 2 x level, 1.2% of attack power and 0.6% of spell power.
class spell_wcme_b19e_saber_slash_reborn : public SpellScript
{
    PrepareSpellScript(spell_wcme_b19e_saber_slash_reborn);

    void AddLevelAndPower(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        float const level = float(caster->GetLevel());
        float const points = float(caster->GetComboPoints());
        float const perPoint = WcmeB19E::RebornSaberSlashPointPerLevel * level +
            caster->GetTotalAttackPowerValue(BASE_ATTACK) * WcmeB19E::RebornSaberSlashAttackPower +
            WcmeB19E::HighestSpellPower(caster) * WcmeB19E::RebornSaberSlashSpellPower;
        SpellInfo const* info = GetSpellInfo();
        float const coreLevelPart = float(WcmeB19E::CoreLevelPart(caster, info, info->Effects[effIndex]));
        float const bonus = WcmeB19E::RebornSaberSlashBasePerLevel * level - coreLevelPart + points * perPoint;
        SetEffectValue(std::max(0, GetEffectValue() + int32(bonus)));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b19e_saber_slash_reborn::AddLevelAndPower, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b19e_spell_data();`n    new wcme_b19e_spell_hooks();`n" +
    "    RegisterSpellScript(spell_wcme_b19e_runic_defense);`n" +
    "    RegisterSpellScript(spell_wcme_b19e_runic_defense_rune);`n" +
    "    RegisterSpellScript(spell_wcme_b19e_saber_slash);`n    RegisterSpellScript(spell_wcme_b19e_saber_slash_reborn);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 19 group F (17 Dec 2026; priority-1 code rows). Bound in the batch's sql/enchants file.
# - Shadow Word: Helpless Death (282078; Mystic Enchant copy 1581894): each Shadow Word: Death hit that deals damage
#   (any copy, by name) puts the archive's heal absorb (282077; 1581895 for the enchant copy) on the target for the
#   damage dealt, added to what is left of an earlier one of yours. The helpers' stray kill proc and their +1 die are
#   cleared at load, so the absorb is exactly the damage. With the Epic enchant Lingering Death (81506) the Epic's own
#   heal negation (WcmeEnchantScripts) applies instead, so the two do not stack.
# - Shoulder The Burden (280215, also taught by Mystic Enchant 850086): moves half (its effect value) of the ally's
#   threat on every enemy that holds the ally on its threat list to the caster, as the Guardian class copy (572904)
#   already does.
# - Skeleton King (299140): Death Pact (every rank and the CoA copy, all on spell_dk_death_pact) no longer kills the
#   minion. In Frost Presence with Bone Shield up, Death Pact refills Bone Shield's charges and gives 299142 (+15% max
#   health), which goes when Bone Shield goes; 299142 is not saved over a relog.
# - Snatch (289342, also taught by Mystic Enchant 850207): the disarm (289344) lasts Snatch's own 4 sec, not 3 sec, as
#   the Ranger copy's contract already does for 803123.
# - Spreading Roots (283456; Mystic Enchant copy 954646): Mass Entanglement (954507) spread its roots to everyone,
#   twice (both spread chains ran with no talent). Now the talent's chain (283457) runs only with 283456, and the
#   enchant's chain (954643) only with 954646 and without 283456, so a Hero holding both spreads once.
Write-Host "Patch: ability review batch 19 group F (Helpless Death, Shoulder The Burden, Skeleton King, Snatch, Spreading Roots)"
& {
$file = 'core/src/server/scripts/Spells/spell_dk.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_dk_death_pact::CheckCast);
'@.Replace("`r`n", "`n")
$replacement = @'
    // Wildcard (patch 55): Skeleton King (299140) keeps the minion; in Frost Presence with Bone Shield up, Death Pact
    // refills the bones and grants 299142 until Bone Shield fades.
    void SkeletonKingKeepsMinion(std::list<WorldObject*>& targetList)
    {
        if (GetCaster()->HasAura(299140))
            targetList.clear();
    }

    void SkeletonKing()
    {
        Unit* caster = GetCaster();
        if (!caster->HasAura(299140) || !(caster->HasAura(48263) || caster->HasAura(1148263)))
            return;
        Aura* bones = caster->GetAura(49222);
        if (!bones)
            bones = caster->GetAura(1149222);
        if (!bones)
            return;
        bones->SetCharges(bones->CalcMaxCharges());
        caster->CastSpell(caster, 299142, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_dk_death_pact::SkeletonKingKeepsMinion, EFFECT_1,
            TARGET_UNIT_DEST_AREA_ALLY);
        AfterCast += SpellCastFn(spell_dk_death_pact::SkeletonKing);
        OnCheckCast += SpellCheckCastFn(spell_dk_death_pact::CheckCast);
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_dk.cpp has no single Death Pact Register block" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 19 group F (17 Dec 2026). Its sql/enchants file binds the spell scripts.
namespace WcmeB19F
{
static constexpr uint32 HelplessDeath = 282078;
static constexpr uint32 HelplessDeathAbsorb = 282077;
static constexpr uint32 HelplessDeathEnchant = 1581894;
static constexpr uint32 HelplessDeathEnchantAbsorb = 1581895;
static constexpr uint32 LingeringDeathEpic = 81506;
static constexpr uint32 SkeletonKingHealth = 299142;
static constexpr uint32 BoneShield = 49222;
static constexpr uint32 BoneShieldCoA = 1149222;
static constexpr uint32 Snatch = 289342;
static constexpr uint32 SnatchDisarm = 289344;
static constexpr uint32 SpreadingRoots = 283456;
static constexpr uint32 SpreadingRootsEnchant = 954646;

static uint32 HelplessDeathAbsorbOf(Unit const* caster)
{
    if (caster->HasAura(LingeringDeathEpic))
        return 0;
    if (caster->HasAura(HelplessDeath))
        return HelplessDeathAbsorb;
    if (caster->HasAura(HelplessDeathEnchant))
        return HelplessDeathEnchantAbsorb;
    return 0;
}

static bool IsShadowWordDeath(SpellInfo const* info)
{
    return (info->SpellFamilyName == SPELLFAMILY_PRIEST || info->SpellFamilyName == SPELLFAMILY_GENERIC) &&
        info->SpellName[0] && std::strcmp(info->SpellName[0], "Shadow Word: Death") == 0 &&
        info->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE);
}

static void NegateHeals(Unit* priest, Unit* target, uint32 absorb, uint32 damage)
{
    int32 amount = int32(std::min<uint32>(damage, uint32(std::numeric_limits<int32>::max() / 2)));
    if (AuraEffect const* left = target->GetAuraEffect(absorb, EFFECT_0, priest->GetGUID()))
        amount += std::max(0, left->GetAmount());
    target->RemoveAurasDueToSpell(absorb, priest->GetGUID());
    priest->CastCustomSpell(target, absorb, &amount, nullptr, nullptr, true);
}
}

class wcme_b19f_spell_data : public GlobalScript
{
public:
    wcme_b19f_spell_data() : GlobalScript("wcme_b19f_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB19F::HelplessDeathAbsorb || info->Id == WcmeB19F::HelplessDeathEnchantAbsorb)
        {
            info->ProcFlags = 0;
            info->ProcCharges = 0;
            info->Effects[EFFECT_0].DieSides = 0;
        }
        if (info->Id == WcmeB19F::SkeletonKingHealth)
            info->AttributesCu |= SPELL_ATTR0_CU_AURA_CANNOT_BE_SAVED;
        if (info->Id == WcmeB19F::SnatchDisarm)
            if (SpellInfo const* snatch = sSpellMgr->GetSpellInfo(WcmeB19F::Snatch))
                info->DurationEntry = snatch->DurationEntry;
    }
};

class wcme_b19f_spell_hooks : public AllSpellScript
{
public:
    wcme_b19f_spell_hooks() : AllSpellScript("wcme_b19f_spell_hooks", { ALLSPELLHOOK_ON_HIT_RESULT }) { }

    void OnSpellHitResult(Spell* spell, Unit* target, uint8 missInfo, uint32 damage, uint32 /*healing*/,
        bool /*critical*/) override
    {
        if (!damage || missInfo != SPELL_MISS_NONE || !spell || !target)
            return;
        Unit* caster = spell->GetCaster();
        if (!caster || caster == target || !WcmeB19F::IsShadowWordDeath(spell->GetSpellInfo()))
            return;
        if (uint32 const absorb = WcmeB19F::HelplessDeathAbsorbOf(caster))
            WcmeB19F::NegateHeals(caster, target, absorb, damage);
    }
};

class wcme_b19f_unit_hooks : public UnitScript
{
public:
    wcme_b19f_unit_hooks() : UnitScript("wcme_b19f_unit_hooks", true, { UNITHOOK_ON_AURA_REMOVE }) { }

    void OnAuraRemove(Unit* unit, AuraApplication* aurApp, AuraRemoveMode /*mode*/) override
    {
        uint32 const id = aurApp->GetBase()->GetId();
        if (id != WcmeB19F::BoneShield && id != WcmeB19F::BoneShieldCoA)
            return;
        if (!unit->HasAura(WcmeB19F::BoneShield) && !unit->HasAura(WcmeB19F::BoneShieldCoA))
            unit->RemoveAurasDueToSpell(WcmeB19F::SkeletonKingHealth);
    }
};

// Shoulder The Burden (280215): moves the effect value's percent of the ally's threat on each enemy to the caster.
class spell_wcme_b19f_shoulder_the_burden : public SpellScript
{
    PrepareSpellScript(spell_wcme_b19f_shoulder_the_burden);

    void TakeThreat(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* ally = GetHitUnit();
        if (!caster || !ally || ally == caster || !caster->IsFriendlyTo(ally))
            return;
        float const share = std::clamp(GetEffectValue(), 0, 100) / 100.0f;
        auto const threats = ally->GetThreatMgr().GetThreatenedByMeList();
        for (auto const& [guid, reference] : threats)
        {
            Unit* enemy = reference->GetOwner();
            float const moved = reference->GetThreat() * share;
            if (!enemy || !enemy->IsAlive() || moved <= 0.0f)
                continue;
            enemy->GetThreatMgr().ScaleThreat(ally, 1.0f - share);
            enemy->GetThreatMgr().AddThreat(caster, moved, GetSpellInfo(), true, true);
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b19f_shoulder_the_burden::TakeThreat, EFFECT_0,
            SPELL_EFFECT_DUMMY);
    }
};

// Mass Entanglement (954507): its spread chains run only for their own talent (283456) or enchant (954646), once.
class spell_wcme_b19f_mass_entanglement : public AuraScript
{
    PrepareAuraScript(spell_wcme_b19f_mass_entanglement);

    void EnchantSpread(AuraEffect const* /*aurEff*/)
    {
        Unit* caster = GetCaster();
        if (!caster || !caster->HasAura(WcmeB19F::SpreadingRootsEnchant) || caster->HasAura(WcmeB19F::SpreadingRoots))
            PreventDefaultAction();
    }

    void TalentSpread(AuraEffect const* /*aurEff*/)
    {
        Unit* caster = GetCaster();
        if (!caster || !caster->HasAura(WcmeB19F::SpreadingRoots))
            PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b19f_mass_entanglement::EnchantSpread, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b19f_mass_entanglement::TalentSpread, EFFECT_2,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b19f_spell_data();`n    new wcme_b19f_spell_hooks();`n" +
    "    new wcme_b19f_unit_hooks();`n    RegisterSpellScript(spell_wcme_b19f_shoulder_the_burden);`n" +
    "    RegisterSpellScript(spell_wcme_b19f_mass_entanglement);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 20 group G (17 Dec 2026; priority-1 code rows). Bound in the batch's sql/enchants rows.
# - Stormcloak (280110, Mystic Enchant 850080 teaches it) and Sunwell (280645, Mystic Enchant 850127) need no C++:
#   Stormcloak is bound to the core's aura_ascension_stormcloak, Sunwell links its periodic dispel aura (280646).
# - Temporal Shield (283386; Pain Suppression's transform 954268 from Mystic Enchant 954267; copy 1584443): counts the
#   damage taken while the shield is up; when it runs its full duration, 75% of that is healed at once. Dispelled,
#   cancelled or broken by death, it restores nothing.
# - Timeguard (280120, Mystic Enchant 850081): the next 3 direct hits that would take the ally below 35% health (its
#   effect 1) deal 40% less (its effect 2); the guard ends after the third. The class copy's extra 20%-of-health clause
#   (spell_ascension_timeguard) is not on this tooltip, so it is not used.
# - Touch of Elune (278080, Mystic Enchant 852306): one mark per caster (a new mark moves it). While it is up, each
#   Wrath, Starfire or Starsurge the caster casts at another target is cast again, free and instant, at the marked enemy
#   (alive, attackable, in the spell's range and line of sight). The +15% damage and critical strike buff (278081)
#   already comes from the mark's own effect 1.
Write-Host "Patch: ability review batch 20 group G (Temporal Shield, Timeguard, Touch of Elune)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 20 group G (17 Dec 2026). Its sql/enchants rows bind the aura scripts.
namespace WcmeB20G
{
static constexpr uint32 Timeguard = 280120;
static constexpr uint32 TimeguardCharges = 3;
static constexpr uint64 TemporalShieldRestorePct = 75;
static constexpr uint32 TouchOfElune = 278080;
static constexpr std::array<char const*, 3> TouchOfEluneSpells = { "Wrath", "Starfire", "Starsurge" };

static bool IsTouchOfEluneSpell(SpellInfo const* info)
{
    if (info->SpellFamilyName != SPELLFAMILY_DRUID || !info->SpellName[0])
        return false;
    for (char const* name : TouchOfEluneSpells)
        if (std::strcmp(info->SpellName[0], name) == 0)
            return true;
    return false;
}

static Unit* TouchOfEluneMark(Unit* caster)
{
    for (Aura* aura : caster->GetSingleCastAuras())
        if (aura->GetId() == TouchOfElune)
            return aura->GetUnitOwner();
    return nullptr;
}
}

class wcme_b20g_spell_data : public GlobalScript
{
public:
    wcme_b20g_spell_data() : GlobalScript("wcme_b20g_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB20G::Timeguard)
            info->ProcCharges = WcmeB20G::TimeguardCharges;
        if (info->Id == WcmeB20G::TouchOfElune)
            info->AttributesEx5 |= SPELL_ATTR5_LIMIT_N;
    }
};

class wcme_b20g_spell_hooks : public AllSpellScript
{
public:
    wcme_b20g_spell_hooks() : AllSpellScript("wcme_b20g_spell_hooks", { ALLSPELLHOOK_ON_CAST }) { }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info || info->SpellFamilyName != SPELLFAMILY_DRUID || spell->IsTriggered() ||
            !WcmeB20G::IsTouchOfEluneSpell(info))
            return;
        Unit* marked = WcmeB20G::TouchOfEluneMark(caster);
        if (!marked || marked == spell->m_targets.GetUnitTarget() || !marked->IsAlive() ||
            !caster->IsValidAttackTarget(marked) ||
            !caster->IsWithinDistInMap(marked, info->GetMaxRange(false, caster, spell)) ||
            !caster->IsWithinLOSInMap(marked))
            return;
        caster->CastSpell(marked, info->Id, true);
    }
};

// Temporal Shield (283386, 954268, 1584443): heals 75% of the damage taken while it was up, if it runs its full time.
class spell_wcme_b20g_temporal_shield : public AuraScript
{
    PrepareAuraScript(spell_wcme_b20g_temporal_shield);

    uint64 _taken = 0;

    void CountDamage(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        if (DamageInfo const* damage = eventInfo.GetDamageInfo())
            _taken += damage->GetDamage();
    }

    void Restore(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE || !_taken || !target->IsAlive())
            return;
        uint32 const amount = uint32(std::min<uint64>(_taken * WcmeB20G::TemporalShieldRestorePct / 100,
            uint64(std::numeric_limits<int32>::max())));
        HealInfo heal(target, target, amount, GetSpellInfo(), GetSpellInfo()->GetSchoolMask());
        target->HealBySpell(heal);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_b20g_temporal_shield::CountDamage, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b20g_temporal_shield::Restore, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Timeguard (280120): each direct hit that would leave the ally below effect 1's health percent deals effect 2's
// percent less, for 3 hits.
class spell_wcme_b20g_timeguard : public AuraScript
{
    PrepareAuraScript(spell_wcme_b20g_timeguard);

    void Unbounded(AuraEffect const* /*aurEff*/, int32& amount, bool& recalculate)
    {
        amount = -1;
        recalculate = false;
    }

    void Absorb(AuraEffect* /*aurEff*/, DamageInfo& damage, uint32& absorb)
    {
        absorb = 0;
        Unit* target = GetTarget();
        AuraEffect const* floorPct = GetEffect(EFFECT_1);
        AuraEffect const* reduction = GetEffect(EFFECT_2);
        if (!floorPct || !reduction)
            return;
        if (damage.GetDamageType() != DIRECT_DAMAGE && damage.GetDamageType() != SPELL_DIRECT_DAMAGE)
            return;
        uint64 const incoming = damage.GetDamage();
        uint64 const floorHealth = uint64(target->GetMaxHealth()) * uint64(std::clamp(floorPct->GetAmount(), 0, 100)) /
            100;
        if (!incoming || uint64(target->GetHealth()) >= incoming + floorHealth)
            return;
        absorb = uint32(std::min<uint64>(incoming * uint64(std::clamp(reduction->GetAmount(), 0, 100)) / 100,
            uint64(std::numeric_limits<int32>::max())));
        if (absorb)
            GetAura()->DropCharge();
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b20g_timeguard::Unbounded, EFFECT_0,
            SPELL_AURA_SCHOOL_ABSORB);
        OnEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_b20g_timeguard::Absorb, EFFECT_0);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b20g_spell_data();`n    new wcme_b20g_spell_hooks();`n" +
    "    RegisterSpellScript(spell_wcme_b20g_temporal_shield);`n    RegisterSpellScript(spell_wcme_b20g_timeguard);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 20 group H (17 Dec 2026; priority-1 code rows). Bound in the batch's sql/enchants file.
# - Umbral Wounds (299000; talent and Mystic Enchant 4839): in Shadowform, Deep Wounds (stock and Bronzebeard copies,
#   spell_warr_deep_wounds) puts its Shadowstrike twin (299001: no bleed mechanic, school Physical and Shadow, armor
#   ignored) on the target in place of the bleed (12721). Switching form carries the other one's remaining damage over.
# - Wraith (chains 284732, 284753, 284754, 284735-284737; 982593-982596; 1588003, 1588005-1588007): the damage the
#   direct hit actually deals (after crits, armor and absorbs; 100%, effect 1) is stored on the haunt; when the haunt
#   ends, is dispelled or its target dies, it heals the rogue for the stored amount (healing reductions apply). A hit
#   that kills heals at once. Each chain gets its tooltip's attack power and spell power share per combo point (the
#   284732 chain per point, the other two per point squared, their Shadow ticks too).
# - Wraith, Epic Mystic Enchant 982592: Ghastly Wraith (982598, put on the target by the enchant's own chance per
#   combo point) raises the rogue's Warlock Shadow damage over time and Shadow or Physical melee ability damage on
#   that target by its amount (10%).
# - Point of No Escape (53298/53299, the copies Wildcard teaches; Bronzebeard 1153298/1153299 already worked): its
#   crit bonus on targets held by your Frost Trap, Freezing Trap or Freezing Arrow now counts for these ids too, and
#   for auto attacks as well as abilities. Its Mystic Enchant (953298) gives its own tooltip's clause: your damage on
#   targets held by your Black Arrow, Counterattack, Concussive Shot, Frost Trap, Freezing Trap or Freezing Arrow is
#   raised by its amount (3%).
# - Draconic Knowledge (talent 435691-435693): while your tamed Dragonkin pet is out it puts an aspect bonus on you
#   from its Intellect (Bronze haste rating, Blue mana per 5 sec, Red crit rating, Green healing, Black attack power,
#   any other spell damage; per rank as the tooltip), through helpers 1190104-1190108 cast by the dragon (owner area
#   auras: gone when the dragon is). The dragon's check runs only while the owner has a rank. The Mystic Enchant copy
#   (1435693) keeps its own handler; both can run together.
Write-Host "Patch: ability review batch 20 group H (Umbral Wounds, Wraith, Point of No Escape, Draconic Knowledge)"
& {
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
            target->CastDelayedSpellWithPeriodicAmount(caster, SPELL_WARRIOR_DEEP_WOUNDS_RANK_PERIODIC, SPELL_AURA_PERIODIC_DAMAGE, damage, EFFECT_0);
'@.Replace("`r`n", "`n")
$replacement = @'
            // Wildcard (patch 55): Umbral Wounds (299000), in Shadowform it is Shadowstrike damage (299001), no bleed.
            // Switching form moves the other one's remaining damage over, so only one runs on the target.
            uint32 bleed = SPELL_WARRIOR_DEEP_WOUNDS_RANK_PERIODIC;
            if (uint32 const twin = SpellMgr::GetRunningScriptTwin())
                bleed = sSpellMgr->GetSpellTwinFor(bleed, twin);
            bool const umbral = caster->GetShapeshiftForm() == FORM_SHADOW && caster->HasAura(299000);
            uint32 const periodic = umbral ? 299001 : SPELL_WARRIOR_DEEP_WOUNDS_RANK_PERIODIC;
            if (AuraEffect const* other = target->GetAuraEffect(umbral ? bleed : 299001, EFFECT_0, caster->GetGUID()))
            {
                if (other->GetTotalTicks() > 0)
                    damage += other->GetOldAmount() * std::max<int32>(other->GetTotalTicks() -
                        int32(other->GetTickNumber()), 0) / other->GetTotalTicks();
                target->RemoveAurasDueToSpell(other->GetId(), caster->GetGUID());
            }
            target->CastDelayedSpellWithPeriodicAmount(caster, periodic, SPELL_AURA_PERIODIC_DAMAGE, damage, EFFECT_0);
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_warrior.cpp has no single Deep Wounds periodic cast" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: ability review batch 20 group H (17 Dec 2026). sql/enchants binds the Wraith aura script to every Wraith
// rank chain; the rest finds its spells by id.
namespace WcmeB20H
{
constexpr uint32 UmbralWounds = 299001;
constexpr uint32 WraithPhysical = 284732;
constexpr std::array<uint32, 2> WraithShadow = { 982593, 1588003 };
constexpr uint32 GhastlyWraith = 982598;

struct WraithScaling
{
    float DirectSpellPower;
    float DirectAttackPower;
    float TickSpellPower;
    float TickAttackPower;
    bool Squared;
};

constexpr WraithScaling WraithPhysicalScaling = { 0.09f, 0.057f, 0.0f, 0.0f, false };
constexpr WraithScaling WraithShadowScaling = { 0.0225f, 0.014625f, 0.0024f, 0.00156f, true };

WraithScaling const* WraithScalingOf(SpellInfo const* info)
{
    if (!info || info->SpellFamilyName != SPELLFAMILY_WARLOCK)
        return nullptr;
    uint32 const first = sSpellMgr->GetFirstSpellInChain(info->Id);
    if (first == WraithPhysical)
        return &WraithPhysicalScaling;
    if (std::find(WraithShadow.begin(), WraithShadow.end(), first) != WraithShadow.end())
        return &WraithShadowScaling;
    return nullptr;
}

float WraithSpellPower(Unit* caster, SpellInfo const* info)
{
    if (SpellSchoolMask const magic = SpellSchoolMask(info->GetSchoolMask() & SPELL_SCHOOL_MASK_MAGIC))
        return float(caster->SpellBaseDamageBonusDone(magic));
    int32 best = 0;
    for (uint8 school = SPELL_SCHOOL_HOLY; school < MAX_SPELL_SCHOOL; ++school)
        best = std::max(best, caster->SpellBaseDamageBonusDone(SpellSchoolMask(1 << school)));
    return float(best);
}

void HealRogue(Unit* rogue, SpellInfo const* info, uint32 amount)
{
    if (!rogue || !rogue->IsAlive() || !amount)
        return;
    uint32 const heal = rogue->SpellHealingBonusTaken(rogue, info, amount, HEAL);
    HealInfo healInfo(rogue, rogue, heal, info, info->GetSchoolMask());
    rogue->HealBySpell(healInfo);
}

int32 GhastlyWraithPct(Unit const* target, Unit const* attacker)
{
    if (!target || !attacker || target == attacker)
        return 0;
    AuraEffect const* ghastly = target->GetAuraEffect(GhastlyWraith, EFFECT_2, attacker->GetGUID());
    return ghastly ? std::max(0, ghastly->GetAmount()) : 0;
}
}

class wcme_b20h_spell_data : public GlobalScript
{
public:
    wcme_b20h_spell_data() : GlobalScript("wcme_b20h_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB20H::UmbralWounds)
            info->AttributesCu |= SPELL_ATTR0_CU_IGNORE_ARMOR;
        if (WcmeB20H::WraithScalingOf(info))
            for (uint8 effect : { EFFECT_0, EFFECT_2 })
                info->Effects[effect].BonusMultiplier = 0.0f;
    }
};

class wcme_b20h_wraith_scaling : public UnitScript
{
public:
    wcme_b20h_wraith_scaling() : UnitScript("wcme_b20h_wraith_scaling", true,
        { UNITHOOK_MODIFY_SPELL_EFFECT_BASE_VALUE, UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN,
          UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void ModifySpellEffectBaseValue(Unit const* caster, SpellInfo const* info, uint8 index, float& value) override
    {
        if (!caster || !caster->IsPlayer() || (index != EFFECT_0 && index != EFFECT_2))
            return;
        WcmeB20H::WraithScaling const* scaling = WcmeB20H::WraithScalingOf(info);
        if (!scaling || (index == EFFECT_0 ? !info->Effects[index].IsEffect(SPELL_EFFECT_SCHOOL_DAMAGE) :
            !info->Effects[index].IsAura(SPELL_AURA_PERIODIC_DAMAGE)))
            return;
        uint8 const points = caster->GetComboPoints();
        if (!points)
            return;
        Unit* rogue = const_cast<Unit*>(caster);
        float const factor = scaling->Squared ? float(points) * float(points) : float(points);
        float const spellPower = index == EFFECT_0 ? scaling->DirectSpellPower : scaling->TickSpellPower;
        float const attackPower = index == EFFECT_0 ? scaling->DirectAttackPower : scaling->TickAttackPower;
        value += factor * (spellPower * WcmeB20H::WraithSpellPower(rogue, info) +
            attackPower * rogue->GetTotalAttackPowerValue(BASE_ATTACK));
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !spellInfo || spellInfo->DmgClass != SPELL_DAMAGE_CLASS_MELEE ||
            !(spellInfo->GetSchoolMask() & (SPELL_SCHOOL_MASK_NORMAL | SPELL_SCHOOL_MASK_SHADOW)))
            return;
        if (int32 const pct = WcmeB20H::GhastlyWraithPct(target, attacker))
            AddPct(damage, pct);
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage,
        SpellInfo const* spellInfo) override
    {
        if (!damage || !spellInfo || spellInfo->SpellFamilyName != SPELLFAMILY_WARLOCK ||
            !(spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_SHADOW) || spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) ||
            spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH))
            return;
        if (int32 const pct = WcmeB20H::GhastlyWraithPct(target, attacker))
            AddPct(damage, pct);
    }
};

class wcme_b20h_wraith_hits : public AllSpellScript
{
public:
    wcme_b20h_wraith_hits() : AllSpellScript("wcme_b20h_wraith_hits", { ALLSPELLHOOK_ON_HIT_RESULT }) { }

    void OnSpellHitResult(Spell* spell, Unit* target, uint8 missInfo, uint32 damage, uint32 /*healing*/,
        bool /*critical*/) override
    {
        if (!spell || !target || missInfo != SPELL_MISS_NONE || !damage)
            return;
        SpellInfo const* info = spell->GetSpellInfo();
        Unit* rogue = spell->GetCaster();
        if (!rogue || !WcmeB20H::WraithScalingOf(info))
            return;
        int32 const share = int32(std::min<uint64>(uint64(damage) * uint64(std::max(0,
            info->Effects[EFFECT_1].CalcValue(rogue))) / 100, uint64(std::numeric_limits<int32>::max())));
        if (AuraEffect* haunt = target->GetAuraEffect(info->Id, EFFECT_1, rogue->GetGUID()))
            haunt->SetAmount(int32(std::min<int64>(int64(std::max(0, haunt->GetAmount())) + share,
                std::numeric_limits<int32>::max())));
        else if (!target->IsAlive())
            WcmeB20H::HealRogue(rogue, info, uint32(share));
    }
};

class spell_wcme_b20h_wraith : public AuraScript
{
    PrepareAuraScript(spell_wcme_b20h_wraith);

    bool _started = false;

    void StartEmpty(AuraEffect const* aurEff, int32& amount, bool& canBeRecalculated)
    {
        amount = _started ? aurEff->GetAmount() : 0;
        _started = true;
        canBeRecalculated = false;
    }

    void HealOnEnd(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (aurEff->GetAmount() > 0)
            WcmeB20H::HealRogue(GetCaster(), GetSpellInfo(), uint32(aurEff->GetAmount()));
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b20h_wraith::StartEmpty, EFFECT_1,
            SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b20h_wraith::HealOnEnd, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b20h_spell_data();`n    new wcme_b20h_wraith_scaling();`n" +
    "    new wcme_b20h_wraith_hits();`n    RegisterSpellScript(spell_wcme_b20h_wraith);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionWarcraftRebornConditions.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$ranks = "    constexpr std::array<uint32, 2> POINT_OF_NO_ESCAPE = { 1153298, 1153299 };`n"
$loader = "void AddAscensionWarcraftRebornConditionScripts()`n{`n"
foreach ($anchor in @($ranks, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionWarcraftRebornConditions.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: ability review batch 20 group H (17 Dec 2026). Point of No Escape on auto attacks, and its Mystic Enchant
// (953298), whose own clause is damage on targets held by the hunter's traps, Black Arrow, Counterattack or Concussive
// Shot.
namespace WcmeB20H
{
constexpr uint32 PointOfNoEscapeEnchant = 953298;
constexpr std::array<std::string_view, 6> PointOfNoEscapeEnchantHolds = { "Frost Trap Aura", "Freezing Trap Effect",
    "Freezing Arrow Effect", "Black Arrow", "Counterattack", "Concussive Shot" };

bool HeldForEnchant(Unit const* target, Unit const* hunter)
{
    for (auto const& [id, application] : target->GetAppliedAuras())
    {
        Aura const* aura = application->GetBase();
        SpellInfo const* info = aura->GetSpellInfo();
        if (aura->GetCasterGUID() == hunter->GetGUID() && info->SpellFamilyName == SPELLFAMILY_HUNTER &&
            info->SpellName[0] && std::find(PointOfNoEscapeEnchantHolds.begin(), PointOfNoEscapeEnchantHolds.end(),
            std::string_view(info->SpellName[0])) != PointOfNoEscapeEnchantHolds.end())
            return true;
    }
    return false;
}

int32 EnchantPct(Unit const* target, Unit const* attacker)
{
    if (!target || !attacker || target == attacker || !attacker->IsPlayer())
        return 0;
    AuraEffect const* enchant = attacker->GetAuraEffect(PointOfNoEscapeEnchant, EFFECT_0);
    return enchant && enchant->GetAmount() > 0 && HeldForEnchant(target, attacker) ? enchant->GetAmount() : 0;
}
}

class wcme_b20h_point_of_no_escape : public UnitScript
{
public:
    wcme_b20h_point_of_no_escape() : UnitScript("wcme_b20h_point_of_no_escape", true,
        { UNITHOOK_ON_BEFORE_ROLL_MELEE_OUTCOME_AGAINST, UNITHOOK_MODIFY_MELEE_DAMAGE,
          UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void OnBeforeRollMeleeOutcomeAgainst(Unit const* attacker, Unit const* victim, WeaponAttackType, int32&, int32&,
        int32&, int32&, int32& critChance, int32&, int32&, int32&, int32&) override
    {
        if (!attacker || !victim || attacker == victim || !attacker->IsPlayer())
            return;
        if (int32 const pct = RankAmount(attacker, POINT_OF_NO_ESCAPE, EFFECT_0);
            pct && HasOwnAura(victim, attacker, SPELLFAMILY_HUNTER, TRAP_EFFECT_FLAGS))
            critChance += pct * 100;
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        if (!damage)
            return;
        if (int32 const pct = WcmeB20H::EnchantPct(target, attacker))
            AddPct(damage, pct);
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* /*spellInfo*/) override
    {
        if (damage <= 0)
            return;
        if (int32 const pct = WcmeB20H::EnchantPct(target, attacker))
            AddPct(damage, pct);
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage,
        SpellInfo const* spellInfo) override
    {
        if (!damage || !spellInfo || spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) ||
            spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH))
            return;
        if (int32 const pct = WcmeB20H::EnchantPct(target, attacker))
            AddPct(damage, pct);
    }
};

'@
$text = $text.Replace($ranks, "    constexpr std::array<uint32, 4> POINT_OF_NO_ESCAPE = { 1153298, 1153299, 53298, 53299 };`n")
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader + "    new wcme_b20h_point_of_no_escape();`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$start = "void StartMinionBehaviour(Creature* minion, Player* owner)`n{`n"
$anchor = @'
    else if (minion->IsPet() && minion->GetCreatureTemplate()->type == CREATURE_TYPE_DRAGONKIN &&
        owner->HasAura(SPELL_DRACONIC_KNOWLEDGE))
        minion->m_Events.AddEventAtOffset(new MinionBehaviourEvent(minion, SPELL_DRACONIC_KNOWLEDGE,
            DRACONIC_KNOWLEDGE_REFRESH, DraconicKnowledge), MINION_FIRST_TICK);
}
'@.Replace("`r`n", "`n")
$replacement = @'
    else if (minion->IsPet() && minion->GetCreatureTemplate()->type == CREATURE_TYPE_DRAGONKIN)
    {
        if (owner->HasAura(SPELL_DRACONIC_KNOWLEDGE))
            minion->m_Events.AddEventAtOffset(new MinionBehaviourEvent(minion, SPELL_DRACONIC_KNOWLEDGE,
                DRACONIC_KNOWLEDGE_REFRESH, DraconicKnowledge), MINION_FIRST_TICK);
        if (WcmeB20HDraconicRank(owner) >= 0)
            minion->m_Events.AddEventAtOffset(new WcmeB20HDraconicTalentEvent(minion), MINION_FIRST_TICK);
    }
}
'@.Replace("`r`n", "`n")
foreach ($a in @($start, $anchor)) {
    if (([regex]::Matches($text, [regex]::Escape($a))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single: $($a.Split("`n")[0])" }
}
$talent = @'
// Wildcard: ability review batch 20 group H (17 Dec 2026). Draconic Knowledge, the talent (435691-435693): the tamed
// dragon puts its aspect's bonus on the owner (owner area auras 1190104-1190108, sql/enchants rows). The dragon's
// 5 sec check starts only when its owner has a rank, and stops once the owner has none.
struct WcmeB20HDraconicAspect
{
    std::string_view Prefix;
    uint32 Helper;
    SpellEffIndex Effect;
    std::array<int32, 3> Pct;
};

constexpr std::array<uint32, 3> WCME_B20H_DRACONIC_RANKS = { 435691, 435692, 435693 };
constexpr uint32 WCME_B20H_DRACONIC_SPELL_POWER = 1190107;
constexpr std::array<uint32, 5> WCME_B20H_DRACONIC_HELPERS = { 1190104, 1190105, 1190106,
    WCME_B20H_DRACONIC_SPELL_POWER, 1190108 };
constexpr std::array<WcmeB20HDraconicAspect, 6> WCME_B20H_DRACONIC_ASPECTS = { {
    { "Bronze", 1190104, EFFECT_0, { 4, 8, 12 } },
    { "Blue", 1190105, EFFECT_0, { 8, 16, 24 } },
    { "Red", 1190106, EFFECT_0, { 5, 10, 15 } },
    { "Green", WCME_B20H_DRACONIC_SPELL_POWER, EFFECT_0, { 5, 10, 15 } },
    { "Black", 1190108, EFFECT_0, { 7, 13, 20 } },
    { "", WCME_B20H_DRACONIC_SPELL_POWER, EFFECT_1, { 5, 10, 15 } } } };

WcmeB20HDraconicAspect const& WcmeB20HDraconicAspectOf(Creature const* dragon)
{
    CreatureFamilyEntry const* family = sCreatureFamilyStore.LookupEntry(dragon->GetCreatureTemplate()->family);
    std::string_view const name = family && family->Name[LOCALE_enUS] ? family->Name[LOCALE_enUS] : "";
    for (WcmeB20HDraconicAspect const& aspect : WCME_B20H_DRACONIC_ASPECTS)
        if (name.starts_with(aspect.Prefix))
            return aspect;
    return WCME_B20H_DRACONIC_ASPECTS.back();
}

int32 WcmeB20HDraconicRank(Player const* owner)
{
    for (int32 rank = int32(WCME_B20H_DRACONIC_RANKS.size()) - 1; rank >= 0; --rank)
        if (owner->HasAura(WCME_B20H_DRACONIC_RANKS[rank]))
            return rank;
    return -1;
}

void WcmeB20HDraconicStop(Creature* dragon)
{
    for (uint32 helper : WCME_B20H_DRACONIC_HELPERS)
        if (dragon->HasAura(helper))
            dragon->RemoveAurasDueToSpell(helper);
}

void WcmeB20HDraconicTalent(Creature* dragon, Player* owner, int32 rank)
{
    WcmeB20HDraconicAspect const& aspect = WcmeB20HDraconicAspectOf(dragon);
    int32 const amount = std::max(1, int32(CalculatePct(dragon->GetStat(STAT_INTELLECT), aspect.Pct[rank])));
    AuraEffect const* current = owner->GetAuraEffect(aspect.Helper, aspect.Effect, dragon->GetGUID());
    if (current && current->GetAmount() == amount)
        return;
    int32 bp0 = aspect.Effect == EFFECT_0 ? amount : 0;
    int32 bp1 = aspect.Effect == EFFECT_1 ? amount : 0;
    dragon->CastCustomSpell(dragon, aspect.Helper, &bp0,
        aspect.Helper == WCME_B20H_DRACONIC_SPELL_POWER ? &bp1 : nullptr, nullptr, true);
}

class WcmeB20HDraconicTalentEvent final : public BasicEvent
{
public:
    explicit WcmeB20HDraconicTalentEvent(Creature* dragon) : _dragon(dragon) { }

    bool Execute(uint64, uint32) override
    {
        Player* owner = _dragon->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (!owner)
            return true;
        int32 const rank = WcmeB20HDraconicRank(owner);
        if (rank < 0)
        {
            WcmeB20HDraconicStop(_dragon);
            return true;
        }
        if (_dragon->IsAlive() && owner->IsInMap(_dragon))
            WcmeB20HDraconicTalent(_dragon, owner, rank);
        _dragon->m_Events.AddEventAtOffset(new WcmeB20HDraconicTalentEvent(_dragon), DRACONIC_KNOWLEDGE_REFRESH);
        return true;
    }

private:
    Creature* _dragon;
};

'@
$text = $text.Replace($start, $talent.Replace("`r`n", "`n") + $start)
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 21 group A (17 Dec 2026; priority-1 code rows). Soul Harvest's no-stack group is in the
# batch's sql/enchants rows; everything here finds its spells by id or misc value, so it needs no binding.
# - Improved Flash Heal (talent 63504-63506, CoA copy 1163504-1163506): their crit bonus shares the class script value
#   the core reads as Renewed Hope (needs Weakened Soul on the target). For these ids it now counts when the healed
#   target is at or below 50% health. The mana cut, the capstone's Inner Focus cut (63506 -> 415011) and the Mystic
#   Enchant copy's flat crit (963504) were already live.
# - Test of Faith (talent 47558-47560): its class script value matched nothing, so neither half worked. Heals of any
#   kind (direct and over time, as the core's own Test of Faith reads them) and the Hero's own damage (spells, periodic
#   ticks and melee swings) to targets below 50% health are raised by its amount (4/8/12%). The heal-only CoA, Reborn
#   and enchant copies (1147558-1147560 and kin) keep the core's own handling.
# - Mind Melt (talent 14910, 33371): its second effect had no reader. Every damaging periodic spell effect the Hero
#   casts on another unit that can crit (magic class, not physical school, not flagged as unable to crit) gets its
#   amount (3/6%) added to its periodic crit chance, on top of whatever chance it already had; when it had none, the
#   target's resilience reduces the bonus as it would any spell crit. Bleeds, weapon and no-class DoTs are left out.
# - Insatiable Blood (talent 102220): casting Hunger for Blood (51662 or the CoA copy 1151662) takes a further second
#   (its effect 1) off the new cooldown for each of the caster's own bleed effects on the target.
Write-Host "Patch: ability review batch 21 group A (Improved Flash Heal, Test of Faith, Mind Melt, Insatiable Blood)"
& {
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$critAnchor = @'
                            case 7997: // Renewed Hope
                            case 7998:
                                if (HasAura(6788) || HasAura(sSpellMgr->GetSpellTwinFor(6788, (*i)->GetId())))
'@.Replace("`r`n", "`n")
$critReplacement = @'
                            case 7997: // Renewed Hope
                            case 7998:
                                // Wildcard (patch 55): Improved Flash Heal shares 7997; its bonus needs the target at or
                                // below 50% health.
                                if ((*i)->GetId() == 63504 || (*i)->GetId() == 63505 || (*i)->GetId() == 63506 ||
                                    (*i)->GetId() == 1163504 || (*i)->GetId() == 1163505 || (*i)->GetId() == 1163506)
                                {
                                    if (!HealthAbovePct(50))
                                        crit_chance += (*i)->GetAmount();
                                }
                                else if (HasAura(6788) || HasAura(sSpellMgr->GetSpellTwinFor(6788, (*i)->GetId())))
'@.Replace("`r`n", "`n")
$healAnchor = @'
    // done scripted mod (take it from owner)
    Unit* owner = GetOwner() ? GetOwner() : this;
    AuraEffectList const& mOverrideClassScript = owner->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS);
    for (AuraEffectList::const_iterator i = mOverrideClassScript.begin(); i != mOverrideClassScript.end(); ++i)
    {
        if (!(*i)->IsAffectedOnSpell(spellProto))
            continue;

        switch ((*i)->GetMiscValue())
        {
            case   21: // Test of Faith
'@.Replace("`r`n", "`n")
$healReplacement = @'
    // done scripted mod (take it from owner)
    Unit* owner = GetOwner() ? GetOwner() : this;
    AuraEffectList const& mOverrideClassScript = owner->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS);
    // Wildcard (patch 55): Test of Faith (47558-47560) raises every heal on targets below 50% health.
    if (victim && victim->HealthBelowPct(50))
        for (AuraEffect const* faith : mOverrideClassScript)
            if (faith->GetId() >= 47558 && faith->GetId() <= 47560)
                AddPct(DoneTotalMod, faith->GetAmount());
    for (AuraEffectList::const_iterator i = mOverrideClassScript.begin(); i != mOverrideClassScript.end(); ++i)
    {
        if (!(*i)->IsAffectedOnSpell(spellProto))
            continue;

        switch ((*i)->GetMiscValue())
        {
            case   21: // Test of Faith
'@.Replace("`r`n", "`n")
foreach ($anchor in @($critAnchor, $healAnchor)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Unit.cpp has no single: $($anchor.Split("`n")[0].Trim())" }
}
$text = $text.Replace($critAnchor, $critReplacement).Replace($healAnchor, $healReplacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
    return std::max(0.0f, critChance);
}

bool AuraEffect::IsAffectedOnSpell(SpellInfo const* spell) const
'@.Replace("`r`n", "`n")
$replacement = @'
    // Wildcard (patch 55): Mind Melt (14910, 33371) adds its amount to the caster's magic periodic damage that crits.
    if (caster && caster->IsPlayer() && target != caster && GetSpellInfo()->DmgClass == SPELL_DAMAGE_CLASS_MAGIC &&
        !GetSpellInfo()->HasAttribute(SPELL_ATTR2_CANT_CRIT) &&
        !(GetSpellInfo()->GetSchoolMask() & SPELL_SCHOOL_MASK_NORMAL) && (GetAuraType() == SPELL_AURA_PERIODIC_DAMAGE ||
        GetAuraType() == SPELL_AURA_PERIODIC_LEECH || GetAuraType() == SPELL_AURA_PERIODIC_DAMAGE_PERCENT))
    {
        float melt = 0.0f;
        for (AuraEffect const* effect : caster->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS))
            if (effect->GetMiscValue() == 14910)
                melt += effect->GetAmount();
        if (melt > 0.0f)
        {
            if (critChance <= 0.0f)
            {
                critChance = 0.0f;
                if (target)
                    Unit::ApplyResilience(target, &melt, nullptr, false, CR_CRIT_TAKEN_SPELL);
            }
            critChance += melt;
        }
    }

'@.Replace("`r`n", "`n") + $anchor
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: SpellAuraEffects.cpp has no single end of AuraEffect::CalcPeriodicCritChance" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 21 group A (17 Dec 2026): Test of Faith damage, Insatiable Blood.
namespace WcmeB21A
{
static constexpr uint32 TestOfFaithFirst = 47558;
static constexpr uint32 TestOfFaithLast = 47560;
static constexpr int32 TestOfFaithHealthPct = 50;
static constexpr uint32 InsatiableBlood = 102220;
static constexpr std::array<uint32, 2> HungerForBlood = { 51662, 1151662 };

static int32 TestOfFaithPct(Unit const* attacker, Unit const* target)
{
    if (!attacker || !target || attacker == target || !attacker->IsPlayer())
        return 0;
    int32 pct = 0;
    for (AuraEffect const* faith : attacker->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS))
        if (faith->GetId() >= TestOfFaithFirst && faith->GetId() <= TestOfFaithLast)
            pct += faith->GetAmount();
    if (pct <= 0 || !target->HealthBelowPct(TestOfFaithHealthPct))
        return 0;
    return pct;
}

static uint32 OwnBleedsOn(Unit const* target, ObjectGuid caster)
{
    uint32 bleeds = 0;
    for (auto const& [id, application] : target->GetAppliedAuras())
    {
        Aura const* aura = application->GetBase();
        if (aura->GetCasterGUID() == caster &&
            (aura->GetSpellInfo()->GetAllEffectsMechanicMask() & (1ULL << MECHANIC_BLEED)))
            ++bleeds;
    }
    return bleeds;
}
}

class wcme_b21a_unit_hooks : public UnitScript
{
public:
    wcme_b21a_unit_hooks() : UnitScript("wcme_b21a_unit_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN,
        UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK, UNITHOOK_MODIFY_MELEE_DAMAGE }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* /*spellInfo*/) override
    {
        if (damage <= 0)
            return;
        if (int32 const pct = WcmeB21A::TestOfFaithPct(attacker, target))
            damage = int32(std::min<int64>(std::numeric_limits<int32>::max(), int64(damage) * (100 + pct) / 100));
    }

    void ModifyPeriodicDamageAurasTick(Unit* target, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!damage || !spellInfo || spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) ||
            spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH))
            return;
        if (int32 const pct = WcmeB21A::TestOfFaithPct(attacker, target))
            damage = uint32(std::min<uint64>(std::numeric_limits<uint32>::max(), uint64(damage) * (100 + pct) / 100));
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        if (!damage)
            return;
        if (int32 const pct = WcmeB21A::TestOfFaithPct(attacker, target))
            damage = uint32(std::min<uint64>(std::numeric_limits<uint32>::max(), uint64(damage) * (100 + pct) / 100));
    }
};

class wcme_b21a_spell_hooks : public AllSpellScript
{
public:
    wcme_b21a_spell_hooks() : AllSpellScript("wcme_b21a_spell_hooks", { ALLSPELLHOOK_ON_CAST }) { }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info || info->SpellFamilyName != SPELLFAMILY_ROGUE ||
            std::find(WcmeB21A::HungerForBlood.begin(), WcmeB21A::HungerForBlood.end(), info->Id) ==
                WcmeB21A::HungerForBlood.end())
            return;
        Player* player = caster->ToPlayer();
        Unit* target = spell->m_targets.GetUnitTarget();
        AuraEffect const* insatiable = caster->GetAuraEffect(WcmeB21A::InsatiableBlood, EFFECT_1);
        if (!player || !target || !insatiable || insatiable->GetAmount() >= 0)
            return;
        if (uint32 const bleeds = WcmeB21A::OwnBleedsOn(target, caster->GetGUID()))
            ModifyAscensionCooldown(player, info->Id, insatiable->GetAmount() * int32(bleeds), false);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b21a_unit_hooks();`n    new wcme_b21a_spell_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 21 group B (17 Dec 2026; priority-1 code rows). Bound in the batch's sql/enchants rows.
# - Mental Quickness (Shaman talent 30812, 30813, 30814, 830815, 830816): a direct hit you deal that is physical gives
#   Magical Quickness (830822, magic damage done up by the talent rank's amount, 2-10%, 6 sec); a direct hit of any
#   other school gives Physical Quickness (840822, physical damage done, same amount). Gaining one removes the other.
#   Only the highest rank the player holds acts.
# - Soul Swap (954614; its Epic twin 2304614): casting it on a target takes a copy of your damage over time effects
#   there (the twin: only Corruption, Curse of Agony and Unstable Affliction), with their current damage per tick, crit
#   chance, stacks, remaining time and tick progress, and puts the 5 sec Exhale override (954615 / 2304615) on you.
#   Soul Swap: Exhale (954853 / 2304853) puts those copies on its target and ends the override. It fails on the target
#   the copies came from, and Soul Swap fails on a target with none of your damage over time effects (so the cooldown
#   is not spent for nothing). The copies stay on the first target.
# - Siegebreaker (954876, 955126-955129): its cone had no radius, so it hit almost nothing; it now reaches 8 yards. When
#   the main target is a player it is knocked back (954877). While a knocked-back target flies (954877, and the twins'
#   1954877 and 2304877, which already knock any target back), each enemy of the warrior it touches is hit once by the
#   matching impact spell (954902 / 1954902 / 2304902: small knockback and that copy's weapon damage). Touching means
#   the bodies come within half a yard along the ground path flown since the last check (every 50 ms while the flight
#   aura lasts, and once more when it runs out, not when it is removed early); height is ignored, and a target that
#   does not move (immune to knockback) touches nothing. The flight auras last about half a second longer than their
#   knockback's flat-ground flight (954877 / 1954877: 18 yd/s across, 7 up, 0.73 sec, now 1.25 sec; 2304877: 13 up,
#   1.35 sec, now 1.9 sec), so a drop to lower ground is still covered. The impact spells now hit the touched enemy
#   itself instead of an area of no size, at up to 100 yards from the warrior (954902 / 1954902 had melee range, so a
#   touched enemy beyond the warrior's reach took nothing). Each enemy is hit at most once per flight.
Write-Host "Patch: ability review batch 21 group B (Mental Quickness, Soul Swap, Siegebreaker)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 21 group B (17 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB21B
{
constexpr std::array<uint32, 5> MentalQuicknessRanks = { 30812, 30813, 30814, 830815, 830816 };
constexpr uint32 MagicalQuickness = 830822;
constexpr uint32 PhysicalQuickness = 840822;

struct SoulSwapForm
{
    uint32 Swap;
    uint32 Exhale;
    uint32 ExhaleOverride;
    bool NamedDotsOnly;
};

constexpr std::array<SoulSwapForm, 2> SoulSwapForms = { {
    { 954614, 954853, 954615, false },
    { 2304614, 2304853, 2304615, true } } };
constexpr std::array<char const*, 3> SoulSwapNamedDots = { "Corruption", "Curse of Agony", "Unstable Affliction" };
constexpr char const* SoulSwapKey = "WcmeB21BSoulSwap";
constexpr uint32 FamilyCountingTicksFromRemaining = 35;

struct CopiedEffect
{
    int32 Amount = 0;
    float CritChance = 0.0f;
    float PctMods = 1.0f;
    int32 PeriodicTimer = 0;
};

struct CopiedDot
{
    uint32 SpellId = 0;
    uint8 EffectMask = 0;
    uint8 Stacks = 1;
    int32 MaxDuration = 0;
    int32 Duration = 0;
    std::array<CopiedEffect, MAX_SPELL_EFFECTS> Effects;
};

struct SoulSwapCopy : DataMap::Base
{
    ObjectGuid Source;
    std::vector<CopiedDot> Dots;
};

struct SiegebreakerFlight
{
    uint32 Flight;
    uint32 Impact;
    uint32 FlightDurationIndex;
};

constexpr std::array<uint32, 5> SiegebreakerRanks = { 954876, 955126, 955127, 955128, 955129 };
constexpr uint32 SiegebreakerKnockback = 954877;
constexpr std::array<SiegebreakerFlight, 3> SiegebreakerFlights = { {
    { 954877, 954902, 568 }, { 1954877, 1954902, 568 }, { 2304877, 2304902, 489 } } };
constexpr uint32 SiegebreakerImpactRangeIndex = 6;
constexpr float SiegebreakerTouchYards = 0.5f;
constexpr float SiegebreakerMinStepYards = 0.1f;

SoulSwapForm const* SoulSwapFormOf(uint32 spellId)
{
    for (SoulSwapForm const& form : SoulSwapForms)
        if (form.Swap == spellId || form.Exhale == spellId)
            return &form;
    return nullptr;
}

bool IsDamageOverTime(Aura const* aura)
{
    SpellInfo const* info = aura->GetSpellInfo();
    if (aura->IsPassive() || aura->GetType() != UNIT_AURA_TYPE || aura->GetDuration() <= 0 || info->IsChanneled())
        return false;
    for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
        if (AuraEffect const* effect = aura->GetEffect(i))
            switch (effect->GetAuraType())
            {
                case SPELL_AURA_PERIODIC_DAMAGE:
                case SPELL_AURA_PERIODIC_DAMAGE_PERCENT:
                case SPELL_AURA_PERIODIC_LEECH:
                    return true;
                default:
                    break;
            }
    return false;
}

bool IsSwappable(Aura const* aura, SoulSwapForm const& form)
{
    if (!IsDamageOverTime(aura))
        return false;
    if (!form.NamedDotsOnly)
        return true;
    char const* name = aura->GetSpellInfo()->SpellName[0];
    return name && std::any_of(SoulSwapNamedDots.begin(), SoulSwapNamedDots.end(),
        [name](char const* dot) { return std::strcmp(name, dot) == 0; });
}

std::vector<Aura const*> SwappableDots(Unit const* caster, Unit const* target, SoulSwapForm const& form)
{
    std::vector<Aura const*> dots;
    for (auto const& [id, application] : target->GetAppliedAuras())
        if (Aura const* aura = application->GetBase(); aura->GetCasterGUID() == caster->GetGUID() &&
            IsSwappable(aura, form))
            dots.push_back(aura);
    return dots;
}

CopiedDot Snapshot(Aura const* aura)
{
    CopiedDot dot;
    dot.SpellId = aura->GetId();
    dot.EffectMask = aura->GetEffectMask();
    dot.Stacks = aura->GetStackAmount();
    dot.MaxDuration = aura->GetMaxDuration();
    dot.Duration = aura->GetDuration();
    for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
        if (AuraEffect const* effect = aura->GetEffect(i))
            dot.Effects[i] = { effect->GetAmount(), effect->GetCritChance(), effect->GetPctMods(),
                effect->GetPeriodicTimer() };
    return dot;
}

void RestoreTickProgress(Unit* caster, Aura* copy, AuraEffect* effect, CopiedDot const& dot)
{
    bool const countsFromRemaining = copy->GetSpellInfo()->SpellFamilyName == FamilyCountingTicksFromRemaining;
    copy->SetDuration(countsFromRemaining ? dot.Duration : dot.MaxDuration - dot.Duration);
    effect->CalculatePeriodic(caster, false, true);
    effect->SetPeriodicTimer(dot.Effects[effect->GetEffIndex()].PeriodicTimer);
}

void Restore(Unit* caster, Unit* target, CopiedDot const& dot)
{
    Aura* copy = caster->AddAura(dot.SpellId, target);
    if (!copy)
        return;
    if (dot.Stacks > 1)
        copy->SetStackAmount(dot.Stacks);
    copy->SetMaxDuration(dot.MaxDuration);
    for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
    {
        AuraEffect* effect = copy->GetEffect(i);
        if (!effect || !(dot.EffectMask & (1 << i)))
            continue;
        effect->ChangeAmount(dot.Effects[i].Amount);
        effect->SetCanBeRecalculated(false);
        effect->SetCritChance(dot.Effects[i].CritChance);
        effect->SetPctMods(dot.Effects[i].PctMods);
        if (effect->IsPeriodic())
            RestoreTickProgress(caster, copy, effect, dot);
    }
    copy->SetDuration(dot.Duration);
}

float DistanceToPath(Position const& point, Position const& from, Position const& to)
{
    float const dx = to.GetPositionX() - from.GetPositionX();
    float const dy = to.GetPositionY() - from.GetPositionY();
    float const lengthSq = dx * dx + dy * dy;
    float const along = lengthSq > 0.0f ? std::clamp(((point.GetPositionX() - from.GetPositionX()) * dx +
        (point.GetPositionY() - from.GetPositionY()) * dy) / lengthSq, 0.0f, 1.0f) : 0.0f;
    return std::hypot(point.GetPositionX() - (from.GetPositionX() + along * dx),
        point.GetPositionY() - (from.GetPositionY() + along * dy));
}

uint32 SiegebreakerImpactOf(uint32 flight)
{
    for (SiegebreakerFlight const& form : SiegebreakerFlights)
        if (form.Flight == flight)
            return form.Impact;
    return 0;
}
}

class wcme_b21b_spell_data : public GlobalScript
{
public:
    wcme_b21b_spell_data() : GlobalScript("wcme_b21b_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (std::find(WcmeB21B::SiegebreakerRanks.begin(), WcmeB21B::SiegebreakerRanks.end(), info->Id) !=
            WcmeB21B::SiegebreakerRanks.end())
            info->Effects[EFFECT_0].RadiusEntry = sSpellRadiusStore.LookupEntry(EFFECT_RADIUS_8_YARDS);
        for (WcmeB21B::SiegebreakerFlight const& form : WcmeB21B::SiegebreakerFlights)
        {
            if (info->Id == form.Flight)
                info->DurationEntry = sSpellDurationStore.LookupEntry(form.FlightDurationIndex);
            if (info->Id != form.Impact)
                continue;
            info->RangeEntry = sSpellRangeStore.LookupEntry(WcmeB21B::SiegebreakerImpactRangeIndex);
            for (SpellEffectInfo& effect : info->Effects)
                    if (effect.Effect)
                {
                    effect.TargetA = SpellImplicitTargetInfo(TARGET_UNIT_TARGET_ENEMY);
                    effect.TargetB = SpellImplicitTargetInfo(0);
                    effect.RadiusEntry = nullptr;
                }
        }
    }
};

class spell_wcme_b21b_mental_quickness : public AuraScript
{
    PrepareAuraScript(spell_wcme_b21b_mental_quickness);

    bool IsHighestRank() const
    {
        auto const own = std::find(WcmeB21B::MentalQuicknessRanks.begin(), WcmeB21B::MentalQuicknessRanks.end(),
            GetId());
        if (own == WcmeB21B::MentalQuicknessRanks.end())
            return false;
        Unit const* owner = GetTarget();
        return std::none_of(own + 1, WcmeB21B::MentalQuicknessRanks.end(),
            [owner](uint32 rank) { return owner->GetAuraApplication(rank) != nullptr; });
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        if (!damage || damage->GetDamageType() == DOT || !(damage->GetDamage() + damage->GetAbsorb()))
            return false;
        return IsHighestRank();
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        bool const physical = eventInfo.GetDamageInfo()->GetSchoolMask() & SPELL_SCHOOL_MASK_NORMAL;
        uint32 const bonus = physical ? WcmeB21B::MagicalQuickness : WcmeB21B::PhysicalQuickness;
        owner->RemoveAurasDueToSpell(physical ? WcmeB21B::PhysicalQuickness : WcmeB21B::MagicalQuickness);
        int32 amount = aurEff->GetAmount();
        owner->CastCustomSpell(owner, bonus, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b21b_mental_quickness::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b21b_mental_quickness::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

class spell_wcme_b21b_soul_swap : public SpellScript
{
    PrepareSpellScript(spell_wcme_b21b_soul_swap);

    SpellCastResult CheckTarget()
    {
        WcmeB21B::SoulSwapForm const* form = WcmeB21B::SoulSwapFormOf(GetSpellInfo()->Id);
        Unit const* target = GetExplTargetUnit();
        if (!form || !target || WcmeB21B::SwappableDots(GetCaster(), target, *form).empty())
            return SPELL_FAILED_BAD_TARGETS;
        return SPELL_CAST_OK;
    }

    void Inhale(SpellEffIndex /*effIndex*/)
    {
        WcmeB21B::SoulSwapForm const* form = WcmeB21B::SoulSwapFormOf(GetSpellInfo()->Id);
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!form || !target)
            return;
        WcmeB21B::SoulSwapCopy* copy = caster->CustomData.GetDefault<WcmeB21B::SoulSwapCopy>(WcmeB21B::SoulSwapKey);
        copy->Source = target->GetGUID();
        copy->Dots.clear();
        for (Aura const* dot : WcmeB21B::SwappableDots(caster, target, *form))
            copy->Dots.push_back(WcmeB21B::Snapshot(dot));
        if (!copy->Dots.empty())
            caster->CastSpell(caster, form->ExhaleOverride, true);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_b21b_soul_swap::CheckTarget);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b21b_soul_swap::Inhale, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

class spell_wcme_b21b_soul_swap_exhale : public SpellScript
{
    PrepareSpellScript(spell_wcme_b21b_soul_swap_exhale);

    SpellCastResult CheckTarget()
    {
        WcmeB21B::SoulSwapForm const* form = WcmeB21B::SoulSwapFormOf(GetSpellInfo()->Id);
        Unit* caster = GetCaster();
        WcmeB21B::SoulSwapCopy const* copy = caster->CustomData.Get<WcmeB21B::SoulSwapCopy>(WcmeB21B::SoulSwapKey);
        if (!form || !copy || copy->Dots.empty() || !caster->HasAura(form->ExhaleOverride))
            return SPELL_FAILED_NOT_READY;
        Unit const* target = GetExplTargetUnit();
        if (!target || target->GetGUID() == copy->Source)
            return SPELL_FAILED_BAD_TARGETS;
        return SPELL_CAST_OK;
    }

    void Exhale(SpellEffIndex /*effIndex*/)
    {
        WcmeB21B::SoulSwapForm const* form = WcmeB21B::SoulSwapFormOf(GetSpellInfo()->Id);
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        WcmeB21B::SoulSwapCopy* copy = caster->CustomData.Get<WcmeB21B::SoulSwapCopy>(WcmeB21B::SoulSwapKey);
        if (!form || !copy || !target || target->GetGUID() == copy->Source)
            return;
        std::vector<WcmeB21B::CopiedDot> const dots = std::move(copy->Dots);
        caster->CustomData.Erase(WcmeB21B::SoulSwapKey);
        caster->RemoveAurasDueToSpell(form->ExhaleOverride);
        for (WcmeB21B::CopiedDot const& dot : dots)
            WcmeB21B::Restore(caster, target, dot);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_b21b_soul_swap_exhale::CheckTarget);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b21b_soul_swap_exhale::Exhale, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

class spell_wcme_b21b_siegebreaker : public SpellScript
{
    PrepareSpellScript(spell_wcme_b21b_siegebreaker);

    void KnockBackPlayer(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit(); target && target->IsPlayer() && target->IsAlive())
            GetCaster()->CastSpell(target, WcmeB21B::SiegebreakerKnockback, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b21b_siegebreaker::KnockBackPlayer, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

class spell_wcme_b21b_siegebreaker_flight : public AuraScript
{
    PrepareAuraScript(spell_wcme_b21b_siegebreaker_flight);

    Position _last;
    GuidSet _struck;

    void Launch(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _last = GetTarget()->GetPosition();
    }

    void Collide(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Sweep();
    }

    void Land(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_EXPIRE)
            Sweep();
    }

    void Sweep()
    {
        Unit* caster = GetCaster();
        Unit* flier = GetTarget();
        Position const from = _last;
        Position const to = flier->GetPosition();
        _last = to;
        uint32 const impact = WcmeB21B::SiegebreakerImpactOf(GetId());
        float const travelled = from.GetExactDist2d(&to);
        if (!caster || !impact || travelled < WcmeB21B::SiegebreakerMinStepYards || !flier->IsAlive() ||
            !caster->IsInMap(flier))
            return;
        float const flierRadius = flier->GetFloatValue(UNIT_FIELD_BOUNDINGRADIUS);
        float const searchYards = travelled + WcmeB21B::SiegebreakerTouchYards;
        std::list<Unit*> nearby;
        Acore::AnyUnfriendlyUnitInObjectRangeCheck check(flier, caster, searchYards);
        Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(flier, nearby, check);
        Cell::VisitObjects(flier, searcher, searchYards);
        for (Unit* unit : nearby)
        {
            if (unit == flier || unit == caster || _struck.count(unit->GetGUID()) ||
                !caster->IsValidAttackTarget(unit) || unit->GetAuraApplication(impact, caster->GetGUID()))
                continue;
            float const contact = flierRadius + unit->GetFloatValue(UNIT_FIELD_BOUNDINGRADIUS) +
                WcmeB21B::SiegebreakerTouchYards;
            if (WcmeB21B::DistanceToPath(unit->GetPosition(), from, to) > contact)
                continue;
            _struck.insert(unit->GetGUID());
            caster->CastSpell(unit, impact, true);
        }
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b21b_siegebreaker_flight::Launch, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b21b_siegebreaker_flight::Collide, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b21b_siegebreaker_flight::Land, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b21b_spell_data();`n" +
    "    RegisterSpellScript(spell_wcme_b21b_mental_quickness);`n" +
    "    RegisterSpellScript(spell_wcme_b21b_soul_swap);`n" +
    "    RegisterSpellScript(spell_wcme_b21b_soul_swap_exhale);`n" +
    "    RegisterSpellScript(spell_wcme_b21b_siegebreaker);`n" +
    "    RegisterSpellScript(spell_wcme_b21b_siegebreaker_flight);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 22 group C (17 Dec 2026). Bound in the batch's sql/enchants rows (review batch 22 group C).
# - Warbringer (talent 57499, rank 2 857499): charging with rank 1 now removes your movement slowing effects half the
#   time (50%); rank 2, the Bronzebeard copy 1157499 (Intervene) and any other holder of the effect still always do.
#   Only a real cast (the spell being prepared) rolls or frees you: can-cast probes from bots and rotation assist
#   neither re-roll nor remove slows.
# - Demolisher (talent 273786, also its Mystic Enchant 1692906): Mortal Strike already put Demolish (273795) on the
#   target. Now each of your melee critical strikes (auto attacks and melee abilities) on a target with your Demolish
#   adds a stack and refreshes it; once it is at its 6 stacks, your next melee critical strike on it spends them. If you
#   also have the Legendary Demolisher (977864), its own script runs Demolish instead and this one stays out.
# - Ready to Demolish! (talent 273801, also its Mystic Enchant 1692664): spending a full Demolish (above) gives you the
#   Ready to Demolish! buff (273796) and its two hidden helpers for its 10 sec. Your next Expose Armor gets Demolishing
#   Strikes (273802: 20% armor penetration for 15 sec, the buff's own proc); your next Counterattack hits 4 more targets
#   (the helper's jump bonus is one higher, because the first target counts) and ignores all armor on each of them; your
#   next Mongoose Bite has no cooldown, always crits and deals 125% more damage to creatures not controlled by players.
#   Using any one of the three ends the other two. The helpers lose their own proc flags so that their single charge is
#   spent when the whole ability has finished, not after its first target; Demolishing Strikes' own removal of the
#   Mongoose helper is dropped (the shared ending does it).
# - Master of Ghouls (52143; its copy 1152143): a Hero's ghoul pet (52150) now comes back after a mount, a flight, a
#   vehicle or a teleport that put it away, as a death knight's does; before, Player::CanResummonPet only let a death
#   knight or a Hero who knew spell 52150 have it back.
Write-Host "Patch: ability review batch 22 group C (Warbringer, Demolisher, Ready to Demolish!, Master of Ghouls)"
& {
$file = 'core/src/server/game/Spells/Spell.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
                        if (strict && m_caster->IsScriptOverriden(m_spellInfo, 6953))
                            m_caster->RemoveMovementImpairingAuras(true);
'@.Replace("`r`n", "`n")
$replacement = @'
                        // Wildcard (patch 55): Warbringer rank 1 (57499) frees you half the time, once per real cast.
                        if (strict && m_spellState == SPELL_STATE_PREPARING)
                        {
                            bool always = false;
                            bool half = false;
                            Unit::AuraEffectList const& overrides =
                                m_caster->GetAuraEffectsByType(SPELL_AURA_OVERRIDE_CLASS_SCRIPTS);
                            for (AuraEffect const* rank : overrides)
                                if (rank->GetMiscValue() == 6953 && rank->IsAffectedOnSpell(m_spellInfo))
                                    (rank->GetId() == 57499 ? half : always) = true;
                            if (always || (half && roll_chance_i(50)))
                                m_caster->RemoveMovementImpairingAuras(true);
                        }
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Spell.cpp has no single Warbringer slow removal" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Entities/Player/Player.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
bool Player::CanResummonPet(uint32 spellid)
{
'@.Replace("`r`n", "`n")
$replacement = @'
bool Player::CanResummonPet(uint32 spellid)
{
    // Wildcard (patch 55): a Hero's Master of Ghouls ghoul comes back after a mount or teleport, as a death knight's.
    if (getClass() == CLASS_HERO && spellid == 52150)
        return CanSeeDKPet();

'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Player.cpp has no single CanResummonPet" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 22 group C (17 Dec 2026). Its sql/enchants rows bind the aura scripts.
namespace WcmeB22C
{
static constexpr uint32 Demolish = 273795;
static constexpr uint32 LegendaryDemolisher = 977864;
static constexpr uint32 ReadyToDemolish = 273801;
static constexpr uint32 ReadyBuff = 273796;
static constexpr uint32 ExposeArmorStrikes = 273802;
static constexpr uint32 CounterattackHelper = 273803;
static constexpr uint32 MongooseHelper = 954095;
static constexpr int32 CounterattackJumps = 5;
static constexpr int32 MongooseMonsterPct = 125;
static constexpr std::array<uint32, 3> ReadyState = { CounterattackHelper, MongooseHelper, ReadyBuff };

static void GrantReady(Unit* owner)
{
    if (!owner->HasAura(ReadyToDemolish))
        return;
    for (uint32 id : ReadyState)
        owner->CastSpell(owner, id, true);
}
}

class wcme_b22c_spell_data : public GlobalScript
{
public:
    wcme_b22c_spell_data() : GlobalScript("wcme_b22c_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB22C::CounterattackHelper)
            info->Effects[EFFECT_0].BasePoints = WcmeB22C::CounterattackJumps - 1;
        if (info->Id == WcmeB22C::CounterattackHelper || info->Id == WcmeB22C::MongooseHelper)
            info->ProcFlags = 0;
        if (info->Id == WcmeB22C::ExposeArmorStrikes)
            info->Effects[EFFECT_2].Effect = SpellEffects(0);
    }
};

class wcme_b22c_mongoose_damage : public UnitScript
{
public:
    wcme_b22c_mongoose_damage() : UnitScript("wcme_b22c_mongoose_damage", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !target || !attacker || !spellInfo || !attacker->IsPlayer() ||
            target->IsCharmedOwnedByPlayerOrPlayer())
            return;
        AuraEffect const* helper = attacker->GetAuraEffect(WcmeB22C::MongooseHelper, EFFECT_2);
        if (helper && helper->IsAffectedOnSpell(spellInfo))
            AddPct(damage, WcmeB22C::MongooseMonsterPct);
    }
};

// Demolisher (273786): melee critical strikes stack your Demolish; at full stacks the next one spends it.
class spell_wcme_b22c_demolisher : public AuraScript
{
    PrepareAuraScript(spell_wcme_b22c_demolisher);

    void StackDemolish(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        if (owner->HasAura(WcmeB22C::LegendaryDemolisher) || !(eventInfo.GetHitMask() & PROC_HIT_CRITICAL) ||
            (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST) ||
            !(eventInfo.GetTypeMask() & (PROC_FLAG_DONE_MELEE_AUTO_ATTACK | PROC_FLAG_DONE_SPELL_MELEE_DMG_CLASS)))
            return;
        Unit* target = eventInfo.GetActionTarget();
        if (!target || target == owner)
            return;
        Aura* demolish = target->GetAura(WcmeB22C::Demolish, owner->GetGUID());
        if (!demolish)
            return;
        if (demolish->GetStackAmount() >= demolish->GetSpellInfo()->StackAmount)
        {
            demolish->Remove();
            WcmeB22C::GrantReady(owner);
            return;
        }
        demolish->ModStackAmount(1);
    }

    void Register() override
    {
        OnProc += AuraProcFn(spell_wcme_b22c_demolisher::StackDemolish);
    }
};

// Ready to Demolish! (273796, 273803, 954095): one empowered ability; spending or losing one part ends the others.
class spell_wcme_b22c_ready_to_demolish : public AuraScript
{
    PrepareAuraScript(spell_wcme_b22c_ready_to_demolish);

    void EndTogether(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        for (uint32 id : WcmeB22C::ReadyState)
            if (id != GetId())
                target->RemoveAurasDueToSpell(id);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b22c_ready_to_demolish::EndTogether, EFFECT_0,
            SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b22c_spell_data();`n    new wcme_b22c_mongoose_damage();`n" +
    "    RegisterSpellScript(spell_wcme_b22c_demolisher);`n" +
    "    RegisterSpellScript(spell_wcme_b22c_ready_to_demolish);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 22 group D (17 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Feral Aggression (talent 16858-16860): its second effect, attack power equal to 50/100/150% of the character's
#   level in Cat, Bear and Dire Bear Form, had no code. The attack power update now adds it (top rank held only) and
#   the talent refreshes attack power when its aura comes or goes (the aura itself only exists in those forms).
# - Survival Instincts (61336, and the copies 1161336 and 1511336): casting it is limited to Cat, Bear and Dire Bear
#   Form (the core's own check also let Ghost Wolf and the Venomancer forms through). Tripling Nurturing Instinct needs
#   no code: SpellAffect.dbc already points 61336's +200% at 47179/47180, and the core recalculates them as Survival
#   Instincts starts and ends (the batch's sql/enchants rows add the Reborn helpers 1147179/1147180).
# - Nurturing Instinct itself stays Cat Form only, as its talent tooltip says (only the unused helper text names
#   Bear), so Survival Instincts triples it in Cat Form.
# - Typhoon, Mystic Companion and Adumbral Companion need nothing here (see the batch report).
Write-Host "Patch: ability review batch 22 group D (Feral Aggression, Survival Instincts)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 22 group D (17 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB22D
{
static constexpr std::array<uint32, 3> FeralAggression = { 16858, 16859, 16860 };

static bool InCatOrBearForm(Unit const* unit)
{
    ShapeshiftForm const form = unit->GetShapeshiftForm();
    return form == FORM_CAT || form == FORM_BEAR || form == FORM_DIREBEAR;
}

static float FeralAggressionAttackPower(Player const* player, float level)
{
    if (!InCatOrBearForm(player))
        return 0.0f;
    int32 levelPct = 0;
    for (uint32 id : FeralAggression)
        if (AuraEffect const* rank = player->GetAuraEffect(id, EFFECT_1))
            levelPct = std::max(levelPct, rank->GetAmount());
    return level * float(levelPct) / 100.0f;
}
}

class wcme_b22d_feral_aggression : public PlayerScript
{
public:
    wcme_b22d_feral_aggression() : PlayerScript("wcme_b22d_feral_aggression",
        { PLAYERHOOK_ON_AFTER_UPDATE_ATTACK_POWER_AND_DAMAGE }) { }

    void OnPlayerAfterUpdateAttackPowerAndDamage(Player* player, float& level, float& /*baseAttPower*/,
        float& attPowerMod, float& /*attPowerMultiplier*/, bool ranged) override
    {
        if (player && !ranged)
            attPowerMod += WcmeB22D::FeralAggressionAttackPower(player, level);
    }
};

// Feral Aggression (16858-16860): attack power is worked out again when the talent's aura comes or goes.
class spell_wcme_b22d_feral_aggression : public AuraScript
{
    PrepareAuraScript(spell_wcme_b22d_feral_aggression);

    void Refresh(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            player->UpdateAttackPowerAndDamage();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b22d_feral_aggression::Refresh, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b22d_feral_aggression::Refresh, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Survival Instincts (61336, 1161336, 1511336): Cat, Bear or Dire Bear Form only.
class spell_wcme_b22d_survival_instincts : public SpellScript
{
    PrepareSpellScript(spell_wcme_b22d_survival_instincts);

    SpellCastResult CheckForm()
    {
        return WcmeB22D::InCatOrBearForm(GetCaster()) ? SPELL_CAST_OK : SPELL_FAILED_ONLY_SHAPESHIFT;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_b22d_survival_instincts::CheckForm);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b22d_feral_aggression();`n" +
    "    RegisterSpellScript(spell_wcme_b22d_feral_aggression);`n" +
    "    RegisterSpellScript(spell_wcme_b22d_survival_instincts);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 23 group A (17 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - The twelve Wildcard finisher copies of Eviscerate (Arcane, Ghostly, Holy, Blazing, Freezing and Shocking Finish,
#   904840-904951) and of Rupture (Aether, Shadow, Dawn, Cinder, Glacial and Lightning Rupture, 904960-904988 and
#   907000-907068) now get the (attack power + spell power) x combo points squared part of their damage, the same
#   contract stock Eviscerate and Rupture carry (0.02 per hit, 0.0039 per tick). They had the stock attack-power-only
#   fallback (finishes) or nothing at all (ruptures). The rupture chains also need spell_rog_rupture, which the
#   batch's sql/enchants rows bind.
# - Agile Coordination's pet buff (275091) gives the pet attack power equal to 15% of the owner's Agility; the aura had
#   a flat 1.
Write-Host "Patch: ability review batch 23 group A (Wildcard finisher copies, Agile Coordination)"
& {
$file = 'core/src/server/coa/AscensionHeroRogue.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$finishAnchor = "    if (IsAnyOf(EVISCERATE_RANKS, id) || IsAnyOf(ENVENOM_RANKS, id))`n"
$ruptureAnchor = "    else if (IsAnyOf(RUPTURE_RANKS, id))`n"
$contractAnchor = "void ApplyAscensionHeroRogueContracts(SpellInfo* spellInfo)`n"
$register = "    RegisterSpellScript(spell_ascension_roll_the_bones);`n"
foreach ($anchor in @($finishAnchor, $ruptureAnchor, $contractAnchor, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionHeroRogue.cpp has no single: $($anchor.Split("`n")[0])" }
}
$helpers = @'
// Wildcard (patch 55): ability review batch 23 group A (17 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB23A
{
static constexpr uint32 FinishFirst = 904840;
static constexpr uint32 FinishChains = 6;
static constexpr uint32 FinishRanks = 12;
static constexpr std::array<uint32, 6> RuptureFirsts = { 904960, 904980, 907000, 907020, 907040, 907060 };
static constexpr uint32 RuptureRanks = 9;
static constexpr uint32 AgileCoordinationBuff = 275091;
static constexpr float AgileCoordinationAgilityPct = 0.15f;

static bool IsFinishRank(uint32 id)
{
    if (id < FinishFirst || id >= FinishFirst + FinishChains * 20)
        return false;
    return (id - FinishFirst) % 20 < FinishRanks;
}

static bool IsRuptureRank(uint32 id)
{
    for (uint32 first : RuptureFirsts)
        if (id >= first && id < first + RuptureRanks)
            return true;
    return false;
}
}

// Agile Coordination (275091 on the pet): attack power equal to 15% of the owner's Agility.
class spell_wcme_b23a_agile_coordination : public AuraScript
{
    PrepareAuraScript(spell_wcme_b23a_agile_coordination);

    void CalcAttackPower(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        if (Unit* caster = GetCaster())
            amount = int32(caster->GetStat(STAT_AGILITY) * WcmeB23A::AgileCoordinationAgilityPct);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b23a_agile_coordination::CalcAttackPower, EFFECT_0,
            SPELL_AURA_ASCENSION_MOD_ATTACK_POWER_FLAT);
    }
};

'@
$text = $text.Replace($contractAnchor, $helpers.Replace("`r`n", "`n") + $contractAnchor)
$text = $text.Replace($finishAnchor,
    "    if (IsAnyOf(EVISCERATE_RANKS, id) || IsAnyOf(ENVENOM_RANKS, id) || WcmeB23A::IsFinishRank(id))`n")
$text = $text.Replace($ruptureAnchor, "    else if (IsAnyOf(RUPTURE_RANKS, id) || WcmeB23A::IsRuptureRank(id))`n")
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b23a_agile_coordination);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 24 group A (17 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Light Lash (907120), Lightning Lash (907870), Mana Lash (907080) and Void Lash (907100), Lava Lash copies taught by
#   the pool and by Mystic Enchants 852071, 852009, 852069 and 852070: their second effect, more damage when the
#   off-hand weapon carries Windfury, had no code (only Lava Lash 60103/1160103 had a script, and it tests
#   Flametongue on any weapon). New script spell_wcme_b24a_windfury_lash adds that effect's percent when the off-hand
#   weapon's temporary enchant casts a Shaman spell with the Windfury flag (stock and CoA Windfury Weapon ranks).
# - Ice Lash (273561, also taught by Mystic Enchant 852220): the same, for Frostbrand. spell_wcme_b24a_frostbrand_lash
#   checks the off-hand's temporary enchant for a Frostbrand Weapon passive (stock ranks) or a Frostbrand Attack
#   (the CoA ranks are on-hit enchants with no aura, so an aura check would miss them).
# - Rime Lash (907862) needs nothing here: patch C3's spell_wcme_rime_lash already tests Windfury on the off-hand.
# - Ice Shock (274680-274696, also taught by Mystic Enchant 852239): a finisher whose base damage per combo point
#   already works, but its spell power and attack power parts per combo point had no coefficient anywhere (data 0,
#   no spell_bonus_data, and the core's combo-point power contract only runs for rogue-family spells).
#   spell_wcme_b24a_ice_shock adds 0.08 of Frost spell power plus 0.06 of melee attack power per combo point to the
#   damage effect's base value, so Frost Shock modifiers, crits and the target's mitigation apply as usual. Its
#   debuff's hover text about Frost damage every 3 sec is left over from the older Ice Shock design (274675, which
#   has that periodic effect); these ranks have no periodic effect and their main text promises none, so none is added.
Write-Host "Patch: ability review batch 24 group A (Windfury and Frostbrand Lash copies, Ice Shock)"
& {
$file = 'core/src/server/scripts/Spells/spell_shaman.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$classAnchor = "class spell_sha_lava_lash : public SpellScript`n"
$register = "    RegisterSpellScript(spell_sha_lava_lash);`n"
foreach ($anchor in @($classAnchor, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: spell_shaman.cpp has no single: $($anchor.Split("`n")[0])" }
}
$classes = @'
// Wildcard (patch 55): ability review batch 24 group A (17 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB24A
{
static flag96 const WindfuryImbue(0, 0, 0x100);
static flag96 const FrostbrandImbue(0x1000000, 0, 0x400000);
static constexpr float IceShockSpellPowerPerPoint = 0.08f;
static constexpr float IceShockAttackPowerPerPoint = 0.06f;

static bool OffHandImbuedWith(Player const* player, flag96 const& imbue)
{
    Item const* offHand = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
    if (!offHand)
        return false;
    uint32 const enchantId = offHand->GetEnchantmentId(TEMP_ENCHANTMENT_SLOT);
    SpellItemEnchantmentEntry const* enchant = enchantId ? sSpellItemEnchantmentStore.LookupEntry(enchantId) : nullptr;
    if (!enchant)
        return false;
    for (uint32 spellId : enchant->spellid)
        if (SpellInfo const* spellInfo = spellId ? sSpellMgr->GetSpellInfo(spellId) : nullptr)
            if (spellInfo->SpellFamilyName == SPELLFAMILY_SHAMAN && (spellInfo->SpellFamilyFlags & imbue))
                return true;
    return false;
}

static int32 WithImbueBonus(Unit* caster, int32 hitDamage, int32 bonusPct, flag96 const& imbue)
{
    Player const* player = caster->ToPlayer();
    if (player && OffHandImbuedWith(player, imbue))
        AddPct(hitDamage, bonusPct);
    return hitDamage;
}
}

// Light, Lightning, Mana and Void Lash (907120, 907870, 907080, 907100): bonus with Windfury on the off-hand.
class spell_wcme_b24a_windfury_lash : public SpellScript
{
    PrepareSpellScript(spell_wcme_b24a_windfury_lash);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        SetHitDamage(WcmeB24A::WithImbueBonus(GetCaster(), GetHitDamage(), GetEffectValue(), WcmeB24A::WindfuryImbue));
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b24a_windfury_lash::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// Ice Lash (273561): bonus with Frostbrand on the off-hand.
class spell_wcme_b24a_frostbrand_lash : public SpellScript
{
    PrepareSpellScript(spell_wcme_b24a_frostbrand_lash);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        SetHitDamage(WcmeB24A::WithImbueBonus(GetCaster(), GetHitDamage(), GetEffectValue(),
            WcmeB24A::FrostbrandImbue));
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b24a_frostbrand_lash::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// Ice Shock (274680-274696): 0.08 spell power and 0.06 attack power per combo point.
class spell_wcme_b24a_ice_shock : public SpellScript
{
    PrepareSpellScript(spell_wcme_b24a_ice_shock);

    void AddPowerPerComboPoint(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        uint8 const comboPoints = caster->GetComboPoints();
        if (!comboPoints)
            return;
        float const perPoint =
            caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask()) * WcmeB24A::IceShockSpellPowerPerPoint +
            caster->GetTotalAttackPowerValue(BASE_ATTACK) * WcmeB24A::IceShockAttackPowerPerPoint;
        SetEffectValue(GetEffectValue() + int32(perPoint * comboPoints));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b24a_ice_shock::AddPowerPerComboPoint, EFFECT_1,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

'@
$text = $text.Replace($classAnchor, $classes.Replace("`r`n", "`n") + $classAnchor)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b24a_windfury_lash);`n" +
    "    RegisterSpellScript(spell_wcme_b24a_frostbrand_lash);`n" +
    "    RegisterSpellScript(spell_wcme_b24a_ice_shock);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 24 group B (17 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Frugal Disposition (talent 282093, also its Mystic Enchant 1692941; and the older Mystic Enchant 81513): its own
#   script replaces the twin link to 1581956 (which gave half the overheal of Healing Wave and Lesser Healing Wave).
#   Only spells named Lesser Healing Wave count (Tidal Shield, Restoration Bolt and Low Tide share its class flag and
#   do not). Overhealing comes back to the target as a heal over time (282095, 75% for the talent; 81514, half for
#   81513, each over 6 sec); a new share adds what the running one had not healed yet. A Lesser Healing Wave that
#   leaves the ally below full health (81513: one that does not overheal) gives the caster the marker 282096, whose
#   crit is a bonus rule for Lesser Healing Wave only; the next Lesser Healing Wave uses it up, and losing the enchant
#   takes it away.
# - Precision Impact (Mystic Enchant 1180200), Fireball and Pyroblast +10% on targets with your Meteor burn: the Meteor
#   burn is a ground aura the Meteor's summoned anchor applies, so the enchant bonus table never saw it as yours, and
#   the burn's ticks (dealt by the anchor) never got Meteor's +20% either. The bonus table now counts the player's own
#   ground-effect anchors (a row of the core's summoned-effect table, not selectable, not hostile to the player) as
#   the player, for the auras they apply and the damage or healing they deal. Other summons keep their own rules.
# - Tree of Wrath (Legendary 86438, player issue #346): the Tree of Life talent's own spell (65139; the core restores
#   its two effects, which only teach Tree of Life 33891 and its passive 5420) has the same name, so the swap counted
#   two originals for one replacement and took the shared path, which sends the client a removal of Tree of Wrath
#   (86435) after Tree of Life was already superseded by it: Tree of Life vanished and Tree of Wrath never showed. A
#   spell whose effects only teach other spells is no longer an original for a swap.
Write-Host "Patch: ability review batch 24 group B (Frugal Disposition, Precision Impact, Tree of Wrath)"
& {
$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
$register = "    RegisterSpellScript(spell_ascension_mystic_frugal_disposition);`n"
foreach ($anchor in @($loader, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 24 group B (17 Dec 2026). Its sql/enchants rows bind the spell script.
namespace WcmeB24B
{
static constexpr uint32 FrugalTalent = 282093;
static constexpr uint32 FrugalTalentHot = 282095;
static constexpr uint32 FrugalEnchantHot = 81514;
static constexpr uint32 FrugalCritBuff = 282096;
static constexpr uint32 FrugalTalentOverhealPct = 75;
static constexpr uint32 FrugalEnchantOverhealPct = 50;
static constexpr uint32 LesserHealingWaveFlag = 0x80;

static bool IsLesserHealingWave(SpellInfo const* spell)
{
    return spell && spell->SpellFamilyName == SPELLFAMILY_SHAMAN &&
        (spell->SpellFamilyFlags[0] & LesserHealingWaveFlag) && spell->SpellName[0] &&
        std::string_view(spell->SpellName[0]) == "Lesser Healing Wave";
}
}

// Frugal Disposition (282093 talent, 81513 Mystic Enchant): Lesser Healing Wave overheal returns as a heal over time.
class spell_wcme_b24b_frugal_disposition : public AuraScript
{
    PrepareAuraScript(spell_wcme_b24b_frugal_disposition);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB24B::FrugalTalentHot, WcmeB24B::FrugalEnchantHot, WcmeB24B::FrugalCritBuff });
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo const* heal = eventInfo.GetHealInfo();
        return heal && heal->GetHeal() && eventInfo.GetActionTarget() &&
            WcmeB24B::IsLesserHealingWave(eventInfo.GetSpellInfo());
    }

    void ReturnOverheal(AuraEffect const* aurEff, Unit* ally, uint32 overheal, bool talent)
    {
        uint32 const hotId = talent ? WcmeB24B::FrugalTalentHot : WcmeB24B::FrugalEnchantHot;
        uint32 const pct = talent ? WcmeB24B::FrugalTalentOverhealPct : WcmeB24B::FrugalEnchantOverhealPct;
        SpellInfo const* hot = sSpellMgr->AssertSpellInfo(hotId);
        uint32 const amplitude = hot->Effects[EFFECT_0].Amplitude;
        int32 const duration = hot->GetMaxDuration();
        uint32 const ticks = amplitude && duration > 0 ? std::max<uint32>(1, uint32(duration) / amplitude) : 1;
        uint32 total = CalculatePct(overheal, pct);
        if (AuraEffect const* running = ally->GetAuraEffect(hotId, EFFECT_0, GetTarget()->GetGUID()))
            total += uint32(std::max<int32>(0, running->GetAmount())) *
                uint32(std::max<int32>(0, running->GetTotalTicks() - int32(running->GetTickNumber())));
        int32 amount = std::max<int32>(1, int32(total / ticks));
        GetTarget()->CastCustomSpell(ally, hotId, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* ally = eventInfo.GetActionTarget();
        HealInfo const* heal = eventInfo.GetHealInfo();
        bool const talent = GetId() == WcmeB24B::FrugalTalent;
        owner->RemoveAurasDueToSpell(WcmeB24B::FrugalCritBuff);
        if (heal->GetHeal() > heal->GetEffectiveHeal())
        {
            ReturnOverheal(aurEff, ally, heal->GetHeal() - heal->GetEffectiveHeal(), talent);
            return;
        }
        if (talent && ally->IsFullHealth())
            return;
        owner->AddAura(WcmeB24B::FrugalCritBuff, owner);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB24B::FrugalCritBuff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b24b_frugal_disposition::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b24b_frugal_disposition::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b24b_frugal_disposition::HandleRemove, EFFECT_0,
            SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b24b_frugal_disposition);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$include = "#include `"DatabaseEnv.h`"`n"
$hasAny = "bool HasAny(Unit const* unit, std::vector<uint32> const& auras, ObjectGuid caster = ObjectGuid::Empty)`n{`n" +
    "    return unit && std::any_of(auras.begin(), auras.end(),`n" +
    "        [unit, caster](uint32 aura) { return unit->HasAura(aura, caster); });`n}`n"
$owner = "    if (!owner || !owner->IsPlayer())`n        return 0.0f;`n    float total = 0.0f;`n"
foreach ($anchor in @($include, $hasAny, $owner)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantBonus.cpp has no single: $($anchor.Split("`n")[0])" }
}
$helpers = @'
// Wildcard (patch 55): ability review batch 24 group B (17 Dec 2026). A player's ground-effect anchor acts for them.
namespace WcmeB24B
{
Unit const* EffectOwner(Unit const* unit)
{
    TempSummon const* summon = unit ? unit->ToTempSummon() : nullptr;
    if (!summon || unit->HasUnitTypeMask(UNIT_MASK_MINION) || !unit->HasUnitFlag(UNIT_FLAG_NOT_SELECTABLE) ||
        !AscensionSummonedEffects::Find(unit->GetUInt32Value(UNIT_CREATED_BY_SPELL), unit->GetEntry()))
        return unit;
    Unit const* summoner = summon->GetSummonerUnit();
    return summoner && summoner->IsPlayer() && !unit->IsHostileTo(summoner) ? summoner : unit;
}

bool HasAuraFrom(Unit const* unit, uint32 auraId, ObjectGuid caster)
{
    if (unit->HasAura(auraId, caster))
        return true;
    auto const range = unit->GetAppliedAuras().equal_range(auraId);
    for (auto itr = range.first; itr != range.second; ++itr)
        if (Unit const* source = itr->second->GetBase()->GetCaster())
            if (source != unit && EffectOwner(source)->GetGUID() == caster)
                return true;
    return false;
}
}

bool HasAny(Unit const* unit, std::vector<uint32> const& auras, ObjectGuid caster = ObjectGuid::Empty)
{
    return unit && std::any_of(auras.begin(), auras.end(), [unit, caster](uint32 aura)
        { return caster.IsEmpty() ? unit->HasAura(aura) : WcmeB24B::HasAuraFrom(unit, aura, caster); });
}

'@
$text = $text.Replace($include, "#include `"AscensionSummonedEffects.h`"`n" + $include)
$text = $text.Replace($hasAny, $helpers.Replace("`r`n", "`n"))
$text = $text.Replace($owner,
    "    if (kind != BonusKind::HealingTaken)`n        owner = WcmeB24B::EffectOwner(owner);`n" + $owner)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$swap = "// Shows an enchant's replacement ability in place of every known rank of the named ability while active " +
    "(learned for`n"
$original = "                if (spell->SpellFamilyName == family && !spell->IsPassive() && WcmeNamed(spell, originalName))`n"
foreach ($anchor in @($swap, $original)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single: $($anchor.Split("`n")[0])" }
}
$helper = @'
// Wildcard (patch 55): ability review batch 24 group B (17 Dec 2026). A spell that only teaches is never an original.
namespace WcmeB24B
{
static bool OnlyTeaches(SpellInfo const* spell)
{
    for (SpellEffectInfo const& effect : spell->GetEffects())
        if (effect.Effect && effect.Effect != SPELL_EFFECT_LEARN_SPELL)
            return false;
    return true;
}
}

'@
$text = $text.Replace($swap, $helper.Replace("`r`n", "`n") + $swap)
$text = $text.Replace($original,
    "                if (spell->SpellFamilyName == family && !spell->IsPassive() && WcmeNamed(spell, originalName) &&`n" +
    "                    !WcmeB24B::OnlyTeaches(spell))`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 25 group A (17 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - All that is Right (277746): the stock Seal of Righteousness damage spells (25742 from 21084/20154's script, 21085
#   from 20154's proc) carry SPELL_ATTR3_SUPPRESS_CASTER_PROCS, so no proc row on the talent could ever see them; only
#   the CoA copy 1125742 could. spell_wcme_b25a_all_that_is_right is bound to all three damage spells and gives one
#   stack of 277747 whenever one of them lands damage while the talent is active (the proc-table route is removed).
# - Arcane Charge (282881): Charge already fires the helper 282883 through the action table; Feral Charge (bear and cat,
#   stock and CoA) did not (cat's daze carries the proc-suppress attribute). spell_wcme_b25a_arcane_charge_feral casts
#   282883 on the Feral Charge target. The helper itself becomes area damage around that target (data).
# - Blade Vortex (285477, Mystic Enchant 986038): was routed to the Reborn twin 1589904, whose core script only knew
#   CoA Blade Flurry 1113877, cut Blade Flurry's cooldown by 5 sec and cast a different vortex that also extended Blade
#   Flurry; none of that is in the tooltip. spell_wcme_b25a_blade_vortex: while any Blade Flurry (13877, 1113877) is
#   active, a damaging melee finisher has a 20% chance per combo point to create the copies' own vortex 986043, its
#   base raised by 10% of spell power (attack power comes from its spell_bonus_data row). The Mystic Enchant 986038
#   also lets one-handed auto-attacks take 2 sec off Blade Flurry's cooldown (at most once per sec, gate kept on the
#   aura), and spell_wcme_b25a_blade_vortex_location puts its vortex on the target's position (986043 itself is
#   placed on the caster, as 285477's text allows). Its halved Blade Flurry attack speed is its own effect 2 (data).
# - Bloom (273348, and the same-shaped 1571884): spell_wcme_b25a_bloom keeps only allies carrying the caster's Seed of
#   Life (273347, 944827, 966246, 1571864) in both effects, and 273348 then removes that seed from each ally it healed.
Write-Host "Patch: ability review batch 25 group A (All that is Right, Arcane Charge, Blade Vortex, Bloom)"
& {
$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
$register = "    RegisterSpellScript(spell_ascension_mystic_blade_vortex);`n"
foreach ($anchor in @($loader, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single: $($anchor.Split("`n")[0])" }
}
$classes = @'
// Wildcard (patch 55): ability review batch 25 group A (17 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB25A
{
static constexpr uint32 AllThatIsRight = 277746;
static constexpr uint32 AllThatIsRightStack = 277747;
static constexpr uint32 ArcaneCharge = 282881;
static constexpr uint32 ArcaneChargeImpact = 282883;
static constexpr uint32 BladeVortex = 986043;
static constexpr float BladeVortexPctPerComboPoint = 20.0f;
static constexpr float BladeVortexSpellPowerShare = 0.1f;
static constexpr uint32 BladeVortexEnchant = 986038;
static constexpr int32 BladeFlurryCooldownCutMs = 2000;
static constexpr uint32 BladeFlurryCutIntervalMs = 1000;
static constexpr uint32 BloomConsumingSeed = 273348;
static constexpr std::array<uint32, 2> BladeFlurries = { 13877, 1113877 };
static constexpr std::array<uint32, 4> SeedsOfLife = { 273347, 944827, 966246, 1571864 };

static bool CarriesSeedFrom(Unit const* ally, ObjectGuid caster)
{
    return std::any_of(SeedsOfLife.begin(), SeedsOfLife.end(),
        [ally, caster](uint32 seed) { return ally->HasAura(seed, caster); });
}
}

// Seal of Righteousness damage (25742, 21085, 1125742): a stack of All that is Right when it deals damage.
class spell_wcme_b25a_all_that_is_right : public SpellScript
{
    PrepareSpellScript(spell_wcme_b25a_all_that_is_right);

    void GrantStack()
    {
        Unit* caster = GetCaster();
        if (caster && GetHitDamage() > 0 && caster->HasAura(WcmeB25A::AllThatIsRight))
            caster->CastSpell(caster, WcmeB25A::AllThatIsRightStack, true);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_b25a_all_that_is_right::GrantStack);
    }
};

// Feral Charge, bear and cat (16979, 49376 and CoA copies): Arcane Charge impact on the target.
class spell_wcme_b25a_arcane_charge_feral : public SpellScript
{
    PrepareSpellScript(spell_wcme_b25a_arcane_charge_feral);

    void Impact()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (caster && target && caster != target && caster->HasAura(WcmeB25A::ArcaneCharge) &&
            caster->IsValidAttackTarget(target))
            caster->CastSpell(target, WcmeB25A::ArcaneChargeImpact, true);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_b25a_arcane_charge_feral::Impact);
    }
};

// Blade Vortex (285477, 986038): finishers under Blade Flurry create 986043; 986038's 1H swings cut Flurry's cooldown.
class spell_wcme_b25a_blade_vortex : public AuraScript
{
    PrepareAuraScript(spell_wcme_b25a_blade_vortex);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB25A::BladeVortex });
    }

    uint32 _lastFlurryCut = 0;
    bool _flurryCutUsed = false;

    static bool IsAutoAttack(ProcEventInfo const& eventInfo)
    {
        return (eventInfo.GetTypeMask() & PROC_FLAG_DONE_MELEE_AUTO_ATTACK) != 0;
    }

    static bool IsOneHandedSwing(Player const* player, DamageInfo const* damage)
    {
        Item const* weapon = player->GetWeaponForAttack(damage->GetAttackType(), true);
        if (!weapon)
            return false;
        uint32 const type = weapon->GetTemplate()->InventoryType;
        return type == INVTYPE_WEAPON || type == INVTYPE_WEAPONMAINHAND || type == INVTYPE_WEAPONOFFHAND;
    }

    static bool FlurryOnCooldown(Player const* player)
    {
        return std::any_of(WcmeB25A::BladeFlurries.begin(), WcmeB25A::BladeFlurries.end(),
            [player](uint32 flurry) { return player->HasSpellCooldown(flurry); });
    }

    bool FlurryCutReady() const
    {
        return !_flurryCutUsed || getMSTimeDiff(_lastFlurryCut, getMSTime()) >= WcmeB25A::BladeFlurryCutIntervalMs;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Player* player = GetTarget()->ToPlayer();
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        if (!player || !damage)
            return false;
        if (IsAutoAttack(eventInfo))
            return GetId() == WcmeB25A::BladeVortexEnchant && IsOneHandedSwing(player, damage) && FlurryCutReady() &&
                FlurryOnCooldown(player);
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell || !spell->NeedsComboPoints() || spell->DmgClass != SPELL_DAMAGE_CLASS_MELEE ||
            !damage->GetDamage() || !eventInfo.GetActionTarget())
            return false;
        if (std::none_of(WcmeB25A::BladeFlurries.begin(), WcmeB25A::BladeFlurries.end(),
            [player](uint32 flurry) { return player->HasAura(flurry); }))
            return false;
        return roll_chance_f(WcmeB25A::BladeVortexPctPerComboPoint * player->GetComboPoints());
    }

    void CutBladeFlurry(Player* player)
    {
        for (uint32 flurry : WcmeB25A::BladeFlurries)
            if (player->HasSpellCooldown(flurry))
                player->ModifySpellCooldown(flurry, -WcmeB25A::BladeFlurryCooldownCutMs);
        _lastFlurryCut = getMSTime();
        _flurryCutUsed = true;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        if (IsAutoAttack(eventInfo))
        {
            CutBladeFlurry(owner->ToPlayer());
            return;
        }
        SpellInfo const* vortex = sSpellMgr->AssertSpellInfo(WcmeB25A::BladeVortex);
        int32 basePoints = vortex->Effects[EFFECT_0].BasePoints +
            int32(owner->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_MAGIC) * WcmeB25A::BladeVortexSpellPowerShare);
        owner->CastCustomSpell(eventInfo.GetActionTarget(), WcmeB25A::BladeVortex, &basePoints, nullptr, nullptr, true,
            nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b25a_blade_vortex::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b25a_blade_vortex::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Blade Vortex 986043 from the Mystic Enchant 986038: placed on the finisher's target.
class spell_wcme_b25a_blade_vortex_location : public SpellScript
{
    PrepareSpellScript(spell_wcme_b25a_blade_vortex_location);

    void AtTargetLocation(SpellDestination& dest)
    {
        SpellInfo const* trigger = GetTriggeringSpell();
        Unit* target = GetSpell()->GetOriginalTarget();
        if (trigger && trigger->Id == WcmeB25A::BladeVortexEnchant && target)
            dest.Relocate(*target);
    }

    void Register() override
    {
        OnDestinationTargetSelect += SpellDestinationTargetSelectFn(
            spell_wcme_b25a_blade_vortex_location::AtTargetLocation, EFFECT_0, TARGET_DEST_CASTER);
    }
};

// Bloom (273348, 1571884): only allies with your Seed of Life; 273348 consumes the seed it bloomed.
class spell_wcme_b25a_bloom : public SpellScript
{
    PrepareSpellScript(spell_wcme_b25a_bloom);

    void KeepSeeded(std::list<WorldObject*>& targets)
    {
        ObjectGuid const caster = GetCaster()->GetGUID();
        targets.remove_if([caster](WorldObject* target)
        {
            Unit const* ally = target->ToUnit();
            return !ally || !WcmeB25A::CarriesSeedFrom(ally, caster);
        });
    }

    void ConsumeSeed()
    {
        Unit* ally = GetHitUnit();
        if (!ally || GetSpellInfo()->Id != WcmeB25A::BloomConsumingSeed)
            return;
        for (uint32 seed : WcmeB25A::SeedsOfLife)
            ally->RemoveAurasDueToSpell(seed, GetCaster()->GetGUID());
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_b25a_bloom::KeepSeeded, EFFECT_0,
            TARGET_UNIT_SRC_AREA_ALLY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_b25a_bloom::KeepSeeded, EFFECT_1,
            TARGET_UNIT_SRC_AREA_ALLY);
        AfterHit += SpellHitFn(spell_wcme_b25a_bloom::ConsumeSeed);
    }
};

'@
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b25a_all_that_is_right);`n" +
    "    RegisterSpellScript(spell_wcme_b25a_arcane_charge_feral);`n" +
    "    RegisterSpellScript(spell_wcme_b25a_blade_vortex);`n" +
    "    RegisterSpellScript(spell_wcme_b25a_blade_vortex_location);`n" +
    "    RegisterSpellScript(spell_wcme_b25a_bloom);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 25 group B (17 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Chilling Blows (talent 281535, also its Mystic Enchant 1693086): each Frostbrand Attack hit adds 281535's effect 0
#   (0.3 sec) to the player's Deep Freeze on the target; on a creature that is permanently immune to stuns (template
#   immunity or an Ascension boss, as Creature::IsImmunedToSpell counts them) it takes 281537's amount (1.5 sec) off
#   Deep Freeze's cooldown instead. The older enchant 81213 keeps its own rule.
# - Dark Surgeon (talent 274209, also its Mystic Enchant 1692687): a Rogue finishing move the player casts applies
#   Surgical Treatment (274204, a heal over time on allies within 40 yards) with one stack per combo point spent
#   (at most 5 in all), read when the finisher lands on its target, before the core clears the points; the
#   Premeditation clauses are the spell's own modifier and ignore-stealth effects.
# - Counterpoise (talent 282348, Mystic Enchants 1693374, 728 (84524) and 1236090 (1582736)): every second the player
#   above half rage has Counterpoise (Melee Haste) 84525 and the player at or below half has Counterpoise (Melee Crit)
#   84526, never both; 1582736's own triggers (hidden copies of the same buffs, cast with no rage test) no longer run.
# - Deadly Instinct (buff 272361 of talent 272362): its 5 charges are spent only by Counterattack and Mongoose Bite
#   damage (other spells share its class flags); the damage itself is bonus-table rules.
# - Divine Charge (280260): each player it reaches who is outdoors and not already mounted rides the steed (280262:
#   mount and speed) and tramples (280261, Divine Trample 280263 every 0.5 sec) for as long as it lasts; leaving the
#   steed ends the trample. A player on that steed can cast without being dismounted, as the Templar's Divine Charge
#   allows.
Write-Host "Patch: ability review batch 25 group B (Chilling Blows, Dark Surgeon, Counterpoise, Deadly Instinct, Divine Charge)"
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_WcmeEnchantScripts()`n{`n"
$register = "    new wcme_epic_batch4_spells();`n"
foreach ($anchor in @($loader, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 25 group B (17 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB25B
{
static constexpr uint32 ChillingBlows = 281535;
static constexpr uint32 ChillingBlowsCooldownCut = 281537;
static constexpr uint32 DarkSurgeon = 274209;
static constexpr uint32 SurgicalTreatment = 274204;
static constexpr uint32 MaxSurgicalTreatmentStacks = 5;
static constexpr uint32 CounterpoiseHaste = 84525;
static constexpr uint32 CounterpoiseCrit = 84526;
static constexpr float CounterpoiseRagePct = 50.0f;
static constexpr uint32 DivineChargeSteed = 280262;
static constexpr uint32 DivineChargeTrample = 280261;

static bool IsPermanentlyStunImmune(Creature const* creature)
{
    if (creature->GetOwnerGUID().IsPlayer())
        return false;
    return creature->HasMechanicTemplateImmunity(1ULL << MECHANIC_STUN) || creature->IsDungeonBoss() ||
        creature->isWorldBoss() || creature->GetCreatureTemplate()->rank == CREATURE_ELITE_WORLDBOSS;
}
}

// Chilling Blows (281535) Frostbrand hits and Dark Surgeon (274209) finishing moves.
class wcme_b25b_spells : public AllSpellScript
{
public:
    wcme_b25b_spells() : AllSpellScript("wcme_b25b_spells", { ALLSPELLHOOK_ON_HIT_RESULT }) { }

    static void ApplySurgicalTreatment(Spell* spell, Unit* caster, Unit* target)
    {
        SpellInfo const* info = spell->GetSpellInfo();
        if (spell->IsTriggered() || info->SpellFamilyName != SPELLFAMILY_ROGUE || !info->NeedsComboPoints() ||
            !caster->HasAura(WcmeB25B::DarkSurgeon))
            return;
        Unit const* explicitTarget = spell->m_targets.GetUnitTarget();
        if (target != (explicitTarget ? explicitTarget : caster))
            return;
        uint32 const points = std::min<uint32>(caster->GetComboPoints(), WcmeB25B::MaxSurgicalTreatmentStacks);
        for (uint32 stack = 0; stack < points; ++stack)
            caster->CastSpell(caster, WcmeB25B::SurgicalTreatment, TRIGGERED_FULL_MASK);
    }

    void OnSpellHitResult(Spell* spell, Unit* target, uint8 missInfo, uint32 damage, uint32 /*healing*/,
        bool /*critical*/) override
    {
        Unit* caster = spell ? spell->GetCaster() : nullptr;
        if (!caster || !target || missInfo != SPELL_MISS_NONE)
            return;
        ApplySurgicalTreatment(spell, caster, target);
        if (!damage || !caster->HasAura(WcmeB25B::ChillingBlows) ||
            !WcmeNamed(spell->GetSpellInfo(), "Frostbrand Attack"))
            return;
        Creature const* creature = target->ToCreature();
        if (creature && WcmeB25B::IsPermanentlyStunImmune(creature))
        {
            SpellInfo const* cut = sSpellMgr->AssertSpellInfo(WcmeB25B::ChillingBlowsCooldownCut);
            WcmeCutCooldownByName(caster, "Deep Freeze", -cut->Effects[EFFECT_0].CalcValue());
            return;
        }
        int32 const extension = sSpellMgr->AssertSpellInfo(WcmeB25B::ChillingBlows)->Effects[EFFECT_0].CalcValue();
        for (auto const& [id, app] : target->GetAppliedAuras())
        {
            Aura* aura = app->GetBase();
            if (aura->GetCasterGUID() == caster->GetGUID() && WcmeNamed(aura->GetSpellInfo(), "Deep Freeze") &&
                aura->GetDuration() > 0)
            {
                aura->SetMaxDuration(aura->GetMaxDuration() + extension);
                aura->SetDuration(aura->GetDuration() + extension);
            }
        }
    }
};

// Counterpoise (282348, 84524, 1582736): melee haste above half rage, melee crit otherwise.
class spell_wcme_b25b_counterpoise : public AuraScript
{
    PrepareAuraScript(spell_wcme_b25b_counterpoise);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB25B::CounterpoiseHaste, WcmeB25B::CounterpoiseCrit });
    }

    void Tick(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (aurEff->GetEffIndex() != EFFECT_0)
            return;
        Unit* owner = GetTarget();
        bool const high = owner->GetPowerPct(POWER_RAGE) > WcmeB25B::CounterpoiseRagePct;
        uint32 const wanted = high ? WcmeB25B::CounterpoiseHaste : WcmeB25B::CounterpoiseCrit;
        owner->RemoveAurasDueToSpell(high ? WcmeB25B::CounterpoiseCrit : WcmeB25B::CounterpoiseHaste);
        if (!owner->HasAura(wanted))
            owner->CastSpell(owner, wanted, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB25B::CounterpoiseHaste);
        GetTarget()->RemoveAurasDueToSpell(WcmeB25B::CounterpoiseCrit);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b25b_counterpoise::Tick, EFFECT_ALL, SPELL_AURA_ANY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b25b_counterpoise::HandleRemove, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Deadly Instinct (272361): only Counterattack and Mongoose Bite spend its charges.
class spell_wcme_b25b_deadly_instinct : public AuraScript
{
    PrepareAuraScript(spell_wcme_b25b_deadly_instinct);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return WcmeNamedAny(eventInfo.GetSpellInfo(), { "Counterattack", "Mongoose Bite" });
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b25b_deadly_instinct::CheckProc);
    }
};

// Divine Charge (280260): every player it reaches rides the steed and tramples while it lasts.
class spell_wcme_b25b_divine_charge : public AuraScript
{
    PrepareAuraScript(spell_wcme_b25b_divine_charge);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB25B::DivineChargeSteed, WcmeB25B::DivineChargeTrample });
    }

    void HandleApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Unit* rider = GetTarget();
        Unit* caster = GetCaster();
        if (!caster || !rider->IsPlayer() || !rider->IsAlive() || !rider->IsOutdoors() || rider->IsMounted() ||
            rider->IsInFlight() || rider->GetVehicle())
            return;
        rider->CastSpell(rider, WcmeB25B::DivineChargeSteed, TRIGGERED_FULL_MASK, nullptr, aurEff, caster->GetGUID());
        if (rider->HasAura(WcmeB25B::DivineChargeSteed, caster->GetGUID()))
            rider->CastSpell(rider, WcmeB25B::DivineChargeTrample, TRIGGERED_FULL_MASK, nullptr, aurEff,
                caster->GetGUID());
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB25B::DivineChargeSteed, GetCasterGUID());
        GetTarget()->RemoveAurasDueToSpell(WcmeB25B::DivineChargeTrample, GetCasterGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b25b_divine_charge::HandleApply, EFFECT_0, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b25b_divine_charge::HandleRemove, EFFECT_0,
            SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Divine Charge steed (280262): leaving the steed ends the trample.
class spell_wcme_b25b_divine_charge_steed : public AuraScript
{
    PrepareAuraScript(spell_wcme_b25b_divine_charge_steed);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB25B::DivineChargeTrample, GetCasterGUID());
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b25b_divine_charge_steed::HandleRemove, EFFECT_0,
            SPELL_AURA_MOUNTED, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b25b_spells();`n" +
    "    RegisterSpellScript(spell_wcme_b25b_counterpoise);`n" +
    "    RegisterSpellScript(spell_wcme_b25b_deadly_instinct);`n" +
    "    RegisterSpellScript(spell_wcme_b25b_divine_charge);`n" +
    "    RegisterSpellScript(spell_wcme_b25b_divine_charge_steed);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$steed = "bool Unit::IsOnDivineSteed() const`n{`n"
if (([regex]::Matches($text, [regex]::Escape($steed))).Count -ne 1) { throw "Core changed: Unit.cpp has no single: $($steed.Split("`n")[0])" }
$general = @'
    // Wildcard (patch 55): ability review batch 25 group B (17 Dec 2026). The general Divine Charge steed (280262).
    if (IsMounted() && !IsInFlight() && HasAura(280262))
        return true;
'@
$text = $text.Replace($steed, $steed + $general.Replace("`r`n", "`n") + "`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 26 group A (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Earth's Blessing (283671, Mystic Enchants 966061 and 1585333): the core's rule already gave the ally the buff
#   (283673) for a direct heal on your Earth Shield target, but nothing gave the shield its two charges back, and the
#   two enchant copies had no rule at all (their Healing Wave or Healing Touch rules are data). spell_wcme_b26a_earths_
#   blessing is bound to the three buffs (283673, 966063, 1585335): when one lands, your Earth Shield on that ally gets
#   2 charges back, never above its maximum. Earth Shield's own heal (379, 1100379) no longer counts for the talent
#   (spell_wcme_b26a_earths_blessing_source on 283671), or each shield proc gave back more charges than it spent.
# - Edge of Fury (276397): Killing Spree (51690, 1151690) no longer steps to each target while the talent is held; the
#   strikes land from where the rogue stands (spell_rog_killing_spree_aura skips the teleport and the position jump;
#   also while its same-name toggle 985227 is on).
#   Its buff 276391 also raises the CoA spree's strikes (1157841, 1157842), which lack the stock strikes' class flag
#   (wcme_b26a_spell_mods), and spell_wcme_b26a_edge_of_fury_spree uses the buff up when a spree ends, as "your next
#   Killing Spree" says. The Blind Revenge grant and the cooldown cut were already live (file 007 and effect 197).
# - Entropic Singularity (280790, 800430): the zone slowed every enemy in it by the same 40%. spell_wcme_b26a_entropic_
#   singularity recasts its slow every tick with a value from 40% at the zone's edge to 80% (the spell's first value)
#   at its centre, by the enemy's distance to the zone (one point under, as the slow spell's data adds one).
# - Eternity (276362): the hook in wcme_epic_batch67_spells gave Eternity whenever energy was 0 after the cast, even if
#   it was 0 before (every Align at 0 energy), and Temporal Distortion did nothing for it. spell_wcme_b26a_eternity on
#   the castable Align, Synchronize and Time-bind spells now needs energy before the cast and none after; it releases
#   the Temporal Distortion stacks (276346): the healing wave 276354 (spell_wcme_b26a_eternity_wave: 25% more per stack,
#   276353's value) and Eternity 276347 for its 2 sec plus 0.6 sec per stack (276373's value). Eternity's mana pulse
#   276352 restores 5% of missing mana, not of maximum mana (spell_wcme_b26a_eternity_mana).
Write-Host "Patch: ability review batch 26 group A (Earth's Blessing, Edge of Fury, Entropic Singularity, Eternity)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$spreeTeleport = '                GetTarget()->CastSpell(target, ' +
    'sSpellMgr->GetSpellTwinFor(SPELL_ROGUE_KILLING_SPREE_TELEPORT, GetId()), true);'
$spree = $spreeTeleport + "`n" + @'

                // xinef: ensure fast coordinates switch, dont wait for client to send opcode
                WorldLocation const& dest = GetTarget()->ToPlayer()->GetTeleportDest();
                GetTarget()->ToPlayer()->UpdatePosition(dest, true);

'@
Edit-Core 'core/src/server/scripts/Spells/spell_rogue.cpp' $spree (@'
                // Wildcard (patch 55): with Edge of Fury (276397) or its toggle (985227) the strikes land from
                // where the rogue stands.
                if (!GetTarget()->HasAura(276397) && !GetTarget()->HasAura(985227))
                {
                    GetTarget()->CastSpell(target,
                        sSpellMgr->GetSpellTwinFor(SPELL_ROGUE_KILLING_SPREE_TELEPORT, GetId()), true);

                    // xinef: ensure fast coordinates switch, dont wait for client to send opcode
                    WorldLocation const& dest = GetTarget()->ToPlayer()->GetTeleportDest();
                    GetTarget()->ToPlayer()->UpdatePosition(dest, true);
                }

'@) 'the teleport in spell_rog_killing_spree_aura::HandleEffectPeriodic'

$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$eternityHeader = '// - Eternity (276362): an Align, Synchronize or Time-bind cast that leaves you at 0 energy ' +
    "gives Eternity (276347).`n"
Edit-Core $enchants $eternityHeader '' 'the Eternity line of the epic batches 6 and 7 header'
$eternityHook = @'

        if (caster->HasAura(276362) && WcmeNamedAny(info, { "Align", "Synchronize", "Time-bind" }))
            caster->m_Events.AddEventAtOffset([caster]()
            {
                if (caster->IsAlive() && caster->GetPower(POWER_ENERGY) == 0)
                    caster->CastSpell(caster, 276347, true);
            }, 1ms);

'@
Edit-Core $enchants $eternityHook '' 'the Eternity hook in wcme_epic_batch67_spells::OnSpellCast'

$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
$register = "    RegisterSpellScript(spell_wcme_b25a_bloom);`n"
foreach ($anchor in @($loader, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single: $($anchor.Split("`n")[0])"
    }
}
$classes = @'
// Wildcard (patch 55): ability review batch 26 group A (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB26A
{
static constexpr uint8 EarthShieldChargesRestored = 2;
static constexpr std::array<uint32, 11> EarthShields = { 974, 975, 32593, 32594, 49283, 49284, 1100974, 1132593,
    1132594, 1149283, 1149284 };
static constexpr std::array<uint32, 2> EarthShieldHeals = { 379, 1100379 };
static constexpr uint32 EdgeOfFury = 276391;
static constexpr std::array<uint32, 2> CoaKillingSpreeStrikes = { 1157841, 1157842 };
static constexpr uint32 EternityTalent = 276362;
static constexpr uint32 Eternity = 276347;
static constexpr uint32 EternityWave = 276354;
static constexpr uint32 TemporalDistortion = 276346;
static constexpr uint32 EternityHealingPerStack = 276353;
static constexpr uint32 EternityTimePerStack = 276373;

static Aura* EarthShieldFrom(Unit const* ally, ObjectGuid caster)
{
    for (uint32 shield : EarthShields)
        if (Aura* aura = ally->GetAura(shield, caster))
            return aura;
    return nullptr;
}

static constexpr int32 SlowDieRoll = 1;

static int32 PerStack(uint32 spellId, Unit* caster)
{
    return sSpellMgr->AssertSpellInfo(spellId)->Effects[EFFECT_0].CalcValue(caster);
}
}

// Earth's Blessing buffs (283673, 966063, 1585335): your Earth Shield on the ally gets 2 charges back, up to its most.
class spell_wcme_b26a_earths_blessing : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26a_earths_blessing);

    void RestoreCharges()
    {
        Unit* caster = GetCaster();
        Unit* ally = GetHitUnit();
        if (!caster || !ally)
            return;
        Aura* shield = WcmeB26A::EarthShieldFrom(ally, caster->GetGUID());
        if (!shield)
            return;
        uint32 const most = shield->CalcMaxCharges(caster);
        uint32 const restored = shield->GetCharges() + WcmeB26A::EarthShieldChargesRestored;
        if (shield->GetCharges() < most)
            shield->SetCharges(uint8(std::min(most, restored)));
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_b26a_earths_blessing::RestoreCharges);
    }
};

// Earth's Blessing (283671): Earth Shield's own heal (379, 1100379) does not count, or the shield never runs out.
class spell_wcme_b26a_earths_blessing_source : public AuraScript
{
    PrepareAuraScript(spell_wcme_b26a_earths_blessing_source);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell)
            return true;
        uint32 const source = sSpellMgr->GetSpellTwinSource(spell->Id);
        return std::none_of(WcmeB26A::EarthShieldHeals.begin(), WcmeB26A::EarthShieldHeals.end(),
            [spell, source](uint32 heal) { return spell->Id == heal || source == heal; });
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b26a_earths_blessing_source::CheckProc);
    }
};

// Killing Spree (51690, 1151690): the spree that ends uses up Edge of Fury (276391).
class spell_wcme_b26a_edge_of_fury_spree : public AuraScript
{
    PrepareAuraScript(spell_wcme_b26a_edge_of_fury_spree);

    void SpendEdge(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB26A::EdgeOfFury);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b26a_edge_of_fury_spree::SpendEdge, EFFECT_0,
            SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Edge of Fury (276391) also raises the CoA Killing Spree strikes (1157841, 1157842).
class wcme_b26a_spell_mods : public GlobalScript
{
public:
    wcme_b26a_spell_mods() : GlobalScript("wcme_b26a_spell_mods", { GLOBALHOOK_ON_SPELL_MOD_FAMILY_MASK }) { }

    void OnSpellModFamilyMask(SpellInfo const* affect, SpellInfo const* check, SpellModifier const* /*mod*/,
        bool& affected) override
    {
        if (!affected && affect->Id == WcmeB26A::EdgeOfFury &&
            std::find(WcmeB26A::CoaKillingSpreeStrikes.begin(), WcmeB26A::CoaKillingSpreeStrikes.end(), check->Id) !=
            WcmeB26A::CoaKillingSpreeStrikes.end())
            affected = true;
    }
};

// Entropic Singularity (280790, 800430): the slow goes from the zone's 40% at its edge to 80% at its centre.
class spell_wcme_b26a_entropic_singularity : public AuraScript
{
    PrepareAuraScript(spell_wcme_b26a_entropic_singularity);

    void Slow(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        Unit* caster = GetCaster();
        Unit* enemy = GetTarget();
        if (!caster || !enemy || GetAura()->GetType() != DYNOBJ_AURA_TYPE)
            return;
        DynamicObject const* zone = GetDynobjOwner();
        float const radius = zone ? zone->GetRadius() : 0.0f;
        float const closeness = radius > 0.0f ? 1.0f - std::min(1.0f, enemy->GetExactDist2d(zone) / radius) : 0.0f;
        int32 const edge = -aurEff->GetAmount();
        int32 const centre = std::max(edge, GetSpellInfo()->Effects[EFFECT_0].CalcValue(caster));
        int32 slow = -(edge + int32(std::lround(float(centre - edge) * closeness))) - WcmeB26A::SlowDieRoll;
        caster->CastCustomSpell(enemy, GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell, &slow, nullptr,
            nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b26a_entropic_singularity::Slow, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE);
    }
};

// Align, Synchronize and Time-bind: with Eternity (276362), a cast that empties your energy releases Temporal
// Distortion (276346) into Eternity's healing wave (276354) and Eternity (276347), longer for each stack.
class spell_wcme_b26a_eternity : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26a_eternity);

    uint32 _energyBefore = 0;

    void RecordEnergy()
    {
        _energyBefore = GetCaster()->GetPower(POWER_ENERGY);
    }

    void Release()
    {
        Unit* caster = GetCaster();
        if (!_energyBefore || caster->GetPower(POWER_ENERGY) || !caster->IsAlive() ||
            !caster->HasAura(WcmeB26A::EternityTalent))
            return;
        uint32 const stacks = caster->GetAuraCount(WcmeB26A::TemporalDistortion);
        caster->CastSpell(caster, WcmeB26A::EternityWave, true);
        caster->RemoveAurasDueToSpell(WcmeB26A::TemporalDistortion);
        caster->CastSpell(caster, WcmeB26A::Eternity, true);
        if (Aura* eternity = caster->GetAura(WcmeB26A::Eternity, caster->GetGUID()))
        {
            int32 const lasts = sSpellMgr->AssertSpellInfo(WcmeB26A::Eternity)->GetMaxDuration() +
                int32(stacks) * WcmeB26A::PerStack(WcmeB26A::EternityTimePerStack, caster);
            eternity->SetMaxDuration(lasts);
            eternity->SetDuration(lasts);
        }
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_b26a_eternity::RecordEnergy);
        AfterCast += SpellCastFn(spell_wcme_b26a_eternity::Release);
    }
};

// Eternity's healing wave (276354): 25% more healing for each Temporal Distortion stack it releases (276353).
class spell_wcme_b26a_eternity_wave : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26a_eternity_wave);

    void Scale()
    {
        Unit* caster = GetCaster();
        uint32 const stacks = caster ? caster->GetAuraCount(WcmeB26A::TemporalDistortion) : 0;
        int32 const heal = GetHitHeal();
        if (!stacks || heal <= 0)
            return;
        int64 const pct = 100 + int64(stacks) * WcmeB26A::PerStack(WcmeB26A::EternityHealingPerStack, caster);
        SetHitHeal(int32(int64(heal) * pct / 100));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_b26a_eternity_wave::Scale);
    }
};

// Eternity's mana pulse (276352): 5% of missing mana (its data gives 5% of maximum mana).
class spell_wcme_b26a_eternity_mana : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26a_eternity_mana);

    void Restore(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* target = GetHitUnit();
        if (!target || !target->IsAlive())
            return;
        uint32 const missing = target->GetMaxPower(POWER_MANA) - target->GetPower(POWER_MANA);
        if (uint32 const gain = CalculatePct(missing, GetEffectValue()))
            GetCaster()->EnergizeBySpell(target, GetSpellInfo()->Id, gain, POWER_MANA);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b26a_eternity_mana::Restore, EFFECT_0, SPELL_EFFECT_ENERGIZE_PCT);
    }
};

'@
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b26a_earths_blessing);`n" +
    "    RegisterSpellScript(spell_wcme_b26a_earths_blessing_source);`n" +
    "    RegisterSpellScript(spell_wcme_b26a_edge_of_fury_spree);`n" +
    "    RegisterSpellScript(spell_wcme_b26a_entropic_singularity);`n" +
    "    RegisterSpellScript(spell_wcme_b26a_eternity);`n" +
    "    RegisterSpellScript(spell_wcme_b26a_eternity_wave);`n" +
    "    RegisterSpellScript(spell_wcme_b26a_eternity_mana);`n" +
    "    new wcme_b26a_spell_mods();`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 26 group B (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Flare Breaker (907560-907568, also taught by Mystic Enchant 852091): a Devastate copy (Sunder Armor, the damage per
#   Sunder stack and the Firestrike school already work), but the two-handed clause had no code: the id-based
#   Devastate 80% check (fix wave 1 D) does not list it. spell_wcme_b26b_flare_breaker sets the spell's weapon damage
#   multiplier to 0.8 before the cast when a two-handed weapon is in the main hand, so only the weapon percentage
#   drops and the flat per-stack part stays whole, as the tooltip's own formula has it.
# - Frost Reserve (talent 282123, Mystic Enchants 1693141, 683 (81522, which also links 282123) and 1235888
#   (1582104)): the per-charge Frost bonus, its consumption and the Water Bolt refill were dummies with no code, and
#   the core rule gave Water Shield rank 1 on Summon Water Elemental whether or not the player knew it (and only for
#   31687). wcme_b26b_hooks adds the best held copy's percent (3, or 2 for 81522) per Water Shield charge to direct
#   Frost spell damage and spends one charge per damaging hit. spell_wcme_b26b_frost_reserve_summon casts the
#   highest Water Shield rank the player knows (stock or CoA) after Summon Water Elemental (31687, 1131687); the core
#   rule is off in SQL. spell_wcme_b26b_frost_reserve_water_bolt puts 282122's amount (2) of charges back on the
#   owner's Water Shield, up to its maximum, when the elemental's Waterbolt hits.
# - Frozen Flesh (talent 282218, Mystic Enchant 1693150; Epic copy 1582381 from Mystic Enchant 1235897): the mark
#   282219 (and the Epic's 1582382) had no proc row and no code, so nothing shattered. spell_wcme_b26b_frozen_flesh
#   (bound to both marks, proc rows in SQL) lets the marking player's Fire spell hits shatter the target: 282219 casts
#   Thawed Flesh 282221 and gives Fire and Ice 282222, three times; 1582382 casts Shattered Flesh 1582384, twice. The
#   count is kept on the aura and starts again when the mark is refreshed (no proc charges, so a marked player's own
#   casts cannot spend them). The two shatter spells ignore the spell level penalty so their spell power shares (SQL)
#   are whole. The Epic's Brain Freeze on Deep Freeze damage is a rule (SQL).
# - Grasp of Darkness (272954 and ranks 272971-272976; Mystic Enchant 852218): Forbidden Power 272963 was never
#   applied. spell_wcme_b26b_grasp_of_darkness sets it on the caster before each tick to one stack per living
#   Tentacle of the Old Gods the caster controls (none: removed), and removes it when the channel ends; SQL points its
#   modifiers at the tick spells. The tick spells (272958, 272965-272970) ignore the spell level penalty so their
#   0.5 spell power share (SQL) is whole.
# - Gravebound Assault (288983; its mark 288984): Gargoyle's Wrath (288946) is cast by the Gargoyle for the death
#   knight, so the mark's own damage-from-caster effect (its class mask names Gargoyle Strike and Gargoyle's Wrath)
#   already adds 100% to it, and wcme_gravebound_gargoyle added another 100% on top (4 times the damage).
#   wcme_gravebound_gargoyle now raises only the Gargoyle's own hits, which the mark cannot see (they are the pet's).
Write-Host ("Patch: ability review batch 26 group B (Flare Breaker, Frost Reserve, Frozen Flesh, Grasp of Darkness, " +
    "Gravebound Assault)")
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_WcmeEnchantScripts()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: WcmeEnchantScripts.cpp has no single: $($loader.Split("`n")[0])"
}
$gravebound = @'
// Gravebound Assault's mark (288984): the marking death knight's Gargoyle, and Unholy Commander's Gargoyle's Wrath
// (credited to the death knight), deal the mark's percentage more damage to the target.
class wcme_gravebound_gargoyle : public UnitScript
{
public:
    wcme_gravebound_gargoyle() : UnitScript("wcme_gravebound_gargoyle", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_MELEE_DAMAGE }) { }

    static uint32 Marked(Unit* target, Unit* attacker, uint32 damage, SpellInfo const* spellInfo)
    {
        if (!target || !attacker || !damage)
            return damage;
        ObjectGuid marker;
        if (attacker->IsCreature() && attacker->GetEntry() == WCME_GARGOYLE_ENTRY)
            marker = attacker->GetOwnerGUID();
        else if (spellInfo && spellInfo->Id == WCME_GARGOYLES_WRATH)
            marker = attacker->GetGUID();
        else
            return damage;
'@
$graveboundFixed = @'
// Gravebound Assault's mark (288984): the marking death knight's Gargoyle deals the mark's percentage more damage to
// the target. Gargoyle's Wrath, credited to the death knight, gets it from the mark's own class mask.
class wcme_gravebound_gargoyle : public UnitScript
{
public:
    wcme_gravebound_gargoyle() : UnitScript("wcme_gravebound_gargoyle", true,
        { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_MELEE_DAMAGE }) { }

    static uint32 Marked(Unit* target, Unit* attacker, uint32 damage)
    {
        if (!target || !attacker || !damage || !attacker->IsCreature() ||
            attacker->GetEntry() != WCME_GARGOYLE_ENTRY)
            return damage;
        ObjectGuid const marker = attacker->GetOwnerGUID();
'@
$graveboundCalls = @'
    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage > 0)
            damage = int32(std::min<uint32>(INT32_MAX, Marked(target, attacker, uint32(damage), spellInfo)));
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        damage = Marked(target, attacker, damage, nullptr);
    }
'@
$graveboundCallsFixed = @'
    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* /*spellInfo*/) override
    {
        if (damage > 0)
            damage = int32(std::min<uint32>(INT32_MAX, Marked(target, attacker, uint32(damage))));
    }

    void ModifyMeleeDamage(Unit* target, Unit* attacker, uint32& damage) override
    {
        damage = Marked(target, attacker, damage);
    }
'@
foreach ($pair in @(@($gravebound, $graveboundFixed), @($graveboundCalls, $graveboundCallsFixed))) {
    $anchor = $pair[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: wcme_gravebound_gargoyle in WcmeEnchantScripts.cpp was not found exactly once"
    }
    $text = $text.Replace($anchor, $pair[1].Replace("`r`n", "`n"))
}
$class = @'
// Wildcard (patch 55): ability review batch 26 group B (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB26B
{
static constexpr float FlareBreakerTwoHanderShare = 0.8f;
static constexpr uint32 FrostReserve = 282123;
static constexpr uint32 FrostReserveRefill = 282122;
static constexpr std::array<uint32, 3> FrostReserveCopies = { 282123, 1582104, 81522 };
static constexpr std::array<uint32, 18> WaterShieldRanks = { 57960, 1157960, 33736, 1133736, 24398, 1124398, 52138,
    1152138, 52136, 1152136, 52134, 1152134, 52131, 1152131, 52129, 1152129, 52127, 1152127 };
static constexpr uint32 FrozenFleshMark = 282219;
static constexpr uint32 FrozenFleshEpicMark = 1582382;
static constexpr uint32 ThawedFlesh = 282221;
static constexpr uint32 FireAndIce = 282222;
static constexpr uint32 ShatteredFlesh = 1582384;
static constexpr uint8 FrozenFleshShatters = 3;
static constexpr uint8 FrozenFleshEpicShatters = 2;
static constexpr uint32 ForbiddenPower = 272963;
static constexpr std::array<uint32, 7> TentacleSummons = { 572302, 272951, 284809, 965446, 992728, 1588181, 1571328 };
static constexpr std::array<uint32, 9> LevelPenaltyFree = { 272958, 272965, 272966, 272967, 272968, 272969, 272970,
    282221, 1582384 };

static Aura* WaterShield(Unit const* unit)
{
    AuraEffect* shield = unit->GetAuraEffect(SPELL_AURA_PROC_TRIGGER_SPELL, SPELLFAMILY_SHAMAN, 0, 0x20, 0);
    return shield ? shield->GetBase() : nullptr;
}

static int32 FrostReservePct(Unit const* unit)
{
    int32 pct = 0;
    for (uint32 copy : FrostReserveCopies)
        if (AuraEffect const* effect = unit->GetAuraEffect(copy, EFFECT_0))
            pct = std::max(pct, effect->GetAmount());
    return pct;
}
}

// Frost Reserve (282123, 1582104, 81522): direct Frost damage gains per Water Shield charge and spends one.
class wcme_b26b_hooks : public UnitScript
{
public:
    wcme_b26b_hooks() : UnitScript("wcme_b26b_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    static void ApplyFrostReserve(Unit* attacker, int32& damage, SpellInfo const* spellInfo)
    {
        if (!(spellInfo->GetSchoolMask() & SPELL_SCHOOL_MASK_FROST))
            return;
        int32 const pct = WcmeB26B::FrostReservePct(attacker);
        Aura* shield = pct > 0 ? WcmeB26B::WaterShield(attacker) : nullptr;
        if (!shield || !shield->GetCharges())
            return;
        AddPct(damage, pct * shield->GetCharges());
        shield->DropCharge();
    }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage > 0 && target && attacker && spellInfo && attacker->IsPlayer())
            ApplyFrostReserve(attacker, damage, spellInfo);
    }
};

// Grasp of Darkness ticks (272958, 272965-272970) and the Frozen Flesh shatters (282221, 1582384): no level penalty.
class wcme_b26b_spell_data : public GlobalScript
{
public:
    wcme_b26b_spell_data() : GlobalScript("wcme_b26b_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (std::find(WcmeB26B::LevelPenaltyFree.begin(), WcmeB26B::LevelPenaltyFree.end(), info->Id) !=
            WcmeB26B::LevelPenaltyFree.end())
            info->IgnoreSpellLevelPenalty = true;
    }
};

// Flare Breaker (907560-907568): 80% of its weapon percentage with a two-handed weapon in the main hand.
class spell_wcme_b26b_flare_breaker : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26b_flare_breaker);

    void TwoHanderShare()
    {
        Player* player = GetCaster()->ToPlayer();
        Item const* weapon = player ? player->GetWeaponForAttack(BASE_ATTACK, true) : nullptr;
        if (weapon && weapon->GetTemplate()->InventoryType == INVTYPE_2HWEAPON)
            GetSpell()->SetScriptWeaponDamageMultiplier(WcmeB26B::FlareBreakerTwoHanderShare);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_b26b_flare_breaker::TwoHanderShare);
    }
};

// Summon Water Elemental (31687, 1131687): Frost Reserve (282123) gives the highest Water Shield rank the caster knows.
class spell_wcme_b26b_frost_reserve_summon : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26b_frost_reserve_summon);

    void GrantWaterShield()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !player->HasAura(WcmeB26B::FrostReserve))
            return;
        for (uint32 rank : WcmeB26B::WaterShieldRanks)
            if (player->HasSpell(rank))
            {
                player->CastSpell(player, rank, true);
                return;
            }
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_b26b_frost_reserve_summon::GrantWaterShield);
    }
};

// Waterbolt (31707, 72898, 1131707, 1172898): Frost Reserve (282123) refills the elemental owner's Water Shield.
class spell_wcme_b26b_frost_reserve_water_bolt : public SpellScript
{
    PrepareSpellScript(spell_wcme_b26b_frost_reserve_water_bolt);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB26B::FrostReserveRefill });
    }

    void Refill()
    {
        Unit* elemental = GetCaster();
        Player* owner = elemental && !elemental->IsPlayer() ?
            elemental->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!owner || !owner->HasAura(WcmeB26B::FrostReserve))
            return;
        Aura* shield = WcmeB26B::WaterShield(owner);
        if (!shield || !shield->IsUsingCharges())
            return;
        int32 const refill = sSpellMgr->AssertSpellInfo(WcmeB26B::FrostReserveRefill)->Effects[EFFECT_0].CalcValue();
        int32 const charges = std::min<int32>(shield->GetCharges() + refill, shield->CalcMaxCharges());
        if (charges > shield->GetCharges())
            shield->SetCharges(uint8(charges));
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_b26b_frost_reserve_water_bolt::Refill);
    }
};

// Frozen Flesh marks (282219, 1582382): the marking player's Fire spell hits shatter the target, 3 or 2 times.
class spell_wcme_b26b_frozen_flesh : public AuraScript
{
    PrepareAuraScript(spell_wcme_b26b_frozen_flesh);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB26B::ThawedFlesh, WcmeB26B::FireAndIce, WcmeB26B::ShatteredFlesh });
    }

    uint8 _shatters = 0;

    bool IsEpic() const
    {
        return GetId() == WcmeB26B::FrozenFleshEpicMark;
    }

    uint8 ShatterLimit() const
    {
        return IsEpic() ? WcmeB26B::FrozenFleshEpicShatters : WcmeB26B::FrozenFleshShatters;
    }

    uint32 ShatterSpell() const
    {
        return IsEpic() ? WcmeB26B::ShatteredFlesh : WcmeB26B::ThawedFlesh;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        Unit const* actor = eventInfo.GetActor();
        return _shatters < ShatterLimit() && spell && damage && actor && actor->GetGUID() == GetCasterGUID() &&
            (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_FIRE) && spell->Id != ShatterSpell() &&
            damage->GetDamage() + damage->GetAbsorb() > 0;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        ++_shatters;
        Unit* caster = GetCaster();
        if (!caster)
            return;
        caster->CastSpell(GetTarget(), ShatterSpell(), true, nullptr, aurEff);
        if (!IsEpic())
            caster->CastSpell(caster, WcmeB26B::FireAndIce, true, nullptr, aurEff);
    }

    void AfterShatter(ProcEventInfo& /*eventInfo*/)
    {
        if (_shatters >= ShatterLimit())
            Remove();
    }

    void Rearm(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _shatters = 0;
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b26b_frozen_flesh::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b26b_frozen_flesh::HandleProc, EFFECT_0,
            SPELL_AURA_ADD_PCT_MODIFIER);
        AfterProc += AuraProcFn(spell_wcme_b26b_frozen_flesh::AfterShatter);
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b26b_frozen_flesh::Rearm, EFFECT_0,
            SPELL_AURA_ADD_PCT_MODIFIER, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

// Grasp of Darkness (272954, 272971-272976): a Forbidden Power stack per controlled Tentacle of the Old Gods.
class spell_wcme_b26b_grasp_of_darkness : public AuraScript
{
    PrepareAuraScript(spell_wcme_b26b_grasp_of_darkness);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB26B::ForbiddenPower });
    }

    static uint32 ControlledTentacles(Unit const* caster)
    {
        return uint32(std::count_if(caster->m_Controlled.begin(), caster->m_Controlled.end(), [](Unit const* minion)
        {
            return minion && minion->IsAlive() && std::find(WcmeB26B::TentacleSummons.begin(),
                WcmeB26B::TentacleSummons.end(), minion->GetUInt32Value(UNIT_CREATED_BY_SPELL)) !=
                WcmeB26B::TentacleSummons.end();
        }));
    }

    void Empower(AuraEffect const* /*aurEff*/)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint32 const stacks = std::min<uint32>(ControlledTentacles(caster),
            sSpellMgr->AssertSpellInfo(WcmeB26B::ForbiddenPower)->StackAmount);
        if (!stacks)
        {
            caster->RemoveAurasDueToSpell(WcmeB26B::ForbiddenPower, caster->GetGUID());
            return;
        }
        caster->CastSpell(caster, WcmeB26B::ForbiddenPower, true);
        if (Aura* power = caster->GetAura(WcmeB26B::ForbiddenPower, caster->GetGUID()))
        {
            power->SetStackAmount(uint8(stacks));
            power->RefreshDuration();
        }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasDueToSpell(WcmeB26B::ForbiddenPower, caster->GetGUID());
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b26b_grasp_of_darkness::Empower, EFFECT_2,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b26b_grasp_of_darkness::HandleRemove, EFFECT_2,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$register = "    new wcme_b26b_hooks();`n" +
    "    new wcme_b26b_spell_data();`n" +
    "    RegisterSpellScript(spell_wcme_b26b_flare_breaker);`n" +
    "    RegisterSpellScript(spell_wcme_b26b_frost_reserve_summon);`n" +
    "    RegisterSpellScript(spell_wcme_b26b_frost_reserve_water_bolt);`n" +
    "    RegisterSpellScript(spell_wcme_b26b_frozen_flesh);`n" +
    "    RegisterSpellScript(spell_wcme_b26b_grasp_of_darkness);`n"
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 27 group A (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Harnessed Energy (283730, Mystic Enchant 1693223; 977745 links to it): Arcane Blast still put its stacking debuff
#   (36032, CoA 1136032) on you, and the core's rule recast the charge buff 283732 at full charges on every cast, whose
#   charges were never spent. spell_mage_arcane_blast now gives one Harnessed Energy charge per Arcane Blast (at most
#   its 5, timer refreshed) in place of the debuff while the talent is held (the core's rule is set to chance 0 in the
#   batch's SQL). spell_wcme_b27a_harnessed_energy (on 283732) spends a charge on each Arcane damage spell other than
#   Arcane Blast; a channel (Arcane Missiles) spends it when the channel ends, so its missiles keep the bonus.
# - Hastened Strikes (283227, Mystic Enchant 1692960): the crit buff 283229 was never given, the cooldown cut reached
#   only the stock Sweeping Strikes and only from auto attacks. spell_wcme_b27a_hastened_strikes takes 2 sec (283228's
#   value) off both Sweeping Strikes on a melee hit, at most once a second (its proc row);
#   spell_wcme_b27a_hastened_strikes_crit gives 283229 while either Sweeping Strikes lasts;
#   spell_wcme_b27a_hastened_strikes_sweep keeps the primary target (your current victim) among the stock strike's
#   (997604) 5 targets. That is the only "hits your primary target" part: the CoA Sweeping Strikes' extra attack is
#   left as it is (sending it to the primary target when alone would copy every hit's damage).
# - Ice Barrage (272427, Mystic Enchant 1692579): it only lent the Legendary twin 1570523 (Frostbolt and Frostfire Bolt,
#   endless Icicles, a different damage formula). spell_wcme_b27a_ice_barrage stores Icicles (985142 chain) from Cone of
#   Cold, Deep Freeze's damage (stock and CoA), Frostbolt, Frostfire Bolt (one per cast) and Ray of Frost (one per
#   damage tick, so up to 5 per channel), up to 5 for 20 sec, and Ice Lance launches them one every 0.1 sec as 830445
#   hits of 3.45 per level plus 830445's value plus 0.33 of spell power plus 0.2145 of attack power; no Icicle is
#   gained while they launch.
# - Lunar Spirits (282353, Mystic Enchant 1693048): it only lent twin 84535 (Moonfire on 3 enemies, Moonfire 90%
#   weaker).
#   spell_wcme_b27a_lunar_spirits: an Arcane Missiles hit on an enemy with your Moonfire puts Lunar Spirits (282358) on
#   up to 5 enemies within 10 yards of it, the struck enemy first (282354's target count and radius).
# - Lunar Synergy (282083, Mystic Enchant 4288): Arcane Missiles damage never reached Eclipse (its proc row turns away
#   triggered spells), and 282082's Owlkin Frenzy effect set the buff to 0.25 sec instead of adding 0.25 sec.
#   aura_ascension_eclipse now takes Arcane Missiles damage as a Lunar Eclipse trigger while Lunar Synergy is held
#   (every other triggered spell is still turned away); so does the CoA Eclipse's spell_ascension_reborn_eclipse, which
#   keeps its Wrath and Starfire critical-hit filter in code now that file 346's proc row drops it;
#   spell_wcme_b27a_lunar_synergy_extend adds 282082's 0.5 sec to
#   Lunar Eclipse and 0.25 sec to Owlkin Frenzy (stock and CoA copies of both).
Write-Host ("Patch: ability review batch 27 group A (Harnessed Energy, Hastened Strikes, Ice Barrage, " +
    "Lunar Spirits, Lunar Synergy)")
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$blastStack = "        GetCaster()->CastSpell(GetCaster(), _triggerSpellId, TRIGGERED_FULL_MASK);`n"
Edit-Core 'core/src/server/scripts/Spells/spell_mage.cpp' $blastStack (@'
        // Wildcard (patch 55): with Harnessed Energy (283730) Arcane Blast adds a Harnessed Energy charge (283732, at
        // most its own number) in place of its stacking debuff.
        Unit* caster = GetCaster();
        if (caster->HasAura(283730))
        {
            if (Aura* energy = caster->GetAura(283732))
            {
                energy->ModCharges(1);
                energy->RefreshDuration();
            }
            else
            {
                caster->CastSpell(caster, 283732, TRIGGERED_FULL_MASK);
                if (Aura* fresh = caster->GetAura(283732))
                    fresh->SetCharges(1);
            }
            return;
        }

'@ + $blastStack) 'the debuff cast in spell_mage_arcane_blast::HandleAfterCast'

$talentProcs = 'core/src/server/coa/AscensionTalentDataProcs.cpp'
$procIncludes = "#include `"ScriptMgr.h`"`n#include `"SpellAuraEffects.h`"`n"
$withSpell = "#include `"ScriptMgr.h`"`n#include `"Spell.h`"`n#include `"SpellAuraEffects.h`"`n"
Edit-Core $talentProcs $procIncludes $withSpell 'the ScriptMgr and SpellAuraEffects includes of the talent procs'
$solarCheck = "    bool CheckSolar(AuraEffect const*, ProcEventInfo& event)`n    {`n" +
    "        return Ready(event, SPELL_SCHOOL_MASK_ARCANE, _solarReady);`n"
Edit-Core $talentProcs $solarCheck (@'
    // Wildcard (patch 55): the proc row lets triggered spells through for Lunar Synergy (282083) only, whose Arcane
    // Missiles damage can trigger Lunar Eclipse; every other triggered spell is turned away as the row used to.
    bool SynergyMissile(ProcEventInfo& event) const
    {
        SpellInfo const* spell = event.GetSpellInfo();
        return spell && spell->SpellFamilyName == SPELLFAMILY_MAGE && (spell->SpellFamilyFlags[0] & 0x200000) &&
            spell->SpellName[0] && std::string_view(spell->SpellName[0]).starts_with("Arcane Missile") &&
            spell->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE) && GetTarget()->HasAura(282083);
    }

    static bool TurnedAway(ProcEventInfo& event)
    {
        Spell const* spell = event.GetProcSpell();
        return spell && spell->IsTriggered() && !spell->GetSpellInfo()->HasAttribute(SPELL_ATTR3_NOT_A_PROC);
    }

    bool CheckSolar(AuraEffect const*, ProcEventInfo& event)
    {
        return !TurnedAway(event) && Ready(event, SPELL_SCHOOL_MASK_ARCANE, _solarReady);

'@) 'aura_ascension_eclipse::CheckSolar'
$lunarCheck = "        return Ready(event, SPELL_SCHOOL_MASK_NATURE, _lunarReady);`n"
Edit-Core $talentProcs $lunarCheck (@'
        if (SynergyMissile(event))
            return GameTime::GetGameTimeMS() >= _lunarReady && !InEclipse();
        return !TurnedAway(event) && Ready(event, SPELL_SCHOOL_MASK_NATURE, _lunarReady);

'@) 'the return of aura_ascension_eclipse::CheckLunar'

$rebornDruid = 'core/src/server/coa/AscensionWarcraftRebornDruid.cpp'
Edit-Core $rebornDruid "#include <utility>`n" "#include <string_view>`n#include <utility>`n" `
    'the utility include of AscensionWarcraftRebornDruid.cpp'
$rebornReady = "        return procSpell && procSpell->SpellFamilyName == SPELLFAMILY_DRUID && " +
    "(procSpell->SpellFamilyFlags[0] & spellFlag) &&`n"
Edit-Core $rebornDruid $rebornReady (@'
        // Wildcard (patch 55): file 346's proc row drops the core row's druid family and critical-hit filter and lets
        // triggered spells through for Lunar Synergy; Wrath and Starfire keep both filters here.
        return procSpell && procSpell->SpellFamilyName == SPELLFAMILY_DRUID &&
            (procSpell->SpellFamilyFlags[0] & spellFlag) && (eventInfo.GetHitMask() & PROC_HIT_CRITICAL) &&
            !TurnedAway(eventInfo) &&

'@) 'the druid check in spell_ascension_reborn_eclipse::Ready'
$rebornLunar = "        return Ready(eventInfo, WRATH_FLAG, _lunarReady);`n"
Edit-Core $rebornDruid $rebornLunar (@'
        if (SynergyMissile(eventInfo))
            return GameTime::GetGameTimeMS() >= _lunarReady && !InEclipse();
        return Ready(eventInfo, WRATH_FLAG, _lunarReady);

'@) 'the return of spell_ascension_reborn_eclipse::CheckLunar'
$rebornInEclipse = "        return GetTarget()->HasAura(ECLIPSE_SOLAR) || GetTarget()->HasAura(ECLIPSE_LUNAR);`n    }`n"
Edit-Core $rebornDruid $rebornInEclipse ($rebornInEclipse + @'

    // Wildcard (patch 55): Lunar Synergy (282083) lets Arcane Missiles damage trigger Lunar Eclipse, as on the stock
    // Eclipse (aura_ascension_eclipse).
    bool SynergyMissile(ProcEventInfo& eventInfo) const
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && spell->SpellFamilyName == SPELLFAMILY_MAGE && (spell->SpellFamilyFlags[0] & 0x200000) &&
            spell->SpellName[0] && std::string_view(spell->SpellName[0]).starts_with("Arcane Missile") &&
            spell->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE) && GetTarget()->HasAura(282083);
    }

    static bool TurnedAway(ProcEventInfo& eventInfo)
    {
        Spell const* spell = eventInfo.GetProcSpell();
        return spell && spell->IsTriggered() && !spell->GetSpellInfo()->HasAttribute(SPELL_ATTR3_NOT_A_PROC);
    }

'@) 'spell_ascension_reborn_eclipse::InEclipse'

$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
Edit-Core $file "#include `"DynamicObject.h`"`n" "#include `"DynamicObject.h`"`n#include `"GameTime.h`"`n" `
    'the DynamicObject include of AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
$register = "    new wcme_b26a_spell_mods();`n"
foreach ($anchor in @($loader, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single: $($anchor.Split("`n")[0])"
    }
}
$classes = @'
// Wildcard (patch 55): ability review batch 27 group A (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB27A
{
static constexpr uint32 HarnessedEnergy = 283732;
static constexpr uint32 ArcaneBlastFlag0 = 0x20000000;
static constexpr Milliseconds ChannelPoll = 250ms;
static constexpr uint32 HastenedStrikes = 283227;
static constexpr uint32 SweepingCooldownCut = 283228;
static constexpr uint32 CriticalSwings = 283229;
static constexpr std::array<uint32, 2> SweepingStrikes = { 12328, 1112328 };
static constexpr uint32 IceBarrageTwin = 1570523;
static constexpr uint32 Icicle = 830445;
static constexpr int32 IcicleDuration = 20000;
static constexpr uint32 IcicleInterval = 100;
static constexpr float IcicleDamagePerLevel = 3.45f;
static constexpr float IcicleSpellPower = 0.33f;
static constexpr float IcicleAttackPower = 0.2145f;
static constexpr std::array<uint32, 43> TwinIcicleSources = { 116, 205, 837, 7322, 8406, 8407, 8408, 10179, 10180,
    10181, 25304, 27071, 27072, 38697, 42841, 42842, 1100116, 1100205, 1100837, 1107322, 1108406, 1108407, 1108408,
    1110179, 1110180, 1110181, 1125304, 1127071, 1127072, 1138697, 1142841, 1142842, 44614, 44660, 44661, 44662, 44663,
    44664, 47610, 1144614, 1144616, 1144617, 1144618 };
static constexpr std::array<uint32, 29> OtherIcicleSources = { 120, 182, 8492, 10159, 10160, 10161, 27087, 42930,
    42931, 688208, 688209, 688210, 688211, 1100120, 1108492, 1110159, 1110160, 1110161, 1127087, 1142930, 1142931,
    71757, 71790, 71791, 71792, 71793, 1171757, 1171758, 984514 };
static constexpr std::array<uint32, 14> IceLances = { 30455, 30483, 30484, 42913, 42914, 300908, 300909, 1130455,
    1130456, 1130457, 1142913, 1142914, 1142915, 1142916 };
static constexpr uint32 LunarSpiritsReach = 282354;
static constexpr uint32 LunarSpirits = 282358;
static constexpr uint32 MoonfireFlag0 = 0x2;
static constexpr std::array<uint32, 2> LunarEclipses = { 48518, 1148518 };
static constexpr std::array<uint32, 2> OwlkinFrenzies = { 48391, 1148391 };

template <std::size_t N>
static bool Listed(std::array<uint32, N> const& ids, uint32 id)
{
    return std::find(ids.begin(), ids.end(), id) != ids.end();
}

static bool ArcaneMissileHit(SpellInfo const* spell)
{
    return spell->SpellFamilyName == SPELLFAMILY_MAGE && (spell->SpellFamilyFlags[0] & 0x200000) &&
        spell->SpellName[0] && std::string_view(spell->SpellName[0]).starts_with("Arcane Missile") &&
        spell->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE);
}

static bool DealsDamage(SpellInfo const* spell)
{
    return spell->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE) || spell->HasEffect(SPELL_EFFECT_WEAPON_DAMAGE) ||
        spell->HasEffect(SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL) || spell->HasEffect(SPELL_EFFECT_NORMALIZED_WEAPON_DMG) ||
        spell->HasEffect(SPELL_EFFECT_WEAPON_PERCENT_DAMAGE) || spell->HasEffect(SPELL_EFFECT_HEALTH_LEECH) ||
        spell->HasAura(SPELL_AURA_PERIODIC_DAMAGE) || spell->HasAura(SPELL_AURA_PERIODIC_LEECH);
}

static uint8 StoredIcicles(Unit const* mage)
{
    for (uint8 count = ICICLES.size(); count > 0; --count)
        if (mage->GetAuraApplication(ICICLES[count - 1]))
            return count;
    return 0;
}

static void LaunchIcicle(Unit* mage, ObjectGuid victim)
{
    Unit* enemy = ObjectAccessor::GetUnit(*mage, victim);
    if (!enemy || !enemy->IsAlive() || !mage->IsAlive())
        return;
    int32 damage = int32(IcicleDamagePerLevel * mage->GetLevel() +
        sSpellMgr->AssertSpellInfo(Icicle)->Effects[EFFECT_0].BasePoints + 1 +
        IcicleSpellPower * mage->SpellBaseDamageBonusDone(SPELL_SCHOOL_MASK_FROST) +
        IcicleAttackPower * mage->GetTotalAttackPowerValue(BASE_ATTACK));
    mage->CastCustomSpell(enemy, Icicle, &damage, nullptr, nullptr, true);
}

static void Extend(Unit* unit, std::array<uint32, 2> const& auras, int32 time)
{
    for (uint32 id : auras)
        if (AuraApplication* application = unit->GetAuraApplication(id))
        {
            Aura* aura = application->GetBase();
            int32 const lasts = aura->GetDuration() + time;
            if (lasts > aura->GetMaxDuration())
                aura->SetMaxDuration(lasts);
            aura->SetDuration(lasts);
        }
}

class ChannelSpend : public BasicEvent
{
public:
    ChannelSpend(Unit* mage, uint32 channel) : _mage(mage), _channel(channel) { }

    bool Execute(uint64 /*time*/, uint32 /*diff*/) override
    {
        Spell const* current = _mage->GetCurrentSpell(CURRENT_CHANNELED_SPELL);
        if (current && current->GetSpellInfo()->Id == _channel)
            _mage->m_Events.AddEventAtOffset(new ChannelSpend(_mage, _channel), ChannelPoll);
        else if (Aura* energy = _mage->GetAura(HarnessedEnergy))
            energy->DropCharge(AURA_REMOVE_BY_EXPIRE);
        return true;
    }

private:
    Unit* _mage;
    uint32 _channel;
};
}

// Harnessed Energy (283732): every Arcane damage spell but Arcane Blast uses a charge; a channel (Arcane Missiles)
// uses it when the channel ends, so its missiles keep the bonus.
class spell_wcme_b27a_harnessed_energy : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27a_harnessed_energy);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell || !(spell->GetSchoolMask() & SPELL_SCHOOL_MASK_ARCANE) ||
            (spell->SpellFamilyName == SPELLFAMILY_MAGE && (spell->SpellFamilyFlags[0] & WcmeB27A::ArcaneBlastFlag0)))
            return false;
        if (spell->IsChanneled() && spell->HasAura(SPELL_AURA_PERIODIC_TRIGGER_SPELL))
        {
            GetTarget()->m_Events.AddEventAtOffset(new WcmeB27A::ChannelSpend(GetTarget(), spell->Id),
                WcmeB27A::ChannelPoll);
            return false;
        }
        return WcmeB27A::DealsDamage(spell);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b27a_harnessed_energy::CheckProc);
    }
};

// Hastened Strikes (283227): a melee hit takes 283228's 2 sec off both Sweeping Strikes, at most once a second.
class spell_wcme_b27a_hastened_strikes : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27a_hastened_strikes);

    void CutCooldown(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        Player* warrior = GetTarget()->ToPlayer();
        if (!warrior)
            return;
        SpellInfo const* cutter = sSpellMgr->AssertSpellInfo(WcmeB27A::SweepingCooldownCut);
        int32 const cut = cutter->Effects[EFFECT_0].CalcValue(warrior);
        for (uint32 sweeping : WcmeB27A::SweepingStrikes)
            if (warrior->HasSpellCooldown(sweeping))
                ModifyAscensionCooldown(warrior, sweeping, cut, false);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_b27a_hastened_strikes::CutCooldown, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Sweeping Strikes (12328, 1112328): with Hastened Strikes you have Critical Swings (283229) while it lasts.
class spell_wcme_b27a_hastened_strikes_crit : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27a_hastened_strikes_crit);

    void Grant(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* warrior = GetTarget();
        if (!warrior->HasAura(WcmeB27A::HastenedStrikes))
            return;
        if (Aura* crit = warrior->AddAura(WcmeB27A::CriticalSwings, warrior))
        {
            crit->SetMaxDuration(GetAura()->GetMaxDuration());
            crit->SetDuration(GetAura()->GetDuration());
        }
    }

    void End(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* warrior = GetTarget();
        for (uint32 sweeping : WcmeB27A::SweepingStrikes)
            if (sweeping != GetId() && warrior->GetAuraApplication(sweeping))
                return;
        warrior->RemoveAurasDueToSpell(WcmeB27A::CriticalSwings);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b27a_hastened_strikes_crit::Grant, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b27a_hastened_strikes_crit::End, EFFECT_0, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Sweeping Strike (997604): with Hastened Strikes the primary target (the caster's victim) is always one of its
// targets.
class spell_wcme_b27a_hastened_strikes_sweep : public SpellScript
{
    PrepareSpellScript(spell_wcme_b27a_hastened_strikes_sweep);

    void KeepPrimary(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Unit* primary = caster ? caster->GetVictim() : nullptr;
        if (!caster || !primary || primary == caster || !primary->IsAlive() ||
            !caster->HasAura(WcmeB27A::HastenedStrikes) || !caster->IsValidAttackTarget(primary))
            return;
        targets.remove(primary);
        int32 const most = int32(GetSpellInfo()->MaxAffectedTargets) +
            caster->GetTotalAuraModifierByAffectMask(SPELL_AURA_MOD_MAX_AFFECTED_TARGETS, GetSpellInfo());
        if (most > 0 && targets.size() >= std::size_t(most))
            Acore::Containers::RandomResize(targets, std::size_t(most - 1));
        targets.push_back(primary);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_b27a_hastened_strikes_sweep::KeepPrimary,
            EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// Ice Barrage (272427): Cone of Cold, Deep Freeze, Frostbolt, Frostfire Bolt and Ray of Frost damage stores an Icicle
// (one per cast, Ray of Frost one per damage tick; up to 5, 20 sec); Ice Lance damage launches them one by one, and
// none is stored while they launch.
// Frostbolt, Frostfire Bolt and Ice Lance are left to the Legendary twin (1570523) when you also hold it.
class spell_wcme_b27a_ice_barrage : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27a_ice_barrage);

    TimePoint _launchingUntil{};
    TimePoint _lastCastAt{};
    uint32 _lastSpell = 0;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!damage || !damage->GetDamage() || !spell || !eventInfo.GetActionTarget())
            return false;
        if (WcmeB27A::Listed(WcmeB27A::OtherIcicleSources, spell->Id))
            return true;
        if (GetTarget()->HasAura(WcmeB27A::IceBarrageTwin))
            return false;
        return WcmeB27A::Listed(WcmeB27A::TwinIcicleSources, spell->Id) ||
            WcmeB27A::Listed(WcmeB27A::IceLances, spell->Id);
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* mage = GetTarget();
        uint32 const id = eventInfo.GetSpellInfo()->Id;
        TimePoint const now = GameTime::Now();
        if (id == _lastSpell && now == _lastCastAt)
            return;
        _lastSpell = id;
        _lastCastAt = now;
        if (WcmeB27A::Listed(WcmeB27A::IceLances, id))
            Launch(mage, eventInfo.GetActionTarget(), now);
        else if (now >= _launchingUntil)
            Store(mage);
    }

    static void Store(Unit* mage)
    {
        uint8 const stored = WcmeB27A::StoredIcicles(mage);
        if (stored && stored < ICICLES.size())
            mage->RemoveAurasDueToSpell(ICICLES[stored - 1]);
        Aura* icicles = stored == ICICLES.size() ? mage->GetAura(ICICLES[stored - 1]) :
            mage->AddAura(ICICLES[stored], mage);
        if (!icicles)
            return;
        icicles->SetMaxDuration(WcmeB27A::IcicleDuration);
        icicles->SetDuration(WcmeB27A::IcicleDuration);
    }

    void Launch(Unit* mage, Unit* enemy, TimePoint now)
    {
        uint8 const stored = WcmeB27A::StoredIcicles(mage);
        if (!stored)
            return;
        mage->RemoveAurasDueToSpell(ICICLES[stored - 1]);
        _launchingUntil = now + Milliseconds(stored * WcmeB27A::IcicleInterval);
        ObjectGuid const victim = enemy->GetGUID();
        for (uint8 i = 0; i < stored; ++i)
            mage->m_Events.AddEventAtOffset([mage, victim]() { WcmeB27A::LaunchIcicle(mage, victim); },
                Milliseconds(1 + i * WcmeB27A::IcicleInterval));
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b27a_ice_barrage::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b27a_ice_barrage::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// Lunar Spirits (282353): an Arcane Missiles hit on an enemy with your Moonfire puts Lunar Spirits (282358) on up to
// 5 enemies within 10 yards of it (282354's numbers), the struck enemy first.
class spell_wcme_b27a_lunar_spirits : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27a_lunar_spirits);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* struck = eventInfo.GetActionTarget();
        return spell && struck && struck != GetTarget() && WcmeB27A::ArcaneMissileHit(spell) &&
            struck->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_DRUID, WcmeB27A::MoonfireFlag0, 0, 0,
                GetTarget()->GetGUID());
    }

    void Unleash(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* mage = GetTarget();
        Unit* struck = eventInfo.GetActionTarget();
        SpellInfo const* reach = sSpellMgr->AssertSpellInfo(WcmeB27A::LunarSpiritsReach);
        std::list<Unit*> enemies = EnemiesNear(struck, mage, reach->Effects[EFFECT_0].CalcRadius(mage));
        enemies.remove(struck);
        enemies.sort(Acore::ObjectDistanceOrderPred(struck));
        enemies.push_front(struck);
        if (reach->MaxAffectedTargets && enemies.size() > reach->MaxAffectedTargets)
            enemies.resize(reach->MaxAffectedTargets);
        for (Unit* enemy : enemies)
            mage->CastSpell(enemy, WcmeB27A::LunarSpirits, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b27a_lunar_spirits::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b27a_lunar_spirits::Unleash, EFFECT_0, SPELL_AURA_ANY);
    }
};

// Lunar Synergy's helper (282082): adds its 0.5 sec to Lunar Eclipse and its 0.25 sec to Owlkin Frenzy (the core's
// effect set Owlkin Frenzy to 0.25 sec).
class spell_wcme_b27a_lunar_synergy_extend : public SpellScript
{
    PrepareSpellScript(spell_wcme_b27a_lunar_synergy_extend);

    void ExtendEclipse(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* druid = GetHitUnit())
            WcmeB27A::Extend(druid, WcmeB27A::LunarEclipses, GetEffectValue());
    }

    void ExtendFrenzy(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* druid = GetHitUnit())
            WcmeB27A::Extend(druid, WcmeB27A::OwlkinFrenzies, GetEffectValue());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b27a_lunar_synergy_extend::ExtendEclipse, EFFECT_0,
            SPELL_EFFECT_ASCENSION_MODIFY_AURA_DURATION);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b27a_lunar_synergy_extend::ExtendFrenzy, EFFECT_1,
            SPELL_EFFECT_ASCENSION_REFRESH_AURA);
    }
};

'@
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b27a_harnessed_energy);`n" +
    "    RegisterSpellScript(spell_wcme_b27a_hastened_strikes);`n" +
    "    RegisterSpellScript(spell_wcme_b27a_hastened_strikes_crit);`n" +
    "    RegisterSpellScript(spell_wcme_b27a_hastened_strikes_sweep);`n" +
    "    RegisterSpellScript(spell_wcme_b27a_ice_barrage);`n" +
    "    RegisterSpellScript(spell_wcme_b27a_lunar_spirits);`n" +
    "    RegisterSpellScript(spell_wcme_b27a_lunar_synergy_extend);`n")
Set-Content $file $text -NoNewline
}



# ---- Ability review, batch 27 group B (18 Dec 2026). Bound in the batch's sql/enchants rows.
# - Nature's Fervor (talent 272282, Mystic Enchant 1692572; Legendary 965283 from Mystic Enchant 3567): nothing gave the
#   talent's buff, and file 003 linked the talent to the unrelated Thrash enchant 1570238.
#   spell_wcme_b27b_natures_fervor (272282) gives Nature's Fervor (272293, shown) and its hidden carrier 272283 when a
#   Lacerate lands on a target at full stacks (given after that hit's own procs, so the Lacerate that spends the buff
#   can give it again, as the Legendary's own rule does).
#   spell_wcme_b27b_natures_fervor_empowered (272283 and the Legendary's 965284) spends the buff on the next Mangle
#   (Bear), Faerie Fire (Feral) or Lacerate: Mangle puts Torn to Scraps on the target (272286; the Legendary's 965183),
#   Faerie Fire gives Favor of the Sprites (272287; the Legendary's 965185, 8 sec as its text says), Lacerate keeps the
#   carrier's own damage modifier and threat buff (272280). The Legendary had only its Lacerate part, used up by any
#   ability.
# - Pack Alpha (talent 281402, Mystic Enchant 1693069; Epics 81139 and 1579878): stock Feral Spirit (51533) gave Pack
#   Alpha's haste (954221) to everyone, the CoA Feral Spirit (1151533) never did, and the two holders were linked to the
#   Epic 1579878, whose cooldown cut names only the CoA Feral Spirit. spell_wcme_b27b_pack_alpha_summon keeps 51533's
#   haste for Pack Alpha holders only; spell_wcme_b27b_pack_alpha_coa_summon gives it on 1151533.
#   spell_wcme_b27b_pack_alpha (281402, 81139): a Stormstrike or Lava Lash hit (once per strike) extends the haste by 1
#   sec (1.5 for 81139) and cuts the cooldown of either Feral Spirit by 3 sec (5 for 81139); a holder of both gets
#   only the Epic's larger values, not both.
#   spell_wcme_b27b_pack_alpha_epic_payload (2414046) makes the Epic 1579878's 5 sec cut reach stock Feral Spirit too.
# - Pyroclasmic Shadows (276551): its granted modifiers (276548) use Ascension's against-monsters and against-players
#   ops, which the core ignores; wcme_kit_target_mods now applies them (+25%, +15% against players).
# - Ragefire Cleave (284950): its infused strike (284952) had a 0% weapon percentage, so it dealt no weapon damage;
#   wcme_b27b_spell_data makes it 100%, sets its flat Fire part to the tooltip's level formula and gives the weapon
#   effect (effect 2, where the core works out the whole weapon hit) the other effects' 2 chain targets, so the
#   target's nearest ally takes the full strike too. The Epic copy (982838) has its own rules in the batch's SQL.
# - Sacred Grove (280665, ranks 280668-280670): the grove gave nothing to allies inside. As the core does for the
#   Primalist copy (800180), wcme_b27b_spell_data turns the grove on allies and makes 280666 an ally aura (+25% healing
#   taken) and 280667 a heal; spell_wcme_b27b_sacred_grove keeps 280666 on each ally while inside and
#   spell_wcme_b27b_sacred_grove_recovery heals 2% of missing health. The ranks ignore the spell level penalty, so the
#   spell and attack power shares (SQL) are whole.
Write-Host ("Patch: ability review batch 27 group B (Nature's Fervor, Pack Alpha, Pyroclasmic Shadows, " +
    "Ragefire Cleave, Sacred Grove)")
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$versusAllowlist = 'id == 978644 || id == 978646 || id == 978648) &&'
$pyroclasmicShadows = "id == 978644 || id == 978646 || id == 978648 ||`n                    id == 276548) &&"
Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' $versusAllowlist $pyroclasmicShadows `
    'the allowlist in wcme_kit_target_mods::Scaled'

$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single: $($loader.Split("`n")[0])"
}
$classes = @'
// Wildcard (patch 55): ability review batch 27 group B (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB27B
{
static constexpr uint32 NaturesFervor = 272293;
static constexpr uint32 NaturesFervorCarrier = 272283;
static constexpr uint32 NaturesFervorLegendary = 965284;
static constexpr uint32 TornToScraps = 272286;
static constexpr uint32 TornToScrapsLegendary = 965183;
static constexpr uint32 FavorOfTheSprites = 272287;
static constexpr uint32 FavorOfTheSpritesLegendary = 965185;
static constexpr int32 FavorOfTheSpritesDuration = 8000;
static constexpr uint32 PackAlphaTalent = 281402;
static constexpr uint32 PackAlphaEpic = 81139;
static constexpr uint32 PackAlpha = 954221;
static constexpr uint32 FeralSpirit = 51533;
static constexpr uint32 CoaFeralSpirit = 1151533;
static constexpr int32 PackAlphaTalentExtension = 1000;
static constexpr int32 PackAlphaEpicExtension = 1500;
static constexpr int32 PackAlphaTalentCut = 3000;
static constexpr int32 PackAlphaEpicCut = 5000;
static constexpr uint32 OneStrikeMs = 500;
static constexpr uint32 RagefireStrike = 284952;
static constexpr int32 RagefireWeaponPctBase = 99;
static constexpr int32 RagefireFlatBase = 69;
static constexpr float RagefireFlatPerLevel = 5.78f;
static constexpr uint32 RagefireTargets = 2;
static constexpr std::array<uint32, 4> SacredGroveRanks = { 280665, 280668, 280669, 280670 };
static constexpr uint32 SacredGroveBlessing = 280666;
static constexpr uint32 SacredGroveRecovery = 280667;

static bool Named(SpellInfo const* spell, std::string_view name)
{
    return spell && spell->SpellName[LOCALE_enUS] && name == spell->SpellName[LOCALE_enUS];
}

static bool HasPackAlpha(Unit const* unit)
{
    return unit && (unit->HasAura(PackAlphaTalent) || unit->HasAura(PackAlphaEpic));
}

static void CutFeralSpirit(Unit* unit, int32 cut)
{
    Player* player = unit ? unit->ToPlayer() : nullptr;
    if (!player)
        return;
    for (uint32 spirit : { FeralSpirit, CoaFeralSpirit })
        if (player->GetSpellCooldownDelay(spirit))
            ModifyAscensionCooldown(player, spirit, -cut, false);
}
}

// Nature's Fervor (272282): a Lacerate on a target at full stacks gives Nature's Fervor (272293) and its carrier
// (272283), after the hit's own procs.
class spell_wcme_b27b_natures_fervor : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27b_natures_fervor);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        return target && target != GetTarget() && WcmeB27B::Named(eventInfo.GetSpellInfo(), "Lacerate");
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        Aura const* lacerate = target->GetAura(eventInfo.GetSpellInfo()->Id, owner->GetGUID());
        if (!lacerate || lacerate->GetStackAmount() < std::max<uint32>(1, lacerate->GetSpellInfo()->StackAmount))
            return;
        owner->m_Events.AddEventAtOffset([owner]()
        {
            if (!owner->IsAlive())
                return;
            owner->CastSpell(owner, WcmeB27B::NaturesFervor, true);
            owner->CastSpell(owner, WcmeB27B::NaturesFervorCarrier, true);
        }, 1ms);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b27b_natures_fervor::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b27b_natures_fervor::HandleProc);
    }
};

// Nature's Fervor carriers (272283, the Legendary's 965284): the next Mangle (Bear) tears the target's armor, the next
// Faerie Fire (Feral) gives Favor of the Sprites, the next Lacerate keeps the carrier's damage and threat parts.
class spell_wcme_b27b_natures_fervor_empowered : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27b_natures_fervor_empowered);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return WcmeB27B::Named(spell, "Lacerate") || WcmeB27B::Named(spell, "Mangle (Bear)") ||
            WcmeB27B::Named(spell, "Faerie Fire (Feral)");
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (WcmeB27B::Named(spell, "Lacerate"))
            return;
        PreventDefaultAction();
        Unit* owner = GetTarget();
        bool const legendary = GetId() == WcmeB27B::NaturesFervorLegendary;
        if (WcmeB27B::Named(spell, "Mangle (Bear)"))
        {
            if (Unit* target = eventInfo.GetActionTarget())
                if (target != owner)
                    owner->CastSpell(target, legendary ? WcmeB27B::TornToScrapsLegendary : WcmeB27B::TornToScraps,
                        true);
            return;
        }
        uint32 const favor = legendary ? WcmeB27B::FavorOfTheSpritesLegendary : WcmeB27B::FavorOfTheSprites;
        owner->CastSpell(owner, favor, true);
        if (Aura* sprites = owner->GetAura(favor, owner->GetGUID()))
        {
            sprites->SetMaxDuration(WcmeB27B::FavorOfTheSpritesDuration);
            sprites->SetDuration(WcmeB27B::FavorOfTheSpritesDuration);
        }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetId() == WcmeB27B::NaturesFervorCarrier)
            GetTarget()->RemoveAurasDueToSpell(WcmeB27B::NaturesFervor);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b27b_natures_fervor_empowered::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b27b_natures_fervor_empowered::HandleProc);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b27b_natures_fervor_empowered::HandleRemove, EFFECT_1,
            SPELL_AURA_PROC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// Pack Alpha (281402, 81139): a Stormstrike or Lava Lash hit extends Pack Alpha (954221) and cuts Feral Spirit's
// cooldown, once per strike; with both, only the Epic's larger values apply.
class spell_wcme_b27b_pack_alpha : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27b_pack_alpha);

    uint32 _lastStrike = 0;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        if (GetId() == WcmeB27B::PackAlphaTalent && GetTarget()->HasAura(WcmeB27B::PackAlphaEpic))
            return false;
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return damage && damage->GetDamage() + damage->GetAbsorb() > 0 &&
            (WcmeB27B::Named(spell, "Stormstrike") || WcmeB27B::Named(spell, "Lava Lash"));
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        uint32 const now = getMSTime();
        if (_lastStrike && getMSTimeDiff(_lastStrike, now) < WcmeB27B::OneStrikeMs)
            return;
        _lastStrike = now;
        Unit* owner = GetTarget();
        bool const epic = GetId() == WcmeB27B::PackAlphaEpic;
        if (Aura* alpha = owner->GetAura(WcmeB27B::PackAlpha, owner->GetGUID()))
        {
            int32 const lasts = alpha->GetDuration() +
                (epic ? WcmeB27B::PackAlphaEpicExtension : WcmeB27B::PackAlphaTalentExtension);
            if (lasts > alpha->GetMaxDuration())
                alpha->SetMaxDuration(lasts);
            alpha->SetDuration(lasts);
        }
        WcmeB27B::CutFeralSpirit(owner, epic ? WcmeB27B::PackAlphaEpicCut : WcmeB27B::PackAlphaTalentCut);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b27b_pack_alpha::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b27b_pack_alpha::HandleProc);
    }
};

// Feral Spirit (51533): its Pack Alpha haste (954221) is only for Pack Alpha holders.
class spell_wcme_b27b_pack_alpha_summon : public SpellScript
{
    PrepareSpellScript(spell_wcme_b27b_pack_alpha_summon);

    void Gate(SpellEffIndex effIndex)
    {
        if (!WcmeB27B::HasPackAlpha(GetCaster()))
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_b27b_pack_alpha_summon::Gate, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b27b_pack_alpha_summon::Gate, EFFECT_1,
            SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// CoA Feral Spirit (1151533): Pack Alpha holders get Pack Alpha (954221).
class spell_wcme_b27b_pack_alpha_coa_summon : public SpellScript
{
    PrepareSpellScript(spell_wcme_b27b_pack_alpha_coa_summon);

    void Grant()
    {
        Unit* caster = GetCaster();
        if (WcmeB27B::HasPackAlpha(caster))
            caster->CastSpell(caster, WcmeB27B::PackAlpha, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_b27b_pack_alpha_coa_summon::Grant);
    }
};

// Pack Alpha (Epic 1579878) cut (2414046): stock Feral Spirit (51533) too.
class spell_wcme_b27b_pack_alpha_epic_payload : public SpellScript
{
    PrepareSpellScript(spell_wcme_b27b_pack_alpha_epic_payload);

    void StockSpirit(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (player && player->GetSpellCooldownDelay(WcmeB27B::FeralSpirit))
            ModifyAscensionCooldown(player, WcmeB27B::FeralSpirit, GetEffectValue(), false);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b27b_pack_alpha_epic_payload::StockSpirit, EFFECT_1,
            SPELL_EFFECT_ASCENSION_MODIFY_COOLDOWN);
    }
};

// Sacred Grove (280665-280670): allies inside the grove have its blessing (280666) while they stay.
class spell_wcme_b27b_sacred_grove : public AuraScript
{
    PrepareAuraScript(spell_wcme_b27b_sacred_grove);

    void Bless(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        caster->CastSpell(GetTarget(), WcmeB27B::SacredGroveBlessing, TRIGGERED_FULL_MASK);
        if (Aura* blessing = GetTarget()->GetAura(WcmeB27B::SacredGroveBlessing, caster->GetGUID()))
        {
            blessing->SetMaxDuration(GetDuration());
            blessing->SetDuration(GetDuration());
        }
    }

    void Unbless(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB27B::SacredGroveBlessing, GetCasterGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b27b_sacred_grove::Bless, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b27b_sacred_grove::Unbless, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

// Sacred Grove's recovery (280667): its percent of the ally's missing health.
class spell_wcme_b27b_sacred_grove_recovery : public SpellScript
{
    PrepareSpellScript(spell_wcme_b27b_sacred_grove_recovery);

    void Missing(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (!target)
            return;
        uint64 const missing = target->GetMaxHealth() - std::min(target->GetHealth(), target->GetMaxHealth());
        uint64 const heal = missing * uint64(std::clamp(GetEffectValue(), 0, 100)) / 100;
        SetEffectValue(int32(std::min<uint64>(heal, uint64(INT32_MAX))));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b27b_sacred_grove_recovery::Missing, EFFECT_0,
            SPELL_EFFECT_HEAL);
    }
};

// Ragefire Cleave's infused strike (284952) and Sacred Grove's spells: the server data the tooltips describe.
class wcme_b27b_spell_data : public GlobalScript
{
public:
    wcme_b27b_spell_data() : GlobalScript("wcme_b27b_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == WcmeB27B::RagefireStrike)
        {
            info->Effects[EFFECT_0].BasePoints = WcmeB27B::RagefireFlatBase;
            info->Effects[EFFECT_0].RealPointsPerLevel = WcmeB27B::RagefireFlatPerLevel;
            info->Effects[EFFECT_2].BasePoints = WcmeB27B::RagefireWeaponPctBase;
            info->Effects[EFFECT_2].ChainTarget = WcmeB27B::RagefireTargets;
        }
        else if (std::find(WcmeB27B::SacredGroveRanks.begin(), WcmeB27B::SacredGroveRanks.end(), info->Id) !=
            WcmeB27B::SacredGroveRanks.end())
        {
            info->Effects[EFFECT_1].TargetB = SpellImplicitTargetInfo(TARGET_DEST_DYNOBJ_ALLY);
            info->IgnoreSpellLevelPenalty = true;
        }
        else if (info->Id == WcmeB27B::SacredGroveBlessing)
        {
            for (SpellEffectInfo& effect : info->Effects)
            {
                effect.Effect = SPELL_EFFECT_APPLY_AURA;
                effect.TargetA = SpellImplicitTargetInfo(TARGET_UNIT_TARGET_ALLY);
            }
            info->Effects[EFFECT_2].ApplyAuraName = SPELL_AURA_MOD_HEALING_PCT;
        }
        else if (info->Id == WcmeB27B::SacredGroveRecovery)
        {
            info->Effects[EFFECT_0].Effect = SPELL_EFFECT_HEAL;
            info->Effects[EFFECT_0].TargetA = SpellImplicitTargetInfo(TARGET_UNIT_TARGET_ALLY);
            info->AttributesEx2 |= SPELL_ATTR2_CANT_CRIT;
        }
    }
};

'@
$register = "    new wcme_b27b_spell_data();`n" +
    "    RegisterSpellScript(spell_wcme_b27b_natures_fervor);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_natures_fervor_empowered);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_pack_alpha);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_pack_alpha_summon);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_pack_alpha_coa_summon);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_pack_alpha_epic_payload);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_sacred_grove);`n" +
    "    RegisterSpellScript(spell_wcme_b27b_sacred_grove_recovery);`n"
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 28 group A (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Empowered Mana Shield (talent 102224-102226): its shield bonus and its rank 3 capstone had no reader.
#   spell_mage_mana_shield (stock and CoA Mana Shield) now adds the held rank's effect 0 percent to the whole shield,
#   and rank 3's capstone (effect 0 misc B, 100) adds that percent of the mage's defense rating on top. The crit part
#   is data (file 347: effect 2 becomes spell crit taken, in place of spell hit taken).
# - Molten Fury (talent 31679, 31680; Mystic Enchant 931679): Ascension's class script value 37325 had no reader.
#   The spell damage switch that serves 4919/4920 now takes 37325 too (every spell, damage over time included), and
#   MeleeDamageBonusDone gives the talent's two ranks the same bonus on weapon abilities (auto attacks excluded).
# - Frost Warding (talent 11189, 28332; Mystic Enchant 911189 and its rank 928332): the negate chance was read without
#   the caster, so the Mystic Enchant's added chance never counted; spell_mage_fire_frost_ward reads it with the mage's
#   modifiers now. Shadow Ward and Arcane Ward (stock and CoA ranks) had no negate at all:
#   spell_wcme_b28a_frost_warding gives them the stock talent's chance to negate the hit and give its damage back as
#   mana (57776). No spell power or Incanter's Absorption part is added to them.
# - Shattered Barrier (talent 44745, 54787, 854787): the capstone's haste (997627) was never given; the core's
#   shatter now gives it with the slow when rank 3 is held, and rank 3 always shatters (the roll read the first
#   icon-2945 dummy, which can be the CoA talent's 50 percent). Ice Barrier rank 9 (43039) and every CoA Ice Barrier
#   (1111426 chain) have no damage effect for the talent's bonus to raise: spell_wcme_b28a_shattered_barrier gives
#   them a hidden damage aura (1190089, file 347, 60 sec) at the talent's percent, timed to the barrier's remaining
#   duration and removed with it.
# - Thundering Blow (talent 282098, Mystic Enchant 1693047; Epic 81515): both only lent twin 1581997 (15 percent,
#   5 sec). The twin's script is registered a second time as spell_wcme_b28a_thundering_blow, which file 347 binds
#   to both (links removed from file 003); it reads each copy's own percent, caps the cut at 10 sec for them (5 for
#   the twin) and lets only the strongest copy held strike. For every copy the cut now reaches the Shockwave-family
#   spell that was cast (Shockwave, the elemental waves and Tectonic Shockwave hit through triggered halves with no
#   cooldown: the cast is the spell on cooldown that triggers the hit) and every spell in its cooldown category; the
#   cap is kept per cast (world tick and cast spell), no longer per Spell pointer, which a new cast could reuse.
Write-Host ("Patch: ability review batch 28 group A (Empowered Mana Shield, Molten Fury, Frost Warding, " +
    "Shattered Barrier, Thundering Blow)")
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$mage = 'core/src/server/scripts/Spells/spell_mage.cpp'
$manaShield = "            // +80.53% from sp bonus`n            float bonus = 0.8053f;`n`n" +
    "            bonus *= caster->SpellBaseDamageBonusDone(GetSpellInfo()->GetSchoolMask());`n" +
    "            bonus *= caster->CalculateLevelPenalty(GetSpellInfo());`n`n" +
    "            amount += int32(bonus);`n"
Edit-Core $mage $manaShield ($manaShield + @'

            // Wildcard (patch 55): Empowered Mana Shield (102224-102226) adds its effect 0 percent to the shield;
            // rank 3's capstone (effect 0 misc B) adds that percent of the mage's defense rating on top.
            for (uint32 empowered : { 102226u, 102225u, 102224u })
            {
                AuraEffect const* rank = caster->GetAuraEffect(empowered, EFFECT_0);
                if (!rank)
                    continue;
                AddPct(amount, rank->GetAmount());
                if (Player* player = caster->ToPlayer())
                    amount += CalculatePct(int32(player->GetUInt32Value(
                        static_cast<uint16>(PLAYER_FIELD_COMBAT_RATING_1) + CR_DEFENSE_SKILL)), rank->GetMiscValueB());
                break;
            }

'@) 'the spell power part of spell_mage_mana_shield::CalculateAmount'

$wardChance = "            int32 chance = talentAurEff->GetSpellInfo()->Effects[EFFECT_1].CalcValue(); " +
    "// SPELL_EFFECT_DUMMY with NO_TARGET`n"
Edit-Core $mage $wardChance (@'
            // Wildcard (patch 55): read with the mage's modifiers, so Mystic Enchant 911189's added chance counts.
            int32 chance = talentAurEff->GetSpellInfo()->Effects[EFFECT_1].CalcValue(target); // dummy, no target

'@) 'the negate chance in spell_mage_fire_frost_ward::Absorb'

$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
$moltenSpell = "            case 4920: // Molten Fury`n            case 4919:`n"
Edit-Core $unit $moltenSpell ($moltenSpell + @'
            case 37325: // Wildcard (patch 55): Ascension's Molten Fury (31679, 31680, Mystic Enchant 931679)

'@) 'the Molten Fury cases of SpellPctDamageModsDone'
$meleeScripts = "        if (spellProto && !spellProto->ValidateAttribute6SpellDamageMods(this, *i, false))`n" +
    "            continue;`n"
Edit-Core $unit $meleeScripts ($meleeScripts + @'

        // Wildcard (patch 55): Molten Fury (31679, 31680) also raises weapon ability damage below 35% health.
        if (spellProto && owner == this && (*i)->GetMiscValue() == 37325 &&
            ((*i)->GetId() == 31679 || (*i)->GetId() == 31680) &&
            victim->HasAuraState(AURA_STATE_HEALTHLESS_35_PERCENT, spellProto, this))
            AddPct(DoneTotalMod, (*i)->GetAmount());

'@) 'the class script loop of MeleeDamageBonusDone'

$shatter = "                                if (roll_chance_i(dummy->GetSpellInfo()->ProcChance))`n" +
    "                                    caster->CastSpell(target, 55080, true, nullptr, GetEffect(0));`n"
Edit-Core 'core/src/server/game/Spells/Auras/SpellAuras.cpp' $shatter (@'
                                // Wildcard (patch 55): rank 3 (854787) always shatters, even when the first
                                // dummy found is the CoA talent's (50 percent); it also gives its haste.
                                if (caster->HasAura(854787) || roll_chance_i(dummy->GetSpellInfo()->ProcChance))
                                {
                                    caster->CastSpell(target, 55080, true, nullptr, GetEffect(0));
                                    if (caster->HasAura(854787))
                                        caster->CastSpell(caster, 997627, true, nullptr, GetEffect(0));
                                }

'@) 'the Shattered Barrier cast on Ice Barrier removal'

$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$thunderingCheck = "        if (!spell || !damage || !damage->GetDamage() || !target || " +
    "spell->SpellFamilyName != SPELLFAMILY_WARRIOR ||`n" +
    "            !(spell->SpellFamilyFlags[1] & WARRIOR_SHOCKWAVE_FLAG1))`n            return false;`n"
Edit-Core $file $thunderingCheck ($thunderingCheck + @'
        // Wildcard (patch 55): only the strongest copy held strikes: talent 282098, then Epic 81515, then 1581997.
        for (uint32 stronger : { 282098u, 81515u })
        {
            if (stronger == GetId())
                break;
            if (GetTarget()->HasAura(stronger))
                return false;
        }

'@) 'the Shockwave check of spell_ascension_mystic_thundering_blow'
$thunderingMembers = "    Spell const* _shockwave = nullptr;`n    int32 _reduced = 0;`n"
Edit-Core $file $thunderingMembers ("    uint32 _castMs = 0;`n    uint32 _castSpell = 0;`n    int32 _reduced = 0;`n    GuidSet _struck;`n") `
    'the cap members of spell_ascension_mystic_thundering_blow'
$thunderingCut = "        if (shockwave != _shockwave)`n        {`n            _shockwave = shockwave;`n" +
    "            _reduced = 0;`n        }`n" +
    "        if (_reduced >= THUNDERING_BLOW_MAX_CDR_MS)`n            return;`n" +
    "        _reduced += THUNDERING_BLOW_CDR_MS;`n" +
    "        player->ModifySpellCooldown(shockwave->GetSpellInfo()->Id, -THUNDERING_BLOW_CDR_MS);`n"
Edit-Core $file $thunderingCut (@'
        // Wildcard (patch 55): the cut goes to the Shockwave-family spell that was cast (the spell that hit, or the
        // one on cooldown that triggered it, as Shockwave and the elemental waves hit through triggered halves) and
        // to every spell sharing its cooldown category. One cap per cast: a cast's targets and halves all hit in the
        // same world tick and the next cast comes a global cooldown later, so a new tick or cast spell resets it.
        uint32 const hitId = shockwave->GetSpellInfo()->Id;
        SpellInfo const* cast = nullptr;
        for (auto const& [spellId, cooldown] : player->GetSpellCooldownMap())
        {
            SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId);
            if (cooldown.itemid || !info || info->SpellFamilyName != SPELLFAMILY_WARRIOR ||
                !(info->SpellFamilyFlags[1] & WARRIOR_SHOCKWAVE_FLAG1))
                continue;
            bool triggersHit = spellId == hitId;
            for (SpellEffectInfo const& effect : info->GetEffects())
                triggersHit = triggersHit || effect.TriggerSpell == hitId;
            if (triggersHit)
            {
                cast = info;
                break;
            }
        }
        if (!cast)
            return;
        uint32 const now = uint32(GameTime::GetGameTimeMS().count());
        if (now != _castMs || cast->Id != _castSpell)
        {
            _castMs = now;
            _castSpell = cast->Id;
            _reduced = 0;
            _struck.clear();
        }
        // Each enemy counts once per cast, also when both cones of an elemental wave hit it.
        if (!_struck.insert(target->GetGUID()).second)
            return;
        // The talent 282098 and the Epic 81515 cut up to 10 sec, the twin 1581997 up to 5.
        if (_reduced >= (GetId() == 1581997 ? THUNDERING_BLOW_MAX_CDR_MS : 2 * THUNDERING_BLOW_MAX_CDR_MS))
            return;
        _reduced += THUNDERING_BLOW_CDR_MS;
        std::vector<uint32> cut = { cast->Id };
        if (uint32 const category = cast->GetCategory())
            for (auto const& [spellId, cooldown] : player->GetSpellCooldownMap())
                if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId);
                    spellId != cast->Id && !cooldown.itemid && info && info->GetCategory() == category)
                    cut.push_back(spellId);
        for (uint32 spellId : cut)
            player->ModifySpellCooldown(spellId, -THUNDERING_BLOW_CDR_MS);

'@) 'the cooldown cut of spell_ascension_mystic_thundering_blow'

$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single AddSC_AscensionMysticEnchantMechanics"
}
$classes = @'

// Wildcard (patch 55): ability review batch 28 group A (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB28A
{
static constexpr std::array<uint32, 2> FrostWardingRanks = { 28332, 11189 };
static constexpr uint32 FrostWardingMana = 57776;
static constexpr uint32 ChaosBoltIcon = 3178;
static constexpr std::array<uint32, 3> ShatteredBarrierRanks = { 854787, 54787, 44745 };
static constexpr uint32 ShatteredBarrierDamage = 1190089;

template <std::size_t N>
AuraEffect const* HeldRank(Unit const* unit, std::array<uint32, N> const& ranks, SpellEffIndex effect)
{
    for (uint32 rank : ranks)
        if (AuraEffect const* aurEff = unit->GetAuraEffect(rank, effect); aurEff && aurEff->GetId() == rank)
            return aurEff;
    return nullptr;
}
}

// Shadow Ward and Arcane Ward (stock and CoA ranks): the stock Frost Warding talent's chance to negate the hit and
// give its damage back as mana, as spell_mage_fire_frost_ward does for Fire Ward and Frost Ward.
class spell_wcme_b28a_frost_warding : public AuraScript
{
    PrepareAuraScript(spell_wcme_b28a_frost_warding);

    void Absorb(AuraEffect* aurEff, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* mage = GetTarget();
        AuraEffect const* talent = WcmeB28A::HeldRank(mage, WcmeB28A::FrostWardingRanks, EFFECT_0);
        if (!talent || !roll_chance_i(talent->GetSpellInfo()->Effects[EFFECT_1].CalcValue(mage)))
            return;
        int32 mana = int32(dmgInfo.GetDamage());
        mage->CastCustomSpell(mage, WcmeB28A::FrostWardingMana, &mana, nullptr, nullptr, true, nullptr, aurEff);
        absorbAmount = 0;
        if (!dmgInfo.GetSpellInfo() || dmgInfo.GetSpellInfo()->SpellIconID != WcmeB28A::ChaosBoltIcon)
            dmgInfo.AbsorbDamage(mana);
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_b28a_frost_warding::Absorb, EFFECT_0);
    }
};

// Ice Barrier rank 9 (43039) and the CoA Ice Barrier ranks have no damage effect for Shattered Barrier to raise:
// while one lasts, the mage has the hidden damage aura 1190089 at the held talent rank's percent, ending with it.
class spell_wcme_b28a_shattered_barrier : public AuraScript
{
    PrepareAuraScript(spell_wcme_b28a_shattered_barrier);

    void Apply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Unit* mage = GetTarget();
        AuraEffect const* talent = WcmeB28A::HeldRank(mage, WcmeB28A::ShatteredBarrierRanks, EFFECT_1);
        if (!talent)
        {
            mage->RemoveAurasDueToSpell(WcmeB28A::ShatteredBarrierDamage);
            return;
        }
        int32 bonus = talent->GetAmount();
        mage->CastCustomSpell(mage, WcmeB28A::ShatteredBarrierDamage, &bonus, nullptr, nullptr, true, nullptr, aurEff);
        Aura* damage = mage->GetAura(WcmeB28A::ShatteredBarrierDamage, mage->GetGUID());
        if (damage && GetAura()->GetDuration() > 0)
        {
            damage->SetMaxDuration(GetAura()->GetDuration());
            damage->SetDuration(GetAura()->GetDuration());
        }
    }

    void Remove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB28A::ShatteredBarrierDamage);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b28a_shattered_barrier::Apply, EFFECT_0,
            SPELL_AURA_SCHOOL_ABSORB, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b28a_shattered_barrier::Remove, EFFECT_0,
            SPELL_AURA_SCHOOL_ABSORB, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$register = "    RegisterSpellScript(spell_wcme_b28a_frost_warding);`n" +
    "    RegisterSpellScript(spell_wcme_b28a_shattered_barrier);`n" +
    "    RegisterSpellScriptWithArgs(spell_ascension_mystic_thundering_blow, `"spell_wcme_b28a_thundering_blow`");`n"
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}


# ---- Ability review, batch 28 group B (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Seal of Ebon Vengeance (288847, taught by Mystic Enchant 852461): already whole since patch C3; nothing here.
# - Blessed Hands (53660, 53661, 853661): already whole since fix wave 2 code batch 12 (wcme_w2c12_unit_hooks).
# - Sacred Shield (53601-53676, shields 58597-58638, CoA 1153601/1158597): ranks 2-4 had no script or proc row (SQL
#   in the batch's file). The Flash of Light crit bonus only looked for the rank 1 shield the target had put on
#   itself; it now reads any rank (stock or CoA) that the healing caster put on the target.
# - Seal of Righteousness (21084, the Wildcard seal): its hit adds 1 + main-hand speed x (0.0085 attack power + 0.072
#   Holy spell power), in spell_pal_seal_of_righteousness and in the Unsealed/Elemental Conviction trigger
#   (WcmeEnchantScripts TriggerSeal); off-hand auto attacks no longer trigger it. The CoA copies (1121084, 1120154)
#   keep the stock 0.022/0.044, as their own text says.
# - Ardent Defender (31850-31852; CoA 1131850-1131852): the lethal-hit save always fired and nothing ever applied its
#   lockout. The Wildcard ranks now save at 33/66/100% per rank, absorb at most 15% of maximum health, give 66234
#   (20% more healing taken) and set the 2 min lockout 66233, shared with Cheat Death (31231, and Ardent Defender's
#   lockout stops the Wildcard Cheat Death ranks) and Spirit of Redemption (Unit::Kill: no spirit form under either
#   lockout; the spirit form sets 66233 for a holder of Ardent Defender or Cheat Death). The CoA ranks keep the full
#   save with their own 90 sec lockout (1166233), as their text says. Wildcard ranks of both talents are matched by
#   spell id (31850-31852, 31228-31230), not by rank chain.
Write-Host "Patch: ability review batch 28 group B (Sacred Shield, Seal of Righteousness, Ardent Defender)"
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
$sacredCrit = "                                if (AuraEffect const* aura = GetAuraEffect(58597, 1, GetGUID()))`n" +
    "                                    crit_chance += aura->GetAmount();`n"
Edit-Core $unit $sacredCrit (@'
                                // Wildcard (patch 55): any rank of the shield, put on this target by the healer.
                                for (uint32 shield : { 58597u, 58636u, 58637u, 58638u, 1158597u })
                                    if (AuraEffect const* aura = GetAuraEffect(shield, EFFECT_1, caster->GetGUID()))
                                    {
                                        crit_chance += aura->GetAmount();
                                        break;
                                    }

'@) 'the Sacred Shield Flash of Light crit in Unit::SpellTakenCritChance'

$redemptionCheck = "        if (aurEff)`n        {`n" +
    "            // Xinef: aura_spirit_of_redemption is triggered by 27827 shapeshift`n"
Edit-Core $unit $redemptionCheck (@'
        // Wildcard (patch 55): no spirit form under Ardent Defender's (66233) or Cheat Death's (31231) lockout.
        if (aurEff && !victim->GetAuraApplication(66233) && !victim->GetAuraApplication(31231))
        {
            // Xinef: aura_spirit_of_redemption is triggered by 27827 shapeshift

'@) 'the Spirit of Redemption talent check in Unit::Kill'
$redemptionForm = "                victim->CastSpell(victim, 27827, true, nullptr, aurEff);`n"
Edit-Core $unit $redemptionForm (@'
                // Wildcard (patch 55): the spirit form sets the shared lockout for Ardent Defender or Cheat Death.
                for (uint32 saver : { 31850u, 31851u, 31852u, 31228u, 31229u, 31230u })
                    if (victim->GetAuraApplication(saver))
                    {
                        victim->AddAura(66233, victim);
                        break;
                    }

'@ + $redemptionForm) 'the Spirit of Redemption form cast in Unit::Kill'

$paladin = 'core/src/server/scripts/Spells/spell_paladin.cpp'
$righteousCheck = "        if (IsJudgementDamageSpell(eventInfo.GetSpellInfo()))`n" +
    "            return target->IsAlive();`n`n" +
    "        return target->IsAlive() && !eventInfo.GetTriggerAuraSpell() &&`n"
Edit-Core $paladin $righteousCheck (@'
        // Wildcard (patch 55): the Wildcard seal (21084) takes main-hand auto attacks only.
        if (GetId() == 21084 && !eventInfo.GetSpellInfo() && damageInfo->GetAttackType() != BASE_ATTACK)
            return false;


'@ + $righteousCheck) 'the checks in spell_pal_seal_of_righteousness::CheckProc'
$righteousDamage = "        int32 bp = std::max<int32>(0, int32((ap * 0.022f + 0.044f * holy) * " +
    "GetTarget()->GetAttackTime(BASE_ATTACK) / 1000));`n"
Edit-Core $paladin $righteousDamage (@'
        // Wildcard (patch 55): the Wildcard seal (21084) uses its own shares plus 1; the CoA copies keep stock.
        bool const wildcardSeal = GetId() == 21084;
        float const apShare = wildcardSeal ? 0.0085f : 0.022f;
        float const spShare = wildcardSeal ? 0.072f : 0.044f;
        int32 bp = std::max<int32>(0, int32((ap * apShare + spShare * holy) *
            GetTarget()->GetAttackTime(BASE_ATTACK) / 1000)) + (wildcardSeal ? 1 : 0);

'@) 'the damage of spell_pal_seal_of_righteousness::HandleProc'

$ardentAbsorb = "    void Absorb(AuraEffect* aurEff, DamageInfo& dmgInfo, uint32& absorbAmount)`n    {`n" +
    "        Unit* victim = GetTarget();`n        int32 remainingHealth = victim->GetHealth() - dmgInfo.GetDamage();`n"
Edit-Core $paladin $ardentAbsorb (@'
    // Wildcard (patch 55): the Wildcard ranks (31850-31852, by id) save at 33/66/100% and share the 2 min lockout
    // 66233 with Cheat Death (31231); the CoA ranks always save, once per 90 sec (1166233).
    int32 WildcardSaveChance() const
    {
        switch (GetId())
        {
            case 31850: return 33;
            case 31851: return 66;
            case 31852: return 100;
            default: return 0;
        }
    }

    bool IsWildcard() const
    {
        return WildcardSaveChance() > 0;
    }

    bool CanSave(Unit const* victim) const
    {
        if (!IsWildcard())
            return !victim->GetAuraApplication(PAL_SPELL_ARDENT_DEFENDER_DEBUFF) &&
                !victim->GetAuraApplication(1166233);
        if (victim->GetAuraApplication(PAL_SPELL_ARDENT_DEFENDER_DEBUFF) || victim->GetAuraApplication(31231))
            return false;
        return roll_chance_i(WildcardSaveChance());
    }


'@ + $ardentAbsorb) 'spell_pal_ardent_defender::Absorb'
$ardentLethal = "        if (remainingHealth <= 0 && " +
    "!victim->ToPlayer()->HasAura(PAL_SPELL_ARDENT_DEFENDER_DEBUFF))`n        {`n" +
    "            // Cast healing spell, completely avoid damage`n            absorbAmount = dmgInfo.GetDamage();`n"
Edit-Core $paladin $ardentLethal (@'
        if (remainingHealth <= 0 && CanSave(victim))
        {
            // Cast healing spell, completely avoid damage
            // Wildcard (patch 55): the Wildcard ranks absorb at most 15% of maximum health.
            absorbAmount = IsWildcard() ? std::min(dmgInfo.GetDamage(), victim->CountPctFromMaxHealth(15)) :
                dmgInfo.GetDamage();

'@) 'the lethal-hit branch of spell_pal_ardent_defender::Absorb'
$ardentHeal = "            victim->CastCustomSpell(PAL_SPELL_ARDENT_DEFENDER_HEAL, SPELLVALUE_BASE_POINT0, " +
    "healAmount, " +
    "victim, true, nullptr, aurEff);`n"
Edit-Core $paladin $ardentHeal ($ardentHeal + @'
            // Wildcard (patch 55): the lockout, and for the Wildcard ranks 20% more healing taken (66234).
            victim->AddAura(IsWildcard() ? uint32(PAL_SPELL_ARDENT_DEFENDER_DEBUFF) : 1166233u, victim);
            if (IsWildcard())
                victim->CastSpell(victim, 66234, true, nullptr, aurEff);

'@) 'the heal cast of spell_pal_ardent_defender::Absorb'

$cheatDeath = "        if (dmgInfo.GetDamage() < target->GetHealth() || " +
    "target->HasSpellCooldown(SPELL_ROGUE_CHEAT_DEATH_COOLDOWN) || !roll_chance_i(absorbChance))`n"
Edit-Core 'core/src/server/scripts/Spells/spell_rogue.cpp' $cheatDeath (@'
        // Wildcard (patch 55): the Wildcard ranks (31228-31230, by id) share Ardent Defender's lockout (66233).
        if ((GetId() == 31228 || GetId() == 31229 || GetId() == 31230) && target->GetAuraApplication(66233))
            return;

'@ + $cheatDeath) 'the checks in spell_rog_cheat_death::Absorb'

$triggerSeal = "            int32 const bp = std::max<int32>(0, " +
    "int32((caster->GetTotalAttackPowerValue(BASE_ATTACK) * " +
    "0.022f +`n                0.044f * holy) * caster->GetAttackTime(BASE_ATTACK) / 1000));`n"
Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' $triggerSeal (@'
            // Wildcard (patch 55): the Wildcard seal (21084) uses its own shares plus 1, as in its script.
            bool const wildcardSeal = sealId == 21084;
            int32 const bp = std::max<int32>(0, int32((caster->GetTotalAttackPowerValue(BASE_ATTACK) *
                (wildcardSeal ? 0.0085f : 0.022f) + (wildcardSeal ? 0.072f : 0.044f) * holy) *
                caster->GetAttackTime(BASE_ATTACK) / 1000)) + (wildcardSeal ? 1 : 0);

'@) 'the Seal of Righteousness damage in TriggerSeal'
}

# ---- Ability review, batch 29 group A (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Power of Light (talent 853510-853512): every rank's healing-from-attack-power and melee crit parts were dummies;
#   rank 3 had a load-time restore, but its healing part kept school mask 0, so it added nothing. The stock-shape
#   table now restores effects 0 and 1 of all three ranks (healing on every magic school, like the unused copies
#   853514-853516). Rank 3's capstone (8% of base mana, 853513) fired on every helpful spell: file 348 gives it a
#   heal-only proc row and spell_wcme_b29a_power_of_light lets it fire only on an untriggered heal with a cast time
#   that the paladin casts on himself.
# - Sheath of Light (talent 53501-53503): the tooltip gives half the percent, doubled for single-target heals; the
#   stock script always gave the full percent. Heals that reach more than one target (area or chain) now give half.
#   Effects 0 and 2 stay dummies: this card has no spell power part (that is Power of Light's).
# - Vampiric Embrace (15286): spell_wcme_b29a_vampiric_embrace_heal (heal 15290) caps each heal at 5% of the
#   priest's maximum health and keeps the party share off the priest (it healed the priest twice). It is usable in
#   every shapeshift form, as its tooltip says: SpellInfo::CheckShapeshift refused it in Tree of Wrath (form 48, a Hero
#   gets it from Legendary 86438) and in forms that allow only their own spells.
# - Remorseless Attacks (talent 14144, 14148; Mystic Enchant 1314148): rank 2's capstone had no reader;
#   spell_wcme_b29a_remorseless_attacks refreshes the rogue's Slice and Dice to its 5 combo point length when the
#   talent triggers. The Mystic Enchant no longer triggers while the talent is known
#   (spell_wcme_b29a_remorseless_enchant).
# - Killing Spree (51690): its strikes (57841, 57842) and Mass Killing Spree's splash copy of the main-hand strike
#   (1190030) now get the +50% with daggers the tooltip gives (195%).
Write-Host ("Patch: ability review batch 29 group A (Power of Light, Sheath of Light, Vampiric Embrace, " +
    "Remorseless Attacks, Killing Spree)")
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$shapes = 'core/src/server/coa/AscensionStockScriptShapes.h'
$restores = "constexpr Restore RESTORES[] = {`n"
Edit-Core $shapes $restores (@'
constexpr std::int32_t MAGIC_SCHOOLS = 126;

constexpr Restore HealingFromAttackPower(std::uint32_t spellId)
{
    return { spellId, 0, { ANY, AURA_DUMMY, ANY },
        { KEEP, AURA_MOD_SPELL_HEALING_OF_ATTACK_POWER, KEEP, KEEP, KEEP, KEEP, KEEP, KEEP, MAGIC_SCHOOLS } };
}

constexpr Restore MeleeCrit(std::uint32_t spellId)
{
    return { spellId, 1, { ANY, AURA_DUMMY, ANY }, { KEEP, AURA_MOD_WEAPON_CRIT_PERCENT } };
}


'@ + $restores) 'the RESTORES table of the stock-shape restores'
$powerOfLight = "    { 853512, 0, { ANY, AURA_DUMMY, ANY }, { KEEP, AURA_MOD_SPELL_HEALING_OF_ATTACK_POWER } },`n" +
    "    { 853512, 1, { ANY, AURA_DUMMY, ANY }, { KEEP, AURA_MOD_WEAPON_CRIT_PERCENT } },`n"
Edit-Core $shapes $powerOfLight (@'
    HealingFromAttackPower(853510), MeleeCrit(853510), HealingFromAttackPower(853511), MeleeCrit(853511),
    HealingFromAttackPower(853512), MeleeCrit(853512),

'@) 'the Power of Light rank 3 restores'

$sheath = "        SpellInfo const* spellInfo = sSpellMgr->AssertSpellInfo(SPELL_PALADIN_SHEATH_OF_LIGHT_HOT);`n" +
    "        int32 amount = CalculatePct(static_cast<int32>(eventInfo.GetHealInfo()->GetHeal()), " +
    "aurEff->GetAmount());`n"
Edit-Core 'core/src/server/scripts/Spells/spell_paladin.cpp' $sheath (@'
        SpellInfo const* spellInfo = sSpellMgr->AssertSpellInfo(SPELL_PALADIN_SHEATH_OF_LIGHT_HOT);
        // Wildcard (patch 55): the stock ranks (53501-53503) give half their percent for heals that reach more than
        // one target (area or chain heals); single-target heals get the full, doubled percent.
        int32 percent = aurEff->GetAmount();
        if (aurEff->GetId() >= 53501 && aurEff->GetId() <= 53503 && eventInfo.GetSpellInfo())
        {
            bool multiTarget = eventInfo.GetSpellInfo()->IsTargetingArea();
            for (SpellEffectInfo const& effect : eventInfo.GetSpellInfo()->GetEffects())
                multiTarget = multiTarget || (effect.IsEffect() && effect.ChainTarget > 1);
            if (multiTarget)
                percent /= 2;
        }
        int32 amount = CalculatePct(static_cast<int32>(eventInfo.GetHealInfo()->GetHeal()), percent);

'@) 'the HoT amount in spell_pal_sheath_of_light::HandleProc'

$spree = "                // Fan of Knives, Hemorrhage, Ghostly Strike`n" +
    "                if ((m_spellInfo->SpellFamilyFlags[1] & 0x40000)`n" +
    "                        || (m_spellInfo->SpellFamilyFlags[0] & 0x6000000))`n"
Edit-Core 'core/src/server/game/Spells/SpellEffects.cpp' $spree (@'
                // Fan of Knives, Hemorrhage, Ghostly Strike
                // Wildcard (patch 55): and Killing Spree's strikes (57841, 57842; Mass Killing Spree's splash 1190030),
                // 195% with daggers as on its tooltip
                if ((m_spellInfo->SpellFamilyFlags[1] & 0x40000)
                        || (m_spellInfo->SpellFamilyFlags[0] & 0x6000000)
                        || m_spellInfo->Id == 57841 || m_spellInfo->Id == 57842 || m_spellInfo->Id == 1190030)

'@) 'the dagger bonus branch of Spell::EffectWeaponDmg'

$shapeshift = "SpellCastResult SpellInfo::CheckShapeshift(uint32 form) const`n{`n"
Edit-Core 'core/src/server/game/Spells/SpellInfo.cpp' $shapeshift ($shapeshift + @'
    // Wildcard (patch 55): Vampiric Embrace's tooltip makes it usable in every shapeshift form.
    if (Id == 15286)
        return SPELL_CAST_OK;

'@) 'the start of SpellInfo::CheckShapeshift'

$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single AddSC_AscensionMysticEnchantMechanics"
}
$classes = @'

// Wildcard (patch 55): ability review batch 29 group A (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB29A
{
static constexpr uint32 PowerOfLightRank3 = 853512;
static constexpr uint32 RemorselessAttacksRank2 = 14148;
static constexpr std::array<uint32, 2> RemorselessAttacksTalent = { 14144, 14148 };
static constexpr uint32 RogueSliceAndDice = 0x40000;
static constexpr uint32 VampiricEmbraceCapPct = 5;
}

// Power of Light rank 3 (853512): the capstone's base mana comes only from an untriggered heal with a cast time that
// the paladin casts on himself.
class spell_wcme_b29a_power_of_light : public AuraScript
{
    PrepareAuraScript(spell_wcme_b29a_power_of_light);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* heal = eventInfo.GetSpellInfo();
        Spell const* cast = eventInfo.GetProcSpell();
        return GetId() == WcmeB29A::PowerOfLightRank3 && heal && cast && !cast->IsTriggered() &&
            eventInfo.GetHealInfo() && eventInfo.GetActionTarget() == GetTarget() && heal->CastTimeEntry &&
            heal->CastTimeEntry->CastTime > 0;
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b29a_power_of_light::CheckProc);
    }
};

// Vampiric Embrace's heal (15290): the party share goes to the other party members only, and each heal is at most 5%
// of the priest's maximum health.
class spell_wcme_b29a_vampiric_embrace_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_b29a_vampiric_embrace_heal);

    void ExcludePriest(std::list<WorldObject*>& targets)
    {
        targets.remove(GetCaster());
    }

    void Cap()
    {
        if (Unit* priest = GetCaster(); priest && GetHitHeal() > 0)
            SetHitHeal(std::min<int32>(GetHitHeal(),
                int32(priest->CountPctFromMaxHealth(WcmeB29A::VampiricEmbraceCapPct))));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_b29a_vampiric_embrace_heal::ExcludePriest,
            EFFECT_0, TARGET_UNIT_CASTER_AREA_PARTY);
        OnHit += SpellHitFn(spell_wcme_b29a_vampiric_embrace_heal::Cap);
    }
};

// Remorseless Attacks rank 2 (14148): when the talent triggers, the rogue's Slice and Dice runs again for its full
// 5 combo point length (duration modifiers included), as Cut to the Chase does.
class spell_wcme_b29a_remorseless_attacks : public AuraScript
{
    PrepareAuraScript(spell_wcme_b29a_remorseless_attacks);

    void Refresh(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        if (GetId() != WcmeB29A::RemorselessAttacksRank2)
            return;
        Unit* rogue = GetTarget();
        AuraEffect const* sliceAndDice = rogue->GetAuraEffect(SPELL_AURA_MOD_MELEE_HASTE, SPELLFAMILY_ROGUE,
            WcmeB29A::RogueSliceAndDice, 0, 0, rogue->GetGUID());
        if (!sliceAndDice)
            return;
        Aura* aura = sliceAndDice->GetBase();
        aura->SetDuration(sliceAndDice->GetSpellInfo()->GetMaxDuration(), true);
        aura->SetMaxDuration(aura->GetDuration());
    }

    void Register() override
    {
        AfterEffectProc += AuraEffectProcFn(spell_wcme_b29a_remorseless_attacks::Refresh, EFFECT_0,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// Remorseless Attacks Mystic Enchant (1314148): does not trigger while the talent (14144, 14148) is known.
class spell_wcme_b29a_remorseless_enchant : public AuraScript
{
    PrepareAuraScript(spell_wcme_b29a_remorseless_enchant);

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        Unit const* rogue = GetTarget();
        return std::none_of(WcmeB29A::RemorselessAttacksTalent.begin(), WcmeB29A::RemorselessAttacksTalent.end(),
            [rogue](uint32 rank) { return rogue->HasAura(rank); });
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b29a_remorseless_enchant::CheckProc);
    }
};

'@
$register = "    RegisterSpellScript(spell_wcme_b29a_power_of_light);`n" +
    "    RegisterSpellScript(spell_wcme_b29a_vampiric_embrace_heal);`n" +
    "    RegisterSpellScript(spell_wcme_b29a_remorseless_attacks);`n" +
    "    RegisterSpellScript(spell_wcme_b29a_remorseless_enchant);`n"
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 29 group B (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Relentless Strikes (talent 14179, 58422, 58423): effect 0 was a plain dummy, so no finisher ever restored energy.
#   wcme_b29b_spell_data makes it the target trigger the core rolls (7/14/20% chance per combo point, so 35/70/100% at
#   5; 25 energy from 14181), as AscensionWarcraftRebornRogue.cpp does for the CoA ranks. Effect 2 stays: its empty
#   class mask is narrowed by SpellAffect.dbc to two hunter helper spells (SpellInfo::IsAffectedBySpellMod), so it
#   touches no rogue spell. The core's roll (Spell::CanExecuteTriggersOnHit) now needs a finishing move (Feint is in
#   the class mask) and leaves the crossover enchant 1358425 idle while any rank of the talent is held, as its text
#   says.
# - Tidal Force (55198): effect 2 cut every shaman spell, heals included, by 100% (empty class mask); it is now the
#   tooltip's +50% Healing Rain duration (Healing Rain's class flag). The buff lasts its tooltip's 10 sec (was 20), no
#   longer casts the empty crit stacks 55166 and no longer ends after 3 critical heals (proc row charges).
#   spell_wcme_b29b_tidal_force_heal (Healing Wave and Lesser Healing Wave ranks): Healing Wave heals the target again
#   1 sec later for effect 0's percent (30) of what it healed (1190097, file 348); Lesser Healing Wave puts Restoring
#   Tide (986104: +5% of the shaman's healing on the target per stack, 3 stacks) on the target for 8 sec.
#   spell_wcme_b29b_tidal_force_rain keeps Healing Rain's tick aura (954834, 955063-955068) up as long as the longer
#   rain. Chain Heal not diminishing is effect 1's data (0.8 + 20 points = 1.0): already live.
# - Siphon Life (63108): spell_wcme_b29b_siphon_life_heal caps its heal (63106) at the talent's effect 0 misc value B
#   percent of maximum health (5); the CoA talent (1163108, value 0) keeps no cap. The damage bonus to Corruption,
#   Seed of Corruption and Unstable Affliction is effect 1's data (already live).
# - Demonic Circle: Summon (48018): Demonic Circle: Teleport (48020) is held, not saved, while the Summon is known:
#   learnt and dropped with it (wcme_b29b_demonic_circle), on spec change, and at login right after the spells load
#   (Player::LoadFromDB, so its action button survives). Forgetting the Summon also takes Teleport off the action bars.
# - Demonic Leap (954521; 2304521, taught by an enchant): its own 1 sec aura is the window. spell_wcme_b29b_demonic_leap
#   clears the cooldown for that second; pressing again leaps with 954539 and starts a fresh full cooldown from that
#   press, and a window that closes unused puts back what was left of the first cooldown. Demonic Burst (283465)
#   counts only the first press (the second removes the window before it finishes), so a double leap is one leap.
Write-Host ("Patch: ability review batch 29 group B (Relentless Strikes, Tidal Force, Siphon Life, " +
    "Demonic Circle, Demonic Leap)")
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$relentless = "    // Relentless strikes, proc only from first effect`n" +
    "    if (triggeredByAura && triggeredByAura->SpellIconID == 559)`n" +
    "        return effMask & (1 << EFFECT_0);`n"
Edit-Core 'core/src/server/game/Spells/Spell.cpp' $relentless (@'
    // Relentless strikes, proc only from first effect
    // Wildcard (patch 55): finishing moves only; the crossover enchant (1358425) is idle beside the talent.
    if (triggeredByAura && triggeredByAura->SpellIconID == 559)
        return (effMask & (1 << EFFECT_0)) && m_spellInfo->NeedsComboPoints() &&
            !(triggeredByAura->Id == 1358425 &&
            (m_caster->HasAura(14179) || m_caster->HasAura(58422) || m_caster->HasAura(58423)));

'@) 'the Relentless Strikes branch of Spell::CanExecuteTriggersOnHit'

$tidalStacks = "                case 55198:   // Tidal Force`n                    {`n" +
    "                        target->CastSpell(target, 55166, true);`n" +
    "                        if (Aura* owner_aura = target->GetAura(55166))`n" +
    "                            owner_aura->SetStackAmount(owner_aura->GetSpellInfo()->StackAmount);`n" +
    "                        return;`n                    }`n"
Edit-Core 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp' $tidalStacks (@'
                case 55198:   // Tidal Force
                    // Wildcard (patch 55): the Wildcard spell has no critical-chance stacks (55166 is empty).
                    return;

'@) 'the Tidal Force case of AuraEffect::HandleAuraDummy'

$loadSpells = "    _LoadSpells(holder.GetPreparedResult(PLAYER_LOGIN_QUERY_LOAD_SPELLS));`n"
Edit-Core 'core/src/server/game/Entities/Player/PlayerStorage.cpp' $loadSpells ($loadSpells + @'
    // Wildcard (patch 55): Demonic Circle: Teleport is held, unsaved, with the Summon; added before the action bars
    // load.
    if (HasSpell(48018) && !HasSpell(48020))
        addSpell(48020, SPEC_MASK_ALL, true, true);

'@) 'the spell load in Player::LoadFromDB'

$burstRule = "        case 283465: return event.Cast && named(`"Demonic Leap`");`n"
Edit-Core 'core/src/server/coa/AscensionSkillcardProcRules.h' $burstRule (@'
        case 283465: return event.Cast && named("Demonic Leap") && event.Qualified;

'@) 'the Demonic Burst rule of AscensionSkillcard::Allows'
$burstEvent = "        case 277143: result.Qualified = target && !target->HasAura(277145, owner->GetGUID()); break;`n"
Edit-Core 'core/src/server/coa/AscensionWildcardSkillcards.cpp' $burstEvent ($burstEvent + @'
        case 283465:
        {
            Aura const* firstLeapWindow = info ? owner->GetAura(info->Id, owner->GetGUID()) : nullptr;
            result.Qualified = firstLeapWindow && firstLeapWindow->GetId() == info->Id;
            break;
        }

'@) 'the Demonic Burst case of Describe in AscensionWildcardSkillcards.cpp'

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_WcmeEnchantScripts()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: WcmeEnchantScripts.cpp has no single: $($loader.Split("`n")[0])"
}
$classes = @'
// Wildcard (patch 55): ability review batch 29 group B (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB29B
{
static constexpr std::array<uint32, 3> RelentlessStrikesRanks = { 14179, 58422, 58423 };
static constexpr uint32 TidalForce = 55198;
static constexpr uint32 TidalForceDurationIndex = 1;
static constexpr uint32 TidalEchoHeal = 1190097;
static constexpr uint32 RestoringTide = 986104;
static constexpr uint32 RestoringTideDurationIndex = 31;
static constexpr uint32 HealingWaveFlag0 = 0x40;
static constexpr uint32 LesserHealingWaveFlag0 = 0x80;
static constexpr uint32 HealingRainFlag2 = 0x04000000;
static constexpr int32 HealingRainDurationPct = 50;
static constexpr uint32 DemonicCircleSummon = 48018;
static constexpr uint32 DemonicCircleTeleport = 48020;
static constexpr uint32 DemonicLeapAgain = 954539;

Aura* HeldTidalForce(Unit* unit)
{
    Aura* aura = unit->GetAura(TidalForce);
    return aura && aura->GetId() == TidalForce ? aura : nullptr;
}
}

// Relentless Strikes and Tidal Force: the server data their tooltips describe.
class wcme_b29b_spell_data : public GlobalScript
{
public:
    wcme_b29b_spell_data() : GlobalScript("wcme_b29b_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        using namespace WcmeB29B;
        if (std::find(RelentlessStrikesRanks.begin(), RelentlessStrikesRanks.end(), info->Id) !=
            RelentlessStrikesRanks.end())
        {
            if (info->Effects[EFFECT_0].ApplyAuraName == SPELL_AURA_DUMMY)
                info->Effects[EFFECT_0].ApplyAuraName = SPELL_AURA_ADD_TARGET_TRIGGER;
        }
        else if (info->Id == TidalForce)
        {
            info->DurationEntry = sSpellDurationStore.LookupEntry(TidalForceDurationIndex);
            SpellEffectInfo& rain = info->Effects[EFFECT_2];
            rain.ApplyAuraName = SPELL_AURA_ADD_PCT_MODIFIER;
            rain.MiscValue = SPELLMOD_DURATION;
            rain.BasePoints = HealingRainDurationPct;
            rain.DieSides = 0;
            rain.SpellClassMask = flag96(0, 0, HealingRainFlag2);
            info->AttributesCu &= ~SPELL_ATTR0_CU_NEGATIVE_EFF2;
        }
        else if (info->Id == RestoringTide)
            info->DurationEntry = sSpellDurationStore.LookupEntry(RestoringTideDurationIndex);
        else if (info->Id == TidalEchoHeal)
            info->AscensionInheritsResolvedAmount = true;
    }
};

// Tidal Force (55198): no critical-heal charges; what it empowers is in the two scripts below.
class spell_wcme_b29b_tidal_force : public AuraScript
{
    PrepareAuraScript(spell_wcme_b29b_tidal_force);

    bool NoProc(ProcEventInfo& /*eventInfo*/)
    {
        return false;
    }

    void NoCharges(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetAura()->SetCharges(0);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b29b_tidal_force::NoProc);
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b29b_tidal_force::NoCharges, EFFECT_0, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

// Healing Wave and Lesser Healing Wave under Tidal Force: the echo 1 sec later, and Restoring Tide on the target.
class spell_wcme_b29b_tidal_force_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_b29b_tidal_force_heal);

    void Empower()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        Aura* tide = caster && target ? WcmeB29B::HeldTidalForce(caster) : nullptr;
        if (!tide || !target->IsAlive())
            return;
        if (GetSpellInfo()->SpellFamilyFlags[0] & WcmeB29B::LesserHealingWaveFlag0)
        {
            caster->CastSpell(target, WcmeB29B::RestoringTide, true);
            return;
        }
        AuraEffect const* echo = tide->GetEffect(EFFECT_0);
        if (!(GetSpellInfo()->SpellFamilyFlags[0] & WcmeB29B::HealingWaveFlag0) || !echo)
            return;
        int32 const amount = int32(CalculatePct(uint64(GetSpell()->GetScriptHealingIncludingOverheal()),
            std::max(echo->GetAmount(), 0)));
        if (amount <= 0)
            return;
        ObjectGuid const targetGuid = target->GetGUID();
        caster->m_Events.AddEventAtOffset([caster, targetGuid, amount]()
        {
            Unit* healed = caster->IsInWorld() ? ObjectAccessor::GetUnit(*caster, targetGuid) : nullptr;
            if (healed && healed->IsAlive())
                caster->CastCustomSpell(healed, WcmeB29B::TidalEchoHeal, &amount, nullptr, nullptr, true);
        }, Milliseconds(1000));
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_b29b_tidal_force_heal::Empower);
    }
};

// Healing Rain's tick aura on its cloud lasts as long as the rain Tidal Force lengthened.
class spell_wcme_b29b_tidal_force_rain : public AuraScript
{
    PrepareAuraScript(spell_wcme_b29b_tidal_force_rain);

    void Lengthen(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        TempSummon* cloud = GetTarget()->ToTempSummon();
        Unit* shaman = cloud ? cloud->GetSummonerUnit() : nullptr;
        if (!shaman || !WcmeB29B::HeldTidalForce(shaman) || GetAura()->GetMaxDuration() <= 0)
            return;
        int32 const duration = GetAura()->GetMaxDuration() * (100 + WcmeB29B::HealingRainDurationPct) / 100;
        GetAura()->SetMaxDuration(duration);
        GetAura()->SetDuration(duration);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b29b_tidal_force_rain::Lengthen, EFFECT_0,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// Siphon Life's heal (63106): at most the talent's effect 0 misc value B percent of maximum health (5 for 63108).
class spell_wcme_b29b_siphon_life_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_b29b_siphon_life_heal);

    void Cap()
    {
        SpellInfo const* talent = GetTriggeringSpell();
        Unit* caster = GetCaster();
        int32 const pct = talent ? talent->Effects[EFFECT_0].MiscValueB : 0;
        if (!caster || pct <= 0)
            return;
        int64 const cap = int64(caster->CountPctFromMaxHealth(pct));
        if (GetHitHeal() > cap)
            SetHitHeal(int32(cap));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_b29b_siphon_life_heal::Cap);
    }
};

// Demonic Circle: Teleport is held, not saved, while Demonic Circle: Summon is known (login: Player::LoadFromDB).
class wcme_b29b_demonic_circle : public PlayerScript
{
public:
    wcme_b29b_demonic_circle() : PlayerScript("wcme_b29b_demonic_circle", { PLAYERHOOK_ON_LEARN_SPELL,
        PLAYERHOOK_ON_FORGOT_SPELL, PLAYERHOOK_ON_AFTER_SPEC_SLOT_CHANGED }) { }

    static void Sync(Player* player)
    {
        if (player->HasSpell(WcmeB29B::DemonicCircleSummon))
        {
            if (!player->HasSpell(WcmeB29B::DemonicCircleTeleport))
                player->learnSpell(WcmeB29B::DemonicCircleTeleport, true);
        }
        else
            player->removeSpell(WcmeB29B::DemonicCircleTeleport, SPEC_MASK_ALL, true);
    }

    // A temporary removal leaves the spell's buttons (Player::removeSpell clears bars only for saved spells).
    static void ClearTeleportButtons(Player* player)
    {
        if (!player->IsInWorld() || player->HasSpell(WcmeB29B::DemonicCircleTeleport))
            return;
        bool barChanged = false;
        for (uint8 button = 0; button < MAX_ACTION_BUTTONS; ++button)
            if (ActionButton const* action = player->GetActionButton(button); action &&
                action->GetType() == ACTION_BUTTON_SPELL && action->GetAction() == WcmeB29B::DemonicCircleTeleport)
            {
                player->removeActionButton(button);
                barChanged = true;
            }
        if (barChanged)
            player->SendInitialActionButtons();
    }

    void OnPlayerLearnSpell(Player* player, uint32 spellId) override
    {
        if (spellId == WcmeB29B::DemonicCircleSummon)
            Sync(player);
    }

    void OnPlayerForgotSpell(Player* player, uint32 spellId) override
    {
        if (spellId != WcmeB29B::DemonicCircleSummon || player->HasSpell(WcmeB29B::DemonicCircleSummon))
            return;
        player->removeSpell(WcmeB29B::DemonicCircleTeleport, SPEC_MASK_ALL, true);
        ClearTeleportButtons(player);
    }

    void OnPlayerAfterSpecSlotChanged(Player* player, uint8 /*newSlot*/) override
    {
        Sync(player);
    }
};

// Demonic Leap (954521, 2304521): its own 1 sec aura is the window. The first leap clears its cooldown for the
// window and keeps it in that aura's amount; a second press removes the window (amount 0 first) and leaps with
// 954539, and its own cooldown starts; a window that closes otherwise puts back what was left of the first one.
class spell_wcme_b29b_demonic_leap : public SpellScript
{
    PrepareSpellScript(spell_wcme_b29b_demonic_leap);

    bool _again = false;

    Aura* Window(Unit* caster)
    {
        Aura* window = caster ? caster->GetAura(GetSpellInfo()->Id) : nullptr;
        return window && window->GetId() == GetSpellInfo()->Id ? window : nullptr;
    }

    void Recall()
    {
        Aura* window = Window(GetCaster());
        if (!window)
            return;
        _again = true;
        if (AuraEffect* held = window->GetEffect(EFFECT_1))
            held->SetAmount(0);
        window->Remove();
    }

    void Leap(SpellEffIndex effIndex)
    {
        if (!_again)
            return;
        PreventHitDefaultEffect(effIndex);
        GetCaster()->CastSpell(GetCaster(), WcmeB29B::DemonicLeapAgain, true);
    }

    void NoWindow()
    {
        if (_again)
            PreventHitAura();
    }

    void OpenWindow()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (_again || !player || GetSpellInfo()->MaxCharges)
            return;
        Aura* window = Window(player);
        AuraEffect* held = window ? window->GetEffect(EFFECT_1) : nullptr;
        uint32 const cooldown = player->GetSpellCooldownDelay(GetSpellInfo()->Id);
        if (!held || !cooldown)
            return;
        held->SetAmount(int32(cooldown));
        player->RemoveSpellCooldown(GetSpellInfo()->Id, true);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_wcme_b29b_demonic_leap::Recall);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b29b_demonic_leap::Leap, EFFECT_0, SPELL_EFFECT_LEAP_BACK);
        AfterHit += SpellHitFn(spell_wcme_b29b_demonic_leap::NoWindow);
        AfterCast += SpellCastFn(spell_wcme_b29b_demonic_leap::OpenWindow);
    }
};

class spell_wcme_b29b_demonic_leap_window : public AuraScript
{
    PrepareAuraScript(spell_wcme_b29b_demonic_leap_window);

    void Close(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        int32 const held = aurEff->GetAmount();
        if (!player || held <= 0 || player->HasSpellCooldown(GetId()))
            return;
        int32 const elapsed = std::max(GetAura()->GetMaxDuration() - std::max(GetAura()->GetDuration(), 0), 0);
        if (held <= elapsed)
            return;
        uint32 const cooldown = uint32(held - elapsed);
        player->AddSpellCooldown(GetId(), 0, cooldown);
        WorldPacket data;
        player->BuildCooldownPacket(data, SPELL_COOLDOWN_FLAG_NONE, GetId(), cooldown);
        player->SendDirectMessage(&data);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b29b_demonic_leap_window::Close, EFFECT_1, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$register = "    new wcme_b29b_spell_data();`n" +
    "    new wcme_b29b_demonic_circle();`n" +
    "    RegisterSpellScript(spell_wcme_b29b_tidal_force);`n" +
    "    RegisterSpellScript(spell_wcme_b29b_tidal_force_heal);`n" +
    "    RegisterSpellScript(spell_wcme_b29b_tidal_force_rain);`n" +
    "    RegisterSpellScript(spell_wcme_b29b_siphon_life_heal);`n" +
    "    RegisterSpellAndAuraScriptPair(spell_wcme_b29b_demonic_leap, spell_wcme_b29b_demonic_leap_window);`n"
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}


# ---- Ability review, batch 30 group A (18 Dec 2026; priority-2 code rows). Bound in the batch's sql/enchants rows.
# - Tactical Mastery (talent 12295, 12676, 12677): rank 3's capstone. The client's own Stagger spells are used: 20231
#   (a hidden passive absorb) is linked to rank 3 in sql/enchants, and spell_wcme_b30a_stagger moves 30% of each direct
#   hit taken from another unit (15% when the attacker is a player or a player's pet) into Stagger (20232), spread
#   evenly over its 10 seconds: new damage is added to what is still due and the 10 seconds start again (the tick
#   timer keeps running, so steady hits do not hold the ticks back). The part is taken after every absorb modifier
#   (hits that ignore absorbs are not staggered). Hits from your duel opponent and his pets are not staggered, and a
#   tick in a duel leaves you at 1 health at least. spell_wcme_b30a_stagger_damage deals each second's share itself,
#   with no armour or other mitigation a second time, and as damage that breaks no crowd control; 20232's other tick
#   (a Colossus Smash cooldown cut) is not used. No stagger with Titan's Grip (46917), Touched by the Light
#   (53590-53592) or the Spirit path (Path of Healing, 84867).
# - En Garde! (277049; Mystic Enchant 1692842 teaches the same spell): spell_wcme_b30a_en_garde keeps the Swashbuckling
#   buff 277060 (25% of Agility as Parry Rating, +10% Stamina) on you while you are in Defensive Stance with a
#   one-handed weapon and an empty off hand (checked every second), and each untriggered finishing move, in any stance,
#   takes 0.6 sec per combo point off your Stagger (20232); the combo points are counted when the move is cast, so a
#   move with travel time counts too. Stagger brought to 0 ends with nothing more to pay.
# - Intervene (3411): spell_wcme_b30a_intervene taunts up to 3 enemies attacking the ally (the nearest to the ally
#   first): their threat is matched to the highest and Taunt's 3 sec aura (355) fixes them on the warrior. Enemies
#   immune to Taunt are skipped.
# - Soul Leech (talent 30293, 30295, 30296): spell_wcme_b30a_soul_leech lets the talent proc from any direct Shadow
#   damage and from Soul Fire, Incinerate, Searing Pain and Conflagrate (the stock row only knew warlock spells);
#   spell_wcme_b30a_soul_leech_heal caps the heal (30294) at the talent's effect 0 misc value B percent of maximum
#   health (15 on every rank). The CoA ranks (1130293 chain, value 0, their own text) keep no cap.
Write-Host ("Patch: ability review batch 30 group A (Tactical Mastery, En Garde!, Intervene, Soul Leech)")
& {
$file = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_AscensionMysticEnchantMechanics()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: AscensionMysticEnchantMechanics.cpp has no single AddSC_AscensionMysticEnchantMechanics"
}
$classes = @'

// Wildcard (patch 55): ability review batch 30 group A (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB30A
{
static constexpr uint32 StaggerDamage = 20232;
static constexpr int32 StaggerPct = 30;
static constexpr int32 StaggerTicks = 10;
static constexpr uint32 TitansGrip = 46917;
static constexpr std::array<uint32, 3> TouchedByTheLight = { 53590, 53591, 53592 };
static constexpr uint32 PathOfHealing = 84867;
static constexpr uint32 SwashbucklingParry = 277060;
static constexpr int32 EnGardeMsPerComboPoint = 600;
static constexpr uint32 EnGardeHandled = 277049;
static constexpr uint32 EnGardeComboPoints = 277061;
static constexpr uint32 Taunt = 355;
static constexpr std::size_t InterveneTaunts = 3;
static constexpr std::array<std::string_view, 4> SoulLeechSpells = { "Soul Fire", "Incinerate", "Searing Pain",
    "Conflagrate" };

static Aura* Stagger(Unit* unit)
{
    Aura* stagger = unit->GetAura(StaggerDamage, unit->GetGUID());
    return stagger && stagger->GetId() == StaggerDamage ? stagger : nullptr;
}

static uint64 TicksLeft(Aura const* stagger, AuraEffect const* tick)
{
    int32 const period = std::max(tick->GetAmplitude(), 1);
    int32 const duration = std::max(stagger->GetDuration(), 0);
    int32 const timer = std::max(tick->GetPeriodicTimer(), 0);
    int64 const byTime = duration >= timer ? (duration - timer) / period + 1 : 0;
    int64 const byCount = std::max<int64>(int64(tick->GetTotalTicks()) - int64(tick->GetTickNumber()), 0);
    return uint64(std::min(byTime, byCount));
}

static void AddStagger(Unit* unit, uint32 amount)
{
    uint64 due = amount;
    Aura* stagger = Stagger(unit);
    if (AuraEffect const* tick = stagger ? stagger->GetEffect(EFFECT_0) : nullptr)
        due += uint64(std::max(tick->GetAmount(), 0)) * TicksLeft(stagger, tick);
    else
        stagger = unit->AddAura(StaggerDamage, unit);
    AuraEffect* tick = stagger ? stagger->GetEffect(EFFECT_0) : nullptr;
    if (!tick)
        return;
    tick->ChangeAmount(int32(std::min<uint64>(INT32_MAX, (due + StaggerTicks - 1) / StaggerTicks)));
    stagger->SetDuration(stagger->GetMaxDuration());
    tick->ResetTicks();
}

static bool FromDuelOpponent(Player const* player, Unit const* attacker)
{
    return player->duel && player->duel->Opponent && attacker->GetCharmerOrOwnerOrSelf() == player->duel->Opponent;
}

static bool InDefensiveStance(Unit const* unit)
{
    return unit->GetShapeshiftForm() == FORM_DEFENSIVESTANCE;
}

static bool OneHandedEmptyOffHand(Player const* player)
{
    Item const* main = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
    uint32 const type = main ? main->GetTemplate()->InventoryType : 0;
    return (type == INVTYPE_WEAPON || type == INVTYPE_WEAPONMAINHAND) &&
        !player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
}
}

// Tactical Mastery rank 3's Stagger (20231, linked to 12677): part of each direct hit from another unit becomes
// Stagger damage over 10 seconds, half as much against players, counted after the absorb is final; not with Titan's
// Grip, Touched by the Light or the Spirit path, and not for hits from a duel opponent.
class spell_wcme_b30a_stagger : public AuraScript
{
    PrepareAuraScript(spell_wcme_b30a_stagger);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB30A::StaggerDamage });
    }

    void Unlimited(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        amount = -1;
        canBeRecalculated = false;
    }

    static bool Excluded(Player const* player)
    {
        return player->HasAura(WcmeB30A::TitansGrip) || player->HasAura(WcmeB30A::PathOfHealing) ||
            std::any_of(WcmeB30A::TouchedByTheLight.begin(), WcmeB30A::TouchedByTheLight.end(),
                [player](uint32 rank) { return player->HasAura(rank); });
    }

    void Absorb(AuraEffect* /*aurEff*/, DamageInfo& damage, uint32& absorb)
    {
        absorb = 0;
        Player* player = GetTarget()->ToPlayer();
        Unit* attacker = damage.GetAttacker();
        if (!player || !attacker || attacker == player || !damage.GetDamage() ||
            (damage.GetDamageType() != DIRECT_DAMAGE && damage.GetDamageType() != SPELL_DIRECT_DAMAGE) ||
            Excluded(player) || WcmeB30A::FromDuelOpponent(player, attacker))
            return;
        int32 const pct = attacker->GetCharmerOrOwnerPlayerOrPlayerItself() ? WcmeB30A::StaggerPct / 2 :
            WcmeB30A::StaggerPct;
        absorb = CalculatePct(damage.GetDamage(), pct);
    }

    void Defer(AuraEffect* /*aurEff*/, DamageInfo& /*damage*/, uint32& absorb)
    {
        if (absorb)
            WcmeB30A::AddStagger(GetTarget(), absorb);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b30a_stagger::Unlimited, EFFECT_0,
            SPELL_AURA_SCHOOL_ABSORB);
        OnEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_b30a_stagger::Absorb, EFFECT_0);
        AfterEffectAbsorb += AuraEffectAbsorbFn(spell_wcme_b30a_stagger::Defer, EFFECT_0);
    }
};

// Stagger (20232): each second deals its share as it was taken (no second mitigation, no crowd control broken, never
// below 1 health in a duel); the periodic Colossus Smash cooldown cut is not part of Tactical Mastery.
class spell_wcme_b30a_stagger_damage : public AuraScript
{
    PrepareAuraScript(spell_wcme_b30a_stagger_damage);

    void Tick(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        Unit* target = GetTarget();
        uint32 damage = uint32(std::max(aurEff->GetAmount(), 0));
        if (!damage || !target->IsAlive() || target->IsImmunedToDamage(target, GetSpellInfo()))
            return;
        uint32 const health = target->GetHealth();
        if (Player const* player = target->ToPlayer(); player && player->duel)
            damage = std::min(damage, health > 1 ? health - 1 : 0);
        if (!damage)
            return;
        SpellPeriodicAuraLogInfo log(aurEff, damage, damage > health ? damage - health : 0, 0, 0, 0.0f, false);
        target->SendPeriodicAuraLog(&log);
        Unit::DealDamage(target, target, damage, nullptr, NODAMAGE, SPELL_SCHOOL_MASK_NORMAL, GetSpellInfo(), false);
    }

    void NoCooldownCut(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b30a_stagger_damage::Tick, EFFECT_0,
            SPELL_AURA_PERIODIC_DAMAGE);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b30a_stagger_damage::NoCooldownCut, EFFECT_2,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// En Garde! (277049): in Defensive Stance, Swashbuckling (one one-handed weapon, empty off hand) keeps its parry and
// Stamina buff (277060) on you; in any stance each untriggered finishing move takes 0.6 sec per combo point (counted
// at cast) off your Stagger.
class spell_wcme_b30a_en_garde : public AuraScript
{
    PrepareAuraScript(spell_wcme_b30a_en_garde);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB30A::SwashbucklingParry, WcmeB30A::StaggerDamage });
    }

    void EverySecond(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 1000;
    }

    void Sync(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        Player const* player = owner->ToPlayer();
        bool const wanted = player && WcmeB30A::InDefensiveStance(player) && WcmeB30A::OneHandedEmptyOffHand(player);
        bool const has = owner->GetAura(WcmeB30A::SwashbucklingParry, owner->GetGUID()) != nullptr;
        if (wanted && !has)
            owner->AddAura(WcmeB30A::SwashbucklingParry, owner);
        else if (!wanted && has)
            owner->RemoveAurasDueToSpell(WcmeB30A::SwashbucklingParry, owner->GetGUID());
    }

    void Remove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(WcmeB30A::SwashbucklingParry, GetTarget()->GetGUID());
    }

    static uint32 ComboPointsSpent(Spell const* finisher, Unit const* owner)
    {
        uint64 const atCast = finisher->GetScriptValue(WcmeB30A::EnGardeComboPoints);
        return atCast ? uint32(atCast) : uint32(owner->GetComboPoints());
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Spell* finisher = const_cast<Spell*>(eventInfo.GetProcSpell());
        if (!finisher || eventInfo.GetActor() != owner || finisher->IsTriggered() ||
            !finisher->GetSpellInfo()->NeedsComboPoints())
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
        {
            finisher->SetScriptValue(WcmeB30A::EnGardeComboPoints, owner->GetComboPoints());
            return false;
        }
        return ComboPointsSpent(finisher, owner) && !finisher->GetScriptValue(WcmeB30A::EnGardeHandled) &&
            WcmeB30A::Stagger(owner);
    }

    void Shorten(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Spell* finisher = const_cast<Spell*>(eventInfo.GetProcSpell());
        finisher->SetScriptValue(WcmeB30A::EnGardeHandled, 1);
        Aura* stagger = WcmeB30A::Stagger(owner);
        if (!stagger)
            return;
        int32 const left = stagger->GetDuration() - WcmeB30A::EnGardeMsPerComboPoint *
            int32(ComboPointsSpent(finisher, owner));
        if (left <= 0)
            stagger->Remove();
        else
            stagger->SetDuration(left);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_b30a_en_garde::EverySecond, EFFECT_0,
            SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b30a_en_garde::Sync, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b30a_en_garde::Remove, EFFECT_0, SPELL_AURA_DUMMY,
            AURA_EFFECT_HANDLE_REAL);
        DoCheckProc += AuraCheckProcFn(spell_wcme_b30a_en_garde::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b30a_en_garde::Shorten);
    }
};

// Intervene (3411): up to 3 enemies attacking the ally, nearest to the ally first, are taunted onto the warrior.
class spell_wcme_b30a_intervene : public SpellScript
{
    PrepareSpellScript(spell_wcme_b30a_intervene);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB30A::Taunt });
    }

    void TauntAttackers(SpellEffIndex /*effIndex*/)
    {
        Unit* warrior = GetCaster();
        Unit* ally = GetHitUnit();
        SpellInfo const* taunt = sSpellMgr->GetSpellInfo(WcmeB30A::Taunt);
        if (!warrior || !ally || ally == warrior || !taunt)
            return;
        std::vector<Unit*> attackers;
        for (Unit* attacker : ally->getAttackers())
            if (attacker && attacker->IsAlive() && attacker->GetVictim() == ally && attacker->CanHaveThreatList() &&
                warrior->IsValidAttackTarget(attacker) && !attacker->IsImmunedToSpell(taunt))
                attackers.push_back(attacker);
        std::sort(attackers.begin(), attackers.end(), [ally](Unit const* a, Unit const* b)
            { return ally->GetExactDistSq(a) < ally->GetExactDistSq(b); });
        if (attackers.size() > WcmeB30A::InterveneTaunts)
            attackers.resize(WcmeB30A::InterveneTaunts);
        for (Unit* attacker : attackers)
        {
            if (!attacker->GetThreatMgr().IsThreatListEmpty())
                attacker->GetThreatMgr().MatchUnitThreatToHighestThreat(warrior);
            warrior->AddAura(WcmeB30A::Taunt, attacker);
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b30a_intervene::TauntAttackers, EFFECT_1,
            SPELL_EFFECT_APPLY_AURA);
    }
};

// Soul Leech (30293 ranks): any direct Shadow damage, and Soul Fire, Incinerate, Searing Pain and Conflagrate.
class spell_wcme_b30a_soul_leech : public AuraScript
{
    PrepareAuraScript(spell_wcme_b30a_soul_leech);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!spell || eventInfo.GetActor() != GetTarget())
            return false;
        std::string_view const name = spell->SpellName[0] ? spell->SpellName[0] : "";
        return (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_SHADOW) ||
            std::find(WcmeB30A::SoulLeechSpells.begin(), WcmeB30A::SoulLeechSpells.end(), name) !=
            WcmeB30A::SoulLeechSpells.end();
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b30a_soul_leech::CheckProc);
    }
};

// Soul Leech's heal (30294): at most the talent's effect 0 misc value B percent of maximum health (15).
class spell_wcme_b30a_soul_leech_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_b30a_soul_leech_heal);

    void Cap()
    {
        SpellInfo const* talent = GetTriggeringSpell();
        Unit* caster = GetCaster();
        int32 const pct = talent ? talent->Effects[EFFECT_0].MiscValueB : 0;
        if (!caster || pct <= 0)
            return;
        int64 const cap = int64(caster->CountPctFromMaxHealth(pct));
        if (GetHitHeal() > cap)
            SetHitHeal(int32(cap));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_b30a_soul_leech_heal::Cap);
    }
};

'@
$register = "    RegisterSpellScript(spell_wcme_b30a_stagger);`n" +
    "    RegisterSpellScript(spell_wcme_b30a_stagger_damage);`n" +
    "    RegisterSpellScript(spell_wcme_b30a_en_garde);`n" +
    "    RegisterSpellScript(spell_wcme_b30a_intervene);`n" +
    "    RegisterSpellScript(spell_wcme_b30a_soul_leech);`n" +
    "    RegisterSpellScript(spell_wcme_b30a_soul_leech_heal);`n"
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 30 group B (18 Dec 2026; priority-2 code rows, Warlock). Bound in the batch's sql/enchants
# rows.
# - Improved Demonic Tactics (talent 54347-54349): the stock script shares the crit only through the warlock demons'
#   passive 35695, and patch 23 also through the tamed beasts', demons', undead, elementals' and dragonkin's passive 06.
#   spell_wcme_b30b_improved_demonic_tactics gives every other demon and undead the warlock controls (Wild Imps, a
#   charmed or enslaved demon, a dominated undead, a ghoul, guardian demons) helper 1190101: melee and spell crit equal
#   to the talent's percent of the warlock's spell crit (frost school, as the stock script), renewed every 10 sec (the
#   helper lasts 15). wcme_b30b_wild_imp_crit gives a new Wild Imp (855350, 855352) the helper at once.
# - Conflagrate (17962): its damage over time (effect 1) was a dummy aura with no duration, so nothing ticked; it now
#   gets the conversion the Reborn copy 1117962 already had (periodic damage, 2 sec ticks, 6 sec). The periodic damage
#   of both copies can crit (AuraEffect::CalcPeriodicCritChance).
# - Destructive Reach (talent 17917, 17918, rank 3 817918): effect 0 was a flat bonus to the first effect value of every
#   warlock spell (empty class mask, no SpellAffect row); it is now the range modifier (2/4/6 yards) on the warlock's
#   damaging spells with a cast time or a channel (Shadow Bolt, Immolate, Drain Life, Rain of Fire, Searing Pain, Drain
#   Soul, Seed of Corruption, Incinerate, Soul Fire, Unstable Affliction, Chaos Bolt, Haunt, Hand of Gul'dan, Inferno,
#   Soul Gorge, Blood Horror), so the client is told the range too. Every bit of that mask also holds a few instant
#   spells (Chaos Meteor, Devil's Ignition, Elemental Immolate, Wraith, Banshee's Wail, Wave of Despair, the Rain of
#   Fire and Seed of Corruption damage parts and others), which get the range as well; no narrower family mask keeps
#   the listed spells. Veil of Shadows (285822, family word1 0x200) is left out: that bit would also lengthen Curse of
#   the Elements and the instant Veil copy 997169. Rank 3's capstone (effect 1, 4) adds that much spell crit chance against hostile targets more
#   than 20 yards away (Unit::SpellTakenCritChance; the aura is checked before hostility and distance).
# - Fire and Brimstone (talent 47266-47268): the damage half (class script 47266) had no reader; the warlock's direct
#   fire spells with a cast time now deal its percent more to targets with the warlock's own Immolate
#   (Unit::SpellPctDamageModsDone). The Mystic Enchant (947266, ranks 947267-947270) raises the talent's two values:
#   spell_wcme_b30b_fire_and_brimstone_enchant recalculates the talent's effects when it comes and goes, and its damage
#   raise counts only for the four spells its text names (Searing Pain, Incinerate, Soul Fire, Chaos Bolt).
# - Ruin (talent 17959, 59738-59741): rank 5's capstone class script (59741) had no reader; its fire and shadow damage
#   bonus (effect 1, 2%) is quadrupled against targets above 75% health (Unit::SpellPctDamageModsDone). The rank numbers
#   are sql/enchants/301's rows (rank 5 set to 33 by this batch).
Write-Host ("Patch: ability review batch 30 group B (Improved Demonic Tactics, Conflagrate, Destructive Reach, " +
    "Fire and Brimstone, Ruin)")
& {
function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "Core changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$conflagrate = "    if (spellInfo->Id == CONFLAGRATE)`n    {`n"
Edit-Core 'core/src/server/coa/AscensionWarcraftRebornWarlock.cpp' $conflagrate (@'
    // Wildcard (patch 55): Destructive Reach (17917, 17918, 817918) adds range (not the first effect value) to the
    // warlock's damaging spells with a cast time or a channel.
    if ((spellInfo->Id == 17917 || spellInfo->Id == 17918 || spellInfo->Id == 817918) &&
        spellInfo->Effects[EFFECT_0].ApplyAuraName == SPELL_AURA_ADD_FLAT_MODIFIER &&
        spellInfo->Effects[EFFECT_0].MiscValue == SPELLMOD_EFFECT1 && !spellInfo->Effects[EFFECT_0].SpellClassMask)
    {
        spellInfo->Effects[EFFECT_0].MiscValue = SPELLMOD_RANGE;
        spellInfo->Effects[EFFECT_0].SpellClassMask = flag96(0x412D, 0x601D0, 0x40010300);
    }

    // Wildcard (patch 55): the stock Conflagrate (17962) ticks like the Reborn copy.
    if (spellInfo->Id == CONFLAGRATE || spellInfo->Id == 17962)
    {

'@) 'the Conflagrate periodic conversion in ApplyAscensionWarcraftRebornWarlockContracts'

$periodicCrit = "            switch (GetSpellInfo()->SpellFamilyName)`n            {`n" +
    "                // Wildcard (patch 55): Rend can crit while one two-handed weapon is wielded " +
    "(nothing in the off hand).`n"
Edit-Core 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp' $periodicCrit (@'
            // Wildcard (patch 55): Conflagrate's damage over time can crit (17962 and the Reborn copy 1117962).
            if (GetId() == 17962 || GetId() == 1117962)
                critChance = modOwner->SpellDoneCritChance(nullptr, GetSpellInfo(), GetSpellInfo()->GetSchoolMask(),
                    BASE_ATTACK, true);

'@ + $periodicCrit) 'the family switch of AuraEffect::CalcPeriodicCritChance'

$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
$moltenFury = "            case 37325: // Wildcard (patch 55): Ascension's Molten Fury " +
    "(31679, 31680, Mystic Enchant 931679)`n" +
    "                if (victim->HasAuraState(AURA_STATE_HEALTHLESS_35_PERCENT, spellProto, this))`n" +
    "                    AddPct(DoneTotalMod, (*i)->GetAmount());`n" +
    "                break;`n"
Edit-Core $unit $moltenFury ($moltenFury + @'
            // Wildcard (patch 55): Fire and Brimstone (47266-47268): the warlock's direct fire spells with a cast time
            // deal more to targets with his own Immolate. The Mystic Enchant's raise (947266) counts only for
            // Searing Pain, Incinerate, Soul Fire and Chaos Bolt; other spells get the talent's own value.
            case 47266:
                if (owner == this && damagetype == SPELL_DIRECT_DAMAGE &&
                    (spellProto->GetSchoolMask() & SPELL_SCHOOL_MASK_FIRE) && spellProto->CastTimeEntry &&
                    spellProto->CastTimeEntry->CastTime > 0 &&
                    victim->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_WARLOCK, 0x4, 0, 0, GetGUID()))
                {
                    int32 bonus = (*i)->GetAmount();
                    if (spellProto->SpellFamilyName != SPELLFAMILY_WARLOCK ||
                        !(spellProto->SpellFamilyFlags & flag96(0x100, 0x200C0, 0)))
                        bonus = std::min(bonus, (*i)->GetSpellInfo()->Effects[(*i)->GetEffIndex()].CalcValue());
                    AddPct(DoneTotalMod, bonus);
                }
                break;
            // Wildcard (patch 55): Ruin rank 5 (59741): its fire and shadow damage bonus (effect 1) is quadrupled
            // against targets above 75% health.
            case 59741:
                if (AuraEffect const* bonus = (*i)->GetBase()->GetEffect(EFFECT_1))
                    if (owner == this && (spellProto->GetSchoolMask() & bonus->GetMiscValue()) &&
                        victim->HealthAbovePct(75))
                        DoneTotalMod *= (100.0f + 4.0f * bonus->GetAmount()) / (100.0f + bonus->GetAmount());
                break;

'@) 'the Molten Fury case of the class scripts in Unit::SpellPctDamageModsDone'

$resilience = "                    Unit::ApplyResilience(this, &crit_chance, nullptr, false, CR_CRIT_TAKEN_SPELL);`n" +
    "                }`n                // scripted (increase crit chance ... against ... target by x%`n"
Edit-Core $unit $resilience (@'
                    // Wildcard (patch 55): Destructive Reach rank 3 (817918): more spell crit chance against hostile
                    // targets more than 20 yards away (effect 1).
                    if (caster && caster != this)
                        if (AuraEffect const* capstone = caster->GetAuraEffect(817918, EFFECT_1))
                            if (capstone->GetId() == 817918 && caster->IsHostileTo(this) &&
                                caster->GetDistance(this) > 20.0f)
                                crit_chance += capstone->GetAmount();

'@ + $resilience) 'the magic branch of Unit::SpellTakenCritChance'

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$loader = "void AddSC_WcmeEnchantScripts()`n{`n"
if (([regex]::Matches($text, [regex]::Escape($loader))).Count -ne 1) {
    throw "Core changed: WcmeEnchantScripts.cpp has no single: $($loader.Split("`n")[0])"
}
$classes = @'

// Wildcard (patch 55): ability review batch 30 group B (18 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB30B
{
static constexpr std::array<uint32, 3> ImprovedDemonicTactics = { 54347, 54348, 54349 };
static constexpr std::array<uint32, 2> WildImps = { 855350, 855352 };
static constexpr std::array<uint32, 6> PetCritPassives = { 35695, 19591, 80242, 80260, 106927, 109375 };
static constexpr uint32 PetCritShare = 1190101;
static constexpr std::array<uint32, 3> FireAndBrimstone = { 47266, 47267, 47268 };

bool IsWildImp(Unit const* unit)
{
    return std::find(WildImps.begin(), WildImps.end(), unit->GetEntry()) != WildImps.end();
}

bool SharesTacticsCrit(Unit const* pet)
{
    if (!pet || !pet->IsAlive() || !pet->IsCreature())
        return false;
    if (IsWildImp(pet))
        return true;
    uint32 const type = pet->GetCreatureType();
    return (type == CREATURE_TYPE_DEMON || type == CREATURE_TYPE_UNDEAD) &&
        std::none_of(PetCritPassives.begin(), PetCritPassives.end(), [pet](uint32 passive)
        { return pet->HasAura(passive); });
}

AuraEffect const* TacticsRank(Unit const* warlock)
{
    for (uint32 rank : ImprovedDemonicTactics)
        if (AuraEffect const* talent = warlock->GetAuraEffect(rank, EFFECT_0); talent && talent->GetId() == rank)
            return talent;
    return nullptr;
}

int32 TacticsCrit(Player const* warlock, AuraEffect const* talent)
{
    return CalculatePct<int32, float>(warlock->GetFloatValue(PLAYER_SPELL_CRIT_PERCENTAGE1 +
        static_cast<uint8>(SPELL_SCHOOL_FROST)), talent->GetSpellInfo()->Effects[EFFECT_0].CalcValue());
}

void GiveTacticsCrit(Unit* pet, int32 amount)
{
    Aura* share = pet->GetAura(PetCritShare);
    if (!share)
        share = pet->AddAura(PetCritShare, pet);
    if (!share)
        return;
    share->SetDuration(share->GetMaxDuration());
    for (uint8 effect : { EFFECT_0, EFFECT_1 })
        if (AuraEffect* crit = share->GetEffect(effect))
            crit->ChangeAmount(amount);
}

void ShareTacticsCrit(Player* warlock, AuraEffect const* talent)
{
    int32 const amount = TacticsCrit(warlock, talent);
    if (amount <= 0)
        return;
    std::vector<Unit*> const pets(warlock->m_Controlled.begin(), warlock->m_Controlled.end());
    for (Unit* pet : pets)
        if (SharesTacticsCrit(pet))
            GiveTacticsCrit(pet, amount);
}
}

// Improved Demonic Tactics (54347-54349): the warlock's demons and undead without a pet crit passive, Wild Imps
// included, get the talent's share of his spell crit (helper 1190101), renewed every 10 sec.
class spell_wcme_b30b_improved_demonic_tactics : public AuraScript
{
    PrepareAuraScript(spell_wcme_b30b_improved_demonic_tactics);

    bool Load() override
    {
        return GetUnitOwner()->IsPlayer();
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 10 * IN_MILLISECONDS;
    }

    void Share(AuraEffect const* aurEff)
    {
        if (std::find(WcmeB30B::ImprovedDemonicTactics.begin(), WcmeB30B::ImprovedDemonicTactics.end(),
            aurEff->GetId()) != WcmeB30B::ImprovedDemonicTactics.end())
            WcmeB30B::ShareTacticsCrit(GetTarget()->ToPlayer(), aurEff);
    }

    void ShareOnApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Share(aurEff);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_b30b_improved_demonic_tactics::CalcPeriodic,
            EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b30b_improved_demonic_tactics::Share, EFFECT_0,
            SPELL_AURA_DUMMY);
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b30b_improved_demonic_tactics::ShareOnApply, EFFECT_0,
            SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Improved Demonic Tactics: a new Wild Imp (855350, 855352) gets the crit share at once.
class wcme_b30b_wild_imp_crit : public AllCreatureScript
{
public:
    wcme_b30b_wild_imp_crit() : AllCreatureScript("wcme_b30b_wild_imp_crit") { }

    void OnCreatureAddWorld(Creature* creature) override
    {
        if (!creature->IsSummon() || !WcmeB30B::IsWildImp(creature))
            return;
        Unit* owner = creature->GetOwner();
        Player* warlock = owner ? owner->ToPlayer() : nullptr;
        AuraEffect const* talent = warlock ? WcmeB30B::TacticsRank(warlock) : nullptr;
        if (!talent)
            return;
        int32 const amount = WcmeB30B::TacticsCrit(warlock, talent);
        if (amount > 0)
            WcmeB30B::GiveTacticsCrit(creature, amount);
    }
};

// Fire and Brimstone Mystic Enchant (947266-947270): it raises both values of the talent (47266-47268), which are
// recalculated when the enchant comes and goes.
class spell_wcme_b30b_fire_and_brimstone_enchant : public AuraScript
{
    PrepareAuraScript(spell_wcme_b30b_fire_and_brimstone_enchant);

    void Recalculate(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* warlock = GetTarget();
        for (uint32 rank : WcmeB30B::FireAndBrimstone)
            for (uint8 effect : { EFFECT_0, EFFECT_1 })
                if (AuraEffect* talent = warlock->GetAuraEffect(rank, effect); talent && talent->GetId() == rank)
                    talent->RecalculateAmount();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b30b_fire_and_brimstone_enchant::Recalculate, EFFECT_1,
            SPELL_AURA_ADD_FLAT_MODIFIER, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b30b_fire_and_brimstone_enchant::Recalculate, EFFECT_1,
            SPELL_AURA_ADD_FLAT_MODIFIER, AURA_EFFECT_HANDLE_REAL);
    }
};

'@
$register = "    RegisterSpellScript(spell_wcme_b30b_improved_demonic_tactics);`n" +
    "    new wcme_b30b_wild_imp_crit();`n" +
    "    RegisterSpellScript(spell_wcme_b30b_fire_and_brimstone_enchant);`n"
$text = $text.Replace($loader, $classes.Replace("`r`n", "`n") + $loader + $register)
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 31 group A (19 Dec 2026; CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Manaripper, Duskripper, Dawnripper, Flameripper and Frostripper (the five Wildcard Rip copies, 904000-904090):
#   each tick adds 1.28% of (attack power + spell power of the copy's magic school) per combo point, worked out when
#   the finisher lands, plus the Rip idols' per-point bonus as stock Rip has. Nothing was bound to these chains, so
#   they only did their per-point base damage.
# - Firefall and Frostfall (Wildcard copies 284677 and 284664, all four ranks): the final star gives Hot Streak or
#   Fingers of Frost only when the caster knows that talent (or has the Random-mode rune 973827), as the text says;
#   it was given to everyone.
# - Firefall, Frostfall and Shadowfall (every rank of the Wildcard chains 284677, 284664, 284650 and of the Mystic
#   Enchant copies 1587884, 1587840, 1587796): the effect ends when the caster changes shapeshift form (into or out of
#   any form), loses control (stun, fear, confuse, charm) or mounts, as every copy's text says.
#   spell_wcme_b31a_fall_cancel checks the effect each second (the star ticks keep Starfall's own script, which only
#   holds the stars), and the core's Shadowfall tick script (spell_ascension_wildcard_shadowfall_tick) now ends the
#   effect on animal form, mount or loss of control.
Write-Host "Patch: ability review batch 31 group A (Wildcard Rip copies, Firefall, Frostfall and Shadowfall)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 31 group A (19 Dec 2026). Its sql/enchants rows bind the aura scripts.
namespace WcmeB31A
{
static constexpr float RipperPowerPerPoint = 0.0128f;
static constexpr uint32 IdolOfFeralShadows = 34241;
static constexpr uint32 IdolOfWorship = 60774;
static constexpr uint32 RandomModeRune = 973827;
static constexpr uint32 FirefallFirstRank = 284677;
static constexpr std::array<uint32, 6> HotStreakRanks = { 44445, 44446, 44448, 1144445, 1144446, 1144448 };
static constexpr std::array<uint32, 5> FingersOfFrostRanks = { 44543, 44545, 944543, 1144543, 1144545 };

template <std::size_t N>
static bool HasAnyAura(Unit const* unit, std::array<uint32, N> const& ids)
{
    for (uint32 id : ids)
        if (unit->HasAura(id))
            return true;
    return false;
}

static bool FallInterrupted(Unit const* caster)
{
    return caster->GetCreatureType() == CREATURE_TYPE_BEAST || caster->IsMounted() ||
        caster->HasUnitState(UNIT_STATE_CONTROLLED) || caster->IsCharmed();
}
}

class spell_wcme_b31a_ripper : public AuraScript
{
    PrepareAuraScript(spell_wcme_b31a_ripper);

    bool Load() override
    {
        Unit* caster = GetCaster();
        return caster && caster->IsPlayer();
    }

    void CalcAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        Unit* caster = GetCaster();
        if (!caster)
            return;
        uint8 const points = caster->ToPlayer()->GetComboPoints();
        if (!points)
            return;

        if (AuraEffect const* idol = caster->GetAuraEffect(WcmeB31A::IdolOfFeralShadows, EFFECT_0))
            amount += points * idol->GetAmount();
        else if (AuraEffect const* idol2 = caster->GetAuraEffect(WcmeB31A::IdolOfWorship, EFFECT_0))
            amount += points * idol2->GetAmount();

        SpellSchoolMask magic = SpellSchoolMask(GetSpellInfo()->GetSchoolMask() & ~SPELL_SCHOOL_MASK_NORMAL);
        if (!magic)
            magic = GetSpellInfo()->GetSchoolMask();
        float const power = caster->GetTotalAttackPowerValue(BASE_ATTACK) +
            float(std::max(0, caster->SpellBaseDamageBonusDone(magic)));
        amount += int32(power * WcmeB31A::RipperPowerPerPoint * points);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b31a_ripper::CalcAmount, EFFECT_0,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};

class spell_wcme_b31a_fall_final_star : public AuraScript
{
    PrepareAuraScript(spell_wcme_b31a_fall_final_star);

    void HandleFinalStar(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        if (owner->HasAura(WcmeB31A::RandomModeRune))
            return;
        bool const firefall = GetSpellInfo()->GetFirstRankSpell()->Id == WcmeB31A::FirefallFirstRank;
        if (firefall ? WcmeB31A::HasAnyAura(owner, WcmeB31A::HotStreakRanks) :
            WcmeB31A::HasAnyAura(owner, WcmeB31A::FingersOfFrostRanks))
            return;
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b31a_fall_final_star::HandleFinalStar, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

class spell_wcme_b31a_fall_cancel : public AuraScript
{
    PrepareAuraScript(spell_wcme_b31a_fall_cancel);

    ShapeshiftForm _castForm = FORM_NONE;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _castForm = GetTarget()->GetShapeshiftForm();
    }

    void HandleTick(AuraEffect const* /*aurEff*/)
    {
        Unit* owner = GetTarget();
        if (owner->GetShapeshiftForm() == _castForm && !WcmeB31A::FallInterrupted(owner))
            return;
        PreventDefaultAction();
        Remove(AURA_REMOVE_BY_CANCEL);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b31a_fall_cancel::HandleApply, EFFECT_0,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b31a_fall_cancel::HandleTick, EFFECT_0,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b31a_ripper);`n" +
    "    RegisterSpellScript(spell_wcme_b31a_fall_final_star);`n" +
    "    RegisterSpellScript(spell_wcme_b31a_fall_cancel);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionWildcardShadowfall.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$dummy = "    void HandleDummy(SpellEffIndex)`n    {`n        GetCaster()->CastSpell(GetHitUnit(), uint32(GetEffectValue()), true);`n    }`n"
if (([regex]::Matches($text, [regex]::Escape($dummy))).Count -ne 1) { throw "Core changed: AscensionWildcardShadowfall.cpp has no single HandleDummy body" }
$replacement = @'
    void HandleDummy(SpellEffIndex)
    {
        Unit* caster = GetCaster();
        // Wildcard (patch 55): animal form, mount or loss of control ends the stars (ability review batch 31 group A).
        if (caster->GetCreatureType() == CREATURE_TYPE_BEAST || caster->IsMounted() ||
            caster->HasUnitState(UNIT_STATE_CONTROLLED) || caster->IsCharmed())
        {
            if (SpellInfo const* spellInfo = GetTriggeringSpell())
                caster->RemoveAurasDueToSpell(spellInfo->Id);
            return;
        }
        caster->CastSpell(GetHitUnit(), uint32(GetEffectValue()), true);
    }

'@
$text = $text.Replace($dummy, $replacement.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 32 group B (19 Dec 2026; CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Master of Arms, Epic copy 978709: when the Mortal Strike follow-up of Strength of Arms (965687, and its unused
#   rank 2 965688) procs on the ability it boosts (its charge is used), a holder of the Epic gains a stack of its own Master of Arms
#   buff (978710, armor penetration rating from Strength, up to 2 stacks). The buff running out on its own gives none.
Write-Host "Patch: ability review batch 32 group B (Master of Arms Epic)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 32 group B (19 Dec 2026). Its sql/enchants rows bind the aura script.
namespace WcmeB32B
{
static constexpr uint32 MasterOfArmsEpic = 978709;
static constexpr uint32 MasterOfArmsEpicBuff = 978710;
}

class spell_wcme_b32b_strength_of_arms_used : public AuraScript
{
    PrepareAuraScript(spell_wcme_b32b_strength_of_arms_used);

    void AfterProcHandler(ProcEventInfo& /*eventInfo*/)
    {
        Unit* target = GetTarget();
        if (target->HasAura(WcmeB32B::MasterOfArmsEpic))
            target->CastSpell(target, WcmeB32B::MasterOfArmsEpicBuff, true);
    }

    void Register() override
    {
        AfterProc += AuraProcFn(spell_wcme_b32b_strength_of_arms_used::AfterProcHandler);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b32b_strength_of_arms_used);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 33 group A (20 Dec 2026; priority-3 CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Kindles for Holy Fire (talent 270327, Mystic Enchant 1692859): its buff 270301 holds Ascension's against-monsters
#   (+25% a stack) and against-players (+20% a stack) modifiers, which the core ignores, so Holy Fire never gained
#   anything, and the buff was never used up. wcme_b33a_hooks raises the direct damage of the next Holy Fire (every
#   copy: Holy Fire's priest class flag) by the stacks' total against the target's kind and then ends the buff. The
#   damage over time is not raised, as the text says.
Write-Host "Patch: ability review batch 33 group A (Kindles for Holy Fire)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 33 group A (20 Dec 2026).
namespace WcmeB33A
{
static constexpr uint32 KindlesForHolyFire = 270301;
}

class wcme_b33a_hooks : public UnitScript
{
public:
    wcme_b33a_hooks() : UnitScript("wcme_b33a_hooks", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* target, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (damage <= 0 || !target || !attacker || !spellInfo || spellInfo->SpellFamilyName != SPELLFAMILY_PRIEST ||
            target == attacker)
            return;
        Aura* kindles = attacker->GetAura(WcmeB33A::KindlesForHolyFire);
        if (!kindles)
            return;
        AuraEffect const* bonus = kindles->GetEffect(target->IsControlledByPlayer() ? EFFECT_1 : EFFECT_0);
        if (!bonus || !bonus->IsAffectedOnSpell(spellInfo))
            return;
        damage = int32(std::min<int64>(INT32_MAX, int64(damage) * (100 + bonus->GetAmount()) / 100));
        kindles->Remove();
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b33a_hooks();`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 33 group B (20 Dec 2026; priority-3 CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Charged Ice (talent 278155, Mystic Enchant 1693473): a new Charged Ice stack no longer resets the buff's (278156)
#   remaining time, as its text says; spell_wcme_b33b_charged_ice keeps the time left from before the stack.
# - Primordial Fury (talent 273488, Mystic Enchant 1692646): while the buff (273487) is up, a critical direct damage
#   ability or spell fires its Elemental hit (273489) only with 50 rage or more, and takes 50 rage from the Hero's rage
#   bar whatever the main power is (spell_wcme_b33b_primordial_fury). Until the build, each qualifying crit fires the
#   hit and the buff's own burn (273490) takes up to 50 rage from any Hero (Wildcard Heroes have rage as an active
#   power), without needing it.
# - Molten Ammo (talent 277818, Mystic Enchant 1693454): while the buff (277819) is up, Aimed Shot, Steady Shot and
#   Multi-Shot hits add half their damage as Fire damage (277820, the buff's own 50 and helper) to the target they hit
#   (spell_wcme_b33b_molten_ammo). Nothing turned the buff into damage.
Write-Host "Patch: ability review batch 33 group B (Charged Ice, Primordial Fury, Molten Ammo)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 33 group B (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB33B
{
static constexpr int32 PrimordialFuryRage = 500;
}

class spell_wcme_b33b_charged_ice : public SpellScript
{
    PrepareSpellScript(spell_wcme_b33b_charged_ice);

    int32 _remaining = 0;

    void RememberRemaining(SpellMissInfo /*missInfo*/)
    {
        Unit* caster = GetCaster();
        if (Aura const* buff = caster->GetAura(GetSpellInfo()->Id, caster->GetGUID()))
            _remaining = buff->GetDuration();
    }

    void KeepRemaining()
    {
        if (_remaining <= 0)
            return;
        Unit* caster = GetCaster();
        if (Aura* buff = caster->GetAura(GetSpellInfo()->Id, caster->GetGUID()))
            buff->SetDuration(_remaining);
    }

    void Register() override
    {
        BeforeHit += BeforeSpellHitFn(spell_wcme_b33b_charged_ice::RememberRemaining);
        AfterHit += SpellHitFn(spell_wcme_b33b_charged_ice::KeepRemaining);
    }
};

class spell_wcme_b33b_primordial_fury : public AuraScript
{
    PrepareAuraScript(spell_wcme_b33b_primordial_fury);

    bool CheckRage(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        return eventInfo.GetActor() == owner && target && target != owner &&
            owner->GetPower(POWER_RAGE) >= WcmeB33B::PrimordialFuryRage;
    }

    void SpendRage(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->ModifyPower(POWER_RAGE, -WcmeB33B::PrimordialFuryRage);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b33b_primordial_fury::CheckRage);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b33b_primordial_fury::SpendRage, EFFECT_1,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b33b_molten_ammo : public AuraScript
{
    PrepareAuraScript(spell_wcme_b33b_molten_ammo);

    bool CheckShot(ProcEventInfo& eventInfo)
    {
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        Unit* target = eventInfo.GetActionTarget();
        return eventInfo.GetActor() == GetTarget() && damage && damage->GetDamage() && target &&
            target != GetTarget();
    }

    void AddFire(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        uint32 const fire = uint32(aurEff->GetMiscValue());
        int32 amount = int32(CalculatePct(eventInfo.GetDamageInfo()->GetDamage(), aurEff->GetAmount()));
        if (!fire || amount <= 0)
            return;
        GetTarget()->CastCustomSpell(eventInfo.GetActionTarget(), fire, &amount, nullptr, nullptr, true, nullptr,
            aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b33b_molten_ammo::CheckShot);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b33b_molten_ammo::AddFire, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b33b_charged_ice);`n" +
    "    RegisterSpellScript(spell_wcme_b33b_primordial_fury);`n" +
    "    RegisterSpellScript(spell_wcme_b33b_molten_ammo);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 34 group C (20 Dec 2026; priority-3 CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Conduit (every rank, 278408 and 278597-278606): the zone lasts one second longer per Lightning Shield charge it
#   eats, and eats the shield, on every rank. The core's duration script looked only for rank 4 (278599).
# - Charged Thunder (283374, also its Mystic Enchant 1692971): Stormstrike refills Lightning Shield (any copy: stock,
#   CoA, Thunder Hide) to its full charges. Its helper 283375 added 99 charges with no cap instead.
#   spell_wcme_b34c_charged_thunder_refill is bound to 283375 in the batch's sql/enchants rows.
# - Flame Throwing (Wildcard ranks 11100, 12353 and 812352): rank 3 now reaches every damaging spell, as ranks 1-2 do
#   (it reached every mage spell instead); the ranks' unlisted +2/4/6 to the first value of every mage spell is gone;
#   and only the highest Flame Throwing range bonus counts on a spell (the CoA copies 1111100 and 1112353 and their
#   Mystic Enchant 1312353 are the similar effects), as the text says.
Write-Host "Patch: ability review batch 34 group C (Conduit, Charged Thunder, Flame Throwing)"
& {
$file = 'core/src/server/coa/AscensionHeroShaman.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$lookup = "        Aura* conduit = caster->GetAura(ConduitBuff, caster->GetGUID());`n"
if (([regex]::Matches($text, [regex]::Escape($lookup))).Count -ne 1) { throw "Core changed: AscensionHeroShaman.cpp has no single Conduit aura lookup" }
$replacement = @'
        // Wildcard (patch 55): any Conduit rank, not only rank 4 (ability review batch 34 group C).
        Aura* conduit = nullptr;
        for (SpellInfo const* rank = sSpellMgr->GetSpellInfo(sSpellMgr->GetFirstSpellInChain(ConduitBuff));
            rank && !conduit; rank = rank->GetNextRankSpell())
            conduit = caster->GetAura(rank->Id, caster->GetGUID());

'@
$text = $text.Replace($lookup, $replacement.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 34 group C (20 Dec 2026). Its sql/enchants rows bind the spell scripts.
namespace WcmeB34C
{
static constexpr uint32 LightningShieldFamilyFlag0 = 0x400;
}

class spell_wcme_b34c_charged_thunder_refill : public SpellScript
{
    PrepareSpellScript(spell_wcme_b34c_charged_thunder_refill);

    void Refill(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* target = GetHitUnit();
        if (!target)
            return;
        AuraEffect* shield = target->GetAuraEffect(SPELL_AURA_PROC_TRIGGER_SPELL, SPELLFAMILY_SHAMAN,
            WcmeB34C::LightningShieldFamilyFlag0, 0, 0, target->GetGUID());
        if (!shield)
            return;
        Aura* aura = shield->GetBase();
        uint8 const full = aura->CalcMaxCharges();
        if (aura->GetCharges() < full)
            aura->SetCharges(full);
    }

    void SkipSecondCopy(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b34c_charged_thunder_refill::Refill, EFFECT_0,
            SPELL_EFFECT_ASCENSION_MODIFY_AURA_CHARGES);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b34c_charged_thunder_refill::SkipSecondCopy, EFFECT_1,
            SPELL_EFFECT_ASCENSION_MODIFY_AURA_CHARGES);
    }
};


'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b34c_charged_thunder_refill);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Spells/SpellInfo.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$special = "    // Flame Throwing has no SpellAffect.dbc row and a zero class mask, so the generic lookup below`n" +
    "    // would match nothing for its range modifier; its tooltip names every damaging spell of its`n" +
    "    // owner, not one spell family. Its other (undocumented) modifier effect is left alone.`n" +
    "    if ((mod->spellId == 11100 || mod->spellId == 12353) && mod->op == SPELLMOD_RANGE)`n" +
    "        return DealsDamage(this);`n"
$anchor = "bool SpellInfo::IsAffectedBySpellMods() const`n{`n"
foreach ($a in @($special, $anchor)) {
    if (([regex]::Matches($text, [regex]::Escape($a))).Count -ne 1) { throw "Core changed: SpellInfo.cpp has no single: $($a.Split("`n")[0])" }
}
$helper = @'
// Wildcard (patch 55): only the highest Flame Throwing range bonus counts (ability review batch 34 group C).
namespace WcmeB34C
{
    constexpr std::array<uint32, 3> FlameThrowingWildcard = { 11100, 12353, 812352 };
    constexpr std::array<uint32, 3> FlameThrowingCoA = { 1111100, 1112353, 1312353 };

    bool IsOneOf(std::array<uint32, 3> const& ids, uint32 id)
    {
        return std::find(ids.begin(), ids.end(), id) != ids.end();
    }

    bool FlameThrowingReaches(SpellInfo const* spell, AuraEffect const* effect)
    {
        if (IsOneOf(FlameThrowingWildcard, effect->GetId()))
            return DealsDamage(spell);
        SpellInfo const* source = effect->GetSpellInfo();
        return spell->IsAffected(source->SpellFamilyName, source->Effects[effect->GetEffIndex()].SpellClassMask);
    }

    bool FlameThrowingCounts(SpellInfo const* spell, SpellModifier const* mod)
    {
        Unit const* owner = mod->ownerAura ? mod->ownerAura->GetUnitOwner() : nullptr;
        if (!owner)
            return true;
        for (AuraEffect const* effect : owner->GetAuraEffectsByType(SPELL_AURA_ADD_FLAT_MODIFIER))
        {
            uint32 const id = effect->GetId();
            if (id == mod->spellId || effect->GetMiscValue() != SPELLMOD_RANGE ||
                !(IsOneOf(FlameThrowingWildcard, id) || IsOneOf(FlameThrowingCoA, id)) ||
                !FlameThrowingReaches(spell, effect))
                continue;
            if (effect->GetAmount() > mod->value || (effect->GetAmount() == mod->value && id < mod->spellId))
                return false;
        }
        return true;
    }
}


'@
$replacement = @'
    // Flame Throwing has no SpellAffect.dbc row and a zero class mask, so the generic lookup below
    // would match nothing for its range modifier; its tooltip names every damaging spell of its
    // owner, not one spell family.
    // Wildcard (patch 55): rank 3 too, range only, highest Flame Throwing bonus (ability review batch 34 group C).
    if (mod->spellId == 11100 || mod->spellId == 12353 || mod->spellId == 812352)
        return mod->op == SPELLMOD_RANGE && DealsDamage(this) && WcmeB34C::FlameThrowingCounts(this, mod);
    if ((mod->spellId == 1111100 || mod->spellId == 1112353 || mod->spellId == 1312353) &&
        mod->op == SPELLMOD_RANGE && !WcmeB34C::FlameThrowingCounts(this, mod))
        return false;

'@
$text = $text.Replace($special, $replacement.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
$text = $text.Replace($anchor, $helper.Replace("`r`n", "`n") + $anchor)
Set-Content $file $text -NoNewline
}


# ---- Ability review, batch 34 group D (20 Dec 2026; priority-3 CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Corrupting Shadows (talent 283090) and Corrupted Shiv (285943): the Corruption they apply is the caster's own
#   version, the highest rank known in the stock chain (172) or the CoA chain (1100172), the CoA one on a tie. They
#   always applied the stock spell, which stacked beside the caster's own CoA Corruption on the same target.
# - Mana Feed (talent 30326 and rank 2 830326): the pet's regeneration (830327, 830328) gives 3% (6% at rank 2) of the
#   pet's missing mana every 5 sec, as the text says, instead of that share of its maximum mana.
Write-Host "Patch: ability review batch 34 group D (Corrupting Shadows' Corruption version, Mana Feed regeneration)"
& {
$file = 'core/src/server/coa/AscensionMysticEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$rank = @'
uint32 CorruptionRank(Unit const* caster)
{
    uint32 rank = SPELL_CORRUPTION_R1;
    Player const* player = caster->ToPlayer();
    for (SpellInfo const* spell = sSpellMgr->GetSpellInfo(SPELL_CORRUPTION_R1); player && spell; spell = spell->GetNextRankSpell())
        if (player->HasSpell(spell->Id))
            rank = spell->Id;
    return rank;
}
'@
$rank = $rank.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($rank))).Count -ne 1) { throw "Core changed: AscensionMysticEnchantScripts.cpp has no single CorruptionRank body" }
$replacement = @'
// Wildcard (patch 55): the caster's own Corruption chain, stock or CoA (ability review batch 34 group D).
uint32 CorruptionRank(Unit const* caster)
{
    static constexpr uint32 CoaCorruptionFirstRank = 1100172;
    uint32 rank = SPELL_CORRUPTION_R1;
    uint8 known = 0;
    Player const* player = caster->ToPlayer();
    for (uint32 firstRank : { uint32(SPELL_CORRUPTION_R1), CoaCorruptionFirstRank })
        for (SpellInfo const* spell = sSpellMgr->GetSpellInfo(firstRank); player && spell;
            spell = spell->GetNextRankSpell())
            if (player->HasSpell(spell->Id) && spell->GetRank() >= known)
            {
                known = spell->GetRank();
                rank = spell->Id;
            }
    return rank;
}
'@
$text = $text.Replace($rank, $replacement.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 34 group D (20 Dec 2026). Its sql/enchants rows bind the spell script.
class spell_wcme_b34d_mana_feed_regen : public SpellScript
{
    PrepareSpellScript(spell_wcme_b34d_mana_feed_regen);

    void HandleEnergize(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* pet = GetHitUnit();
        int32 const power = GetSpellInfo()->Effects[effIndex].MiscValue;
        if (!pet || !pet->IsAlive() || power < 0 || power >= int32(MAX_POWERS))
            return;
        Powers const type = Powers(power);
        int32 const missing = int32(pet->GetMaxPower(type)) - int32(pet->GetPower(type));
        int32 const gain = missing > 0 ? CalculatePct(missing, GetEffectValue()) : 0;
        if (gain > 0)
            GetCaster()->EnergizeBySpell(pet, GetSpellInfo()->Id, gain, type);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b34d_mana_feed_regen::HandleEnergize, EFFECT_0,
            SPELL_EFFECT_ENERGIZE_PCT);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b34d_mana_feed_regen);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 35 group A (20 Dec 2026; CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Boulder Dash (Wildcard 281160): while the Hero rolls, spells and abilities they cast themselves fail, as for the
#   Primalist's own Boulder Dash (500692). The CoA cast lock only looked at the Primalist copy; the Primalist check is
#   unchanged. The immunity, pacify and damage coefficient rows are in the batch's sql/enchants rows.
# - Hemostasis (Wildcard 281190): stunning a target opens the reactivation window (281193) and swaps Hemostasis for
#   Blood Burst (281192) on the bar for as long as the window lasts; Blood Burst always strikes the trapped target, pops
#   the orb and lets its healing cut (281194) land. The CoA version (681304, 302895, 803326) keeps its own scripts.
# - Seismic Tremor (Wildcard 281240-281244): the damage over time starts low and grows every tick; the total over the
#   whole duration is unchanged (tick k of n deals 2k/(n+1) of an even tick).
# - Spite (Wildcard 281250): the three shots come first and the leap back follows the third shot, as on the
#   Barbarian's Spite (707584). The core's Hero script leapt at the cast; it now only stops that early leap, and the
#   Barbarian volley script (registered again as spell_wcme_b35a_spite_volley) fires 281251 and leaps.
# - Inferno Barrier (Wildcard 289428-289433): an attacker who deals damage to the shielded ally, by melee, ranged or
#   spell (not over time), takes the barrier's Fire damage plus a tenth of the caster's Spirit, like the Pyromancer's
#   own copy (504380). The barrier's damage shield effect becomes a proc (so melee does not hit twice).
Write-Host "Patch: ability review batch 35 group A (Boulder Dash, Hemostasis, Seismic Tremor, Spite, Inferno Barrier)"
& {
$file = 'core/src/server/coa/AscensionPrimalistBoulder.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$enum = "    BoulderPacify = 681302`n"
$lock = "        if (UsesAscensionClassMechanics(caster->ToPlayer(), CLASS_WILDWALKER) && !spell->IsTriggered() &&`n            caster->HasAura(BoulderDash, caster->GetGUID()))`n"
foreach ($anchor in @($enum, $lock)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionPrimalistBoulder.cpp has no single: $($anchor.Split("`n")[0])" }
}
$newEnum = "    BoulderPacify = 681302,`n    WildcardBoulderDash = 281160`n"
$newLock = @'
        // Wildcard (patch 55): the Wildcard copy locks casting too (ability review batch 35 group A).
        if (!spell->IsTriggered() && ((UsesAscensionClassMechanics(caster->ToPlayer(), CLASS_WILDWALKER) &&
            caster->HasAura(BoulderDash, caster->GetGUID())) ||
            (caster->IsPlayer() && caster->HasAura(WildcardBoulderDash, caster->GetGUID()))))

'@
$text = $text.Replace($enum, $newEnum)
$text = $text.Replace($lock, $newLock.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionBarbarianAbilities.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$volley = @'
        Player* player = Owner(GetCaster());
        Unit* target = GetTarget();
        if (!player || !target->IsAlive() || !player->IsValidAttackTarget(target) || _shots >= 3)
            return;
        player->CastSpell(target, GetId() == 707584 ? 520541 : 807236, true, nullptr, effect);
        if (++_shots == 3 && GetId() == 707584)
            LeapBack(player);

'@
$volley = $volley.Replace("`r`n", "`n").TrimEnd("`n") + "`n"
$leap = @'
        PreventHitDefaultEffect(index);
        SpellEffectInfo const& leap = GetSpellInfo()->Effects[index];
        player->JumpTo(leap.MiscValue / 10.0f, leap.CalcValue() / 10.0f, false);
        sScriptMgr->AnticheatSetUnderACKmount(player);
        player->SetFallInformation(GameTime::GetGameTime().count(), player->GetPositionZ());

'@
$leap = $leap.Replace("`r`n", "`n").TrimEnd("`n") + "`n"
$register = "    RegisterSpellScript(aura_ascension_barbarian_volley);`n"
foreach ($anchor in @($volley, $leap, $register)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionBarbarianAbilities.cpp has no single: $($anchor.Split("`n")[0])" }
}
$newVolley = @'
        // Wildcard (patch 55): the Wildcard Spite (281250) shoots 281251 three times, then leaps back (ability review
        // batch 35 group A).
        bool const wildcardSpite = GetId() == 281250;
        Player* player = wildcardSpite && GetCaster() ? GetCaster()->ToPlayer() : Owner(GetCaster());
        Unit* target = GetTarget();
        if (!player || !target->IsAlive() || !player->IsValidAttackTarget(target) || _shots >= 3)
            return;
        player->CastSpell(target, GetId() == 707584 ? 520541 : wildcardSpite ? 281251 : 807236, true, nullptr, effect);
        if (++_shots == 3 && (GetId() == 707584 || wildcardSpite))
            LeapBack(player);

'@
$newLeap = @'
        // Wildcard (patch 55): no leap at the cast; spell_wcme_b35a_spite_volley leaps after the third shot.
        PreventHitDefaultEffect(index);

'@
$text = $text.Replace($volley, $newVolley.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
$text = $text.Replace($leap, $newLeap.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
$text = $text.Replace($register, $register + "    RegisterSpellScriptWithArgs(aura_ascension_barbarian_volley, `"spell_wcme_b35a_spite_volley`");`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 35 group A (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB35A
{
static constexpr uint32 Hemostasis = 281190;
static constexpr uint32 BloodBurst = 281192;
static constexpr uint32 HemostasisReady = 281193;
static constexpr uint32 InfernoBarrierFirst = 289428;
static constexpr uint32 InfernoBarrierLast = 289433;
static constexpr uint32 InfernoRetaliation = 524623;
static constexpr float InfernoSpiritShare = 0.1f;

Unit* HemostasisVictim(Player* player)
{
    if (!player || !player->IsAlive() || !player->IsInWorld() || !player->HasActiveSpell(Hemostasis))
        return nullptr;
    Aura* window = player->GetAura(HemostasisReady, player->GetGUID());
    if (!window)
        return nullptr;
    Unit* victim = ObjectAccessor::GetUnit(*player, ObjectGuid(window->GetScriptValue(Hemostasis)));
    return victim && victim->IsAlive() && player->InSamePhase(victim) && player->IsValidAttackTarget(victim) &&
        victim->HasAura(Hemostasis, player->GetGUID()) ? victim : nullptr;
}
}

class spell_wcme_b35a_hemostasis : public AuraScript
{
    PrepareAuraScript(spell_wcme_b35a_hemostasis);

    void OpenWindow(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !player->HasActiveSpell(WcmeB35A::Hemostasis))
            return;
        Aura* window = player->AddAura(WcmeB35A::HemostasisReady, player);
        if (!window)
            return;
        window->SetScriptValue(WcmeB35A::Hemostasis, GetTarget()->GetGUID().GetRawValue());
        if (player->GetSpellMap().find(WcmeB35A::BloodBurst) == player->GetSpellMap().end())
            player->learnSpell(WcmeB35A::BloodBurst, true);
        player->SetTemporarySpellReplacement(WcmeB35A::Hemostasis, WcmeB35A::BloodBurst);
        if (player->GetTemporarySpellReplacement(WcmeB35A::Hemostasis) != WcmeB35A::BloodBurst)
            player->RemoveAurasDueToSpell(WcmeB35A::HemostasisReady, player->GetGUID());
    }

    void CloseWindow(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;
        Aura* window = player->GetAura(WcmeB35A::HemostasisReady, player->GetGUID());
        if (window && window->GetScriptValue(WcmeB35A::Hemostasis) == GetTarget()->GetGUID().GetRawValue())
            player->RemoveAurasDueToSpell(WcmeB35A::HemostasisReady, player->GetGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b35a_hemostasis::OpenWindow, EFFECT_0, SPELL_AURA_MOD_STUN,
            AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b35a_hemostasis::CloseWindow, EFFECT_0,
            SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_b35a_hemostasis_ready : public AuraScript
{
    PrepareAuraScript(spell_wcme_b35a_hemostasis_ready);

    void CloseWindow(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
        {
            player->SetTemporarySpellReplacement(WcmeB35A::Hemostasis, 0);
            player->removeSpell(WcmeB35A::BloodBurst, SPEC_MASK_ALL, true);
        }
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b35a_hemostasis_ready::CloseWindow, EFFECT_0,
            SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_b35a_blood_burst : public SpellScript
{
    PrepareSpellScript(spell_wcme_b35a_blood_burst);

    void PopOwnOrb(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* victim = GetHitUnit())
            victim->RemoveAurasDueToSpell(WcmeB35A::Hemostasis, GetCaster()->GetGUID());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b35a_blood_burst::PopOwnOrb, EFFECT_2,
            SPELL_EFFECT_REMOVE_AURA);
    }
};

class wcme_b35a_blood_burst_target : public AllSpellScript
{
public:
    wcme_b35a_blood_burst_target() : AllSpellScript("wcme_b35a_blood_burst_target",
        { ALLSPELLHOOK_CAN_PREPARE, ALLSPELLHOOK_ON_SPELL_CHECK_CAST }) { }

    bool CanPrepare(Spell* spell, SpellCastTargets const* /*targets*/, AuraEffect const* /*triggeredByAura*/) override
    {
        if (spell->GetSpellInfo()->Id != WcmeB35A::BloodBurst)
            return true;
        Unit* victim = WcmeB35A::HemostasisVictim(spell->GetCaster()->ToPlayer());
        if (!victim)
            return false;
        spell->m_targets.SetUnitTarget(victim);
        return true;
    }

    void OnSpellCheckCast(Spell* spell, bool /*strict*/, SpellCastResult& result) override
    {
        if (spell->GetSpellInfo()->Id != WcmeB35A::BloodBurst)
            return;
        Unit* victim = WcmeB35A::HemostasisVictim(spell->GetCaster()->ToPlayer());
        if (!victim || victim != spell->m_targets.GetUnitTarget())
            result = SPELL_FAILED_BAD_TARGETS;
    }
};

class spell_wcme_b35a_seismic_tremor_ramp : public AuraScript
{
    PrepareAuraScript(spell_wcme_b35a_seismic_tremor_ramp);

    int32 _evenTick = 0;
    int32 _lastSet = 0;

    void Ramp(AuraEffect const* aurEff)
    {
        AuraEffect* dot = GetEffect(aurEff->GetEffIndex());
        int32 const totalTicks = aurEff->GetTotalTicks();
        if (!dot || totalTicks <= 0)
            return;
        if (dot->GetAmount() != _lastSet)
            _evenTick = dot->GetAmount();
        int32 const tick = std::clamp<int32>(int32(aurEff->GetTickNumber()), 1, totalTicks);
        _lastSet = int32(int64(_evenTick) * 2 * tick / (totalTicks + 1));
        dot->SetAmount(_lastSet);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b35a_seismic_tremor_ramp::Ramp, EFFECT_1,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};

class spell_wcme_b35a_inferno_barrier : public AuraScript
{
    PrepareAuraScript(spell_wcme_b35a_inferno_barrier);

    bool CheckAttacker(ProcEventInfo& eventInfo)
    {
        Unit* attacker = eventInfo.GetActor();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        SpellInfo const* spellInfo = eventInfo.GetSpellInfo();
        return attacker && attacker != GetTarget() && attacker->IsAlive() && damage &&
            (damage->GetDamage() || damage->GetAbsorb()) &&
            (!spellInfo || spellInfo->Id != WcmeB35A::InfernoRetaliation) &&
            GetTarget()->IsValidAttackTarget(attacker);
    }

    void Retaliate(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* caster = GetCaster();
        if (!caster)
            return;
        int32 damage = aurEff->GetAmount() + int32(caster->GetStat(STAT_SPIRIT) * WcmeB35A::InfernoSpiritShare);
        GetTarget()->CastCustomSpell(eventInfo.GetActor(), WcmeB35A::InfernoRetaliation, &damage, nullptr, nullptr,
            true, nullptr, aurEff, caster->GetGUID());
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b35a_inferno_barrier::CheckAttacker);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b35a_inferno_barrier::Retaliate, EFFECT_1, SPELL_AURA_DUMMY);
    }
};

class wcme_b35a_spell_data : public GlobalScript
{
public:
    wcme_b35a_spell_data() : GlobalScript("wcme_b35a_spell_data", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* spellInfo) override
    {
        if (spellInfo->Id == WcmeB35A::HemostasisReady || spellInfo->Id == 281161)
        {
            spellInfo->AttributesCu |= SPELL_ATTR0_CU_AURA_CANNOT_BE_SAVED;
            spellInfo->AttributesCu &= ~SPELL_ATTR0_CU_FORCE_AURA_SAVING;
        }
        else if (spellInfo->Id >= WcmeB35A::InfernoBarrierFirst && spellInfo->Id <= WcmeB35A::InfernoBarrierLast &&
            spellInfo->Effects[EFFECT_1].ApplyAuraName == SPELL_AURA_DAMAGE_SHIELD)
            spellInfo->Effects[EFFECT_1].ApplyAuraName = SPELL_AURA_DUMMY;
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$registrations = @'
    RegisterSpellScript(spell_wcme_b35a_hemostasis);
    RegisterSpellScript(spell_wcme_b35a_hemostasis_ready);
    RegisterSpellScript(spell_wcme_b35a_blood_burst);
    new wcme_b35a_blood_burst_target();
    RegisterSpellScript(spell_wcme_b35a_seismic_tremor_ramp);
    RegisterSpellScript(spell_wcme_b35a_inferno_barrier);
    new wcme_b35a_spell_data();

'@
$text = $text.Replace($register, $register + $registrations.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 35 group B (20 Dec 2026; CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Build: Repulsion Unit (280300): its summon named a creature that does not exist (280301), so nothing appeared. It
#   now builds the Tinker's Repulsion Unit (500366), and the device script accepts a Hero who built it with 280300 as
#   its owner (it only knew Tinkers), so it knocks back enemies within 6 yards every 5 sec while it stands. Build:
#   Noise Box (280310, found broken the same way in review) builds the core's redirected device 52036, which now also
#   takes a Hero who built it with 280310 as its owner, so it no longer vanishes at once.
# - Spectral Warden (280770): its summon named a missing creature (280771); it now calls the Reaper's Spectral Warden
#   guardian (100481) with the Reaper's guardian damage, and the party shield adds 1.5 times the caster's Stamina for
#   any caster, as the text says (the Stamina share only reached the Reaper copy 805716).
# - Death's Due (280360): the closing Shadowfrost strike (280361) lands only when the target is below 20% health as the
#   curse ends (spell_wcme_b35b_deaths_due); it landed whatever the target's health. Its spell power and attack power
#   shares are in the batch's spell_bonus_data rows.
# - Dark Tonic (289270-289274): the heal adds three times the drinker's Stamina, as the text says. The Witch Hunter
#   tonic script knew only the class copies (six times Stamina, Witch Hunters only); those are unchanged.
# - Tracer Augmentation (280655): putting it on the gun did nothing (no script took its enchant effect). The Tinker
#   augmentation script now also takes this copy, for any caster with a gun: enchant 280658 for an hour, whose passive
#   (280656) adds 5% weapon damage as Fire (280657) to each ranged auto attack through the batch's spell_proc row.
Write-Host "Patch: ability review batch 35 group B (Repulsion Unit, Spectral Warden, Death's Due, Dark Tonic, Tracer Augmentation)"
& {
$file = 'core/src/server/coa/AscensionTinkerSummons.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = @'
        if (!player && summoner && me->GetEntry() == 226112)
            player = summoner->ToPlayer();
'@.Replace("`r`n", "`n")
$replacement = @'
        if (!player && summoner && me->GetEntry() == 226112)
            player = summoner->ToPlayer();
        // Wildcard (patch 55): a Hero's Build: Repulsion Unit (280300) or Build: Noise Box (280310) device (ability
        // review batch 35 group B).
        if (!player && summoner && ((me->GetEntry() == 500366 && me->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 280300) ||
            (me->GetEntry() == 52036 && me->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 280310)))
            player = summoner->ToPlayer();
'@.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or the Firepot Drone section did not run): AscensionTinkerSummons.cpp has no single device owner fallback" }
$text = $text.Replace($anchor, $replacement)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionReaperTalents.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    SPELL_SPECTRAL_WARDEN = 805716,
'@, @'
    SPELL_SPECTRAL_WARDEN = 805716,
    SPELL_WILDCARD_SPECTRAL_WARDEN = 280770,
'@, 'Spectral Warden id')
$edits += ,@(@'
        if (!player || player->getClass() != CLASS_REAPER || !guardian ||
            (guardian->GetEntry() != NPC_SPECTRAL_WARDEN && guardian->GetEntry() != NPC_SPECTRAL_SCYTHE &&
'@, @'
        // Wildcard (patch 55): also a Hero's Spectral Warden (280770) guardian (ability review batch 35 group B).
        if (!player || !guardian || (player->getClass() != CLASS_REAPER &&
                guardian->GetUInt32Value(UNIT_CREATED_BY_SPELL) != SPELL_WILDCARD_SPECTRAL_WARDEN) ||
            (guardian->GetEntry() != NPC_SPECTRAL_WARDEN && guardian->GetEntry() != NPC_SPECTRAL_SCYTHE &&
'@, 'spectral guardian class gate')
$edits += ,@(@'
            value += caster->GetStat(STAT_STAMINA) * 1.5f;

'@, @'
            value += caster->GetStat(STAT_STAMINA) * 1.5f;

        // Wildcard (patch 55): the Hero's Spectral Warden shield, any caster (ability review batch 35 group B).
        if (caster && caster->IsPlayer() && info->Id == SPELL_WILDCARD_SPECTRAL_WARDEN && index == EFFECT_1 &&
            info->Effects[index].IsAura(SPELL_AURA_SCHOOL_ABSORB))
            value += caster->GetStat(STAT_STAMINA) * 1.5f;

'@, 'Spectral Warden Stamina share')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionReaperTalents.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionWitchHunterTonics.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
bool IsDarkTonicContract(SpellInfo const* spellInfo)
{
    if (!spellInfo || !(spellInfo->Id == 680491 || (spellInfo->Id >= 572295 && spellInfo->Id <= 572298)))
        return false;

    SpellEffectInfo const& heal = spellInfo->Effects[EFFECT_0];
    return spellInfo->SpellFamilyName == WITCH_HUNTER_SPELL_FAMILY &&
        spellInfo->SpellFamilyFlags == flag96(0, 67108864, 512) &&
'@, @'
// Wildcard (patch 55): the Hero's Dark Tonic ranks 289270-289274 (ability review batch 35 group B).
bool IsWildcardDarkTonic(SpellInfo const* spellInfo)
{
    return spellInfo && spellInfo->Id >= 289270 && spellInfo->Id <= 289274;
}

bool IsDarkTonicContract(SpellInfo const* spellInfo)
{
    bool const wildcard = IsWildcardDarkTonic(spellInfo);
    if (!spellInfo || !(wildcard || spellInfo->Id == 680491 || (spellInfo->Id >= 572295 && spellInfo->Id <= 572298)))
        return false;

    SpellEffectInfo const& heal = spellInfo->Effects[EFFECT_0];
    return (wildcard || (spellInfo->SpellFamilyName == WITCH_HUNTER_SPELL_FAMILY &&
        spellInfo->SpellFamilyFlags == flag96(0, 67108864, 512))) &&
'@, 'Dark Tonic contract')
$edits += ,@(@'
    bool Load() override
    {
        return IsWitchHunter(GetCaster());
    }

    void ScaleHealing(SpellEffIndex)
    {
        if (_scaled)
            return;
        _scaled = true;

        double bonus = 6.0 * GetCaster()->GetStat(STAT_STAMINA);
'@, @'
    bool Load() override
    {
        if (IsWildcardDarkTonic(GetSpellInfo()))
            return GetCaster()->IsPlayer();
        return IsWitchHunter(GetCaster());
    }

    void ScaleHealing(SpellEffIndex)
    {
        if (_scaled)
            return;
        _scaled = true;

        double bonus = (IsWildcardDarkTonic(GetSpellInfo()) ? 3.0 : 6.0) * GetCaster()->GetStat(STAT_STAMINA);
'@, 'Dark Tonic load and Stamina share')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionWitchHunterTonics.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionTinkerAugmentations.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @()
$edits += ,@(@'
    {653245, 9995, 653246}
}};

Augmentation const* GetAugmentation(SpellInfo const* spellInfo)
{
    if (!spellInfo || spellInfo->SpellFamilyName != uint32(CLASS_TINKER) + 6 ||
        spellInfo->SpellFamilyFlags != flag96(0, 0, 8388608) ||
        spellInfo->EquippedItemClass != ITEM_CLASS_WEAPON ||
'@, @'
    {653245, 9995, 653246}
}};

// Wildcard (patch 55): the Hero's Tracer Augmentation, any caster (ability review batch 35 group B).
constexpr Augmentation WILDCARD_TRACER_AUGMENTATION = {280655, 280658, 280656};

Augmentation const* GetAugmentation(SpellInfo const* spellInfo)
{
    bool const wildcard = spellInfo && spellInfo->Id == WILDCARD_TRACER_AUGMENTATION.SpellId;
    if (!spellInfo || (!wildcard && (spellInfo->SpellFamilyName != uint32(CLASS_TINKER) + 6 ||
        spellInfo->SpellFamilyFlags != flag96(0, 0, 8388608))) ||
        spellInfo->EquippedItemClass != ITEM_CLASS_WEAPON ||
'@, 'augmentation spell checks')
$edits += ,@(@'
    for (Augmentation const& augmentation : AUGMENTATIONS)
        if (augmentation.SpellId == spellInfo->Id && effect.MiscValue == int32(augmentation.EnchantmentId))
            return &augmentation;
'@, @'
    if (wildcard)
        return effect.MiscValue == int32(WILDCARD_TRACER_AUGMENTATION.EnchantmentId) ?
            &WILDCARD_TRACER_AUGMENTATION : nullptr;

    for (Augmentation const& augmentation : AUGMENTATIONS)
        if (augmentation.SpellId == spellInfo->Id && effect.MiscValue == int32(augmentation.EnchantmentId))
            return &augmentation;
'@, 'augmentation table lookup')
$edits += ,@(@'
    if (!player || !UsesAscensionClassMechanics(player, CLASS_TINKER) || !GetAugmentation(spellInfo))
        return nullptr;
'@, @'
    Augmentation const* augmentation = GetAugmentation(spellInfo);
    if (!player || !augmentation ||
        (augmentation != &WILDCARD_TRACER_AUGMENTATION && !UsesAscensionClassMechanics(player, CLASS_TINKER)))
        return nullptr;
'@, 'augmentation gun class gate')
foreach ($edit in $edits) {
    $anchor = $edit[0].Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: AscensionTinkerAugmentations.cpp has no single $($edit[2])" }
    $text = $text.Replace($anchor, $edit[1].Replace("`r`n", "`n"))
}
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 35 group B (20 Dec 2026). Its sql/enchants rows bind the spell script.
namespace WcmeB35B
{
struct SummonEntry
{
    uint32 SpellId;
    uint32 MissingEntry;
    uint32 Entry;
};

static constexpr SummonEntry SummonEntries[] = {
    { 280300, 280301, 500366 },
    { 280770, 280771, 100481 },
};

static constexpr int32 DeathsDueHealthPct = 20;
}

class wcme_b35b_summon_entries : public GlobalScript
{
public:
    wcme_b35b_summon_entries() : GlobalScript("wcme_b35b_summon_entries", { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        for (WcmeB35B::SummonEntry const& summon : WcmeB35B::SummonEntries)
            if (info->Id == summon.SpellId && info->Effects[EFFECT_0].Effect == SPELL_EFFECT_SUMMON &&
                info->Effects[EFFECT_0].MiscValue == int32(summon.MissingEntry))
                info->Effects[EFFECT_0].MiscValue = int32(summon.Entry);
    }
};

class spell_wcme_b35b_deaths_due : public AuraScript
{
    PrepareAuraScript(spell_wcme_b35b_deaths_due);

    void StrikeAtEndBelowThreshold(AuraEffect const* aurEff)
    {
        if (GetAura()->GetDuration() > aurEff->GetAmplitude() ||
            !GetTarget()->HealthBelowPct(WcmeB35B::DeathsDueHealthPct))
            PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b35b_deaths_due::StrikeAtEndBelowThreshold, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b35b_summon_entries();`n" +
    "    RegisterSpellScript(spell_wcme_b35b_deaths_due);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 36 group C (20 Dec 2026; CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Green Salve (Wildcard Hero ability 138253, ranks 280860-280868): when the heal over time ends, its jump heal
#   (280869) now goes to the nearby party or raid member with the lowest health, not the salve's own target, and to
#   that one ally only (spell_wcme_b36c_green_salve, spell_wcme_b36c_green_salve_seek). The Venomancer's own script
#   does this only for Venomancers. With Book of Shadra it seeks on every tick, as the Venomancer's does.
# - Spore (Wildcard Hero ability 138273, ranks 281090-281096): 10 sec after it lands (the time of its helper 281097),
#   it drops the Mushroom zone (281098) below the target, which hits every enemy still in it about 3 sec later with
#   281099 (spell_wcme_b36c_spore). Nothing dropped it for a Hero; the Venomancer's mushroom serves Venomancers only.
#   One Mushroom per Spore; recasting Spore on the target allows another. The zone's own summon (the Venomancer's
#   mushroom creature, which would leave at once for a Hero) is skipped (spell_wcme_b36c_spore_mushroom).
# - Starcall (Wildcard Hero ability 138320, 289250): its hit adds half the Hero's block value, as the Starcaller's own
#   Starcall does (spell_wcme_b36c_starcall). That was coded only for the Starcaller.
# - Shadowflame (Warlock ability 41912): ranks 3-7 (954958-954962) now leave their own damage over time
#   (954963-954967); the core's script gave them rank 2's (61291). Ranks 1-2 and their CoA copies are unchanged.
# - Lava Rush ranks 2-5 (965262-965265): their party haste is 10%, as their text says (their own 10 is passed to the
#   shared buff 965260, spell_wcme_b36c_lava_rush_haste); the buff gave its own 5%, rank 1's number.
Write-Host "Patch: ability review batch 36 group C (Green Salve, Spore, Starcall, Shadowflame, Lava Rush)"
& {
$file = 'core/src/server/scripts/Spells/spell_warlock.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$cast = "        if (Unit* target = GetHitUnit())`n" +
    "            GetCaster()->CastSpell(target, sSpellMgr->GetSpellTwinFor(`n" +
    "                sSpellMgr->GetSpellTwinSource(GetSpellInfo()->Id) == 47897 ? 47960 : 61291, GetSpellInfo()->Id), true);`n"
if (([regex]::Matches($text, [regex]::Escape($cast))).Count -ne 1) { throw "Core changed: spell_warlock.cpp has no single Shadowflame damage over time cast" }
$replacement = @'
        if (Unit* target = GetHitUnit())
        {
            uint32 const id = GetSpellInfo()->Id;
            // Wildcard (patch 55): ranks 3-7 leave their own damage over time (ability review batch 36 group C).
            if (sSpellMgr->GetFirstSpellInChain(id) == 47897 && sSpellMgr->GetSpellRank(id) > 2)
                if (uint32 const ranked = sSpellMgr->GetSpellWithRank(47960, sSpellMgr->GetSpellRank(id), true))
                {
                    GetCaster()->CastSpell(target, ranked, true);
                    return;
                }
            GetCaster()->CastSpell(target, sSpellMgr->GetSpellTwinFor(
                sSpellMgr->GetSpellTwinSource(id) == 47897 ? 47960 : 61291, id), true);
        }

'@
$text = $text.Replace($cast, $replacement.Replace("`r`n", "`n").TrimEnd("`n") + "`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 36 group C (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB36C
{
static constexpr uint32 GreenSalveSeekHeal = 280869;
static constexpr uint32 BookOfShadra = 705957;
static constexpr uint32 SporeMushroomDelay = 281097;
static constexpr uint32 SporeMushroom = 281098;
static constexpr float StarcallBlockValueShare = 0.5f;
}

class spell_wcme_b36c_green_salve : public AuraScript
{
    PrepareAuraScript(spell_wcme_b36c_green_salve);

    bool _sought = false;

    void SeekLowestAlly(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (!caster || (_sought && !caster->HasAura(WcmeB36C::BookOfShadra)))
            return;
        SpellInfo const* heal = sSpellMgr->GetSpellInfo(WcmeB36C::GreenSalveSeekHeal);
        if (!heal)
            return;
        _sought = true;
        float const radius = heal->Effects[EFFECT_0].CalcRadius(caster);
        std::list<Unit*> allies;
        Acore::AnyFriendlyUnitInObjectRangeCheck check(target, caster, radius);
        Acore::UnitListSearcher<Acore::AnyFriendlyUnitInObjectRangeCheck> searcher(target, allies, check);
        Cell::VisitObjects(target, searcher, radius);
        Unit* lowest = nullptr;
        for (Unit* ally : allies)
            if (ally != target && ally->IsAlive() && (ally == caster || caster->IsInRaidWith(ally)) &&
                (!lowest || ally->GetHealthPct() < lowest->GetHealthPct()))
                lowest = ally;
        if (!lowest)
            return;
        int32 amount = aurEff->GetAmount();
        caster->CastCustomSpell(lowest, WcmeB36C::GreenSalveSeekHeal, &amount, nullptr, nullptr, true, nullptr, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b36c_green_salve::SeekLowestAlly, EFFECT_1,
            SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE);
    }
};

class spell_wcme_b36c_green_salve_seek : public SpellScript
{
    PrepareSpellScript(spell_wcme_b36c_green_salve_seek);

    void KeepChosenAlly(std::list<WorldObject*>& targets)
    {
        targets.clear();
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_b36c_green_salve_seek::KeepChosenAlly,
            EFFECT_0, TARGET_UNIT_DEST_AREA_ALLY);
    }
};

class spell_wcme_b36c_spore : public AuraScript
{
    PrepareAuraScript(spell_wcme_b36c_spore);

    bool _dropped = false;

    void ArmMushroom(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _dropped = false;
    }

    void TimeMushroom(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        SpellInfo const* delay = sSpellMgr->GetSpellInfo(WcmeB36C::SporeMushroomDelay);
        isPeriodic = true;
        amplitude = delay && delay->Effects[EFFECT_0].Amplitude > 0 ? delay->Effects[EFFECT_0].Amplitude : 10000;
    }

    void DropMushroom(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (_dropped || !caster || !caster->IsAlive() || !caster->IsInMap(target))
            return;
        _dropped = true;
        caster->CastSpell(target, WcmeB36C::SporeMushroom, true);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b36c_spore::ArmMushroom, EFFECT_2, SPELL_AURA_ANY,
            AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wcme_b36c_spore::TimeMushroom, EFFECT_2, SPELL_AURA_ANY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wcme_b36c_spore::DropMushroom, EFFECT_2, SPELL_AURA_ANY);
    }
};

class spell_wcme_b36c_spore_mushroom : public SpellScript
{
    PrepareSpellScript(spell_wcme_b36c_spore_mushroom);

    void SkipCreature(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_wcme_b36c_spore_mushroom::SkipCreature, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

class spell_wcme_b36c_starcall : public SpellScript
{
    PrepareSpellScript(spell_wcme_b36c_starcall);

    void AddBlockValue(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;
        SetEffectValue(GetEffectValue() + int32(player->GetShieldBlockValue() * WcmeB36C::StarcallBlockValueShare));
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b36c_starcall::AddBlockValue, EFFECT_0,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

class spell_wcme_b36c_lava_rush_haste : public AuraScript
{
    PrepareAuraScript(spell_wcme_b36c_lava_rush_haste);

    void GrantHaste(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* target = GetTarget();
        uint32 haste = aurEff->GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell;
        if (!haste || !sSpellMgr->GetSpellInfo(haste))
            return;
        target->CastCustomSpell(haste, SPELLVALUE_BASE_POINT0, aurEff->GetAmount(), target, true, nullptr, aurEff);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_b36c_lava_rush_haste::GrantHaste, EFFECT_0,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b36c_green_salve);`n" +
    "    RegisterSpellScript(spell_wcme_b36c_green_salve_seek);`n" +
    "    RegisterSpellScript(spell_wcme_b36c_spore);`n" +
    "    RegisterSpellScript(spell_wcme_b36c_spore_mushroom);`n" +
    "    RegisterSpellScript(spell_wcme_b36c_starcall);`n" +
    "    RegisterSpellScript(spell_wcme_b36c_lava_rush_haste);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 36 group D (20 Dec 2026; CODE-IDS rows). Bound in the batch's sql/enchants rows.
# - Enrage (5229, CoA 1105229): the Bear and Dire Bear Form passives lost a fixed 48 and 59 points of armor bonus,
#   numbers set for stock data, so the cut was about 29% in Bear Form and 32% in Dire Bear Form. The cut is now 27%
#   and 16% of the form's whole armor multiplier, as the tooltip says, whatever the passive's value (every copy of
#   the passives, Survival of the Fittest included). The Tier 10 four-piece exception stays.
# - Feral Swiftness (17002, 24866, CoA 1117002 and 1124866): the dodge passive is cast only while in Cat, Bear or Dire
#   Bear Form (the talent's own binding cast it at login in any form), and the higher rank is checked first. The
#   Cat Form bindings are in the batch's rows.
# - Heroic Fury (60970): also refreshes Siegebreaker (954876, its ranks 955126-955129, 1954876 and 2304876, which
#   Mystic Enchant 1398223 teaches). The CoA copy 1160970 names Intercept only and keeps doing only that.
# - Vigilance (trigger 50725, CoA 1150725): each hit also refreshes the Hero Taunt (277421); the stock copy, whose
#   text names Growl, also refreshes Growl (6795 and its copies, Hero Growl 277420).
Write-Host "Patch: ability review batch 36 group D (Enrage, Feral Swiftness, Heroic Fury, Vigilance)"
& {
$file = 'core/src/server/scripts/Spells/spell_druid.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$enrage = @'
        int32 mod = 0;
        switch (sSpellMgr->GetSpellTwinSource(GetId()))
        {
            case SPELL_DRUID_BEAR_FORM_PASSIVE:
                mod = -48;
                break;
            case SPELL_DRUID_DIRE_BEAR_FORM_PASSIVE:
                mod = -59;
                break;
            default:
                return;
        }

        amount += mod;
'@
$enrageNew = @'
        // Wildcard (patch 55): Enrage's tooltip cuts the form's whole armor multiplier by 27% or 16%.
        int32 cutPct = 0;
        switch (sSpellMgr->GetSpellTwinSource(GetId()))
        {
            case SPELL_DRUID_BEAR_FORM_PASSIVE:
                cutPct = 27;
                break;
            case SPELL_DRUID_DIRE_BEAR_FORM_PASSIVE:
                cutPct = 16;
                break;
            default:
                return;
        }

        amount -= ((100 + amount) * cutPct + 50) / 100;
'@
$swift = @'
        if (uint8 rank = hasTalent(SPELL_DRUID_FERAL_SWIFTNESS_R1) ? 1 : (hasTalent(SPELL_DRUID_FERAL_SWIFTNESS_R2) ? 2 : 0))
'@
$swiftNew = @'
        // Wildcard (patch 55): the talent's own binding also lands here; the dodge is for these three forms only.
        ShapeshiftForm const form = player->GetShapeshiftForm();
        if (form != FORM_CAT && form != FORM_BEAR && form != FORM_DIREBEAR)
            return;
        if (uint8 rank = hasTalent(SPELL_DRUID_FERAL_SWIFTNESS_R2) ? 2 : (hasTalent(SPELL_DRUID_FERAL_SWIFTNESS_R1) ? 1 : 0))
'@
foreach ($anchor in @($enrage, $swift)) {
    $a = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($a))).Count -ne 1) { throw "Core changed: spell_druid.cpp has no single: $($a.Trim().Split("`n")[0])" }
}
$text = $text.Replace($enrage.Replace("`r`n", "`n"), $enrageNew.Replace("`r`n", "`n"))
$text = $text.Replace($swift.Replace("`r`n", "`n"), $swiftNew.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Spells/Auras/SpellAuras.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$fury = @'
            for (uint32 intercept : sSpellMgr->GetSpellAndRelatives(20252))
                target->ToPlayer()->RemoveSpellCooldown(intercept, true);
'@
$fury = $fury.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($fury))).Count -ne 1) { throw 'Core changed: SpellAuras.cpp has no single Heroic Fury Intercept reset' }
$siege = @'
        // Wildcard (patch 55): the stock Heroic Fury's tooltip also refreshes Siegebreaker.
        if (GetId() == 60970 && target->IsPlayer())
            for (uint32 siegebreaker : { 954876u, 955126u, 955127u, 955128u, 955129u, 1954876u, 2304876u })
                if (target->ToPlayer()->HasSpellCooldown(siegebreaker))
                    target->ToPlayer()->RemoveSpellCooldown(siegebreaker, true);
'@
$text = $text.Replace($fury, $fury + "`n" + $siege.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/scripts/Spells/spell_warrior.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$vigil = @'
        if (Player* target = GetHitPlayer())
            for (uint32 taunt : sSpellMgr->GetSpellAndRelatives(SPELL_WARRIOR_TAUNT))
                target->RemoveSpellCooldown(taunt, true);
'@
$vigil = $vigil.Replace("`r`n", "`n")
if (([regex]::Matches($text, [regex]::Escape($vigil))).Count -ne 1) { throw 'Core changed: spell_warrior.cpp has no single Vigilance Taunt reset' }
$vigilNew = @'
        if (Player* target = GetHitPlayer())
        {
            for (uint32 taunt : sSpellMgr->GetSpellAndRelatives(SPELL_WARRIOR_TAUNT))
                target->RemoveSpellCooldown(taunt, true);
            // Wildcard (patch 55): the Hero Taunt, and Growl where the stock tooltip names it.
            std::vector<uint32> wildcardTaunts = { 277421 };
            if (GetSpellInfo()->Id == 50725)
            {
                std::vector<uint32> const growls = sSpellMgr->GetSpellAndRelatives(6795);
                wildcardTaunts.insert(wildcardTaunts.end(), growls.begin(), growls.end());
                wildcardTaunts.push_back(277420);
            }
            for (uint32 taunt : wildcardTaunts)
                if (target->HasSpellCooldown(taunt))
                    target->RemoveSpellCooldown(taunt, true);
        }
'@
$text = $text.Replace($vigil, $vigilNew.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 38 group A (20 Dec 2026; CODE-NEW rows). Bound in the batch's sql/enchants rows.
# - Hypnosis (Druid ability 42037, 955072): its sleep lasts at most 6 sec on players, as its text says (the core gave
#   the general 10 sec). The second copy (2305072), whose own text names 8 sec, lasts at most 8 sec on players.
# - Mass Entanglement (Druid ability 41967, 954507): its root lasts at most 6 sec on players. When a rooted enemy's
#   root breaks early (damage, a dispel or a removal effect; not when it runs out), that enemy is slowed by Crippling
#   Vines (954499), which nothing cast (spell_wcme_b38a_mass_entanglement_vines). Its cannot-miss flag is in the rows.
# - Improved Moonfire (Druid talent 40509, rank 3 816823): the capstone. A direct Arcane critical hit on a target
#   that has the caster's Moonfire deals one extra tick of that Moonfire, at most once every 1.5 sec
#   (spell_wcme_b38a_improved_moonfire on the companion 816824, which rank 3 now grants through the rows).
# - Absolute Hellfire (talent 37537, 284789; Mystic Enchant 1693287 teaches it): Flamestrike and Meteor damage marks
#   the target (284790, 3 sec), and each Rain of Fire hit on a marked target adds the talent's Fire damage (284788)
#   (spell_wcme_b38a_absolute_hellfire). Nothing did either.
# - Absolute Zero (285148, 983166, 1589093 and the Mystic Enchants that teach them): the stun comes only when the
#   target reaches the slow's full 5 stacks, which are then cleared (spell_wcme_b38a_absolute_zero); every tick
#   stunned before.
Write-Host "Patch: ability review batch 38 group A (Hypnosis, Entanglement, Improved Moonfire, Absolute Hellfire, Zero)"
& {
$file = 'core/src/server/game/Spells/SpellMgr.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$amphibimorph = @'
    // Amphibimorph's tooltip specifies eight seconds against players, before diminishing returns.
    if (spellproto->SpellFamilyName == 19 && spellproto->Id == 500952)
        return 8 * IN_MILLISECONDS;

'@
$amphibimorph = $amphibimorph.Replace("`r`n", "`n")
$found = ([regex]::Matches($text, [regex]::Escape($amphibimorph))).Count
if ($found -ne 1) { throw 'Core changed: SpellMgr.cpp has no single Amphibimorph player limit' }
$limits = @'
    // Wildcard (patch 55): Hypnosis and Mass Entanglement state six seconds against players; the Hypnosis copy
    // 2305072 states eight.
    if (spellproto->Id == 955072 || spellproto->Id == 954507)
        return 6 * IN_MILLISECONDS;
    if (spellproto->Id == 2305072)
        return 8 * IN_MILLISECONDS;

'@
$text = $text.Replace($amphibimorph, $amphibimorph + $limits.Replace("`r`n", "`n"))
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 38 group A (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB38A
{
static constexpr uint32 CripplingVines = 954499;
static constexpr uint32 HellfireBurst = 284788;
static constexpr uint32 HellfireMark = 284790;

inline bool Named(SpellInfo const* spell, std::string_view name)
{
    return spell && spell->SpellName[LOCALE_enUS] && name == spell->SpellName[LOCALE_enUS];
}

inline bool MarksForHellfire(SpellInfo const* spell)
{
    return Named(spell, "Flamestrike") || Named(spell, "Meteor");
}
}

class spell_wcme_b38a_mass_entanglement_vines : public AuraScript
{
    PrepareAuraScript(spell_wcme_b38a_mass_entanglement_vines);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB38A::CripplingVines });
    }

    void SlowOnBreak(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        AuraRemoveMode const removeMode = GetTargetApplication()->GetRemoveMode();
        if (removeMode != AURA_REMOVE_BY_DEFAULT && removeMode != AURA_REMOVE_BY_ENEMY_SPELL)
            return;
        Unit* caster = GetCaster();
        Unit* target = GetTarget();
        if (!caster || !target->IsAlive() || !caster->IsInMap(target))
            return;
        caster->CastSpell(target, WcmeB38A::CripplingVines, true, nullptr, aurEff);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b38a_mass_entanglement_vines::SlowOnBreak, EFFECT_0,
            SPELL_AURA_MOD_ROOT, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_b38a_improved_moonfire : public AuraScript
{
    PrepareAuraScript(spell_wcme_b38a_improved_moonfire);

    AuraEffect const* OwnMoonfire(Unit* target) const
    {
        ObjectGuid const owner = GetTarget()->GetGUID();
        for (AuraEffect const* dot : target->GetAuraEffectsByType(SPELL_AURA_PERIODIC_DAMAGE))
            if (dot->GetCasterGUID() == owner && WcmeB38A::Named(dot->GetSpellInfo(), "Moonfire"))
                return dot;
        return nullptr;
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        return target && target != GetTarget() && target->IsAlive() && eventInfo.GetDamageInfo() &&
            OwnMoonfire(target);
    }

    void ExtraTick(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* target = eventInfo.GetActionTarget();
        AuraEffect const* dot = target ? OwnMoonfire(target) : nullptr;
        if (!dot)
            return;
        if (AuraApplication* application = dot->GetBase()->GetApplicationOfTarget(target->GetGUID()))
            dot->PeriodicTick(application, GetTarget());
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b38a_improved_moonfire::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b38a_improved_moonfire::ExtraTick, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

class spell_wcme_b38a_absolute_hellfire : public AuraScript
{
    PrepareAuraScript(spell_wcme_b38a_absolute_hellfire);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ WcmeB38A::HellfireBurst, WcmeB38A::HellfireMark });
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Unit* target = eventInfo.GetActionTarget();
        if (!spell || !target || target == GetTarget() || !target->IsAlive() || !eventInfo.GetDamageInfo())
            return false;
        if (WcmeB38A::MarksForHellfire(spell))
            return true;
        return WcmeB38A::Named(spell, "Rain of Fire") &&
            target->HasAura(WcmeB38A::HellfireMark, GetTarget()->GetGUID());
    }

    void MarkOrBurn(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* target = eventInfo.GetActionTarget();
        if (!target)
            return;
        uint32 const spell = WcmeB38A::MarksForHellfire(eventInfo.GetSpellInfo()) ? WcmeB38A::HellfireMark :
            WcmeB38A::HellfireBurst;
        GetTarget()->CastSpell(target, spell, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b38a_absolute_hellfire::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b38a_absolute_hellfire::MarkOrBurn, EFFECT_0,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b38a_absolute_zero : public SpellScript
{
    PrepareSpellScript(spell_wcme_b38a_absolute_zero);

    void HoldStun(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void StunAtFullStacks()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !target->IsAlive())
            return;
        SpellInfo const* chill = sSpellMgr->GetSpellInfo(GetSpellInfo()->Effects[EFFECT_1].TriggerSpell);
        uint32 const stun = GetSpellInfo()->Effects[EFFECT_2].TriggerSpell;
        if (!chill || !sSpellMgr->GetSpellInfo(stun))
            return;
        Aura* stacks = target->GetAura(chill->Id, caster->GetGUID());
        if (!stacks || stacks->GetStackAmount() < std::max<uint32>(chill->StackAmount, 1))
            return;
        stacks->Remove();
        caster->CastSpell(target, stun, true);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_wcme_b38a_absolute_zero::HoldStun, EFFECT_2,
            SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b38a_absolute_zero::HoldStun, EFFECT_2,
            SPELL_EFFECT_TRIGGER_SPELL);
        AfterHit += SpellHitFn(spell_wcme_b38a_absolute_zero::StunAtFullStacks);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b38a_mass_entanglement_vines);`n" +
    "    RegisterSpellScript(spell_wcme_b38a_improved_moonfire);`n" +
    "    RegisterSpellScript(spell_wcme_b38a_absolute_hellfire);`n" +
    "    RegisterSpellScript(spell_wcme_b38a_absolute_zero);`n")
Set-Content $file $text -NoNewline
}

# ---- Ability review, batch 38 group B (20 Dec 2026; CODE-NEW rows). Bound in the batch's sql/enchants rows.
# - Air Strike (Wildcard Hero ability 138337, 289365; Mystic Enchant 4906 teaches it): its blast (289366) always
#   lands as a critical strike (wcme_b38b_spell_hooks, crit chance hook). The blast itself already fires when the
#   marked zone runs out: the zone's single tick and its expiry fall in the same update, tick first.
# - Arcane Vanguard (talent 16592, 299030; Mystic Enchant 4843): casting Charge or Intercept (every copy a player can
#   cast) on a target that carries your Arcane Breach (299031) removes the mark, takes the time in 299032's first
#   value (5 sec) off the remaining cooldown of every Blink copy, and after its second value (750 ms) casts the
#   highest rank of Arcane Explosion you know, stock or CoA (wcme_b38b_spell_hooks, cast hook). The mark itself was
#   already placed by the core's rule.
# - Aligned with Time (talent 36871, 276367 and CoA 1576988; Mystic Enchants 1692916 and 1235689): the bonus the
#   talent writes into the third value of your Time-bind bond (276344, CoA 1576859) and of Time-bound (276360) now
#   raises the healing of your Align (276343, CoA 1576837, and Steward of Eternity's 986163) on an ally who carries your
#   bond or Time-bound (Steward's 986164 and 986161 too) by the talent's 15% (spell_wcme_b38b_aligned_with_time).
#   Nothing read that value for heals.
# - Arrows of Fire and Arrows of Frost (281674 and 281667, CoA 1580583 and 1580560; Mystic Enchants 4646, 4645,
#   1235239, 1235238): each ranged hit, Auto Shot included, costs the mana share in the mana spell's value (281668 or
#   1580561: 2% of maximum mana) and then fires the arrow; without that mana no arrow fires
#   (spell_wcme_b38b_arrows). The batch's proc rows fire them and keep the aura's third effect (the spell that
#   removes both arrows) from firing; a spell group makes the two arrows replace each other.
Write-Host "Patch: ability review batch 38 group B (Air Strike, Arcane Vanguard, Aligned with Time, Arrows)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 38 group B (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB38B
{
static constexpr uint32 AirStrikeBlast = 289366;
static constexpr uint32 ArcaneBreach = 299031;
static constexpr uint32 ArcaneVanguardTimings = 299032;
static constexpr int32 BlinkCutFallbackMs = 5000;
static constexpr int32 ExplosionDelayFallbackMs = 750;
static constexpr std::array<uint32, 2> ArcaneExplosionFirstRanks = { 1449, 1101449 };
static constexpr std::array<uint32, 7> Blinks = { 1953, 1101953, 100009, 688600, 688601, 688602, 688603 };
static constexpr std::array<uint32, 5> TimeBonds = { 276344, 1576859, 276360, 986164, 986161 };
static constexpr std::array<uint32, 2> AlignedWithTime = { 276367, 1576988 };

bool IsVanguardGapCloser(uint32 spellId)
{
    switch (spellId)
    {
        case 100: case 6178: case 11578:
        case 1100100: case 1106178: case 1111578:
        case 688604: case 688605: case 688606: case 688607:
        case 954617: case 42003:
        case 20252: case 1120252:
            return true;
        default:
            return false;
    }
}

int32 TimingOr(uint8 effIndex, int32 fallback)
{
    SpellInfo const* timings = sSpellMgr->GetSpellInfo(ArcaneVanguardTimings);
    if (!timings)
        return fallback;
    int32 const value = timings->Effects[effIndex].CalcValue();
    return value > 0 ? value : fallback;
}

uint32 HighestKnownArcaneExplosion(Player const* player)
{
    uint32 best = 0;
    uint8 bestRank = 0;
    for (uint32 firstRank : ArcaneExplosionFirstRanks)
        for (uint32 id = sSpellMgr->GetLastSpellInChain(firstRank); id; id = sSpellMgr->GetPrevSpellInChain(id))
            if (player->HasSpell(id))
            {
                uint8 const rank = sSpellMgr->GetSpellRank(id);
                if (rank > bestRank)
                {
                    best = id;
                    bestRank = rank;
                }
                break;
            }
    return best;
}
}

class wcme_b38b_spell_hooks : public AllSpellScript
{
public:
    wcme_b38b_spell_hooks() : AllSpellScript("wcme_b38b_spell_hooks", { ALLSPELLHOOK_ON_CAST,
        ALLSPELLHOOK_ON_CRIT_CHANCE }) { }

    void OnSpellCritChance(Spell* spell, Unit* /*target*/, float& chance) override
    {
        if (spell && spell->GetSpellInfo()->Id == WcmeB38B::AirStrikeBlast)
            chance = 100.0f;
    }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !info || !WcmeB38B::IsVanguardGapCloser(info->Id))
            return;
        Player* player = caster->ToPlayer();
        Unit* target = spell->m_targets.GetUnitTarget();
        if (!player || !target)
            return;
        Aura* breach = target->GetAura(WcmeB38B::ArcaneBreach, player->GetGUID());
        if (!breach)
            return;
        breach->Remove();
        int32 const blinkCut = WcmeB38B::TimingOr(EFFECT_0, WcmeB38B::BlinkCutFallbackMs);
        for (uint32 blink : WcmeB38B::Blinks)
            if (player->HasSpellCooldown(blink))
                player->ModifySpellCooldown(blink, -blinkCut);
        uint32 const explosion = WcmeB38B::HighestKnownArcaneExplosion(player);
        if (!explosion)
            return;
        int32 const delay = WcmeB38B::TimingOr(EFFECT_1, WcmeB38B::ExplosionDelayFallbackMs);
        player->m_Events.AddEventAtOffset([player, explosion]()
        {
            if (player->IsInWorld() && player->IsAlive())
                player->CastSpell(player, explosion, true);
        }, Milliseconds(delay));
    }
};

class spell_wcme_b38b_aligned_with_time : public SpellScript
{
    PrepareSpellScript(spell_wcme_b38b_aligned_with_time);

    void RaiseHeal()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || GetHitHeal() <= 0)
            return;
        bool bound = false;
        for (uint32 bond : WcmeB38B::TimeBonds)
            bound = bound || target->HasAura(bond, caster->GetGUID());
        if (!bound)
            return;
        int32 bonusPct = 0;
        for (uint32 talent : WcmeB38B::AlignedWithTime)
            if (AuraEffect const* effect = caster->GetAuraEffect(talent, EFFECT_0))
                bonusPct = std::max(bonusPct, effect->GetAmount());
        if (bonusPct <= 0)
            return;
        int32 heal = GetHitHeal();
        SetHitHeal(AddPct(heal, bonusPct));
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_wcme_b38b_aligned_with_time::RaiseHeal);
    }
};

class spell_wcme_b38b_arrows : public AuraScript
{
    PrepareAuraScript(spell_wcme_b38b_arrows);

    uint32 ManaSpell() const
    {
        return GetId() == 1580583 || GetId() == 1580560 ? 1580561 : 281668;
    }

    int32 ManaCost() const
    {
        SpellInfo const* mana = sSpellMgr->GetSpellInfo(ManaSpell());
        if (!mana)
            return 0;
        return CalculatePct(int32(GetTarget()->GetMaxPower(POWER_MANA)), mana->Effects[EFFECT_0].CalcValue());
    }

    bool CanPay(ProcEventInfo& eventInfo)
    {
        Spell const* shot = eventInfo.GetProcSpell();
        if (shot && shot->IsTriggered() && !(eventInfo.GetTypeMask() & PROC_FLAG_DONE_RANGED_AUTO_ATTACK))
            return false;
        int32 const cost = ManaCost();
        return cost > 0 && int32(GetTarget()->GetPower(POWER_MANA)) >= cost;
    }

    void PayMana(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        GetTarget()->ModifyPower(POWER_MANA, -ManaCost());
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b38b_arrows::CanPay);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b38b_arrows::PayMana, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b38b_spell_hooks();`n" +
    "    RegisterSpellScript(spell_wcme_b38b_aligned_with_time);`n" +
    "    RegisterSpellScript(spell_wcme_b38b_arrows);`n")
Set-Content $file $text -NoNewline
}
# ---- Ability review, batch 39 group A (20 Dec 2026; CODE-NEW rows). Bound in the batch's sql/enchants rows.
# - Bathe in Blood (talent 36820, 275860; Mystic Enchant 1692776; Rogue enchant copy 1575790, Mystic Enchant 1235557):
#   the finisher's dummy (275864, copy 1575792) now adds one stack of Bathe in Blood (275862, copy 1575791) for each
#   of your bleeds on the target, up to 30; at 30 stacks it is not refreshed (spell_wcme_b39a_bathe_in_blood). Each
#   stack raises the periodic damage of every bleed you own (bleed mechanic, any class) by the buff's first value
#   (10%, copy 4%) (wcme_b39a_bleed_hooks); the buff's own modifier, which reached only Crimson Tempest (and every rogue
#   damage over time for the copy), is set to zero (spell_wcme_b39a_bathe_in_blood_mods).
# - Battle Cultist: Firebrand (Mystic Enchant 577's rank 4, 81189; CoA copy 1580177): its refresh (986188) renews your
#   Immolate on the target but no longer Elemental Immolation, as its text says (spell_wcme_b39a_firebrand_refresh).
#   The talent's auto attack crits are data (a linked helper with its own proc row).
# - Battle Fatigue (talent 36594, 272854; Mystic Enchant 1692607; warrior enchant copy 1571240): the debuff (272848,
#   copy 1571220) raises every physical hit of its caster, abilities of any class and auto attacks, not only warrior
#   spells (AuraEffect::IsAffectedOnSpell and the auto attack branch of Unit::MeleeDamageBonusTaken).
# - Battle Glaive (talent 36975, 277555; Mystic Enchant 1693418): every warrior damaging ability that lands (not "on
#   next swing" ones, not triggered, once per cast) adds a stack of 277556 for 6 sec; the third casts Battle Glaive
#   Ready! (277557: +40% damage, clears the count) and resets Glaive Toss (every rank and the 2304821 copy)
#   (spell_wcme_b39a_battle_glaive). The next Glaive Toss uses the buff up after both glaives are thrown
#   (spell_wcme_b39a_glaive_toss).
Write-Host "Patch: ability review batch 39 group A (Bathe in Blood, Firebrand, Battle Fatigue, Battle Glaive)"
& {
$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "    // Wildcard (patch 55): Holy Fire's debuff (Divine Fury) raises all the caster's damage of its schools.`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: SpellAuraEffects.cpp has no single Divine Fury branch in AuraEffect::IsAffectedOnSpell" }
$text = $text.Replace($anchor,
    "    // Wildcard (patch 55): Battle Fatigue's debuff raises every physical hit of its caster, not only warrior spells.`n" +
    "    if (GetAuraType() == SPELL_AURA_MOD_DAMAGE_FROM_CASTER && (m_spellInfo->Id == 272848 || m_spellInfo->Id == 1571220))`n" +
    "        return true;`n" + $anchor)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "            // Wildcard (patch 55): Holy Fire's debuff (Divine Fury) counts for the caster's auto attacks too.`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: Unit.cpp has no single Divine Fury auto attack branch" }
$text = $text.Replace($anchor,
    "            // Wildcard (patch 55): so does Battle Fatigue's debuff, for the caster's own swings.`n" +
    "            if (aurEff->GetId() == 272848 || aurEff->GetId() == 1571220)`n" +
    "                return attacker && attacker->GetGUID() == aurEff->GetCasterGUID();`n" + $anchor)
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 39 group A (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB39A
{
static constexpr uint32 BatheInBlood = 275862;
static constexpr uint32 BatheInBloodCopy = 1575791;
static constexpr uint32 BatheInBloodCopyDummy = 1575792;
static constexpr std::array<uint32, 2> BatheInBloodBuffs = { BatheInBlood, BatheInBloodCopy };
static constexpr uint32 BattleGlaiveCount = 277556;
static constexpr uint32 BattleGlaiveReady = 277557;
static constexpr std::array<uint32, 8> GlaiveTosses = { 954821, 955253, 955254, 955255, 955256, 955257, 955258,
    2304821 };

bool IsBleed(SpellInfo const* info)
{
    return info && (info->GetAllEffectsMechanicMask() & (1ULL << MECHANIC_BLEED)) != 0;
}

int32 OwnBleedsOn(Unit const* target, ObjectGuid casterGuid)
{
    int32 bleeds = 0;
    for (auto const& [id, application] : target->GetAppliedAuras())
    {
        Aura const* aura = application->GetBase();
        if (aura->GetCasterGUID() == casterGuid && IsBleed(aura->GetSpellInfo()))
            ++bleeds;
    }
    return bleeds;
}

int32 BleedBonusPct(Unit const* attacker)
{
    int32 pct = 0;
    for (uint32 buff : BatheInBloodBuffs)
        if (Aura const* aura = attacker->GetAura(buff))
            if (aura->GetId() == buff)
                pct += int32(aura->GetStackAmount()) * aura->GetSpellInfo()->Effects[EFFECT_0].CalcValue();
    return pct;
}
}

class wcme_b39a_bleed_hooks : public UnitScript
{
public:
    wcme_b39a_bleed_hooks() : UnitScript("wcme_b39a_bleed_hooks", true,
        { UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    void ModifyPeriodicDamageAurasTick(Unit* /*target*/, Unit* attacker, uint32& damage, SpellInfo const* spellInfo) override
    {
        if (!damage || !attacker || !spellInfo || spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL) ||
            spellInfo->HasAura(SPELL_AURA_OBS_MOD_HEALTH) || !WcmeB39A::IsBleed(spellInfo))
            return;
        int32 const pct = WcmeB39A::BleedBonusPct(attacker);
        if (pct <= 0)
            return;
        damage = uint32(std::min<uint64>(std::numeric_limits<uint32>::max(), uint64(damage) * (100 + pct) / 100));
    }
};

class spell_wcme_b39a_bathe_in_blood : public SpellScript
{
    PrepareSpellScript(spell_wcme_b39a_bathe_in_blood);

    void AddStacks(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        int32 bleeds = WcmeB39A::OwnBleedsOn(target, caster->GetGUID());
        if (bleeds <= 0)
            return;
        uint32 const buff = GetSpellInfo()->Id == WcmeB39A::BatheInBloodCopyDummy ? WcmeB39A::BatheInBloodCopy :
            WcmeB39A::BatheInBlood;
        Aura* aura = caster->GetAura(buff, caster->GetGUID());
        if (aura && aura->GetId() == buff && aura->GetStackAmount() >= aura->GetSpellInfo()->StackAmount)
            return;
        if (!aura || aura->GetId() != buff)
        {
            aura = caster->AddAura(buff, caster);
            --bleeds;
        }
        if (aura && bleeds > 0)
            aura->ModStackAmount(bleeds);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b39a_bathe_in_blood::AddStacks, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

class spell_wcme_b39a_bathe_in_blood_mods : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39a_bathe_in_blood_mods);

    void ZeroModifier(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        amount = 0;
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_b39a_bathe_in_blood_mods::ZeroModifier, EFFECT_0,
            SPELL_AURA_ADD_PCT_MODIFIER);
    }
};

class spell_wcme_b39a_firebrand_refresh : public SpellScript
{
    PrepareSpellScript(spell_wcme_b39a_firebrand_refresh);

    void RefreshImmolate(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        flag96 const mask = GetSpellInfo()->Effects[effIndex].SpellClassMask;
        for (auto const& [id, application] : target->GetAppliedAuras())
        {
            Aura* aura = application->GetBase();
            SpellInfo const* info = aura->GetSpellInfo();
            if (aura->GetCasterGUID() != caster->GetGUID() || aura->GetDuration() <= 0 ||
                info->SpellFamilyName != GetSpellInfo()->SpellFamilyName || !(info->SpellFamilyFlags & mask) ||
                !info->HasAura(SPELL_AURA_PERIODIC_DAMAGE) ||
                std::string_view(info->SpellName[LOCALE_enUS]) == "Elemental Immolation")
                continue;
            aura->RefreshDuration();
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b39a_firebrand_refresh::RefreshImmolate, EFFECT_0,
            SPELL_EFFECT_ASCENSION_MODIFY_FAMILY_DOT_DURATION);
    }
};

class spell_wcme_b39a_battle_glaive : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39a_battle_glaive);

    uint32 _lastSpell = 0;
    uint64 _lastMs = 0;

    bool CountsAbility(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        DamageInfo* damage = eventInfo.GetDamageInfo();
        if (!spell || !damage || spell->SpellFamilyName != SPELLFAMILY_WARRIOR ||
            spell->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING) || spell->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING_NO_DAMAGE) ||
            damage->GetDamage() + damage->GetAbsorb() == 0)
            return false;
        if (Spell const* cast = eventInfo.GetProcSpell(); cast && cast->IsTriggered())
            return false;
        uint64 const now = uint64(GameTime::GetGameTimeMS().count());
        if (spell->Id == _lastSpell && now == _lastMs)
            return false;
        _lastSpell = spell->Id;
        _lastMs = now;
        return true;
    }

    void Count(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Aura const* count = owner->GetAura(WcmeB39A::BattleGlaiveCount);
        if (!count || count->GetId() != WcmeB39A::BattleGlaiveCount ||
            count->GetStackAmount() < count->GetSpellInfo()->StackAmount)
        {
            owner->CastSpell(owner, WcmeB39A::BattleGlaiveCount, true);
            return;
        }
        owner->RemoveAurasDueToSpell(WcmeB39A::BattleGlaiveCount);
        owner->CastSpell(owner, WcmeB39A::BattleGlaiveReady, true);
        if (Player* player = owner->ToPlayer())
            for (uint32 toss : WcmeB39A::GlaiveTosses)
                if (player->HasSpellCooldown(toss))
                    player->RemoveSpellCooldown(toss, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39a_battle_glaive::CountsAbility);
        OnProc += AuraProcFn(spell_wcme_b39a_battle_glaive::Count);
    }
};

class spell_wcme_b39a_glaive_toss : public SpellScript
{
    PrepareSpellScript(spell_wcme_b39a_glaive_toss);

    void UseReady()
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasDueToSpell(WcmeB39A::BattleGlaiveReady);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_wcme_b39a_glaive_toss::UseReady);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_b39a_bleed_hooks();`n" +
    "    RegisterSpellScript(spell_wcme_b39a_bathe_in_blood);`n" +
    "    RegisterSpellScript(spell_wcme_b39a_bathe_in_blood_mods);`n" +
    "    RegisterSpellScript(spell_wcme_b39a_firebrand_refresh);`n" +
    "    RegisterSpellScript(spell_wcme_b39a_battle_glaive);`n" +
    "    RegisterSpellScript(spell_wcme_b39a_glaive_toss);`n")
Set-Content $file $text -NoNewline
}
# ---- Ability review, batch 39 group A2 (20 Dec 2026; CODE-NEW rows). Bound in the batch's sql/enchants rows.
# - Unrelenting Storm (Shaman talent 40727; rank 3 is 30666): its capstone now works. While the rank 3 haste buff
#   (412002) holds three stacks, you carry Unleash The Storm (412003, synced to the buff's time left;
#   spell_wcme_b39a2_unrelenting_storm). With it, every Chain Lightning you cast (any copy, any rank, by name; not
#   triggered ones such as Lightning Overload's) puts Unleashed Storm (412004: +13% spell damage taken for 12 sec) on
#   each enemy it damages (spell_wcme_b39a2_unleash_the_storm). The debuff does not stack with Curse of the Elements,
#   Earth and Moon or Ebon Plague (data: core group 1101).
# - Astral Realm (General talent 36486, 271625; Mystic Enchant 1692526): only Thunderstorm damage counts (any copy, by
#   name). Its hits restore 10% of your maximum mana (271631) once per cast. An enemy player who carries your own
#   Unleashed Storm when Thunderstorm damages it is sent with you into the Astral Realm for 8 sec (271629 on it, 271633
#   on you); 271629 brings the target's -20% damage and healing (271634, data link). Thunderstorm no longer shifts
#   every target, monsters included (spell_wcme_b39a2_astral_realm). The dimension is the client's own pair of auras
#   on 271629 and 271633 (invisibility type 10 and its detection); whether a shifted player can still attack players
#   outside it needs an in-game test.
# - Astral Storm (Legendary 832617, spell_wcme_astral_storm in WcmeEnchantScripts.cpp): its player clause looked for
#   412000, your own haste buff, on the enemy, so it never fired; it now looks for your Unleashed Storm (412004).
Write-Host "Patch: ability review batch 39 group A2 (Unrelenting Storm capstone, Astral Realm)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 39 group A2 (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB39A2
{
static constexpr uint32 UnleashTheStorm = 412003;
static constexpr uint32 UnleashedStorm = 412004;
static constexpr uint8 CapstoneStacks = 3;
static constexpr uint32 AstralMana = 271631;
static constexpr uint32 AstralRealmTarget = 271629;
static constexpr uint32 AstralRealmSelf = 271633;

bool IsNamed(SpellInfo const* info, char const* name)
{
    return info && info->SpellName[0] && std::strcmp(info->SpellName[0], name) == 0;
}

bool DealtDamage(ProcEventInfo& eventInfo)
{
    DamageInfo const* damage = eventInfo.GetDamageInfo();
    return damage && damage->GetDamage() + damage->GetAbsorb() > 0;
}

bool DirectHitOn(ProcEventInfo& eventInfo, Unit const* owner, char const* spellName)
{
    Unit const* target = eventInfo.GetActionTarget();
    return target && target != owner && !(eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK) &&
        DealtDamage(eventInfo) && IsNamed(eventInfo.GetSpellInfo(), spellName);
}
}

class spell_wcme_b39a2_unrelenting_storm : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39a2_unrelenting_storm);

    void SyncCapstone(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetStackAmount() < WcmeB39A2::CapstoneStacks)
            return;
        Unit* owner = GetTarget();
        Aura* unleash = owner->GetAura(WcmeB39A2::UnleashTheStorm, owner->GetGUID());
        if (unleash && unleash->GetId() != WcmeB39A2::UnleashTheStorm)
            unleash = nullptr;
        if (!unleash)
            unleash = owner->AddAura(WcmeB39A2::UnleashTheStorm, owner);
        if (!unleash)
            return;
        unleash->SetMaxDuration(GetDuration());
        unleash->SetDuration(GetDuration());
    }

    void ClearCapstone(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAura(WcmeB39A2::UnleashTheStorm, GetTarget()->GetGUID());
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wcme_b39a2_unrelenting_storm::SyncCapstone, EFFECT_0,
            SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b39a2_unrelenting_storm::ClearCapstone, EFFECT_0,
            SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_b39a2_unleash_the_storm : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39a2_unleash_the_storm);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        if (Spell const* cast = eventInfo.GetProcSpell(); cast && cast->IsTriggered())
            return false;
        return WcmeB39A2::DirectHitOn(eventInfo, GetTarget(), "Chain Lightning");
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39a2_unleash_the_storm::CheckProc);
    }
};

class spell_wcme_b39a2_astral_realm : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39a2_astral_realm);

    uint32 _lastSpell = 0;
    uint64 _lastMs = 0;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return WcmeB39A2::DirectHitOn(eventInfo, GetTarget(), "Thunderstorm");
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        uint32 const spellId = eventInfo.GetSpellInfo()->Id;
        uint64 const now = uint64(GameTime::GetGameTimeMS().count());
        if (spellId != _lastSpell || now != _lastMs)
        {
            _lastSpell = spellId;
            _lastMs = now;
            owner->CastSpell(owner, WcmeB39A2::AstralMana, true, nullptr, aurEff);
        }
        if (!target->IsPlayer() || !target->IsAlive())
            return;
        Aura const* storm = target->GetAura(WcmeB39A2::UnleashedStorm, owner->GetGUID());
        if (!storm || storm->GetId() != WcmeB39A2::UnleashedStorm)
            return;
        owner->CastSpell(target, WcmeB39A2::AstralRealmTarget, true, nullptr, aurEff);
        owner->CastSpell(owner, WcmeB39A2::AstralRealmSelf, true, nullptr, aurEff);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39a2_astral_realm::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b39a2_astral_realm::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b39a2_unrelenting_storm);`n" +
    "    RegisterSpellScript(spell_wcme_b39a2_unleash_the_storm);`n" +
    "    RegisterSpellScript(spell_wcme_b39a2_astral_realm);`n")
Set-Content $file $text -NoNewline
}
& {
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$edits = @(
    @("on a player with your Unrelenting Storm (412000) they send",
      "on a player with your Unleashed Storm (412004) they send"),
    @("    static constexpr uint32 UNRELENTING_STORM = 412000;`n",
      "    static constexpr uint32 UNLEASHED_STORM = 412004;`n"),
    @("        if (!target->HasAura(UNRELENTING_STORM, owner->GetGUID()))`n            return;`n",
      ("        Aura const* storm = target->GetAura(UNLEASHED_STORM, owner->GetGUID());`n" +
       "        if (!storm || storm->GetId() != UNLEASHED_STORM)`n            return;`n")))
foreach ($edit in $edits) {
    if (([regex]::Matches($text, [regex]::Escape($edit[0]))).Count -ne 1) { throw "Core changed: WcmeEnchantScripts.cpp has no single Astral Storm line: $($edit[0].Split("`n")[0])" }
    $text = $text.Replace($edit[0], $edit[1])
}
Set-Content $file $text -NoNewline
}
# ---- Ability review, batch 39 group B (20 Dec 2026; CODE-NEW rows). Bound in the batch's sql/enchants rows.
# - Blademaster (talent 36619, 273318; Mystic Enchant 1692633): parrying an attack, while Blademaster (273308) is not
#   up, gives Blademaster and its Death Strike and Riposte modifiers (273315: 4 more targets; 273325: a further 10%
#   attack speed slow) for 10 sec (spell_wcme_b39b_blademaster). While Blademaster is up, every Devastate hits the
#   other enemies within Shatter's radius for 273311's share (100%) of its unmitigated damage and puts Shatter's
#   armor cut (273312) on them and on the target, and every Riposte adds 273319's combo points (2) to its target
#   (spell_wcme_b39b_blademaster_empowered). The batch's spell_dbc rows let the two modifiers last the 10 sec.
#   Death Strike heals once per cast, for the first target it hits, when a modifier makes it hit more targets: every
#   copy the core's spell_dk_death_strike handles counts its hits (spell_wcme_b39b_death_strike_once) and the heal
#   (45470) drops the repeats (spell_wcme_b39b_death_strike_heal). The core's script stays bound.
# - Blazing Barrier (283392, 954323, 1584463; Mystic Enchants 4678, 3521, 1235211 teach them): when the shield is
#   used up by damage it releases Blast Nova (1190099), a 3 sec slow on enemies around you
#   (spell_wcme_b39b_blazing_barrier). Playing with Fire's procs (31638, 31639) also take 1 sec (2 sec on a critical
#   strike, at most 15 sec per cooldown, counted again when a new cooldown starts) off 954323's cooldown, as that
#   copy's text says (spell_wcme_b39b_playing_with_fire_barrier). No pushback while it holds was already live (fully
#   absorbed hits cause none).
# - Blink and you'll miss it! (talent 36541, 272185; Mystic Enchant 1692562): only spells cast with a cast time count
#   (spell_wcme_b39b_blink_and_miss, check proc); each proc also cuts every other Blink copy's cooldown (CoA, Mystic
#   Enchant, the second rank set, Faerie and Unchained Blink) by 272182's value, which only names three of them.
# - Blood Venom (talent 36709, 274438; Mystic Enchant 1693386): Bloodthirst (every copy) gives 274445
#   (spell_wcme_b39b_blood_venom); the next Envenom spends it, keeps up to 274446's value (2) of its combo points on
#   the target and gives Toxic Strikes (274447) (spell_wcme_b39b_blood_venom_envenom).
# - Bloody Claws (talent 36649, 273705, and 1572419; Mystic Enchants 1692658 and 1235460): Claw (both rank chains)
#   adds the talent's second value (20% or 25%) of attack power to its damage, with melee bonuses applied
#   (spell_wcme_b39b_bloody_claws). The core ignores that modifier type.
Write-Host "Patch: ability review batch 39 group B (Blademaster, Blazing Barrier, Blink and you'll miss it!, Blood Venom, Bloody Claws)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard (patch 55): ability review batch 39 group B (20 Dec 2026). Its sql/enchants rows bind the scripts.
namespace WcmeB39B
{
static constexpr uint32 BlademasterBuff = 273308;
static constexpr uint32 BlademasterDevastate = 273311;
static constexpr uint32 BlademasterDeathStrike = 273315;
static constexpr uint32 BlademasterRiposte = 273325;
static constexpr uint32 Shatter = 273312;
static constexpr uint32 RiposteComboPoints = 273319;
static constexpr uint32 BlinkCooldownCut = 272182;
static constexpr std::array<uint32, 10> OtherBlinks = { 1101953, 100009, 688600, 688601, 688602, 688603, 92426,
    1583151, 978728, 1574803 };
static constexpr uint32 BlastNova = 1190099;
static constexpr uint32 BarrierCutByPlayingWithFire = 954323;
static constexpr int32 PlayingWithFireCapMs = 15000;
static constexpr std::array<uint32, 4> SecondSetBloodthirsts = { 688020, 688021, 688022, 688023 };
static constexpr uint32 BloodVenomComboPoints = 274446;
static constexpr std::array<uint32, 2> BloodyClaws = { 273705, 1572419 };
static constexpr char const* DeathStrikeHealGateKey = "WcmeB39BDeathStrikeHealGate";

struct DeathStrikeHealGate : DataMap::Base
{
    uint64 AtMs = 0;
    uint32 Skipped = 0;
};

bool HasFamilyFlag(SpellInfo const* spell, SpellFamilyNames family, uint8 word, uint32 flag)
{
    return spell && spell->SpellFamilyName == uint32(family) && (spell->SpellFamilyFlags[word] & flag);
}

bool IsDevastate(SpellInfo const* spell)
{
    return spell && spell->Id != Shatter && HasFamilyFlag(spell, SPELLFAMILY_WARRIOR, 1, 0x40);
}

bool IsRiposte(SpellInfo const* spell)
{
    return HasFamilyFlag(spell, SPELLFAMILY_ROGUE, 1, 0x100);
}

bool IsBloodthirst(SpellInfo const* spell)
{
    return spell && (HasFamilyFlag(spell, SPELLFAMILY_WARRIOR, 1, 0x400) ||
        std::find(SecondSetBloodthirsts.begin(), SecondSetBloodthirsts.end(), spell->Id) != SecondSetBloodthirsts.end());
}

int32 ValueOf(uint32 spellId, uint8 effIndex, int32 fallback)
{
    SpellInfo const* info = sSpellMgr->GetSpellInfo(spellId);
    return info ? info->Effects[effIndex].CalcValue() : fallback;
}

void Splash(Unit* attacker, Unit* victim, SpellInfo const* spell, uint32 amount)
{
    if (!amount || !victim->IsAlive())
        return;
    SpellNonMeleeDamage log(attacker, victim, spell, spell->GetSchoolMask());
    attacker->CalculateSpellDamageTaken(&log, int32(std::min<uint32>(amount, INT32_MAX)), spell);
    attacker->SendSpellNonMeleeDamageLog(&log);
    attacker->DealSpellDamage(&log, false);
}

std::list<Unit*> EnemiesNear(Unit* caster, float yards)
{
    std::list<Unit*> units;
    Acore::AnyUnfriendlyUnitInObjectRangeCheck check(caster, caster, yards);
    Acore::UnitListSearcher<Acore::AnyUnfriendlyUnitInObjectRangeCheck> searcher(caster, units, check);
    Cell::VisitObjects(caster, searcher, yards);
    units.remove_if([caster](Unit* unit) { return !caster->IsValidAttackTarget(unit) || !caster->IsWithinLOSInMap(unit); });
    return units;
}

void CutCooldown(Player* player, uint32 spellId, int32 ms)
{
    uint32 const remaining = player->GetSpellCooldownDelay(spellId);
    if (!remaining || ms <= 0)
        return;
    if (uint32(ms) >= remaining)
        player->RemoveSpellCooldown(spellId, true);
    else
        player->ModifySpellCooldown(spellId, -ms);
}
}

class spell_wcme_b39b_blademaster : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_blademaster);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return (eventInfo.GetHitMask() & PROC_HIT_PARRY) && !GetTarget()->GetAura(WcmeB39B::BlademasterBuff);
    }

    void Empower(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        for (uint32 buff : { WcmeB39B::BlademasterBuff, WcmeB39B::BlademasterDeathStrike, WcmeB39B::BlademasterRiposte })
            owner->CastSpell(owner, buff, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39b_blademaster::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b39b_blademaster::Empower);
    }
};

class spell_wcme_b39b_blademaster_empowered : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_blademaster_empowered);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return eventInfo.GetActionTarget() && (WcmeB39B::IsDevastate(spell) || WcmeB39B::IsRiposte(spell));
    }

    void Empower(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        if (WcmeB39B::IsRiposte(eventInfo.GetSpellInfo()))
        {
            int32 const points = WcmeB39B::ValueOf(WcmeB39B::RiposteComboPoints, EFFECT_0, 2);
            if (points > 0 && target->IsAlive())
                owner->AddComboPoints(target, int8(points));
            return;
        }
        SpellInfo const* shatter = sSpellMgr->GetSpellInfo(WcmeB39B::Shatter);
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        if (!shatter || !damage)
            return;
        int32 const pct = WcmeB39B::ValueOf(WcmeB39B::BlademasterDevastate, EFFECT_0, 100);
        uint32 const splash = uint32(CalculatePct(uint64(damage->GetUnmitigatedDamage()), pct));
        if (target->IsAlive())
            owner->AddAura(WcmeB39B::Shatter, target);
        for (Unit* enemy : WcmeB39B::EnemiesNear(owner, shatter->Effects[EFFECT_1].CalcRadius(owner)))
        {
            if (enemy == target)
                continue;
            WcmeB39B::Splash(owner, enemy, shatter, splash);
            if (enemy->IsAlive())
                owner->AddAura(WcmeB39B::Shatter, enemy);
        }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39b_blademaster_empowered::CheckProc);
        OnProc += AuraProcFn(spell_wcme_b39b_blademaster_empowered::Empower);
    }
};

class spell_wcme_b39b_death_strike_once : public SpellScript
{
    PrepareSpellScript(spell_wcme_b39b_death_strike_once);

    uint32 _targetsHit = 0;

    void SkipLaterHeals(SpellMissInfo missInfo)
    {
        Unit* caster = GetCaster();
        if (missInfo != SPELL_MISS_NONE || !caster || ++_targetsHit == 1)
            return;
        auto* gate = caster->CustomData.GetDefault<WcmeB39B::DeathStrikeHealGate>(WcmeB39B::DeathStrikeHealGateKey);
        uint64 const now = uint64(GameTime::GetGameTimeMS().count());
        if (gate->AtMs != now)
        {
            gate->AtMs = now;
            gate->Skipped = 0;
        }
        ++gate->Skipped;
    }

    void Register() override
    {
        BeforeHit += BeforeSpellHitFn(spell_wcme_b39b_death_strike_once::SkipLaterHeals);
    }
};

class spell_wcme_b39b_death_strike_heal : public SpellScript
{
    PrepareSpellScript(spell_wcme_b39b_death_strike_heal);

    void DropRepeatHeal(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        auto* gate = caster->CustomData.Get<WcmeB39B::DeathStrikeHealGate>(WcmeB39B::DeathStrikeHealGateKey);
        if (!gate || !gate->Skipped || gate->AtMs != uint64(GameTime::GetGameTimeMS().count()))
            return;
        --gate->Skipped;
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wcme_b39b_death_strike_heal::DropRepeatHeal, EFFECT_0,
            SPELL_EFFECT_HEAL);
    }
};

class spell_wcme_b39b_blazing_barrier : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_blazing_barrier);

    void ReleaseBlastNova(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_ENEMY_SPELL || aurEff->GetAmount() > 0)
            return;
        Unit* owner = GetTarget();
        if (owner->IsAlive())
            owner->CastSpell(owner, WcmeB39B::BlastNova, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_wcme_b39b_blazing_barrier::ReleaseBlastNova, EFFECT_0,
            SPELL_AURA_SCHOOL_ABSORB, AURA_EFFECT_HANDLE_REAL);
    }
};

class spell_wcme_b39b_playing_with_fire_barrier : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_playing_with_fire_barrier);

    int32 _cutThisCooldown = 0;
    uint32 _lastRemaining = 0;

    void CutBarrier(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        uint32 const remaining = player->GetSpellCooldownDelay(WcmeB39B::BarrierCutByPlayingWithFire);
        if (!remaining || remaining > _lastRemaining)
            _cutThisCooldown = 0;
        _lastRemaining = remaining;
        if (!remaining)
            return;
        int32 const ms = std::min((eventInfo.GetHitMask() & PROC_HIT_CRITICAL) ? 2000 : 1000,
            WcmeB39B::PlayingWithFireCapMs - _cutThisCooldown);
        if (ms <= 0)
            return;
        _cutThisCooldown += ms;
        WcmeB39B::CutCooldown(player, WcmeB39B::BarrierCutByPlayingWithFire, ms);
        _lastRemaining = player->GetSpellCooldownDelay(WcmeB39B::BarrierCutByPlayingWithFire);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_b39b_playing_with_fire_barrier::CutBarrier, EFFECT_2,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b39b_blink_and_miss : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_blink_and_miss);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Spell const* spell = eventInfo.GetProcSpell();
        return spell && spell->GetCastTime() > 0;
    }

    void CutOtherBlinks(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        int32 const cut = -WcmeB39B::ValueOf(WcmeB39B::BlinkCooldownCut, EFFECT_0, -1000);
        for (uint32 blink : WcmeB39B::OtherBlinks)
            WcmeB39B::CutCooldown(player, blink, cut);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39b_blink_and_miss::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b39b_blink_and_miss::CutOtherBlinks, EFFECT_1,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b39b_blood_venom : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_blood_venom);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return WcmeB39B::IsBloodthirst(eventInfo.GetSpellInfo());
    }

    void GrantVenom(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), aurEff->GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_b39b_blood_venom::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_b39b_blood_venom::GrantVenom, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b39b_blood_venom_envenom : public AuraScript
{
    PrepareAuraScript(spell_wcme_b39b_blood_venom_envenom);

    void PreservePoints(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* actor = eventInfo.GetActor();
        Unit* target = eventInfo.GetActionTarget();
        if (!actor || !target)
            return;
        int32 const keep = std::min<int32>(actor->GetComboPoints(target),
            WcmeB39B::ValueOf(WcmeB39B::BloodVenomComboPoints, EFFECT_0, 2));
        if (keep <= 0)
            return;
        ObjectGuid const guid = target->GetGUID();
        actor->m_Events.AddEventAtOffset([actor, guid, keep]()
        {
            if (Unit* victim = ObjectAccessor::GetUnit(*actor, guid))
                if (victim->IsAlive())
                    actor->AddComboPoints(victim, int8(keep));
        }, 100ms);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_wcme_b39b_blood_venom_envenom::PreservePoints, EFFECT_0,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b39b_bloody_claws : public SpellScript
{
    PrepareSpellScript(spell_wcme_b39b_bloody_claws);

    void AddAttackPower(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;
        int32 pct = 0;
        for (uint32 talent : WcmeB39B::BloodyClaws)
            if (AuraEffect const* effect = caster->GetAuraEffect(talent, EFFECT_1))
                if (effect->GetId() == talent)
                    pct += effect->GetAmount();
        if (pct <= 0)
            return;
        SpellInfo const* claw = GetSpellInfo();
        uint32 bonus = uint32(CalculatePct(caster->GetTotalAttackPowerValue(BASE_ATTACK), pct));
        bonus = caster->MeleeDamageBonusDone(target, bonus, BASE_ATTACK, claw, claw->GetSchoolMask());
        bonus = target->MeleeDamageBonusTaken(caster, bonus, BASE_ATTACK, claw, claw->GetSchoolMask());
        SetHitDamage(GetHitDamage() + int32(bonus));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_b39b_bloody_claws::AddAttackPower, EFFECT_0,
            SPELL_EFFECT_WEAPON_DAMAGE);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    RegisterSpellScript(spell_wcme_b39b_blademaster);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_blademaster_empowered);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_death_strike_once);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_death_strike_heal);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_blazing_barrier);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_playing_with_fire_barrier);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_blink_and_miss);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_blood_venom);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_blood_venom_envenom);`n" +
    "    RegisterSpellScript(spell_wcme_b39b_bloody_claws);`n")
Set-Content $file $text -NoNewline
}
