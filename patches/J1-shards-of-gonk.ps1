# Shards of Gonk (the ability Loa's Assault, 277550, and the Mystic Enchant Zandalari Windreaver) are visible. Their
# "gonk visual" (902156) is a missile that needs a unit to fly to, but the scripts aimed it at a spot, so the cast failed
# and nobody saw where a shard lay. Each shard now has an invisible marker creature: the missile flies to it, and it
# wears the client's shard visual (902160) for 15 sec or until you pick the shard up. Both scripts share one list class,
# held by the aura (Zandalari Windreaver kept its shards in a map shared by all map threads, and gave the 10 rage twice,
# because the speed spell 902159 already gives it). Critical throws of Loa's Assault trigger the talent Piercing Shots,
# as its text says. No setting. Run by the build from the workspace root, after J0. Throws if an anchor is gone. Listed
# in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Shards of Gonk are visible"
$scripts = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $scripts @'
struct WcmeGonkShard { uint32 map; Position spot; TimePoint until; };
std::unordered_map<ObjectGuid, std::vector<WcmeGonkShard>> WcmeGonkShards; // Shards of Gonk waiting to be picked up
'@ @'
struct WcmeGonkShard { uint32 map; Position spot; TimePoint until; ObjectGuid marker; };

// The Shards of Gonk an owner can walk over: each lies 4 to 7 yards from them, for 15 sec.
class WcmeGonkShardList
{
public:
    void Drop(Unit* owner)
    {
        Position spot = owner->GetPosition();
        owner->MovePositionToFirstCollision(spot, frand(4.0f, 7.0f), frand(0.0f, 2.0f * float(M_PI)));
        ObjectGuid marker;
        if (Creature* shard = owner->SummonCreature(MARKER, spot, TEMPSUMMON_TIMED_DESPAWN, 15000))
        {
            marker = shard->GetGUID();
            owner->CastSpell(shard, MISSILE, true);
            if (Aura* visual = shard->AddAura(LYING, shard))
            {
                visual->SetMaxDuration(15000);
                visual->SetDuration(15000);
            }
        }
        _shards.push_back({ owner->GetMapId(), spot, GameTime::Now() + 15s, marker });
    }

    // How many shards the owner stands on now; they are gone from the ground.
    uint8 PickUp(Unit* owner)
    {
        TimePoint const now = GameTime::Now();
        uint8 reached = 0;
        std::erase_if(_shards, [&](WcmeGonkShard const& shard)
        {
            if (now >= shard.until || shard.map != owner->GetMapId())
                return true;
            if (!owner->IsAlive() || owner->GetExactDist2d(&shard.spot) > 2.0f)
                return false;
            RemoveMarker(owner, shard);
            ++reached;
            return true;
        });
        return reached;
    }

    void Clear(Unit* owner)
    {
        for (WcmeGonkShard const& shard : _shards)
            RemoveMarker(owner, shard);
        _shards.clear();
    }

private:
    static constexpr uint32 MARKER = 15384;    // an invisible trigger creature
    static constexpr uint32 MISSILE = 902156;
    static constexpr uint32 LYING = 902160;

    static void RemoveMarker(Unit* owner, WcmeGonkShard const& shard)
    {
        if (Creature* marker = ObjectAccessor::GetCreature(*owner, shard.marker))
            marker->DespawnOrUnsummon();
    }

    std::vector<WcmeGonkShard> _shards;
};
'@ 'the Shards of Gonk list'

# Zandalari Windreaver
Edit-Core $scripts @'
    static constexpr uint32 GONK_SPEED = 902159;
    static constexpr uint32 GONK_VISUAL = 902156;

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 250;
    }

    void Sync(bool active)
'@ @'
    static constexpr uint32 GONK_SPEED = 902159;

    WcmeGonkShardList _shards;

    void CalcPeriod(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 250;
    }

    void Sync(bool active)
'@ 'the constants of Zandalari Windreaver'
Edit-Core $scripts '            WcmeGonkShards.erase(owner->GetGUID());' '            _shards.Clear(owner);' `
    'the end of Zandalari Windreaver'
Edit-Core $scripts @'
        auto shards = WcmeGonkShards.find(owner->GetGUID());
        if (shards == WcmeGonkShards.end())
            return;
        TimePoint const now = GameTime::Now();
        auto& list = shards->second;
        for (auto shard = list.begin(); shard != list.end();)
        {
            if (now >= shard->until || shard->map != owner->GetMapId())
            {
                shard = list.erase(shard);
                continue;
            }
            if (!owner->IsAlive() || owner->GetExactDist2d(&shard->spot) > 2.0f)
            {
                ++shard;
                continue;
            }
            shard = list.erase(shard);
            owner->EnergizeBySpell(owner, GONK_SPEED, 100, POWER_RAGE);
'@ @'
        for (uint8 reached = _shards.PickUp(owner); reached; --reached)
        {
'@ 'the pickup of Zandalari Windreaver'
Edit-Core $scripts @'
        if (list.empty())
            WcmeGonkShards.erase(shards);
    }
'@ @'
    }
'@ 'the end of the pickup of Zandalari Windreaver'
Edit-Core $scripts @'
        PreventDefaultAction();
        Unit* owner = GetTarget();
        float const angle = frand(0.0f, 2.0f * float(M_PI));
        float const distance = frand(4.0f, 7.0f);
        Position spot = owner->GetPosition();
        owner->MovePositionToFirstCollision(spot, distance, angle);
        WcmeGonkShards[owner->GetGUID()].push_back({ owner->GetMapId(), spot, GameTime::Now() + 15s });
        if (SpellInfo const* visual = sSpellMgr->GetSpellInfo(GONK_VISUAL))
        {
            SpellCastTargets targets;
            targets.SetDst(spot);
            owner->CastSpell(targets, visual, nullptr, TRIGGERED_FULL_MASK);
        }
'@ @'
        PreventDefaultAction();
        _shards.Drop(GetTarget());
'@ 'the drop of Zandalari Windreaver'

# Loa's Assault
Edit-Core $scripts @'
    static constexpr uint32 GONK_VISUAL = 902156;
    static constexpr uint32 ECHO = 277553;
'@ @'
    static constexpr uint32 OFF_HAND = 277552;
    static constexpr uint32 ECHO = 277553;
    static constexpr uint32 PIERCING_SHOTS = 63468;
'@ "the constants of Loa's Assault"
Edit-Core $scripts '    std::vector<WcmeGonkShard> _shards;

    void CalcPeriod' '    WcmeGonkShardList _shards;
    TimePoint _dropped;

    void CalcPeriod' "the shards of Loa's Assault"
Edit-Core $scripts '        GetTarget()->RemoveAurasDueToSpell(FREE_SLAM);' @'
        _shards.Clear(GetTarget());
        GetTarget()->RemoveAurasDueToSpell(FREE_SLAM);
'@ "the end of Loa's Assault"
Edit-Core $scripts @'
        TimePoint const now = GameTime::Now();
        uint8 reached = 0;
        std::erase_if(_shards, [&](WcmeGonkShard const& shard)
        {
            if (now >= shard.until || shard.map != owner->GetMapId())
                return true;
            if (!owner->IsAlive() || owner->GetExactDist2d(&shard.spot) > 2.0f)
                return false;
            ++reached;
            return true;
        });
        for (; reached; --reached)
'@ @'
        for (uint8 reached = _shards.PickUp(owner); reached; --reached)
'@ "the pickup of Loa's Assault"
Edit-Core $scripts @'
        PreventDefaultAction();
        Unit* owner = GetTarget();
        Position spot = owner->GetPosition();
        owner->MovePositionToFirstCollision(spot, frand(4.0f, 7.0f), frand(0.0f, 2.0f * float(M_PI)));
        _shards.push_back({ owner->GetMapId(), spot, GameTime::Now() + 15s });
        if (SpellInfo const* visual = sSpellMgr->GetSpellInfo(GONK_VISUAL))
        {
            SpellCastTargets targets;
            targets.SetDst(spot);
            owner->CastSpell(targets, visual, nullptr, TRIGGERED_FULL_MASK);
        }
'@ @'
        PreventDefaultAction();
        PiercingShots(GetTarget(), eventInfo);
        // One shard for each use: both throws land at the same moment, and either of them can miss.
        if (TimePoint const now = GameTime::Now(); now != _dropped)
        {
            _dropped = now;
            _shards.Drop(GetTarget());
        }
'@ "the drop of Loa's Assault"
Edit-Core $scripts @'
        return eventInfo.GetSpellInfo() && eventInfo.GetSpellInfo()->Id == LOAS_ASSAULT && WcmeDealtDamage(eventInfo);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
'@ @'
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && (spell->Id == LOAS_ASSAULT || spell->Id == OFF_HAND) && WcmeDealtDamage(eventInfo);
    }

    // The text says both throws can trigger Piercing Shots, which itself only looks at Hunter spells.
    static void PiercingShots(Unit* owner, ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        SpellInfo const* bleed = sSpellMgr->GetSpellInfo(PIERCING_SHOTS);
        if (!target || !(eventInfo.GetHitMask() & PROC_HIT_CRITICAL) || !bleed || bleed->GetMaxTicks() <= 0)
            return;
        for (AuraEffect const* talent : owner->GetAuraEffectsByType(SPELL_AURA_PROC_TRIGGER_SPELL))
            if (talent->GetSpellInfo()->SpellFamilyName == SPELLFAMILY_HUNTER &&
                WcmeNamed(talent->GetSpellInfo(), "Piercing Shots"))
            {
                // Both throws land at once, so this adds to a running bleed itself: of two delayed casts at the same
                // moment (CastDelayedSpellWithPeriodicAmount) only the last one stays.
                int32 const damage = int32(eventInfo.GetDamageInfo()->GetDamage());
                int32 amount = CalculatePct(damage, talent->GetAmount()) / int32(bleed->GetMaxTicks());
                AuraEffect const* running = target->GetAuraEffect(PIERCING_SHOTS, EFFECT_0, owner->GetGUID());
                if (int32 const ticks = running ? running->GetTotalTicks() : 0)
                {
                    int32 const left = std::max<int32>(ticks - int32(running->GetTickNumber()), 0);
                    amount += running->GetOldAmount() * left / ticks;
                }
                owner->CastCustomSpell(PIERCING_SHOTS, SPELLVALUE_BASE_POINT0, amount, target,
                    TriggerCastFlags(TRIGGERED_FULL_MASK & ~TRIGGERED_NO_PERIODIC_RESET), nullptr, running,
                    owner->GetGUID());
                return;
            }
    }

    void HandleProc(ProcEventInfo& eventInfo)
'@ "the check of Loa's Assault"
Edit-Core $scripts @'
// Loa's Assault (852449): a hit of the ability (277550) drops a Shard of Gonk near you for 15 sec. Walking over it
// gives 10 rage, a little speed (902159) and Echo of Windreaver (277553); every third one makes the next Slam free.
'@ @'
// Loa's Assault (hidden passive 1195016, held while you know the ability 277550, see sql/enchants/531): a hit of the
// ability drops a Shard of Gonk near you for 15 sec. Walking over it gives 10 rage, a little speed (902159) and Echo of
// Windreaver (277553); every third one makes the next Slam free.
'@ "the comment above Loa's Assault"
