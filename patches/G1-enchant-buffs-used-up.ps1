# The enchant rule script (coa_mystic_enchant_proc) uses up a buff and starts a cooldown in a step after the proc. The core
# skips that step when a script replaces the proc's own spell, which this script does for every rule that names its own spell,
# every rule on a dummy effect and every cast without a target. Those buffs were never used up and those cooldowns never
# started (found by the combat sim, 25 Dec 2026). Now the script does it itself, just before it casts the rule's spell: the spell
# can't set the rule off again, and a used up counter can't take the buff it leads to with it (the core removes the spell an
# aura triggers together with that aura). A rule whose spell is the buff it uses up only uses it up.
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
            target = caster;
        PreventDefaultAction();
        if (target != caster && trigger->Effects
'@ @'
            target = caster;
        if (!ReplaceDefaultAction(effect, eventInfo, trigger->Id))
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
        if (!ReplaceDefaultAction(effect, eventInfo, trigger ? trigger->Id : 0))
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
        if (!ReplaceDefaultAction(effect, eventInfo, triggerId))
            return;

'@ 'the rule trigger'

Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
    void Consume(AuraEffect const* effect, ProcEventInfo& eventInfo)
    {

'@ @'
    // Wildcard (patch G1): the core skips Consume when the default action is replaced, so it runs here, before the cast: an
    // aura that is used up takes a permanent buff it triggers with it. False: the rule's spell is what it used up.
    bool ReplaceDefaultAction(AuraEffect const* effect, ProcEventInfo& eventInfo, uint32 trigger)
    {
        PreventDefaultAction();
        EffectRule const* rule = _fired[effect->GetEffIndex()];
        Consume(effect, eventInfo);
        return !rule || std::find(rule->ConsumeAura.begin(), rule->ConsumeAura.end(), trigger) == rule->ConsumeAura.end();
    }

    void Consume(AuraEffect const* effect, ProcEventInfo& eventInfo)
    {

'@ 'the after-proc step'
