# Power of the Elements works, for every permanent pet (James, 2 Dec 2026: "if there is a fallback option use it ... each
# elemental family gets a different buff that also has a general fallback for enslaved elementals"; pet audit group 7).
# The shaman talent (423785, 423822-423825) is a copy of Master Demonologist's layout with no rows, so it did nothing.
# Companion SQL sql/enchants/202-power-of-the-elements.sql gives each rank a pet-0 row with its "other elementals" buff
# (420140-420144), which the core casts on any permanent pet (and an enslaved creature). This script swaps that buff for
# the element's own when the pet is an elemental of that element, by creature family (CreatureFamily.dbc 301-343):
#   Fire 420100+rank: Fire, Magma, Bound/Unbound Fire, Fire Revenant, Fire Ascendant, Pandaren Fire Spirit
#   Water 420110+rank: Water, Ice, Steam, Bound/Unbound Water, Water/Sea/Ice Revenant, Water/Ice Ascendant, Pandaren Water
#   Air 420120+rank: Air, Bound/Unbound Air, Unbound Lightning, Air Revenant, Air Ascendant, Pandaren Air Spirit, Djinn
#   Earth 420130+rank: Earth, Sand, Bound/Unbound Earth, Earth Revenant, Earth Ascendant, Pandaren Earth, Gemstone
#     Colossus, Geode
# Every other pet keeps the "other elementals" buff. Magma, Ice, Steam, Sand, Lightning, Djinn, Gemstone Colossus and
# Geode are placed by their names (a guess, flagged for review). The swap is applied in the three places the core turns a
# pet aura into a spell (cast, remove on pet change, and the "is this a pet aura" check used when saving the pet).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Power of the Elements gives an elemental pet its element's buff, any other pet the general one"

$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
Edit-Core $unit "void Unit::AddPetAura(PetAura const* petSpell)`n{`n" (@'
// Power of the Elements (patch 31): the pet aura rows give every pet the "other elementals" buff (420140-420144); an
// elemental pet gets its element's buff of the same rank instead, by creature family.
static uint32 WcmePetAuraFor(PetAura const* petAura, Unit const* pet)
{
    uint32 const auraId = petAura->GetAura(pet->GetEntry());
    if (auraId < 420140 || auraId > 420144)
        return auraId;
    Creature const* creature = pet->ToCreature();
    CreatureTemplate const* info = creature ? creature->GetCreatureTemplate() : nullptr;
    if (!info)
        return auraId;
    uint32 const rank = auraId - 420140;
    switch (info->family)
    {
        case 303: case 305: case 315: case 320: case 328: case 335: case 342:
            return 420100 + rank; // fire
        case 304: case 306: case 316: case 321: case 323: case 329: case 330: case 332: case 336: case 337: case 343:
            return 420110 + rank; // water
        case 301: case 313: case 317: case 322: case 326: case 333: case 340: case 345:
            return 420120 + rank; // air
        case 302: case 307: case 314: case 318: case 327: case 334: case 341: case 346: case 347:
            return 420130 + rank; // earth
        default:
            return auraId;
    }
}

'@ + "void Unit::AddPetAura(PetAura const* petSpell)`n{`n") 'the start of Unit::AddPetAura'
Edit-Core $unit 'pet->RemoveAurasDueToSpell(petSpell->GetAura(pet->GetEntry()));' `
    'pet->RemoveAurasDueToSpell(WcmePetAuraFor(petSpell, pet)); // Wildcard: patch 31' 'the pet line in Unit::RemovePetAura'
Edit-Core $unit 'charm->RemoveAurasDueToSpell(petSpell->GetAura(charm->GetEntry()));' `
    'charm->RemoveAurasDueToSpell(WcmePetAuraFor(petSpell, charm)); // Wildcard: patch 31' 'the charm line in Unit::RemovePetAura'
Edit-Core $unit '    uint32 auraId = aura->GetAura(GetEntry());' `
    '    uint32 auraId = WcmePetAuraFor(aura, this); // Wildcard: patch 31' 'the aura lookup in Unit::CastPetAura'
Edit-Core $unit '        if (petAura->GetAura(GetEntry()) == aura->GetId())' `
    '        if (WcmePetAuraFor(petAura, this) == aura->GetId()) // Wildcard: patch 31' 'the aura lookup in Unit::IsPetAura'
