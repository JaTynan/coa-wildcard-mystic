# Shapeshift quality of life (James, 10 Dec 2026: WoW Forever style). In a druid form or another form that acts as a
# shapeshift (Travel, Bear, Cat, Aquatic, flight forms, Ghost Wolf, Metamorphosis, Lich Form, Stalker, Scorpid and Wind
# Serpent forms and the like), items marked "not while shapeshifted" now work: scrolls, enchanting scrolls and weapon
# oils, poisons, quest items, keys and gadgets (potions, food, drink, bandages and herbs already worked). So do mining,
# lockpicking, skinning and opening chests, doors and quest objects. Talking to a flight master in such a form now
# leaves the form and takes the flight, instead of refusing (not while casting). Not changed: mounts, vehicles and
# other form-changing items, stance-like forms (Tree of Wrath keeps its own spell list), a form that allows only its own
# spells (Ghoul, Zombie, giants), Spirit of Redemption, and a spell that names the form as forbidden. The client
# patch removes the same mark (client-patch/forms_qol.py), since the client also refuses on its own. Setting
# Wildcard.ShapeshiftItems (1 on, 0 = as before), read when such a use is tried. Run by the build from the workspace
# root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: items, gathering, opening and flight masters work in shapeshift forms"

$file = 'core/src/server/game/Spells/Spell.cpp'
$check = "            SpellCastResult shapeError = m_spellInfo->CheckShapeshift(m_caster->GetShapeshiftForm());`n"
Edit-Core $file $check ($check + @'
            // Wildcard (patch A1): items, opening and gathering work in a shapeshift form.
            if (shapeError == SPELL_FAILED_NOT_SHAPESHIFT &&
                WcmeUsableInForm(m_caster, m_spellInfo, m_CastItem != nullptr))
                shapeError = SPELL_CAST_OK;

'@) 'the shapeshift check in Spell::CheckCast'

$function = "SpellCastResult Spell::CheckCast(bool strict, uint32* /*param1*/, uint32* /*param2*/)`n{`n"
Edit-Core $file $function (@'
// Wildcard (patch A1): a spell from an item, or one that opens or gathers, may be used in a form that acts as a
// shapeshift, unless the spell itself changes form, mounts or takes a vehicle, the form allows only its own spells
// or is Spirit of Redemption, or the spell forbids that form by name. Stance-like forms (Tree of Wrath's own spell
// list included) are left to the core.
static bool WcmeUsableInForm(Unit const* caster, SpellInfo const* spellInfo, bool fromItem)
{
    if (!caster->IsPlayer())
        return false;
    if (!fromItem && !spellInfo->HasEffect(SPELL_EFFECT_OPEN_LOCK) && !spellInfo->HasEffect(SPELL_EFFECT_SKINNING))
        return false;
    uint32 const form = caster->GetShapeshiftForm();
    if (!form || form == FORM_SPIRITOFREDEMPTION || (spellInfo->StancesNot & (uint64(1) << (form - 1))))
        return false;
    SpellShapeshiftFormEntry const* shapeInfo = sSpellShapeshiftFormStore.LookupEntry(form);
    if (!shapeInfo || (shapeInfo->flags1 & (SHAPESHIFT_FLAG_STANCE | SHAPESHIFT_FLAG_CAN_ONLY_CAST_SHAPESHIFT_SPELLS)))
        return false;
    for (AuraType aura : { SPELL_AURA_MOD_SHAPESHIFT, SPELL_AURA_TRANSFORM, SPELL_AURA_MOUNTED,
                           SPELL_AURA_CONTROL_VEHICLE,
                           SPELL_AURA_MOD_INCREASE_MOUNTED_SPEED, SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED })
        if (spellInfo->HasAura(aura))
            return false;
    return sConfigMgr->GetOption<bool>("Wildcard.ShapeshiftItems", true);
}

'@ + $function) 'Spell::CheckCast'

$taxi = "        if (IsInDisallowedMountForm())`n        {`n" +
    "            GetSession()->SendActivateTaxiReply(ERR_TAXIPLAYERSHAPESHIFTED);`n"
Edit-Core 'core/src/server/game/Entities/Player/Player.cpp' $taxi (@'
        // Wildcard (patch A1): a flight master takes you out of a shapeshift form instead of refusing, unless you are
        // casting, in Spirit of Redemption, or in a form that allows only its own spells.
        if (IsInDisallowedMountForm() && GetShapeshiftForm() && GetShapeshiftForm() != FORM_SPIRITOFREDEMPTION &&
            !IsNonMeleeSpellCast(false) && sConfigMgr->GetOption<bool>("Wildcard.ShapeshiftItems", true))
            if (SpellShapeshiftFormEntry const* shapeInfo = sSpellShapeshiftFormStore.LookupEntry(GetShapeshiftForm()))
                if (!(shapeInfo->flags1 & SHAPESHIFT_FLAG_CAN_ONLY_CAST_SHAPESHIFT_SPELLS))
                    RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

'@ + $taxi) 'the shapeshift refusal in Player::ActivateTaxiPathTo'
