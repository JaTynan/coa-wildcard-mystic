# Frost scales with attack power and spell power (James, 12 Dec 2026, "Frozen Conduit" as a base change): a Wildcard
# Hero's frost build should work with physical or caster gear, so every player Frost spell and ability now scales
# with both. A Frost-only damage spell (direct or over time) with a spell power coefficient and no attack power one
# also gains attack power at 65% of that coefficient (Frostbolt, Ice Lance, Cone of Cold, Frost Shock and other mage
# and shaman frost). James chose "slightly lower attack power scaling"; 65% is the rate Ascension's own two-stat frost
# spells such as Ice Age use. One with an attack power coefficient and no spell power one also gains spell power at
# the same coefficient (Frost Fever; Icy Touch and Howling Blast already have both). A spell that already has both,
# or neither, is
# unchanged; gear of the spell's own stat deals what it did before. Players and bots alike (bots are players).
# Attack power modifiers such as Impurity are not carried into the new spell power term. Weapon damage strikes (Frost
# Strike, Obliterate) use the weapon path and are not touched. Attack power is the caster's higher of melee and
# ranged, then that side's attacker bonus on the target, so Hunter's Mark does not lift a caster with no ranged attack
# power. The spell power side uses the same total spell power the spell's own coefficient uses.
# Settings, read once: Wildcard.FrostHybridScaling (1 = on, 0 = stock) and Wildcard.FrostHybridAttackPowerRate
# (0.65). Run by the build from the workspace root after the numeric patches. Throws if an anchor is gone. Listed in
# CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: frost spells scale with attack power and spell power"

$file = 'core/src/server/game/Entities/Unit/Unit.cpp'

$anchor = @'
    // Done fixed damage bonus auras
    // These physical Primalist effects explicitly scale with Nature spell power.
'@
$replacement = @'
    // Wildcard (patch C4): Frost spells scale with attack power and spell power
    static bool const wildcardFrostHybridScaling = sConfigMgr->GetOption<bool>("Wildcard.FrostHybridScaling", true);
    bool const wildcardFrostHybrid = wildcardFrostHybridScaling && IsPlayer() &&
        spellProto->GetSchoolMask() == SPELL_SCHOOL_MASK_FROST;
    float wildcardApCoeff = 0.0f;

    // Done fixed damage bonus auras
    // These physical Primalist effects explicitly scale with Nature spell power.
'@
Edit-Core $file $anchor $replacement 'the fixed damage bonus comment of SpellDamageBonusDone'

$anchor = 'DoneTotal += int32(bonus->ap_dot_bonus * stack * ApCoeffMod * APbonus);'
$replacement = @'
DoneTotal += int32(bonus->ap_dot_bonus * stack * ApCoeffMod * APbonus);
                wildcardApCoeff = bonus->ap_dot_bonus * stack;
'@
Edit-Core $file $anchor $replacement 'the over-time attack power term of SpellDamageBonusDone'

$anchor = 'DoneTotal += int32(apCoeff * stack * ApCoeffMod * APbonus);'
$replacement = @'
DoneTotal += int32(apCoeff * stack * ApCoeffMod * APbonus);
                wildcardApCoeff = apCoeff * stack;
'@
Edit-Core $file $anchor $replacement 'the direct attack power term of SpellDamageBonusDone'

$anchor = @'
    // Unleashed Frost Glyph has no base SP term, but Unleashed Power supplies
'@
$replacement = @'
    if (wildcardFrostHybrid && wildcardApCoeff <= 0.0f && coeff > 0.0f)
    {
        float hybridCoeff = coeff;
        if (Player* modOwner = GetSpellModOwner())
        {
            hybridCoeff *= 100.0f;
            modOwner->ApplySpellMod(spellProto->Id, SPELLMOD_BONUS_MULTIPLIER, hybridCoeff);
            hybridCoeff /= 100.0f;
        }
        static float const attackPowerRate = sConfigMgr->GetOption<float>("Wildcard.FrostHybridAttackPowerRate", 0.65f);
        bool const ranged = GetTotalAttackPowerValue(RANGED_ATTACK) > GetTotalAttackPowerValue(BASE_ATTACK);
        float const attackPower = GetTotalAttackPowerValue(ranged ? RANGED_ATTACK : BASE_ATTACK) +
            float(victim->GetTotalAuraModifier(ranged ? SPELL_AURA_RANGED_ATTACK_POWER_ATTACKER_BONUS :
                SPELL_AURA_MELEE_ATTACK_POWER_ATTACKER_BONUS));
        DoneTotal += int32(attackPower * hybridCoeff * attackPowerRate * CalculateLevelPenalty(spellProto) * stack);
    }
    else if (wildcardFrostHybrid && wildcardApCoeff > 0.0f && coeff <= 0.0f)
        DoneTotal += int32(wildcardApCoeff * DoneAdvertisedBenefit);
    // Unleashed Frost Glyph has no base SP term, but Unleashed Power supplies
'@
Edit-Core $file $anchor $replacement 'the Unleashed Frost Glyph note of SpellDamageBonusDone'
