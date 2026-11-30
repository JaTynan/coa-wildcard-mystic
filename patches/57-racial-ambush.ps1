# Night Elf signature racial: Ambush (docs/race-kits.md). Design agreed with James on 30 November: stealth (Shadowmeld,
# Stealth, Prowl, Vanish) builds a stack every 1.2 sec, up to 20 (24 sec). Each damaging or healing ability spends up to
# 5 stacks: 5% more damage or healing per stack spent (+25% for 5), so a full buff powers the next 4 abilities. Its
# threat: against an enemy already attacking you, normal; against one attacking your pet or a group member, half the
# threat goes to them (like a short Misdirection); otherwise half the threat is simply cut. Heals get the cut only.
# Casting Shadowmeld gives 10 stacks at once, and Shadowmeld's cooldown is 1 min for everyone (Night Elves are the only
# race with it). A Night Elf player who stands still out of combat for 15 sec slips into Shadowmeld by itself, without
# its cooldown, and stacks then build from none; also in battlegrounds, but not while carrying a flag. Unused stacks
# fade 15 sec after stealth ends. Auto-attacks, poisons and procs get no bonus (the spell_proc row and the effects'
# masks limit it to abilities). The buff is our spell 9990004 (sql/enchants/150-custom-spells.sql and the client patch,
# client-patch/custom_spells.py), with the aura script spell_wcme_ambush bound there. Run by the build from the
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
$add = "    bool WcmeAmbushStealthed = false;`n    bool WcmeAmbushAutoMeld = false;`n    uint32 WcmeAmbushStackTimer = 0;`n    uint32 WcmeAmbushStillMs = 0;`n    float WcmeAmbushX = 0.0f, WcmeAmbushY = 0.0f, WcmeAmbushZ = 0.0f;`n    int32 WcmeAmbushThreat = 0;      // the buff's threat effect for the ability being cast (0 or -50)`n    uint32 WcmeAmbushRedirectMs = 0; // time left on the threat hand-off`n    uint32 WcmeAmbushSpentMs = 0;    // when stacks were last spent, and on which spell (one spend per cast)`n    uint32 WcmeAmbushSpentSpell = 0;`n"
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
namespace WcmeAmbush
{
    constexpr uint32 Ready = 9990004;      // up to 20 stacks; each ability spends up to 5
    constexpr uint32 Recharging = 9990059; // no longer applied; cleared when the racial is off
    constexpr uint8 MaxStacks = 20;
    constexpr uint8 MeldStacks = 10;        // Shadowmeld: half at once
    constexpr uint8 SpendStacks = 5;        // per ability
    constexpr int32 PerStack = 5;           // % damage or healing per stack spent
    constexpr int32 ThreatCut = -50;        // % threat on a boosted ability, unless the enemy is attacking you
    constexpr uint32 HandOffPct = 50;       // % of that ability's threat passed to the pet or group member being attacked
    constexpr uint32 StackMs = 1200;
    constexpr uint32 StillMs = 15000;       // standing still out of combat before the automatic Shadowmeld
    constexpr uint32 FadeMs = 15000;        // after stealth ends, unused stacks fade
    constexpr uint32 HandOffMs = 2000;      // long enough for a projectile to land

    inline bool IsShadowmeld(uint32 id) { return id == 58984 || id == 59002 || id == 1158984; }
    inline bool HasShadowmeld(Player* player)
    {
        return player->HasAura(58984) || player->HasAura(59002) || player->HasAura(1158984);
    }

    // The buff's effects for its current stacks: damage and healing for the stacks the next ability will spend
    // (the core would multiply the spell's per-stack value by all the stacks), and the threat set for this cast.
    inline void SetAmounts(Player* player, Aura* ready)
    {
        int32 const spend = std::min<int32>(SpendStacks, ready->GetStackAmount());
        if (AuraEffect* damage = ready->GetEffect(EFFECT_0))
            damage->ChangeAmount(PerStack * spend);
        if (AuraEffect* healing = ready->GetEffect(EFFECT_1))
            healing->ChangeAmount(PerStack * spend);
        if (AuraEffect* threat = ready->GetEffect(EFFECT_2))
            threat->ChangeAmount(player->WcmeAmbushThreat);
    }

    inline void ClearHandOff(Player* player)
    {
        if (player->WcmeAmbushRedirectMs)
            player->GetThreatMgr().UnregisterRedirectThreat(Ready);
        player->WcmeAmbushRedirectMs = 0;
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
        uint8 have = ready ? ready->GetStackAmount() : 0;
        if (have >= MaxStacks)
            return;
        if (!ready)
        {
            ready = player->AddAura(Ready, player);
            if (!ready)
                return;
            have = 1;
            --count;
        }
        uint8 const want = uint8(std::min<uint32>(MaxStacks, uint32(have) + count));
        if (want != have)
            ready->SetStackAmount(want);
        SetAmounts(player, ready);
        if (want >= MaxStacks)
            WcmeFx::Play(player, 0, 6346); // the wisp's "yes", at full strength; the buff wears the starlight hands
    }

    // Carrying a battleground flag (Warsong Gulch, Eye of the Storm): stealth would drop it.
    static bool CarriesFlag(Player* player)
    {
        return player->HasAura(23333) || player->HasAura(23335) || player->HasAura(34976);
    }

    // The automatic Shadowmeld, for players (bots stand still often and have their own stealth logic).
    static void UpdateStill(Player* player, uint32 diff, bool stealthed)
    {
        float const x = player->GetPositionX(), y = player->GetPositionY(), z = player->GetPositionZ();
        bool const moved = std::fabs(x - player->WcmeAmbushX) > 0.05f || std::fabs(y - player->WcmeAmbushY) > 0.05f ||
            std::fabs(z - player->WcmeAmbushZ) > 0.05f;
        player->WcmeAmbushX = x; player->WcmeAmbushY = y; player->WcmeAmbushZ = z;
        if (moved || stealthed || !player->IsAlive() || player->IsInCombat() || player->IsMounted() ||
            player->GetVehicle() || player->IsInFlight() || player->IsNonMeleeSpellCast(false) ||
            player->GetSession()->IsBot() || CarriesFlag(player))
        {
            player->WcmeAmbushStillMs = 0;
            return;
        }
        player->WcmeAmbushStillMs += diff;
        if (player->WcmeAmbushStillMs < WcmeAmbush::StillMs)
            return;
        player->WcmeAmbushStillMs = 0;
        if (player->AddAura(58984, player))
            player->WcmeAmbushAutoMeld = true;
    }

    // Before a boosted ability lands: decide its threat from whom the enemy is attacking.
    void OnPlayerSpellCast(Player* player, Spell* spell, bool /*skipCheck*/) override
    {
        using namespace WcmeAmbush;
        if (!spell || spell->IsTriggered() || player->getRace() != RACE_NIGHTELF)
            return;
        Aura* ready = player->GetAura(Ready);
        if (!ready)
            return;
        ClearHandOff(player);
        player->WcmeAmbushThreat = 0;
        Unit* target = spell->m_targets.GetUnitTarget();
        if (target && target != player && target->IsCreature() && player->IsValidAttackTarget(target))
        {
            Unit* victim = target->GetVictim();
            if (victim != player)
            {
                Player* owner = victim ? victim->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
                bool const ours = owner && (owner == player || player->IsInSameRaidWith(owner));
                if (ours)
                {
                    player->GetThreatMgr().RegisterRedirectThreat(Ready, victim->GetGUID(), HandOffPct);
                    player->WcmeAmbushRedirectMs = HandOffMs;
                }
                else
                    player->WcmeAmbushThreat = ThreatCut;
            }
        }
        else if (spell->GetSpellInfo()->HasEffect(SPELL_EFFECT_HEAL) || spell->GetSpellInfo()->HasAura(SPELL_AURA_PERIODIC_HEAL))
            player->WcmeAmbushThreat = ThreatCut; // heals: the cut only
        SetAmounts(player, ready);
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        using namespace WcmeAmbush;
        if (player->getRace() != RACE_NIGHTELF)
            return;
        if (player->WcmeAmbushRedirectMs)
        {
            if (player->WcmeAmbushRedirectMs > diff)
                player->WcmeAmbushRedirectMs -= diff;
            else
                ClearHandOff(player);
        }
        if (!sConfigMgr->GetOption<bool>("Racials.Ambush", true))
        {
            for (uint32 spell : {Ready, Recharging})
                if (player->HasAura(spell))
                    player->RemoveAurasDueToSpell(spell);
            ClearHandOff(player);
            player->WcmeAmbushStealthed = false;
            player->WcmeAmbushAutoMeld = false;
            return;
        }
        bool stealthed = player->IsAlive() && player->HasAuraType(SPELL_AURA_MOD_STEALTH);
        UpdateStill(player, diff, stealthed);
        // Read again: the automatic Shadowmeld may have just started, and this update must see it while its flag is
        // still set (otherwise the next update would take it for a cast Shadowmeld and give 10 stacks).
        stealthed = player->IsAlive() && player->HasAuraType(SPELL_AURA_MOD_STEALTH);
        if (!stealthed)
        {
            // Leaving stealth: what was built fades 15 sec later if no ability uses it.
            if (player->WcmeAmbushStealthed)
                if (Aura* ready = player->GetAura(Ready))
                {
                    ready->SetMaxDuration(int32(FadeMs));
                    ready->SetDuration(int32(FadeMs));
                }
            player->WcmeAmbushStealthed = false;
            player->WcmeAmbushAutoMeld = false;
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
            if (!player->WcmeAmbushAutoMeld && HasShadowmeld(player))
                AddStacks(player, MeldStacks);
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

// The buff's proc (spell_proc row in 150-custom-spells.sql: damaging or healing abilities, on hit): spends up to 5
// stacks, once per cast even when an area ability hits several targets.
class spell_wcme_ambush : public AuraScript
{
    PrepareAuraScript(spell_wcme_ambush);

    void HandleProc(ProcEventInfo& eventInfo)
    {
        using namespace WcmeAmbush;
        Player* player = GetTarget()->ToPlayer();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        if (!player || !spell)
            return;
        uint32 const now = getMSTime();
        if (player->WcmeAmbushSpentSpell == spell->Id && getMSTimeDiff(player->WcmeAmbushSpentMs, now) < 300)
            return;
        player->WcmeAmbushSpentSpell = spell->Id;
        player->WcmeAmbushSpentMs = now;
        uint8 const have = GetStackAmount();
        if (have <= SpendStacks)
        {
            Remove();
            return;
        }
        SetStackAmount(have - SpendStacks);
        SetAmounts(player, GetAura());
    }

    void Register() override
    {
        AfterProc += AuraProcFn(spell_wcme_ambush::HandleProc);
    }
};

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_ambush();`n    RegisterSpellScript(spell_wcme_ambush);`n")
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

    // Wildcard: Night Elf Ambush (docs/race-kits.md): Shadowmeld's cooldown is 1 min. Spell data loads once at server
    // start, so the setting is read then.
    if (sConfigMgr->GetOption<bool>("Racials.Ambush", true))
        ApplySpellFix({ 58984, 59002, 1158984 }, [](SpellInfo* spellInfo)
        {
            spellInfo->RecoveryTime = 60000;
        });
'@
if (-not $text.Contains("#include `"Config.h`"`n")) {
    $first = "#include `"SpellMgr.h`"`n"
    if (-not $text.Contains($first)) { throw 'CoA changed: SpellInfoCorrections.cpp has no #include "SpellMgr.h"' }
    $text = $text.Replace($first, $first + "#include `"Config.h`"`n")
}
Set-Content $file $text.Replace($anchor, $anchor + $fix.Replace("`r`n", "`n")) -NoNewline
}
