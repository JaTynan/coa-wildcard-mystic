# Two new Arcane tank Mystic Enchants beside Aegis Overdrive, which stays as it is (James, 12 Dec 2026: split its
# idea into a Retaliation-style cooldown and a passive; the passive triggers on shields only, leaving dodge, parry
# and block to other builds). Spells and cards: client-patch/custom_spells.py and custom_cards.py; spell_proc,
# wcme_enchant_teach: sql/enchants/316-arcane-shield-enchants.sql.
# - Missile Battery (Epic, 9990076): teaches Missile Battery (9990077, 2 min cooldown, 30 sec, 20 charges). Each enemy
#   hit on you while it is up fires one Arcane Missile (9990078) back at the attacker, once a second per attacker.
# - Overcharged Ward (Epic, 9990079): each 1000 damage your absorb shields soak sets off Ward Detonation (9990080,
#   Arcane damage around you), at most once every 2 sec.
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Missile Battery and Overcharged Ward Mystic Enchants"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'

$anchor = @'
// Virulent Harvest (custom card 9990006, spell 9990069): each tick of the holder's damage over time effects first gains
'@
$replacement = @'
// Wildcard (patch D0): Missile Battery (custom card, spell 9990076, teaches 9990077): while the 9990077 buff is up,
// each enemy hit on you (melee, ranged or spell; absorbed and blocked hits too, not damage over time ticks) fires one
// Arcane Missile (9990078) back at that attacker, at most once a second per attacker. Each missile uses one of the
// buff's 20 charges (spell_proc, sql/enchants/316-arcane-shield-enchants.sql).
class spell_wcme_missile_battery : public AuraScript
{
    PrepareAuraScript(spell_wcme_missile_battery);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* owner = GetTarget();
        Unit* attacker = eventInfo.GetActor();
        if (!attacker || attacker == owner || !attacker->IsAlive() || !owner->IsValidAttackTarget(attacker))
            return false;
        auto ready = _nextMissile.find(attacker->GetGUID());
        return ready == _nextMissile.end() || GameTime::Now() >= ready->second;
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* attacker = eventInfo.GetActor();
        _nextMissile[attacker->GetGUID()] = GameTime::Now() + 1s;
        GetTarget()->CastSpell(attacker, 9990078, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_missile_battery::CheckProc);
        OnProc += AuraProcFn(spell_wcme_missile_battery::HandleProc);
    }

    std::unordered_map<ObjectGuid, TimePoint> _nextMissile;
};

// Wildcard (patch D0): Overcharged Ward (custom card, spell 9990079): damage that any absorb shield on you soaks up
// (Mana Shield, Mana-forged Barrier, Power Word: Shield and the rest) charges the ward; each 1000 absorbed sets off Ward
// Detonation (9990080, Arcane damage to enemies around you), at most once every 2 sec. At most 2000 is kept toward
// the next one, so a single huge hit gives one detonation, not a burst of them.
class spell_wcme_overcharged_ward : public AuraScript
{
    PrepareAuraScript(spell_wcme_overcharged_ward);

    static constexpr uint32 ABSORBED_PER_DETONATION = 1000;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damage = eventInfo.GetDamageInfo();
        return damage && damage->GetAbsorb() > 0;
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        _absorbed = std::min(_absorbed + eventInfo.GetDamageInfo()->GetAbsorb(), 2 * ABSORBED_PER_DETONATION);
        if (_absorbed < ABSORBED_PER_DETONATION || GameTime::Now() < _nextDetonation)
            return;
        _absorbed -= ABSORBED_PER_DETONATION;
        _nextDetonation = GameTime::Now() + 2s;
        GetTarget()->CastSpell(GetTarget(), 9990080, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_overcharged_ward::CheckProc);
        OnProc += AuraProcFn(spell_wcme_overcharged_ward::HandleProc);
    }

    uint32 _absorbed = 0;
    TimePoint _nextDetonation;
};

// Virulent Harvest (custom card 9990006, spell 9990069): each tick of the holder's damage over time effects first gains
'@
Edit-Core $file $anchor $replacement 'the Virulent Harvest comment'

Edit-Core $file "    RegisterSpellScript(spell_wcme_aegis_overdrive);`n" "    RegisterSpellScript(spell_wcme_aegis_overdrive);`n    RegisterSpellScript(spell_wcme_missile_battery);`n    RegisterSpellScript(spell_wcme_overcharged_ward);`n" 'the Aegis Overdrive script registration'
