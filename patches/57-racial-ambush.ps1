# Night Elf signature racial: Ambush (docs/race-kits.md). Design agreed with James on 30 November: stealth (Shadowmeld,
# Stealth, Prowl, Vanish) builds a stack every 1.2 sec, up to 20 (24 sec). Each damaging or healing ability spends up to
# 5 stacks: 5% more damage or healing per stack spent (+25% for 5), so a full buff powers the next 4 abilities. Its
# threat: against an enemy already attacking you, normal; against one attacking your pet or a group member, half the
# threat goes to them (like a short Misdirection); otherwise half the threat is simply cut. Heals get the cut only.
# Casting Shadowmeld gives 10 stacks at once, and Shadowmeld's cooldown is 1 min for everyone (Night Elves are the only
# race with it). A Night Elf player who stands still out of combat for 15 sec slips into Shadowmeld by itself, without
# its cooldown, and stacks then build from none; also in battlegrounds, but not while carrying a flag, nor in arenas. Unused stacks
# fade 15 sec after stealth ends. Procs and poisons never spend stacks; they and auto-attacks share the boost only during the 2.5 sec window
# after a boosted ability. Abilities that neither deal damage nor heal don't spend stacks. The buff is our spell
# 9990004 (sql/enchants/150-custom-spells.sql and the client patch, client-patch/custom_spells.py). Run by the build from the
# workspace root, after 40-battlegrounds.ps1 and 54-racial-plainsrunning.ps1. Throws if an anchor is gone. Listed in
# CHANGES.md. Racials.Ambush = 0 turns it off.
$ErrorActionPreference = 'Stop'

# ---- Per-player state, on the player (map updates run on several threads, so no shared table)
Write-Host "Patch: Ambush state on Player"
& {
$file = 'core/src/server/game/Entities/Player/Player.h'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "public:`n    explicit Player(WorldSession* session);`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw 'Core changed: the Player constructor in Player.h was not found' }
$add = "    bool WcmeAmbushStealthed = false;`n    uint32 WcmeAmbushStackTimer = 0;`n    uint32 WcmeAmbushStillMs = 0;`n    float WcmeAmbushX = 0.0f, WcmeAmbushY = 0.0f, WcmeAmbushZ = 0.0f;`n    uint32 WcmeAmbushActiveMs = 0;   // time left on the boost of the ability just cast`n    bool WcmeAmbushEmpty = false;    // the last stacks were spent: the buff goes when the boost ends`n    int32 WcmeAmbushBoost = 0;       // the open window's damage and healing, and its threat effect`n    int32 WcmeAmbushBoostThreat = 0;`n    bool WcmeAmbushChannel = false;  // the open window is a channel's`n"
Set-Content $file $text.Replace($anchor, $anchor + $add) -NoNewline
}

Write-Host "Patch: Ambush for Night Elves (Racials.Ambush)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Night Elf Ambush (docs/race-kits.md).
// How it works: the buff 9990004 holds the stacks; its damage, healing and threat effects are 0 except for a short
// window after the player casts an ability that deals damage or heals. At that cast the stacks are spent (up to 5)
// and the effects are set (5% per stack spent; threat 0 or -50%, or a 50% hand-off). The window covers the ability's
// own hit, including a bolt in flight; auto-attacks and procs inside it share the boost, which is the price of not
// tracking each hit. Triggered spells (procs, poisons) never open a window themselves.
namespace WcmeAmbush
{
    constexpr uint32 Ready = 9990004;      // up to 20 stacks
    constexpr uint32 Recharging = 9990059; // no longer applied; cleared when the racial is off
    constexpr uint8 MaxStacks = 20;
    constexpr uint8 MeldStacks = 10;        // Shadowmeld: half at once
    constexpr uint8 SpendStacks = 5;        // per ability
    constexpr int32 PerStack = 5;           // % damage or healing per stack spent
    constexpr int32 ThreatCut = -50;        // % threat on a boosted ability, unless the enemy is attacking you
    constexpr uint32 HandOffPct = 50;       // % of threat passed to the pet or group member being attacked
    constexpr uint32 StackMs = 1200;
    constexpr uint32 StillMs = 15000;       // standing still out of combat before the automatic Shadowmeld
    constexpr uint32 FadeMs = 15000;        // after stealth ends, unused stacks fade
    constexpr uint32 BoostMs = 2500;        // the window for the ability's hit (a bolt from 40 yd included)

    inline bool IsShadowmeld(uint32 id) { return id == 58984 || id == 59002 || id == 1158984; }

    // Does the ability deal damage or heal, itself or through a spell it triggers (one level)? Buffs, marks and crowd
    // control don't spend stacks. Abilities driven only by dummy or script effects aren't recognised (docs/race-kits.md).
    inline bool DealsOrHeals(SpellInfo const* info, bool follow = true)
    {
        for (SpellEffectInfo const& effect : info->Effects)
        {
            switch (effect.Effect)
            {
                case SPELL_EFFECT_SCHOOL_DAMAGE: case SPELL_EFFECT_HEALTH_LEECH: case SPELL_EFFECT_HEAL:
                case SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL: case SPELL_EFFECT_WEAPON_PERCENT_DAMAGE:
                case SPELL_EFFECT_WEAPON_DAMAGE: case SPELL_EFFECT_NORMALIZED_WEAPON_DMG: case SPELL_EFFECT_POWER_BURN:
                case SPELL_EFFECT_HEAL_MAX_HEALTH: case SPELL_EFFECT_HEAL_MECHANICAL: case SPELL_EFFECT_HEAL_PCT:
                    return true;
                case SPELL_EFFECT_TRIGGER_SPELL: case SPELL_EFFECT_TRIGGER_SPELL_WITH_VALUE: case SPELL_EFFECT_TRIGGER_MISSILE:
                    if (follow && effect.TriggerSpell)
                        if (SpellInfo const* triggered = sSpellMgr->GetSpellInfo(effect.TriggerSpell))
                            if (DealsOrHeals(triggered, false))
                                return true;
                    break;
                case SPELL_EFFECT_APPLY_AURA: case SPELL_EFFECT_PERSISTENT_AREA_AURA:
                    switch (effect.ApplyAuraName)
                    {
                        case SPELL_AURA_PERIODIC_DAMAGE: case SPELL_AURA_PERIODIC_HEAL: case SPELL_AURA_PERIODIC_LEECH:
                        case SPELL_AURA_PERIODIC_DAMAGE_PERCENT: case SPELL_AURA_OBS_MOD_HEALTH:
                            return true;
                        case SPELL_AURA_PERIODIC_TRIGGER_SPELL: case SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE:
                            if (follow && effect.TriggerSpell)
                                if (SpellInfo const* triggered = sSpellMgr->GetSpellInfo(effect.TriggerSpell))
                                    if (DealsOrHeals(triggered, false))
                                        return true;
                            break;
                        default:
                            break;
                    }
                    break;
                default:
                    break;
            }
        }
        return false;
    }

    inline bool IsHeal(SpellInfo const* info)
    {
        return info->HasEffect(SPELL_EFFECT_HEAL) || info->HasEffect(SPELL_EFFECT_HEAL_PCT) ||
            info->HasEffect(SPELL_EFFECT_HEAL_MAX_HEALTH) || info->HasAura(SPELL_AURA_PERIODIC_HEAL) ||
            info->HasAura(SPELL_AURA_OBS_MOD_HEALTH);
    }

    // The buff's effects: the boost while a window is open, otherwise 0.
    inline void SetAmounts(Aura* ready, int32 boost, int32 threat)
    {
        if (AuraEffect* damage = ready->GetEffect(EFFECT_0))
            damage->ChangeAmount(boost);
        if (AuraEffect* healing = ready->GetEffect(EFFECT_1))
            healing->ChangeAmount(boost);
        if (AuraEffect* effect = ready->GetEffect(EFFECT_2))
            effect->ChangeAmount(threat);
    }

    // Close the window: effects back to 0, hand-off cleared, the buff removed if its stacks were all spent.
    inline void EndBoost(Player* player)
    {
        if (player->WcmeAmbushActiveMs)
            player->GetThreatMgr().UnregisterRedirectThreat(Ready);
        player->WcmeAmbushActiveMs = 0;
        if (Aura* ready = player->GetAura(Ready))
        {
            if (player->WcmeAmbushEmpty)
                ready->Remove();
            else
                SetAmounts(ready, 0, 0);
        }
        player->WcmeAmbushEmpty = false;
        player->WcmeAmbushBoost = 0;
        player->WcmeAmbushBoostThreat = 0;
        player->WcmeAmbushChannel = false;
    }
}

class wcme_ambush : public PlayerScript
{
public:
    wcme_ambush() : PlayerScript("wcme_ambush", {PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_SPELL_CAST}) { }

    static void AddStacks(Player* player, uint8 count)
    {
        using namespace WcmeAmbush;
        Aura* ready = player->GetAura(Ready);
        if (ready && player->WcmeAmbushEmpty)
        {
            // Spent but still open: the new stacks replace the last one.
            player->WcmeAmbushEmpty = false;
            ready->SetStackAmount(std::min<uint8>(MaxStacks, count));
            SetAmounts(ready, player->WcmeAmbushBoost, player->WcmeAmbushBoostThreat);
            return;
        }
        uint8 have = ready ? ready->GetStackAmount() : 0;
        if (have >= MaxStacks)
            return;
        if (!ready)
        {
            player->WcmeAmbushEmpty = false; // a spent buff that already expired
            ready = player->AddAura(Ready, player);
            if (!ready)
                return;
            have = 1;
            --count;
        }
        uint8 const want = uint8(std::min<uint32>(MaxStacks, uint32(have) + count));
        if (want != have)
            ready->SetStackAmount(want);
        SetAmounts(ready, player->WcmeAmbushBoost, player->WcmeAmbushBoostThreat); // keeps an open window's boost
        if (want >= MaxStacks)
            WcmeFx::Play(player, 0, 6346); // the wisp's "yes", at full strength; the buff wears the starlight hands
    }

    // Carrying a battleground flag (Warsong Gulch, Eye of the Storm): stealth would drop it.
    static bool CarriesFlag(Player* player)
    {
        return player->HasAura(23333) || player->HasAura(23335) || player->HasAura(34976);
    }

    // The automatic Shadowmeld, for players (bots stand still often and have their own stealth logic). Not in arenas:
    // the start room would give everyone a free stealth before the gates.
    static void UpdateStill(Player* player, uint32 diff, bool stealthed)
    {
        float const x = player->GetPositionX(), y = player->GetPositionY(), z = player->GetPositionZ();
        bool const moved = std::fabs(x - player->WcmeAmbushX) > 0.05f || std::fabs(y - player->WcmeAmbushY) > 0.05f ||
            std::fabs(z - player->WcmeAmbushZ) > 0.05f;
        player->WcmeAmbushX = x; player->WcmeAmbushY = y; player->WcmeAmbushZ = z;
        if (moved || stealthed || !player->IsAlive() || player->IsInCombat() || player->IsMounted() ||
            player->GetVehicle() || player->IsInFlight() || player->IsNonMeleeSpellCast(false) ||
            player->GetSession()->IsBot() || player->InArena() || CarriesFlag(player))
        {
            player->WcmeAmbushStillMs = 0;
            return;
        }
        player->WcmeAmbushStillMs += diff;
        if (player->WcmeAmbushStillMs < WcmeAmbush::StillMs)
            return;
        player->WcmeAmbushStillMs = 0;
        player->AddAura(58984, player);
    }

    void OnPlayerSpellCast(Player* player, Spell* spell, bool /*skipCheck*/) override
    {
        using namespace WcmeAmbush;
        if (!spell || spell->IsTriggered() || player->getRace() != RACE_NIGHTELF ||
            !sConfigMgr->GetOption<bool>("Racials.Ambush", true))
            return;
        SpellInfo const* info = spell->GetSpellInfo();
        // Casting Shadowmeld gives 10 stacks, stealthed already or not.
        if (IsShadowmeld(info->Id))
        {
            AddStacks(player, MeldStacks);
            return;
        }
        Aura* ready = player->GetAura(Ready);
        if (!ready || !DealsOrHeals(info))
            return;
        if (player->WcmeAmbushEmpty)
        {
            EndBoost(player); // the last stacks went on the ability before: this one gets nothing
            return;
        }
        // A window still open from the ability before stays open (its bolt may still be flying); only its hand-off goes.
        if (player->WcmeAmbushActiveMs)
            player->GetThreatMgr().UnregisterRedirectThreat(Ready);
        uint8 const have = ready->GetStackAmount();
        uint8 const spend = std::min<uint8>(SpendStacks, have);
        // Threat: the enemy attacking you, normal; attacking your pet or a group member, half to them; else cut.
        int32 threat = 0;
        Unit* target = spell->m_targets.GetUnitTarget();
        if (IsHeal(info))
            threat = ThreatCut;
        else if (target && target != player && target->IsCreature() && player->IsValidAttackTarget(target))
        {
            Unit* victim = target->GetVictim();
            if (victim != player)
            {
                Player* owner = victim ? victim->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
                if (owner && (owner == player || player->IsInSameRaidWith(owner)))
                    player->GetThreatMgr().RegisterRedirectThreat(Ready, victim->GetGUID(), HandOffPct);
                else
                    threat = ThreatCut;
            }
        }
        else if (!target && player->getAttackers().empty())
            threat = ThreatCut; // an area ability with no target: the cut, unless enemies are attacking you
        if (have > spend)
            ready->SetStackAmount(have - spend);
        else
            player->WcmeAmbushEmpty = true; // keep the buff for its effects until the window ends
        player->WcmeAmbushBoost = PerStack * spend;
        player->WcmeAmbushBoostThreat = threat;
        SetAmounts(ready, player->WcmeAmbushBoost, threat);
        // A channel keeps the boost while it lasts (at most 10 sec), so its ticks are covered; it ends with the channel.
        player->WcmeAmbushChannel = info->IsChanneled();
        player->WcmeAmbushActiveMs = player->WcmeAmbushChannel ?
            std::min<uint32>(10000, std::max<uint32>(BoostMs, uint32(std::max(0, info->GetDuration())) + 500)) : BoostMs;
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        using namespace WcmeAmbush;
        if (player->getRace() != RACE_NIGHTELF)
            return;
        if (player->WcmeAmbushActiveMs)
        {
            // A channel that stopped early (moved, interrupted, cancelled): half a second more for its last tick.
            if (player->WcmeAmbushChannel && !player->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
            {
                player->WcmeAmbushChannel = false;
                player->WcmeAmbushActiveMs = std::min<uint32>(player->WcmeAmbushActiveMs, 500);
            }
            if (player->WcmeAmbushActiveMs > diff)
                player->WcmeAmbushActiveMs -= diff;
            else
                EndBoost(player);
        }
        if (!sConfigMgr->GetOption<bool>("Racials.Ambush", true))
        {
            EndBoost(player);
            for (uint32 spell : {Ready, Recharging})
                if (player->HasAura(spell))
                    player->RemoveAurasDueToSpell(spell);
            player->WcmeAmbushStealthed = false;
            return;
        }
        bool const stealthed = player->IsAlive() && player->HasAuraType(SPELL_AURA_MOD_STEALTH);
        UpdateStill(player, diff, stealthed);
        if (!stealthed)
        {
            // Out of stealth: what was built fades 15 sec later if no ability uses it (also after a relog).
            if (Aura* ready = player->GetAura(Ready))
                if (ready->GetMaxDuration() < 0 && !player->WcmeAmbushEmpty)
                {
                    ready->SetMaxDuration(int32(FadeMs));
                    ready->SetDuration(int32(FadeMs));
                }
            player->WcmeAmbushStealthed = false;
            return;
        }
        if (!player->WcmeAmbushStealthed)
        {
            // Back in stealth: it lasts again until used.
            if (Aura* ready = player->GetAura(Ready))
            {
                ready->SetMaxDuration(-1);
                ready->SetDuration(-1);
            }
            player->WcmeAmbushStackTimer = 0;
        }
        player->WcmeAmbushStealthed = true;
        player->WcmeAmbushStackTimer += diff;
        while (player->WcmeAmbushStackTimer >= StackMs)
        {
            player->WcmeAmbushStackTimer -= StackMs;
            AddStacks(player, 1);
        }
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_ambush();`n")
Set-Content $file $text -NoNewline
}

# ---- Shadowmeld's cooldown: 1 min (every player copy; Night Elves are the only race with it)
Write-Host "Patch: Ambush shortens Shadowmeld's cooldown"
& {
$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "void SpellMgr::LoadSpellInfoCorrections()`n{`n    uint32 oldMSTime = getMSTime();`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw 'CoA changed: LoadSpellInfoCorrections was not found' }
$fix = @'

    // Wildcard: Night Elf Ambush (docs/race-kits.md): Shadowmeld's cooldown is 1 min, and the Ambush buff isn't saved.
    // Spell data loads once at server start, so the setting is read then.
    if (sConfigMgr->GetOption<bool>("Racials.Ambush", true))
    {
        ApplySpellFix({ 58984, 59002, 1158984 }, [](SpellInfo* spellInfo)
        {
            spellInfo->RecoveryTime = 60000;
        });
        // The Ambush buff isn't saved: its boost window and stacks don't survive a logout.
        ApplySpellFix({ 9990004 }, [](SpellInfo* spellInfo)
        {
            spellInfo->AttributesCu |= SPELL_ATTR0_CU_AURA_CANNOT_BE_SAVED;
        });
    }
'@
if (-not $text.Contains("#include `"Config.h`"`n")) {
    $first = "#include `"SpellMgr.h`"`n"
    if (-not $text.Contains($first)) { throw 'CoA changed: SpellInfoCorrections.cpp has no #include "SpellMgr.h"' }
    $text = $text.Replace($first, $first + "#include `"Config.h`"`n")
}
Set-Content $file $text.Replace($anchor, $anchor + $fix.Replace("`r`n", "`n")) -NoNewline
}
