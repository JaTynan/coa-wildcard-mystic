# Enchants and talents that give a cooldown to an ability without one (26 Dec 2026): the core only changed a cooldown
# that was already there, so Storm of Swords left Slam without its 14 sec, Tree of Wrath left its instant Lightning
# Bolt without its 6 sec, and so on. The added cooldown now starts, on every rank you know. With it, what those
# enchants still lacked (data in 507-cooldowns-from-enchants.sql): Whirlwind shortens Slam for Storm of Swords,
# Rupture sets off Bloodletting's area strike, and Bountiful Gift's Mark of the Wild lasts 30 sec again (since patch
# A0 made the buff 60 min, it lasted 30.5 min). No setting. Run by the build from the workspace root, after A0 and
# H0. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: cooldowns given to abilities without one"

$file = 'core/src/server/game/Entities/Player/Player.cpp'
Edit-Core $file @'
            sScriptMgr->OnPlayerSpellCooldownCalculated(this, spellInfo, spell, uint32(rec));
'@ @'
            sScriptMgr->OnPlayerSpellCooldownCalculated(this, spellInfo, spell, uint32(rec));

        // Wildcard (patch H1): an ability without a cooldown gets the one an enchant or talent gives it (Storm of
        // Swords: Slam, 14 sec), on every rank you know. The rank cast may be one you don't (a buff on a low-level
        // friend).
        if (spell && !itemId && !rec && !catrec && !spellInfo->MaxCharges)
        {
            int32 added = 0;
            ApplySpellMod(spellInfo->Id, SPELLMOD_COOLDOWN, added, spell);
            if (added > 0)
            {
                bool started = false;
                for (SpellInfo const* rank = spellInfo->GetFirstRankSpell(); rank; rank = rank->GetNextRankSpell())
                    if (HasSpell(rank->Id))
                    {
                        AddSpellCooldown(rank->Id, 0, uint32(added), true);
                        WorldPacket data;
                        BuildCooldownPacket(data, SPELL_COOLDOWN_FLAG_NONE, rank->Id, uint32(added));
                        SendDirectMessage(&data);
                        started = true;
                    }
                if (started)
                    return;
            }
        }
'@ 'the cooldown an ability gets from an enchant'

$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
Edit-Core $file @'
        ApplySpellFix({
            1126, 5232, 6756, 5234, 8907, 9884, 9885, 26990, 48469,
'@ @'
        // Wildcard (patch H1): the versions that cut Mark of the Wild down to 15 or 30 sec counted from its old 30 min;
        // the copies of Mark of the Wild they reach last 60 min as well, or nothing would be left of them.
        if (sSpellDurationStore.LookupEntry(42)) // 60 min
            ApplySpellFix({ 601126, 1101126, 1105232, 1105234, 1106756, 1108907, 1109884, 1109885, 1126990, 1148469 },
                [](SpellInfo* spellInfo) { spellInfo->DurationEntry = sSpellDurationStore.LookupEntry(42); });
        ApplySpellFix({ 965336, 283604, 103116 }, [](SpellInfo* spellInfo)
        {
            for (SpellEffectInfo& effect : spellInfo->Effects)
                if (effect.ApplyAuraName == SPELL_AURA_ADD_FLAT_MODIFIER && effect.MiscValue == SPELLMOD_DURATION)
                    effect.BasePoints -= 30 * MINUTE * IN_MILLISECONDS;
        });
        ApplySpellFix({
            1126, 5232, 6756, 5234, 8907, 9884, 9885, 26990, 48469,
'@ 'the longer Mark of the Wild'

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
void AddSC_WcmeEnchantScripts()
{

'@ @'

// Wildcard (patch H1): Storm of Swords (983675): each enemy your Whirlwind's main hand hits takes 0.5 sec off Slam and
// the abilities that take its bonuses, 1 sec while you wield a single two-handed weapon.
class spell_wcme_storm_of_swords : public AuraScript
{
    PrepareAuraScript(spell_wcme_storm_of_swords);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && (spell->Id == 1680 || spell->Id == 1101680);
    }

    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;
        Item const* weapon = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
        bool const single = weapon && weapon->GetTemplate()->InventoryType == INVTYPE_2HWEAPON &&
            !player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND);
        std::vector<uint32> slams;
        for (auto const& [spellId, cooldown] : player->GetSpellCooldownMap())
            if (SpellInfo const* spell = sSpellMgr->GetSpellInfo(spellId))
                if (spell->SpellFamilyName == SPELLFAMILY_WARRIOR && (spell->SpellFamilyFlags[0] & 0x200000) &&
                    player->HasSpellCooldown(spellId))
                    slams.push_back(spellId);
        for (uint32 spellId : slams)
            player->ModifySpellCooldown(spellId, single ? -1000 : -500);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_storm_of_swords::CheckProc);
        OnProc += AuraProcFn(spell_wcme_storm_of_swords::HandleProc);
    }
};

// Wildcard (patch H1): Bloodletting (977994): Rupture on an enemy with your Rend sets off its area strike (977996);
// idle with the enchants its text names (Hydra's Venom, Spell Shredder, Carnage Incarnate).
class spell_wcme_bloodletting : public AuraScript
{
    PrepareAuraScript(spell_wcme_bloodletting);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        if (WcmeNamed(eventInfo.GetSpellInfo(), "Razorvine")) // Razorlash's own bleed shares Rupture's class flag
            return false;
        return target && target != GetTarget() && target->IsAlive() &&
            target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_WARRIOR, 0x20, 0, 0,
                GetTarget()->GetGUID()) &&
            !WcmeHasAnyAura(GetTarget(), { 852424, 997242, 1591162, 978233, 852264, 986008,
                1590982 });
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_bloodletting::CheckProc);
    }
};

// Wildcard (patch H1): Bloodletting's strike (977996) puts the highest Rend you know on each enemy it hits.
class spell_wcme_bloodletting_strike : public SpellScript
{
    PrepareSpellScript(spell_wcme_bloodletting_strike);

    void HandleAfterHit()
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* target = GetHitUnit();
        if (!player || !target || !target->IsAlive())
            return;
        SpellInfo const* best = nullptr;
        for (uint32 first : { 772u, 1100772u })
            for (SpellInfo const* rank = sSpellMgr->GetSpellInfo(first); rank; rank = rank->GetNextRankSpell())
                if (player->HasSpell(rank->Id) && (!best || rank->SpellLevel >= best->SpellLevel))
                    best = rank;
        if (best)
            player->AddAura(best->Id, target);
    }

    void Register() override { AfterHit += SpellHitFn(spell_wcme_bloodletting_strike::HandleAfterHit); }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_storm_of_swords);
    RegisterSpellScript(spell_wcme_bloodletting);
    RegisterSpellScript(spell_wcme_bloodletting_strike);

'@ 'the enchant scripts'
