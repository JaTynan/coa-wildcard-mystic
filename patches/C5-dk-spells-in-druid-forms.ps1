# Death Knight spells in druid forms (James, 12 Dec 2026, Wildcard compatibility): a Wildcard Hero in Cat, Bear, Dire
# Bear or Moonkin form may cast the Death Knight spells that need no weapon (Icy Touch, Howling Blast, Pestilence,
# Blood Boil, Death and Decay, Grave Coil, Rune Tap, Bone Shield, Icebound Fortitude, Raise Dead, Path of Frost and the
# ghoul commands and the like), which the data marks "not while shapeshifted". Tree of Life keeps CoA's own rule
# (AscensionTreeOfLife.cpp): heals stay in the form, any other spell takes you out of it first. Still refused in a form: the weapon strikes (Plague Strike,
# Scourge Strike, Obliterate, Death Strike, Rune Strike and the like: a weapon requirement or weapon damage), any
# spell that changes form, mounts or takes a vehicle (Frost Presence is a form), and a spell that forbids that form by
# name. Other forms (Travel, Ghost Wolf, Metamorphosis and so on) are unchanged. The client patch removes the same mark
# (client-patch/forms_qol.py), since the client refuses on its own. Players and bots. Setting
# Wildcard.DeathKnightSpellsInDruidForms (1 on, 0 = as before), read once. Run by the build from the workspace root
# after patch A1, whose shapeshift check it extends. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Death Knight spells without a weapon can be cast in druid forms"

$file = 'core/src/server/game/Spells/Spell.cpp'

$anchor = @'
                WcmeUsableInForm(m_caster, m_spellInfo, m_CastItem != nullptr))
                shapeError = SPELL_CAST_OK;
'@
$replacement = @'
                WcmeUsableInForm(m_caster, m_spellInfo, m_CastItem != nullptr))
                shapeError = SPELL_CAST_OK;
            if (shapeError == SPELL_FAILED_NOT_SHAPESHIFT && WcmeDeathKnightSpellInDruidForm(m_caster, m_spellInfo))
                shapeError = SPELL_CAST_OK;
'@
Edit-Core $file $anchor $replacement 'the patch A1 shapeshift override in Spell::CheckCast'

$anchor = "SpellCastResult Spell::CheckCast(bool strict, uint32* /*param1*/, uint32* /*param2*/)`n{`n"
$replacement = @'
// Wildcard (patch C5): a Death Knight spell that needs no weapon may be cast in a druid combat form.
static bool WcmeDeathKnightSpellInDruidForm(Unit const* caster, SpellInfo const* spellInfo)
{
    static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.DeathKnightSpellsInDruidForms", true);
    if (!enabled || !caster->IsPlayer() || spellInfo->EquippedItemClass == ITEM_CLASS_WEAPON)
        return false;
    uint32 const id = spellInfo->Id;
    bool const ghoulCommandOrPathOfFrost = id == 889 || id == 891 || id == 893 || id == 895 || id == 3714;
    if (spellInfo->SpellFamilyName != SPELLFAMILY_DEATHKNIGHT && !ghoulCommandOrPathOfFrost)
        return false;
    for (auto weaponDamage : { SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL, SPELL_EFFECT_WEAPON_DAMAGE,
                               SPELL_EFFECT_WEAPON_PERCENT_DAMAGE, SPELL_EFFECT_NORMALIZED_WEAPON_DMG })
        if (spellInfo->HasEffect(weaponDamage))
            return false;
    uint32 const form = caster->GetShapeshiftForm();
    if (form != FORM_CAT && form != FORM_BEAR && form != FORM_DIREBEAR && form != FORM_MOONKIN)
        return false;
    if (spellInfo->StancesNot & (uint64(1) << (form - 1)))
        return false;
    for (AuraType aura : { SPELL_AURA_MOD_SHAPESHIFT, SPELL_AURA_TRANSFORM, SPELL_AURA_MOUNTED,
                           SPELL_AURA_CONTROL_VEHICLE,
                           SPELL_AURA_MOD_INCREASE_MOUNTED_SPEED, SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED })
        if (spellInfo->HasAura(aura))
            return false;
    return true;
}

'@ + $anchor
Edit-Core $file $anchor $replacement 'Spell::CheckCast after the patch A1 helper'
