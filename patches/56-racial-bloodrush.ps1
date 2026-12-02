# Orc signature racial: Bloodrush (docs/race-kits.md). Relentless but reckless. For each enemy in combat with you, +2%
# damage, up to 5 enemies, gone out of combat. Each killing blow adds a stack of Rush, up to 5, and each stack lasts its
# own 15 sec in or out of combat (James, 2 December: each kill tracked separately, so holding 5 needs a kill every 3 sec;
# at 5, a kill renews the oldest stack): per stack +10% movement speed on foot (on top of Sprint and the like)
# and +2% haste, and 1% more damage taken (2% until 30 November). The buffs are our spells 9990002 (stacks = enemies), 9990003 (Rush, stacks =
# kills) and hidden 9990056 (Rush's damage taken, kept at Rush's stacks). Blood Fury also adds one stack of Rush, timed like
# a kill's (James, 2 December; from 20 November to 2 December it also paused Rush), and while Blood Fury lasts Bloodrush
# stays on out of combat, at the most enemies it counted and at least one. The hold is Blood Fury's
# first 10 sec (Wildcard characters' copy lasts 10 sec; some class copies last 15) (James, 30 November:
# "so it can be used to keep moving between long pulls as well as just for burst"): sql/enchants/150-custom-spells.sql and the client patch
# (client-patch/custom_spells.py). Run by the build from the workspace root, after 40-battlegrounds.ps1, whose script
# loader this registers in. Throws if an anchor is gone. Listed in CHANGES.md. Racials.Bloodrush = 0 turns it off.
$ErrorActionPreference = 'Stop'

Write-Host "Patch: Blood Fury state on Player"
& {
$file = 'core/src/server/game/Entities/Player/Player.h'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$anchor = "public:`n    explicit Player(WorldSession* session);`n"
if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw 'Core changed: the Player constructor in Player.h was not found' }
Set-Content $file $text.Replace($anchor, $anchor + "    uint32 WcmeBloodFurySpell = 0; // the Blood Fury last cast, while it may still be on (patch 56)`n    uint32 WcmeBloodFuryMs = 0;    // what is left of its 10 sec hold`n    std::array<uint32, 5> WcmeRushMs{}; // what is left of each Rush stack, 0 = none (patch 56)`n") -NoNewline
}

Write-Host "Patch: Bloodrush for Orcs (Racials.Bloodrush)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$include = "#include `"PlayerScript.h`"`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
foreach ($anchor in @($include, $register, $loader)) {
    if (-not $text.Contains($anchor)) { throw "Core changed (or 40-battlegrounds.ps1 did not run): AscensionAdventurerCache.cpp has no: $($anchor.Split("`n")[0])" }
}
$class = @'
// Wildcard: Orc Bloodrush (docs/race-kits.md).
class wcme_bloodrush : public PlayerScript
{
public:
    wcme_bloodrush() : PlayerScript("wcme_bloodrush", {PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_CREATURE_KILL, PLAYERHOOK_ON_PVP_KILL,
        PLAYERHOOK_ON_SPELL_CAST}) { }

    static constexpr uint32 Stacks = 9990002;
    static constexpr uint32 Rush = 9990003;      // per stack: +10% speed on foot, +2% haste
    static constexpr uint32 Reckless = 9990056;  // per stack: 1% more damage taken (hidden, follows Rush)
    static constexpr uint8 MaxRush = 5;
    static constexpr int32 RushTime = 15000;

    static bool Applies(Player* player)
    {
        return player->getRace() == RACE_ORC && sConfigMgr->GetOption<bool>("Racials.Bloodrush", true);
    }

    static uint8 Enemies(Player* player)
    {
        uint32 enemies = 0;
        auto count = [&](auto const& refs)
        {
            for (auto const& [guid, ref] : refs)
                // Not friendly, rather than hostile: a neutral (yellow) mob you are fighting is still an enemy.
                if (Unit* other = ref->GetOther(player); other && other->IsAlive() && !player->IsFriendlyTo(other))
                    ++enemies;
        };
        count(player->GetCombatManager().GetPvECombatRefs());
        count(player->GetCombatManager().GetPvPCombatRefs());
        return uint8(std::min<uint32>(enemies, 5));
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        if (player->getRace() != RACE_ORC)
            return;
        player->WcmeBloodFuryMs = player->WcmeBloodFuryMs > diff ? player->WcmeBloodFuryMs - diff : 0;
        bool const applies = Applies(player); // one setting read per update
        if (!applies)
            for (uint32 spell : {Rush, Reckless})
                if (player->HasAura(spell))
                    player->RemoveAurasDueToSpell(spell);
        RunDown(player, diff);
        FollowRush(player);
        uint8 enemies = (applies && player->IsAlive() && player->IsInCombat()) ? Enemies(player) : 0;
        Aura* aura = player->GetAura(Stacks);
        // Blood Fury keeps Bloodrush on: never fewer stacks than it had, and at least one.
        if (applies && player->IsAlive() && BloodFury(player))
            enemies = std::max<uint8>({ enemies, uint8(aura ? aura->GetStackAmount() : 0), uint8(1) });
        if (!enemies)
        {
            if (aura)
                player->RemoveAura(aura);
            return;
        }
        if (!aura)
            aura = player->AddAura(Stacks, player);
        if (aura && aura->GetStackAmount() != enemies)
            aura->SetStackAmount(enemies);
    }

    // Every player copy of Blood Fury CoA keeps.
    static bool IsBloodFury(uint32 id)
    {
        switch (id)
        {
            case 20572: case 33697: case 33702: case 760344: case 814283: case 814284: case 814285: case 1120572:
            case 1133697: case 1133702:
                return true;
            default:
                return false;
        }
    }

    // Is the Blood Fury this player last cast still on them, within its first 10 sec? One aura lookup, only after a
    // cast. Some copies last 15 sec; the hold is 10 sec for all (the length balance-reviewer assessed).
    static constexpr uint32 HoldMs = 10000;
    static bool BloodFury(Player* player)
    {
        if (player->WcmeBloodFurySpell && (!player->WcmeBloodFuryMs || !player->HasAura(player->WcmeBloodFurySpell)))
            player->WcmeBloodFurySpell = 0;
        return player->WcmeBloodFurySpell != 0;
    }

    // Blood Fury adds one stack of Rush, as a kill does.
    void OnPlayerSpellCast(Player* player, Spell* spell, bool /*skipCheck*/) override
    {
        if (!spell || spell->IsTriggered())
            return;
        if (IsBloodFury(spell->GetSpellInfo()->Id))
        {
            player->WcmeBloodFurySpell = spell->GetSpellInfo()->Id;
            player->WcmeBloodFuryMs = HoldMs;
            Kill(player);
        }
    }

    void OnPlayerCreatureKill(Player* killer, Creature* /*killed*/) override { Kill(killer); }
    void OnPlayerPVPKill(Player* killer, Player* killed) override
    {
        if (killer != killed)
            Kill(killer);
    }

private:
    // One more stack of Rush with its own 15 sec; at 5 stacks the oldest is renewed instead.
    static void Kill(Player* killer)
    {
        if (!killer || !Applies(killer) || !killer->IsAlive())
            return;
        auto& timers = killer->WcmeRushMs;
        if (!killer->HasAura(Rush))
            timers.fill(0); // something removed Rush: start counting again
        else if (Aura const* saved = killer->GetAura(Rush); !Count(timers))
            // Rush came back from a relog without its timers: give each saved stack what the buff has left.
            std::fill_n(timers.begin(), std::min<uint8>(saved->GetStackAmount(), MaxRush), uint32(std::max(saved->GetDuration(), 1)));
        uint8 const had = Count(timers);
        *std::min_element(timers.begin(), timers.end()) = uint32(RushTime); // an empty slot, or the oldest stack
        if (!Show(killer))
            return;
        if (!had)
            WcmeFx::Play(killer, 4010); // Death Wish's red flash; the Rush buff then wears its looping red hands
        else if (had < MaxRush && Count(timers) >= MaxRush)
            WcmeFx::Play(killer, 9990102, 306097); // full Rush: Bloodlust's head burst (silent copy), the modern war shout
        FollowRush(killer);
    }

    static uint8 Count(std::array<uint32, 5> const& timers)
    {
        return uint8(std::count_if(timers.begin(), timers.end(), [](uint32 ms) { return ms != 0; }));
    }

    // Each stack runs down on its own; Rush shows the count, and its timer shows when the last stack ends.
    static void RunDown(Player* player, uint32 diff)
    {
        auto& timers = player->WcmeRushMs;
        uint8 const had = Count(timers);
        if (!had)
            return;
        if (!player->HasAura(Rush) || !player->IsAlive())
        {
            timers.fill(0); // removed (death, a dispel, the setting turned off)
            return;
        }
        for (uint32& ms : timers)
            ms = ms > diff ? ms - diff : 0;
        if (Count(timers) != had)
            Show(player);
    }

    // Puts Rush at the number of live stacks, lasting until the last one ends; removes it at none.
    static bool Show(Player* player)
    {
        auto const& timers = player->WcmeRushMs;
        uint8 const stacks = Count(timers);
        Aura* aura = player->GetAura(Rush);
        if (!stacks)
        {
            if (aura)
                player->RemoveAura(aura);
            return false;
        }
        if (!aura && !(aura = player->AddAura(Rush, player)))
            return false;
        if (aura->GetStackAmount() != stacks)
            aura->SetStackAmount(stacks);
        int32 const last = int32(*std::max_element(timers.begin(), timers.end()));
        aura->SetMaxDuration(std::max(last, aura->GetMaxDuration()));
        aura->SetDuration(last);
        return true;
    }

    // The damage taken rides on its own hidden aura (a harmful effect would make Rush show as a debuff), kept at Rush's
    // stacks and gone with it; put back if something removed it.
    static void FollowRush(Player* player)
    {
        Aura const* rush = player->GetAura(Rush);
        uint8 const stacks = (rush && player->IsAlive()) ? rush->GetStackAmount() : 0;
        Aura* reckless = player->GetAura(Reckless);
        if (!stacks)
        {
            if (reckless)
                player->RemoveAura(reckless);
            return;
        }
        if (!reckless)
            reckless = player->AddAura(Reckless, player);
        if (reckless && reckless->GetStackAmount() != stacks)
            reckless->SetStackAmount(stacks);
    }
};

'@
$text = $text.Replace($include, $include + "#include `"Spell.h`"`n#include `"SpellInfo.h`"`n")
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_bloodrush();`n")
Set-Content $file $text -NoNewline
}
