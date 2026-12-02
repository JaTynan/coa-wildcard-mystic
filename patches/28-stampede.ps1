# Stampede works (James, 2 Dec 2026: pet abilities work as their tooltips say, for every pet kind; pet audit of 2 Dec,
# fix group 6). The Wildcard ability (290060) summons its herd handler (290063, creature 841091), but the core's table of
# summoned effects listed that pair as a still anchor, so the handler stood where it was summoned and did nothing: its
# ticker (290064) and the herd's damage (290065, which marks enemies with 290068 and slows them with 290070) were never
# cast. Three changes:
# 1. The handler gets the same row as the Reborn twin (1180063): it runs 30 yards forward over its life and every
#    0.2 sec casts the herd's damage around itself. Companion SQL sql/enchants/198-stampede.sql binds the ticker to the
#    core's ticker script, as the core does for 1180064.
# 2. The mark is a "damage taken from caster" aura, and the core counts it only for the caster's own spells. The mark
#    of 290060 is meant for the caster's pet only, and the Reborn mark (1180068) for the caster and the pet. Only these
#    two marks change: every other aura of that kind keeps the core's rule. The pet's auto attacks count too.
# 3. The herd deals 50% more damage while the caster's pet has Bestial Wrath (19574, or CoA's 1119574 and 1219574).
# 4. Each enemy takes at most 8 hits from one herd (James, 2 Dec: "Stampede capped at 8"). Companion SQL binds
#    spell_wcme_stampede_hit_cap to 290065 and 1180065.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Stampede's herd runs and hits (at most 8 times per enemy), its mark counts for the pet, and Bestial Wrath adds 50%"

# 1. The handler's row in the table of summoned effects.
Edit-Core 'core/src/server/coa/AscensionSummonedEffects.h' "    Still(290063, 841091),`n" `
    "    Ranked(290063, 841091, Behaviour::Tick, 290064, 290065, 0, Motion::Forward, 30.0f), // Wildcard: patch 28`n" `
    'the Stampede handler row (290063, 841091)'

# 2. Who Stampede's mark counts for.
$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
$taken = "uint32 Unit::SpellDamageBonusTaken(Unit* caster, SpellInfo const* spellProto, uint32 pdamage, DamageEffectType damagetype, uint32 stack)`n"
Edit-Core $unit $taken (@'
// Wildcard (patch 28): who Stampede's mark counts for. 290068 (Wildcard Stampede): the caster's pet only. 1180068
// (Reborn Stampede): the caster and the caster's pet. Every other "damage taken from caster" aura keeps the core's rule.
static bool WildcardIsStampedeMark(AuraEffect const* aurEff)
{
    return aurEff->GetId() == 290068 || aurEff->GetId() == 1180068;
}

static bool WildcardStampedeMarkCounts(AuraEffect const* aurEff, Unit const* attacker)
{
    if (!attacker)
        return false;
    if (attacker->IsPet() && attacker->GetOwnerGUID() == aurEff->GetCasterGUID())
        return true;
    // An enslaved or charmed creature counts as the pet too (as in patch 23), never a vehicle.
    if (attacker->IsCreature() && !attacker->IsVehicle() && attacker->GetCharmerGUID() == aurEff->GetCasterGUID())
        return true;
    return aurEff->GetId() == 1180068 && attacker->GetGUID() == aurEff->GetCasterGUID();
}


'@ + $taken) 'the start of Unit::SpellDamageBonusTaken'

Edit-Core $unit "            if (aurEff->GetCasterGUID() == caster->GetGUID() && aurEff->IsAffectedOnSpell(spellProto))`n" @'
            if (WildcardIsStampedeMark(aurEff)) // Wildcard: patch 28
                return WildcardStampedeMarkCounts(aurEff, caster) && aurEff->IsAffectedOnSpell(spellProto);
            if (aurEff->GetCasterGUID() == caster->GetGUID() && aurEff->IsAffectedOnSpell(spellProto))

'@ 'the damage-from-caster check in Unit::SpellDamageBonusTaken'

Edit-Core $unit "            return attacker->GetGUID() == aurEff->GetCasterGUID() && aurEff->IsAffectedOnSpell(spellProto);`n" @'
            if (WildcardIsStampedeMark(aurEff)) // Wildcard: patch 28
                return WildcardStampedeMarkCounts(aurEff, attacker) && aurEff->IsAffectedOnSpell(spellProto);
            return attacker->GetGUID() == aurEff->GetCasterGUID() && aurEff->IsAffectedOnSpell(spellProto);

'@ 'the damage-from-caster check in Unit::MeleeDamageBonusTaken'

$special = "    // .. taken pct (special attacks)`n    if (spellProto)`n"
Edit-Core $unit $special (@'
    // Wildcard (patch 28): Stampede's mark also counts for auto attacks; the core's rule is for spells only.
    if (!spellProto)
        TakenTotalMod *= GetTotalAuraMultiplier(SPELL_AURA_MOD_DAMAGE_FROM_CASTER, [attacker, damageSchoolMask](AuraEffect const* aurEff)
        {
            return WildcardIsStampedeMark(aurEff) && WildcardStampedeMarkCounts(aurEff, attacker) &&
                (aurEff->GetMiscValue() & damageSchoolMask);
        });


'@ + $special) 'the special-attack damage taken block in Unit::MeleeDamageBonusTaken'

# 3. Bestial Wrath on the pet: the herd hits 50% harder.
Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Stampede (290060, Reborn 1180060; patch 28): the herd's hits (290065, 1180065) deal 50% more damage while the
// caster's pet (any kind) has Bestial Wrath (19574, or CoA's 1119574 and 1219574).
class wcme_stampede_bestial_wrath : public UnitScript
{
public:
    wcme_stampede_bestial_wrath() : UnitScript("wcme_stampede_bestial_wrath", true, { UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN }) { }

    void ModifySpellDamageTaken(Unit* /*target*/, Unit* attacker, int32& damage, SpellInfo const* spellInfo) override
    {
        if (!spellInfo || (spellInfo->Id != 290065 && spellInfo->Id != 1180065) || !attacker || damage <= 0)
            return;
        Player* player = attacker->ToPlayer();
        Unit* pet = player ? player->GetPet() : nullptr;
        if (!pet && player) // an enslaved or charmed creature counts as the pet too (as in patch 23), never a vehicle
            if (Unit* charm = player->GetCharm(); charm && charm->IsCreature() && !charm->IsVehicle() &&
                charm->GetCharmerGUID() == player->GetGUID())
                pet = charm;
        if (pet && (pet->HasAura(19574) || pet->HasAura(1119574) || pet->HasAura(1219574)))
            damage += damage / 2;
    }
};

// Stampede hit cap (James, 2 Dec 2026: "Stampede capped at 8"; balance review of the pet audit): the herd casts its
// hit (290065, Reborn 1180065) every 0.2 sec for 8 sec, so a large creature, a target against a wall or one running
// with the herd could take all 40 hits. Each enemy now takes at most 8 hits from one herd. The herd creature casts the
// hit, so its GUID marks one cast of Stampede. Map threads can run two herds at once, hence the lock.
class spell_wcme_stampede_hit_cap : public SpellScript
{
    PrepareSpellScript(spell_wcme_stampede_hit_cap);

    static constexpr uint8 HIT_CAP = 8;
    static constexpr uint32 FORGET_MS = 30000; // a herd lives 8 sec
    static constexpr uint32 STALE_MS = 10000;  // counts older than this belong to a herd that has gone

    struct Herd
    {
        uint32 seen = 0;
        std::unordered_map<ObjectGuid, uint8> hits;
    };

    static std::mutex& Lock() { static std::mutex lock; return lock; }
    static std::unordered_map<ObjectGuid, Herd>& Herds() { static std::unordered_map<ObjectGuid, Herd> herds; return herds; }

    void Filter(std::list<WorldObject*>& targets)
    {
        Unit* herd = GetCaster();
        if (!herd)
            return;
        std::lock_guard<std::mutex> guard(Lock());
        auto found = Herds().find(herd->GetGUID());
        if (found == Herds().end() || uint32(GameTime::GetGameTimeMS().count()) - found->second.seen > STALE_MS)
            return; // no hits yet, or an old herd whose GUID came round again
        auto const& hits = found->second.hits;
        targets.remove_if([&hits](WorldObject* target)
        {
            auto hit = hits.find(target->GetGUID());
            return hit != hits.end() && hit->second >= HIT_CAP;
        });
    }

    void Count(SpellEffIndex /*effIndex*/)
    {
        Unit* herd = GetCaster();
        Unit* target = GetHitUnit();
        if (!herd || !target)
            return;
        uint32 const now = uint32(GameTime::GetGameTimeMS().count());
        std::lock_guard<std::mutex> guard(Lock());
        auto& herds = Herds();
        if (herds.size() > 32)
            for (auto it = herds.begin(); it != herds.end();)
                it = (now - it->second.seen > FORGET_MS) ? herds.erase(it) : std::next(it);
        Herd& entry = herds[herd->GetGUID()];
        if (now - entry.seen > STALE_MS)
            entry.hits.clear(); // a new herd with an old herd's GUID
        entry.seen = now;
        uint8& count = entry.hits[target->GetGUID()];
        if (count < HIT_CAP)
            ++count;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_wcme_stampede_hit_cap::Filter, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget += SpellEffectFn(spell_wcme_stampede_hit_cap::Count, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_stampede_bestial_wrath(); // patch 28
    RegisterSpellScript(spell_wcme_stampede_hit_cap); // patch 28

'@ 'the start of AddSC_WcmeEnchantScripts'

# 4. The hit cap needs std::mutex.
Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' "#include <map>`n" "#include <map>`n#include <mutex>`n" 'the <map> include in WcmeEnchantScripts.cpp'
