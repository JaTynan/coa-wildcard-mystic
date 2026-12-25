# TIMBERRR (Epic 81160): your Force of Nature summons 3 more treants, and its text cuts their damage by 20%, or 40% against
# players. Nothing read the cut, so six treants dealt twice the damage of three. The cut now counts for every direct hit and
# every tick of a treant or Fungarian that a Force of Nature spell summoned (found by the combat sim, 25 Dec 2026). The talent
# of the same name (281462) has no damage cut in its text and keeps full damage.
# No setting, no SQL. Run by the build from the workspace root, after mystic-enchants-scripts.patch. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: TIMBERRR's treants deal the damage its text gives"

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
// - Dire Bear Form (9634, and Reborn 1109634: both shift to form 8, FORM_DIREBEAR): 15% more damage taken from players
//   and their pets (the tooltip's PvP clause).
'@ @'
// - Dire Bear Form (9634, and Reborn 1109634: both shift to form 8, FORM_DIREBEAR): 15% more damage taken from players
//   and their pets (the tooltip's PvP clause).
// - TIMBERRR (Epic 81160): treants and Fungarians of a Force of Nature spell deal 20% less damage, or 40% less to players
//   (patch G0). The talent (281462) has no such cut.
'@ 'the wave 1d damage notes'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        { UNITHOOK_MODIFY_MELEE_DAMAGE, UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    static float Multiplier(Unit* target, Unit* attacker, SpellInfo const* spellInfo, bool bear, bool mechanic, bool brainFreeze)
    {
        float mod = 1.0f;
'@ @'
        { UNITHOOK_MODIFY_MELEE_DAMAGE, UNITHOOK_MODIFY_SPELL_DAMAGE_TAKEN, UNITHOOK_MODIFY_PERIODIC_DAMAGE_AURAS_TICK }) { }

    static bool TimberrrTreant(Unit const* attacker)
    {
        if (!attacker->IsSummon())
            return false;
        Unit const* owner = attacker->GetOwner();
        if (!owner || !owner->HasAura(81160))
            return false;
        SpellInfo const* summoned = sSpellMgr->GetSpellInfo(attacker->GetUInt32Value(UNIT_CREATED_BY_SPELL));
        return summoned && summoned->SpellFamilyName == SPELLFAMILY_DRUID && (summoned->SpellFamilyFlags[1] & 0x200);
    }

    static float Multiplier(Unit* target, Unit* attacker, SpellInfo const* spellInfo, bool bear, bool mechanic, bool brainFreeze,
        bool treant)
    {
        float mod = treant ? (target->IsPlayer() ? 0.6f : 0.8f) : 1.0f;
'@ 'the wave 1d damage factor'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        bool const mechanic = attacker->HasAuraType(SPELL_AURA_MOD_DAMAGE_DONE_FOR_MECHANIC);
        if (!bear && !mechanic)
            return;
        float const m = Multiplier(target, attacker, nullptr, bear, mechanic, false);
'@ @'
        bool const mechanic = attacker->HasAuraType(SPELL_AURA_MOD_DAMAGE_DONE_FOR_MECHANIC);
        bool const treant = TimberrrTreant(attacker);
        if (!bear && !mechanic && !treant)
            return;
        float const m = Multiplier(target, attacker, nullptr, bear, mechanic, false, treant);
'@ 'the wave 1d melee hook'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        if (!bear && !mechanic && !brainFreeze)
            return;
        float const m = Multiplier(target, attacker, spellInfo, bear, mechanic, brainFreeze);
'@ @'
        bool const treant = TimberrrTreant(attacker);
        if (!bear && !mechanic && !brainFreeze && !treant)
            return;
        float const m = Multiplier(target, attacker, spellInfo, bear, mechanic, brainFreeze, treant);
'@ 'the wave 1d spell hook'

Edit-Core 'core/src/server/coa/AscensionAdventurerCache.cpp' @'
        if (!bear && !mechanic)
            return;
        float const m = Multiplier(target, attacker, spellInfo, bear, mechanic, false);
'@ @'
        bool const treant = TimberrrTreant(attacker);
        if (!bear && !mechanic && !treant)
            return;
        float const m = Multiplier(target, attacker, spellInfo, bear, mechanic, false, treant);
'@ 'the wave 1d tick hook'
