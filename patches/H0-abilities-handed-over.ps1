# Enchants whose text shows an ability the player never got, and swaps that stayed at the first rank (26 Dec 2026).
# Adds the table wcme_enchant_swap (rows in sql/enchants/506): the enchant's original ability shows as its replacement
# at the rank that fits the level, or the ability is taught. Fel Corruption's rules know every rank of Felblade and
# Fel Cleave.
# Totemic Shatter, Festering Strike's spread, Blightheart, Ice Shock's combo points and Ebon Dawn's Light and Shadow get
# scripts, bound in sql/enchants/506. No setting. Run by the build from the workspace root, after G9. Throws if an
# anchor is gone. Listed in CHANGES.md.
# Also: Big Game Shot adds its 20% of ranged attack power, Razorvine no longer makes the next Razorlash instant, and the
# Legendary's Felblade loses 4 sec of its cooldown instead of all of it.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: enchants that hand over their ability"

$file = 'core/src/server/coa/AscensionMysticEnchant.cpp'
Edit-Core $file @'
std::vector<std::pair<uint32, uint32>> Replacements(Enchant const& enchant)
{
    std::vector<std::pair<uint32, uint32>> pairs;
'@ @'
// Wildcard (patch H0): wcme_enchant_swap (enchant_spell, original, replacement). While the enchant is active, every
// rank of the original, the Reborn one included, shows as the rank of the replacement that fits the player's level.
std::unordered_map<uint32, std::vector<std::pair<uint32, uint32>>> WcmeTableSwaps;
std::unordered_set<uint32> WcmeTableReplacements;

std::vector<std::pair<uint32, uint32>> Replacements(Enchant const& enchant)
{
    std::vector<std::pair<uint32, uint32>> pairs;
    if (auto const swaps = WcmeTableSwaps.find(enchant.Spell); swaps != WcmeTableSwaps.end())
        return swaps->second;
'@ 'the start of Replacements'

Edit-Core $file @'
    return replacement == WCME_ROTTING_BREATH || replacement == WCME_SCORCHED_EARTH ||
'@ @'
    // Wildcard (patch H0): and every replacement named in wcme_enchant_swap.
    return WcmeTableReplacements.contains(replacement) ||
        replacement == WCME_ROTTING_BREATH || replacement == WCME_SCORCHED_EARTH ||
'@ 'the replacements that take the Reborn version too'

Edit-Core $file @'
// wcme_enchant_override (enchant_spell, roll): 1 = always in the scroll rolls
'@ @'
// Wildcard (patch H0): the enchants whose text shows an ability the core never handed over. A row with original 0
// teaches the spell beside whatever else the enchant does (wcme_enchant_teach holds one spell per enchant and skips
// enchants that replace a spell). Read at every startup, after wcme_enchant_teach, whose rows stay in force.
void WcmeLoadSwaps()
{
    WcmeTableSwaps.clear();
    WcmeTableReplacements.clear();
    if (!WorldTableExists("wcme_enchant_swap"))
        return;
    uint32 swaps = 0, taught = 0;
    if (QueryResult result = WorldDatabase.Query("SELECT enchant_spell, original, replacement FROM wcme_enchant_swap"))
        do
        {
            Field* fields = result->Fetch();
            uint32 const spell = fields[0].Get<uint32>();
            uint32 const original = fields[1].Get<uint32>();
            uint32 const replacement = fields[2].Get<uint32>();
            auto const itr = Loaded.BySpell.find(spell);
            if (itr == Loaded.BySpell.end() || !sSpellMgr->GetSpellInfo(replacement) ||
                (original && !sSpellMgr->GetSpellInfo(original)))
            {
                LOG_ERROR("sql.sql", "wcme_enchant_swap: enchant {}, original {} or replacement {} does not exist",
                    spell, original, replacement);
                continue;
            }
            WcmeTableSwaps[spell].emplace_back(original, replacement);
            WcmeTableReplacements.insert(replacement);
            ++(original ? swaps : taught);
        } while (result->NextRow());
    LOG_INFO("coa", "Mystic enchants given their ability: {} replaced, {} taught", swaps, taught);
}

// wcme_enchant_override (enchant_spell, roll): 1 = always in the scroll rolls
'@ 'the override comment'

Edit-Core $file @'
            LoadExtraTeaches();
'@ @'
            LoadExtraTeaches();
            WcmeLoadSwaps();
'@ 'the startup loaders'


$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
            if (chaosBolt || spell->Id == FELBLADE)
'@ @'
            // Wildcard (patch H0): every rank of Felblade and Fel Cleave.
            uint32 const first = sSpellMgr->GetFirstSpellInChain(spell->Id);
            if (chaosBolt || first == FELBLADE)
'@ 'Fel Corruption: the Felblade cast'

Edit-Core $file @'
            if (chaosBolt || spell->Id == FEL_CLEAVE)
'@ @'
            if (chaosBolt || first == FEL_CLEAVE)
'@ 'Fel Corruption: the Fel Cleave cast'

Edit-Core $file @'
            if (spell->Id == FEL_CLEAVE && WcmeHasAnyAura
'@ @'
            if (first == FEL_CLEAVE && WcmeHasAnyAura
'@ 'Fel Corruption: Fel Flames'

Edit-Core $file @'
        if (spell->Id == FELBLADE && owner->HasAura(MOLTEN_CORE_CHAOS)
'@ @'
        if (sSpellMgr->GetFirstSpellInChain(spell->Id) == FELBLADE && owner->HasAura(MOLTEN_CORE_CHAOS)
'@ 'Fel Corruption: the Felblade hit'

Edit-Core $file @'
        WcmeSyncTaughtRank(GetTarget(), std::array<uint32, 1>{ FELBLADE }, true);
'@ @'
        WcmeSyncTaughtRank(GetTarget(), std::array<uint32, 5>{ FELBLADE, 984187, 984188, 984189, 984190 }, true);
'@ 'Fel Corruption: the taught Felblade (true)'

Edit-Core $file @'
        WcmeSyncTaughtRank(GetTarget(), std::array<uint32, 1>{ FELBLADE }, false);
'@ @'
        WcmeSyncTaughtRank(GetTarget(), std::array<uint32, 5>{ FELBLADE, 984187, 984188, 984189, 984190 }, false);
'@ 'Fel Corruption: the taught Felblade (false)'

Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{
'@ @'

// Wildcard (patch H0): Totemic Shatter (92274 teaches 92487 Fire, 92488 Earth, 92489 Air, 92490 Water): destroys your
// totem of that element and strikes the enemies around you with its burst (92276 to 92279); needs the totem standing.
class spell_wcme_totemic_shatter : public SpellScript
{
    PrepareSpellScript(spell_wcme_totemic_shatter);

    static std::pair<uint8, uint32> SlotAndBurst(uint32 id)
    {
        switch (id)
        {
            case 92487:
                return { SUMMON_SLOT_TOTEM_FIRE, 92276 };
            case 92488:
                return { SUMMON_SLOT_TOTEM_EARTH, 92277 };
            case 92489:
                return { SUMMON_SLOT_TOTEM_AIR, 92278 };
            default:
                return { SUMMON_SLOT_TOTEM_WATER, 92279 };
        }
    }

    Creature* StandingTotem()
    {
        Unit* caster = GetCaster();
        Creature* totem = caster->GetMap()->GetCreature(caster->m_SummonSlot[SlotAndBurst(GetSpellInfo()->Id).first]);
        return totem && totem->IsTotem() && totem->IsAlive() ? totem : nullptr;
    }

    SpellCastResult CheckTotem()
    {
        return StandingTotem() ? SPELL_CAST_OK : SPELL_FAILED_TOTEMS;
    }

    void Shatter()
    {
        Creature* totem = StandingTotem();
        if (!totem)
            return;
        Unit* caster = GetCaster();
        totem->DespawnOrUnsummon();
        caster->CastSpell(caster, SlotAndBurst(GetSpellInfo()->Id).second, true);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_totemic_shatter::CheckTotem);
        AfterCast += SpellCastFn(spell_wcme_totemic_shatter::Shatter);
    }
};

// Wildcard (patch H0): Festering Strike (84443, Maul for a Plague Bearer) spreads its Infected Blood (81400), and your
// Rabies (81401) if the target has it, to the enemies within 8 yards of the target.
class spell_wcme_festering_strike : public SpellScript
{
    PrepareSpellScript(spell_wcme_festering_strike);

    void Spread()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!target)
            return;
        bool const rabies = target->HasAura(81401, caster->GetGUID());
        for (Unit* enemy : WcmeEnemiesNear(caster, target, 8.0f, 20))
        {
            if (enemy == target)
                continue;
            caster->CastSpell(enemy, 81400, true);
            if (rabies)
                caster->CastSpell(enemy, 81401, true);
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_festering_strike::Spread);
    }
};

// Wildcard (patch H0): Blightheart (985274): at full stacks, Faerie Fire (Feral) uses it up for the protection and the
// damaging area (985275).
class spell_wcme_blightheart : public AuraScript
{
    PrepareAuraScript(spell_wcme_blightheart);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        return GetStackAmount() >= GetSpellInfo()->StackAmount &&
            WcmeNamed(eventInfo.GetSpellInfo(), "Faerie Fire (Feral)");
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        owner->CastSpell(owner, 985275, true);
        Remove();
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_blightheart::CheckProc);
        OnProc += AuraProcFn(spell_wcme_blightheart::HandleProc);
    }
};

// Wildcard (patch H0): Ice Shock (978643, Frost Shock as a finishing move): the hit adds 12% of attack power and 4%
// for each combo point, each tick 12% of spell power and 5% more for each point (its spell_bonus_data row is zero).
class spell_wcme_ice_shock_hit : public SpellScript
{
    PrepareSpellScript(spell_wcme_ice_shock_hit);

    void AddAttackPower(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        SetEffectValue(GetEffectValue() + int32(WcmeAttackPower(caster) * (0.12f + 0.04f * caster->GetComboPoints())));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_ice_shock_hit::AddAttackPower, EFFECT_1,
            SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

class spell_wcme_ice_shock_tick : public AuraScript
{
    PrepareAuraScript(spell_wcme_ice_shock_tick);

    void AddSpellPower(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        if (Unit* caster = GetCaster())
            amount += int32(WcmeSpellPower(caster) * (0.12f + 0.05f * caster->GetComboPoints()));
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_ice_shock_tick::AddSpellPower, EFFECT_2,
            SPELL_AURA_PERIODIC_DAMAGE);
    }
};

// Wildcard (patch H0): Ebon Dawn (984060) and its talent (285411): a Holy spell gives a stack of Light, a Shadow
// spell a stack of Shadow. Ebon Dawn and Holy Fire use up both: 5 Light give Dusk (Shadow damage), 5 Shadow give Dawn
// (Holy damage), 5 of both give Twilight.
class spell_wcme_dusk_and_dawn : public AuraScript
{
    PrepareAuraScript(spell_wcme_dusk_and_dawn);

    struct Set
    {
        uint32 Light;
        uint32 Shadow;
        uint32 Dusk;
        uint32 Dawn;
        uint32 Twilight;
    };

    static constexpr Set ENCHANT = { 984067, 984068, 984070, 984069, 984071 };
    static constexpr Set TALENT = { 285414, 285419, 285420, 285422, 285421 };
    static constexpr uint8 FULL = 5;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        // With both, the enchant alone keeps count.
        return spell && (spell->GetSchoolMask() & (SPELL_SCHOOL_MASK_HOLY | SPELL_SCHOOL_MASK_SHADOW)) &&
            (GetId() == 984060 || !GetTarget()->HasAura(984060));
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* owner = GetTarget();
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        Set const& set = GetId() == 984060 ? ENCHANT : TALENT;
        if (!WcmeNamedAny(spell, { "Ebon Dawn", "Holy Fire" }))
        {
            if (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_HOLY)
                owner->CastSpell(owner, set.Light, true);
            if (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_SHADOW)
                owner->CastSpell(owner, set.Shadow, true);
            return;
        }
        bool const light = owner->GetAuraCount(set.Light) >= FULL;
        bool const shadow = owner->GetAuraCount(set.Shadow) >= FULL;
        owner->RemoveAurasDueToSpell(set.Light);
        owner->RemoveAurasDueToSpell(set.Shadow);
        if (light || shadow)
            owner->CastSpell(owner, light && shadow ? set.Twilight : light ? set.Dusk : set.Dawn, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_dusk_and_dawn::CheckProc);
        OnProc += AuraProcFn(spell_wcme_dusk_and_dawn::HandleProc);
    }
};

// Wildcard (patch H0): Boundless Thunder (92278) starts at a random enemy near you, not at the nearest.
class spell_wcme_boundless_thunder : public SpellScript
{
    PrepareSpellScript(spell_wcme_boundless_thunder);

    static constexpr float BOLT_RANGE = 20.0f;

    void PickRandom(WorldObject*& target)
    {
        std::list<Unit*> const enemies = WcmeEnemiesNear(GetCaster(), GetCaster(), BOLT_RANGE, 50);
        if (!enemies.empty())
            target = Acore::Containers::SelectRandomContainerElement(enemies);
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wcme_boundless_thunder::PickRandom, EFFECT_0,
            TARGET_UNIT_NEARBY_ENEMY);
    }
};

// Wildcard (patch H0): the Felblade that Fel Corruption (984165) teaches moves up with the player's level.
class wcme_fel_corruption_level : public PlayerScript
{
public:
    wcme_fel_corruption_level() : PlayerScript("wcme_fel_corruption_level", { PLAYERHOOK_ON_LEVEL_CHANGED }) { }

    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        if (player->HasAura(984165))
            WcmeSyncTaughtRank(player, std::array<uint32, 5>{ 984168, 984187, 984188, 984189, 984190 }, true);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_totemic_shatter);
    RegisterSpellScript(spell_wcme_boundless_thunder);
    new wcme_fel_corruption_level();
    RegisterSpellScript(spell_wcme_dusk_and_dawn);
    RegisterSpellScript(spell_wcme_ice_shock_hit);
    RegisterSpellScript(spell_wcme_ice_shock_tick);
    RegisterSpellScript(spell_wcme_festering_strike);
    RegisterSpellScript(spell_wcme_blightheart);
'@ 'the new ability scripts'


$file = 'core/src/server/game/Spells/SpellEffects.cpp'
Edit-Core $file @'
    bool const isPhysical = (m_spellSchoolMask & SPELL_SCHOOL_MASK_NORMAL);
    if (isPhysical && (fixed_bonus || spell_bonus))
'@ @'
    // Wildcard (patch H0): Big Game Shot of Nesingwary's enchant (982377 and ranks) adds 20% of ranged attack power.
    if (m_spellInfo->GetFirstRankSpell()->Id == 982377)
        spell_bonus += int32(m_caster->GetTotalAttackPowerValue(RANGED_ATTACK) * 0.2f);

    bool const isPhysical = (m_spellSchoolMask & SPELL_SCHOOL_MASK_NORMAL);
    if (isPhysical && (fixed_bonus || spell_bonus))
'@ 'Big Game Shot: 20% of ranged attack power'


$file = 'core/src/server/game/Spells/Auras/SpellAuraEffects.cpp'
Edit-Core $file @'
    // Wildcard (patch 55): the Epic's Glacial Light, a priest spell, benefits from Shatter and from Fingers of Frost.
'@ @'
    // Wildcard (patch H0): Razorvine, the bleed of Razorlash, has Rupture's class flag but is no finishing move, so it
    // does not make the next Razorlash instant.
    if (GetAuraType() == SPELL_AURA_ADD_TARGET_TRIGGER && m_spellInfo->Id == 982448 &&
        spell->SpellName[LOCALE_enUS] && std::string_view(spell->SpellName[LOCALE_enUS]) == "Razorvine")
        return false;

    // Wildcard (patch 55): the Epic's Glacial Light, a priest spell, benefits from Shatter and from Fingers of Frost.
'@ 'Razorvine is no finishing move'


$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $file @'
static constexpr std::array<uint32, 7> Felblades = { 276067, 984168, 984187, 984188, 984189, 984190, 1576328 };
'@ @'
// Wildcard (patch H0): not the Felblade of the Legendary Fel Corruption, whose cooldown only drops by 4 sec.
static constexpr std::array<uint32, 2> Felblades = { 276067, 1576328 };
'@ 'Felblade: which copies are ready again at once'
