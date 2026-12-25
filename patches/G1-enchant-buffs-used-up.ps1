# The enchant rule script (coa_mystic_enchant_proc) uses up a buff and starts a cooldown in a step after the proc. The core
# skips that step when a script replaces the proc's own spell, which this script does for every rule that names its own spell,
# every rule on a dummy effect and every cast without a target. Those buffs were never used up and those cooldowns never
# started (found by the combat sim, 25 Dec 2026). Now the script does it itself. The cooldown starts before the cast, so the
# spell can't set the rule off again. The buff goes after the cast, as in the core, so it still strengthens the spell; only an
# aura that itself triggers the spell goes first, because the core removes a permanent buff together with the aura that
# triggers it. A rule whose spell is the buff it uses up only uses it up. A rule that shares its enchant with a second script
# (Demonic Whirl, Blessing of the Divines 1571465) starts its cooldown too.
# No setting, no SQL. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: enchant buffs are used up and their cooldowns start"

Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
        if (!ruleTrigger && (eventInfo.GetActionTarget() || HasActionScript()))
            return;
'@ @'
        if (!ruleTrigger && (eventInfo.GetActionTarget() || HasActionScript()))
        {
            // Wildcard (patch G1): a second script may replace the default action, and then Consume never runs
            if (rule)
                _ready[effect->GetEffIndex()] = GameTime::Now() + rule->Cooldown;
            return;
        }
'@ 'the second script'

Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
            target = caster;
        PreventDefaultAction();
        if (target != caster && trigger->Effects
'@ @'
            target = caster;
        UsedUpAuras const used(*this, effect, eventInfo, trigger->Id);
        if (used.IncludesTrigger)
            return;
        if (target != caster && trigger->Effects
'@ 'the aimed trigger'

Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
    void CastPctTrigger(AuraEffect const* effect, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        SpellInfo const* trigger = sSpellMgr->GetSpellInfo(effect->GetSpellInfo()->Effects[effect->GetEffIndex()].TriggerSpell);

'@ @'
    void CastPctTrigger(AuraEffect const* effect, ProcEventInfo& eventInfo)
    {
        SpellInfo const* trigger = sSpellMgr->GetSpellInfo(effect->GetSpellInfo()->Effects[effect->GetEffIndex()].TriggerSpell);
        UsedUpAuras const used(*this, effect, eventInfo, trigger ? trigger->Id : 0);
        if (used.IncludesTrigger)
            return;

'@ 'the percent trigger'

Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
        if (!rule)
            return;
        PreventDefaultAction();
        uint32 const triggerId = !rule->TriggerSpells.empty() ? Acore::Containers::SelectRandomContainerElement(rule->TriggerSpells) :
            effect->GetSpellInfo()->Effects[effect->GetEffIndex()].TriggerSpell;

'@ @'
        if (!rule)
            return;
        uint32 const triggerId = !rule->TriggerSpells.empty() ? Acore::Containers::SelectRandomContainerElement(rule->TriggerSpells) :
            effect->GetSpellInfo()->Effects[effect->GetEffIndex()].TriggerSpell;
        UsedUpAuras const used(*this, effect, eventInfo, triggerId);
        if (used.IncludesTrigger)
            return;

'@ 'the rule trigger'

Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
    void Consume(AuraEffect const* effect, ProcEventInfo& eventInfo)
    {

'@ @'
    // Wildcard (patch G1): the core skips Consume when the default action is replaced, so the handlers that do so hold one
    // of these while they cast. It starts the cooldown at once and uses the auras up after the cast, except one that
    // triggers the spell itself: a permanent buff would go with it.
    struct UsedUpAuras
    {
        UsedUpAuras(spell_ascension_mystic_enchant_proc& script, AuraEffect const* effect, ProcEventInfo& eventInfo,
            uint32 trigger) : Owner(script.GetTarget()), Target(eventInfo.GetActionTarget()), Trigger(trigger)
        {
            script.PreventDefaultAction();
            std::swap(Rule, script._fired[effect->GetEffIndex()]);
            if (!Rule)
                return;
            script._ready[effect->GetEffIndex()] = GameTime::Now() + Rule->Cooldown;
            IncludesTrigger = std::find(Rule->ConsumeAura.begin(), Rule->ConsumeAura.end(), trigger) !=
                Rule->ConsumeAura.end();
            Remove(true);
        }
        ~UsedUpAuras() { Remove(false); }
        UsedUpAuras(UsedUpAuras const&) = delete;
        UsedUpAuras& operator=(UsedUpAuras const&) = delete;

        void Remove(bool beforeCast) const
        {
            if (!Rule)
                return;
            for (uint32 aura : Rule->ConsumeAura)
            {
                SpellInfo const* info = sSpellMgr->GetSpellInfo(aura);
                bool const triggers = info && std::any_of(info->Effects.begin(), info->Effects.end(),
                    [this](SpellEffectInfo const& effect) { return Trigger && effect.TriggerSpell == Trigger; });
                if (triggers != beforeCast)
                    continue;
                Owner->RemoveAurasDueToSpell(aura);
                if (Target && Target != Owner)
                    Target->RemoveAurasDueToSpell(aura, Owner->GetGUID());
            }
        }

        Unit* Owner;
        Unit* Target;
        uint32 Trigger;
        EffectRule const* Rule = nullptr;
        bool IncludesTrigger = false;
    };

    void Consume(AuraEffect const* effect, ProcEventInfo& eventInfo)
    {

'@ 'the after-proc step'
