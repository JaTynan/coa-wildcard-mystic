# Night Elf signature racial: Ambush (docs/race-kits.md). Since 30 November (James) it builds while you are stealthed
# (Shadowmeld, Stealth, Prowl, Vanish): one stack every 0.8 sec, up to 20. Each stack makes your next ability deal or
# heal 5% more and cost 1% less, so 10 stacks (8 sec) is the old figure (50% more, 10% cheaper) and 20 stacks (16 sec)
# doubles it. Casting Shadowmeld gives 10 stacks at once. A Night Elf player who stands still out of combat for 15 sec
# slips into Shadowmeld by itself (without using its cooldown; not in battlegrounds or arenas), and stacks then build
# from nothing. Unused stacks fade 15 sec after stealth ends (balance-reviewer, 30 November). Stealthing in
# combat gives little unless you disengage. The buff is our spell 9990004 (sql/enchants/150-custom-spells.sql and the
# client patch, client-patch/custom_spells.py); its one charge is used up by the next ability that hits (spell_proc
# row in the same SQL file), whatever the stacks. The 20 sec Ambush Recharging debuff (9990059) is no longer applied.
# Run by the build from the workspace root, after 40-battlegrounds.ps1 and 54-racial-plainsrunning.ps1. Throws if an
# anchor is gone. Listed in CHANGES.md. Racials.Ambush = 0 turns it off.
$ErrorActionPreference = 'Stop'

# ---- Per-player state, on the player (map updates run on several threads, so no shared table)
Write-Host "Patch: Ambush state on Player"
& {
$file = 'core/src/server/game/Entities/Player/Player.h'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "public:`n    explicit Player(WorldSession* session);`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw 'Core changed: the Player constructor in Player.h was not found' }
$add = "    bool WcmeAmbushStealthed = false;`n    bool WcmeAmbushAutoMeld = false;`n    uint32 WcmeAmbushStackTimer = 0;`n    uint32 WcmeAmbushStillMs = 0;`n    float WcmeAmbushX = 0.0f, WcmeAmbushY = 0.0f, WcmeAmbushZ = 0.0f;`n"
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
class wcme_ambush : public PlayerScript
{
public:
    wcme_ambush() : PlayerScript("wcme_ambush", {PLAYERHOOK_ON_UPDATE}) { }

    static constexpr uint32 Ready = 9990004;      // 20 stacks; one charge, used by the next ability
    static constexpr uint32 Recharging = 9990059; // no longer applied; cleared when the racial is off
    static constexpr uint32 Shadowmeld = 58984;
    static constexpr uint8 MaxStacks = 20;
    static constexpr uint8 MeldStacks = 10;        // Shadowmeld: half at once
    static constexpr uint32 StackMs = 800;
    static constexpr uint32 StillMs = 15000;       // standing still out of combat before the automatic Shadowmeld
    static constexpr uint32 FadeMs = 15000;        // after stealth ends, unused stacks fade

    static void AddStacks(Player* player, uint8 count)
    {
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
        if (want >= MaxStacks)
            WcmeFx::Play(player, 0, 6346); // the wisp's "yes", at full strength; the buff wears the starlight hands
    }

    // The automatic Shadowmeld, for players (bots stand still often and have their own stealth logic).
    static void UpdateStill(Player* player, uint32 diff, bool stealthed)
    {
        float const x = player->GetPositionX(), y = player->GetPositionY(), z = player->GetPositionZ();
        bool const moved = std::fabs(x - player->WcmeAmbushX) > 0.05f || std::fabs(y - player->WcmeAmbushY) > 0.05f ||
            std::fabs(z - player->WcmeAmbushZ) > 0.05f;
        player->WcmeAmbushX = x; player->WcmeAmbushY = y; player->WcmeAmbushZ = z;
        // Not in battlegrounds or arenas: stealth would drop a carried flag and hide a node defender for free.
        if (moved || stealthed || !player->IsAlive() || player->IsInCombat() || player->IsMounted() ||
            player->GetVehicle() || player->IsInFlight() || player->IsNonMeleeSpellCast(false) ||
            player->GetSession()->IsBot() || player->GetMap()->IsBattlegroundOrArena())
        {
            player->WcmeAmbushStillMs = 0;
            return;
        }
        player->WcmeAmbushStillMs += diff;
        if (player->WcmeAmbushStillMs < StillMs)
            return;
        player->WcmeAmbushStillMs = 0;
        if (player->AddAura(Shadowmeld, player))
            player->WcmeAmbushAutoMeld = true;
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        if (player->getRace() != RACE_NIGHTELF)
            return;
        if (!sConfigMgr->GetOption<bool>("Racials.Ambush", true))
        {
            for (uint32 spell : {Ready, Recharging})
                if (player->HasAura(spell))
                    player->RemoveAurasDueToSpell(spell);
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
            // Leaving stealth: what was built fades 15 sec later if no ability uses it, so it can't be carried
            // from fight to fight (and start-room stacks go at the arena gates with the other short buffs).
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
            if (!player->WcmeAmbushAutoMeld && player->HasAura(Shadowmeld))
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

'@
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_ambush();`n")
Set-Content $file $text -NoNewline
}
