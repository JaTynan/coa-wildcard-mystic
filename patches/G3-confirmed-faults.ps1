# Faults the test-server sweep confirmed that need code (26 Dec 2026; the rest is sql/enchants/497-confirmed-faults.sql):
# - Dusk Till Dawn (414494): at 5 stacks of its buff (414497) your Shadowburn uses the stacks up and puts your Corruption
#   (the highest rank you know, any version) on every enemy it hits. File 497 gives the stacks and the 5 targets.
# - Indomitable (84374): while Last Stand is on you, Tactical Mastery's Stagger defers 10% more of each hit (884374 holds
#   the number, which nothing read); half as much from players, like the rest of Stagger.
# - Dark Arrow (81279): an enemy that dies with its mark (9931034) raises a Summoned Skeleton for you, for 30 sec, as
#   Cursed Arrows does. The creature its own summon names was never in the database.
# - Viper Sting drains whole points of mana, so a small bonus (Accrual 2%, Focused 3%, on 1% of the target's mana) rounded
#   to nothing below about 5,000 mana. The fraction now carries over to the next tick.
# No setting. Run by the build from the workspace root, after G2. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: confirmed faults (Dusk Till Dawn, Indomitable, Dark Arrow, Viper Sting)"

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'

Edit-Core $cache @'
class spell_wcme_b43a_ebbing_tides : public SpellScript
'@ @'
// Wildcard: Dusk Till Dawn (Mystic Enchant 414494), its buff at 5 stacks.
class spell_wcme_dusk_till_dawn_spread : public AuraScript
{
    PrepareAuraScript(spell_wcme_dusk_till_dawn_spread);

    static uint32 KnownCorruption(Player const* player)
    {
        uint32 best = 0;
        uint32 bestLevel = 0;
        for (uint32 first : { 172, 1100172, 997103 })
            for (SpellInfo const* rank = sSpellMgr->GetSpellInfo(first); rank; rank = rank->GetNextRankSpell())
                if (player->HasSpell(rank->Id) && (!best || rank->SpellLevel > bestLevel))
                {
                    best = rank->Id;
                    bestLevel = rank->SpellLevel;
                }
        return best;
    }

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        return GetStackAmount() >= GetSpellInfo()->StackAmount;
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_FINISH)
        {
            Remove();
            return;
        }
        Player* player = GetTarget()->ToPlayer();
        Unit* victim = eventInfo.GetActionTarget();
        if (!player || !victim || !victim->IsAlive())
            return;
        if (uint32 const corruption = KnownCorruption(player))
            player->CastSpell(victim, corruption, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_dusk_till_dawn_spread::CheckProc);
        OnEffectProc += AuraEffectProcFn(spell_wcme_dusk_till_dawn_spread::HandleProc, EFFECT_1,
            SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

class spell_wcme_b43a_ebbing_tides : public SpellScript
'@ 'the end of the Dusk Till Dawn scripts'

Edit-Core $cache @'
    RegisterSpellScript(spell_wcme_b43a_dusk_till_dawn_buff);
'@ @'
    RegisterSpellScript(spell_wcme_b43a_dusk_till_dawn_buff);
    RegisterSpellScript(spell_wcme_dusk_till_dawn_spread);
'@ 'the Dusk Till Dawn registration'

Edit-Core $cache @'
static constexpr uint32 CursedArrowCoa = 1580605;
'@ @'
static constexpr uint32 CursedArrowCoa = 1580605;
static constexpr uint32 DarkArrowMark = 9931034; // Mystic Enchant Dark Arrow (81279)
'@ 'the Cursed Arrows ids'

Edit-Core $cache @'
    for (uint32 curse : { CursedArrow, CursedArrowCoa })
'@ @'
    for (uint32 curse : { CursedArrow, CursedArrowCoa, DarkArrowMark })
'@ 'the curses that raise a skeleton'

$mechanics = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'

Edit-Core $mechanics @'
        int32 const pct = attacker->GetCharmerOrOwnerPlayerOrPlayerItself() ? WcmeB30A::StaggerPct / 2 :
            WcmeB30A::StaggerPct;
'@ @'
        int32 pct = WcmeB30A::StaggerPct;
        if (player->HasAura(WcmeB30A::IndomitableEnchant) &&
            std::any_of(WcmeB30A::LastStand.begin(), WcmeB30A::LastStand.end(),
                [player](uint32 buff) { return player->HasAura(buff); }))
            if (SpellInfo const* more = sSpellMgr->GetSpellInfo(WcmeB30A::IndomitableStagger))
                pct += more->Effects[EFFECT_0].CalcValue();
        if (attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
            pct /= 2;
'@ 'the Stagger share'

Edit-Core $mechanics @'
static constexpr int32 StaggerPct = 30;
'@ @'
static constexpr int32 StaggerPct = 30;
static constexpr uint32 IndomitableEnchant = 84374;
static constexpr uint32 IndomitableStagger = 884374;
static constexpr std::array<uint32, 3> LastStand = { 12976, 1112976, 1362976 };
'@ 'the Stagger numbers'

Edit-Core $cache @'
        int32 extra = int32(fullDrain - baseDrain);
        if (power == POWER_MANA && extra > 0)
'@ @'
        _drainFraction += fullDrain - baseDrain;
        int32 extra = int32(_drainFraction);
        _drainFraction -= float(extra);
        if (power == POWER_MANA && extra > 0)
'@ 'the Viper Sting extra drain'

Edit-Core $cache @'
    PrepareAuraScript(spell_wcme_b62b_viper_sting);
'@ @'
    PrepareAuraScript(spell_wcme_b62b_viper_sting);

    float _drainFraction = 0.0f;
'@ 'the Viper Sting script'
