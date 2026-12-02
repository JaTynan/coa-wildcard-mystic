# Pet talents and abilities reach every permanent pet (James, 2 Dec 2026: "all pets benefit from all pet talents and
# abilities where possible", overriding beast-only or demon-only tooltips; temporary pets excluded). Pet audit of 2 Dec:
# 1. A Wildcard Hero's summoned pets (warlock demons, the Master of Ghouls ghoul, the permanent water elemental) were not
#    permanent pets (Pet::IsPermanentPetFor: the class checks answer no for class 10), so CastPetAuras skipped them and
#    pet-talent auras such as Focused Fire, Kindred Spirits and Spirit Bond never reached them. A Hero now counts a
#    summoned demon, undead or the permanent water elemental as permanent, as a warlock, death knight or mage would.
# 2. Spells whose data names only some creature types now accept any pet: Intimidation, Bestial Wrath, Spirit Bond's
#    and Kindred Spirits rank 1's pet auras, Soul Link, Unholy Frenzy, Ghoul Frenzy, Dark Domination, Dark Pact and
#    Demonic Synergy's buffs (TargetCreatureType 0, the pattern stock uses for Dismiss Pet), and the CoA copies of the
#    same spells (the 11xxxxx/12xxxxx class versions, the Aroy versions and the Mystic Enchant versions), which kept
#    their beast-only or demon-only limits, plus CoA's beast-only copies of Mend Pet, Eyes of the Beast and Unrelenting
#    Wrath, and the demon-only Demonic Influence pet buffs and the spell that clears them.
# 3. (3 Dec, pet tooltip audit) No pet learned its family passives. The core builds each family's passive list from
#    the family skill lines and skips any passive with a spell level (DBCStores.cpp, stock data has 0 there); in CoA's
#    Spell.dbc every family passive has spell level 1 (the tamed pet passives 01-10, the warlock demon passives, the
#    undead ones, the hunter pet scaling 34902-34904), so the lists came out empty for every family but one. So pets
#    never had their damage, crit, armour and speed passives, and every talent that works through them (Unleashed
#    Fury, Ferocity, Frenzy, Endurance Training, Demonic Tactics, Unholy Power, Serpent's Swiftness's cast speed and
#    others) had nothing to change, and warlock demons never took their owner's stats (their scaling auras 34947 and
#    34956-34958 come only from the family list). Level 1 now counts as no level, as stock intends. CoA's 90% area
#    avoidance passives stay out, because the core already gives the ghoul and summoned demons their own.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: pet talents and abilities reach every permanent pet"

$pet = 'core/src/server/game/Entities/Pet/Pet.cpp'
Edit-Core $pet "            else`n                return IsAscensionClass(owner->getClass());`n" @'
            else if (owner->getClass() == CLASS_HERO) // Wildcard (patch 19): a Hero's demons, ghoul and water elemental,
                return !isTemporarySummoned() &&      // never a timed summon (James: temporary pets are excluded)
                    (GetCreatureTemplate()->type == CREATURE_TYPE_DEMON || GetCreatureTemplate()->type == CREATURE_TYPE_UNDEAD ||
                    GetStockPetEntry(GetEntry()) == NPC_WATER_ELEMENTAL_PERM);
            else
                return IsAscensionClass(owner->getClass());

'@ 'the fallback in Pet::IsPermanentPetFor'

$fixes = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
$anchor = "void SpellMgr::LoadSpellInfoCorrections()`n{`n    uint32 oldMSTime = getMSTime();`n"
$fix = @'

    // Wildcard (patch 19): these pet spells accept every permanent pet, not only the creature types their data names.
    ApplySpellFix({
        19577, 1119577, 1219577, 619577,            // Intimidation (and CoA's copies)
        19574, 619574, 1119574, 1219574,            // Bestial Wrath
        19579, 24529, 1119579, 1124529,             // Spirit Bond pet auras
        57447, 1157447,                             // Kindred Spirits rank 1 pet aura
        19028, 1119028, 1219028, 1469028, 619028,   // Soul Link
        91232, 1441232,                             // Unholy Frenzy
        63560, 1163560, 1263560,                    // Ghoul Frenzy
        285158, 983221, 1589139,                    // Dark Domination
        18220, 18221, 18937, 18938, 27265, 59092,   // Dark Pact
        1118220, 1118937, 1118938, 1127265, 1159092, 1218220, 618220, // Dark Pact (CoA copies)
        283399, 283400, 965655, 965656,             // Demonic Synergy buffs
        818058, 1100136, 1103111, 1103661, 1103662, 1113542, 1113543, 1113544, 1127046, 1148989, 1148990, 600136, // Mend Pet copies
        965289, 984913, 1570349,                    // Unrelenting Wrath copies (beast or beast+dragonkin)
        1101002,                                    // Eyes of the Beast copy
        272727, 272729, 965314, 1570975, 272726     // Demonic Influence pet buffs and their clean-up
        }, [](SpellInfo* spellInfo)
    {
        spellInfo->TargetCreatureType = 0;
    });
'@
Edit-Core $fixes $anchor ($anchor + $fix) 'LoadSpellInfoCorrections'

# 3. Family passives with spell level 1 load.
Edit-Core 'core/src/server/game/DataStores/DBCStores.cpp' "                if (spellEntry->SpellLevel)`n" `
    ("                // Wildcard (patch 19): CoA gives every family passive level 1. CoA's 90% area avoidance passives`n" +
     "                // (80252 undead, 80199 demon) are left out: the core already gives the ghoul and the summoned demons`n" +
     "                // their own (62137, 32233), and the two multiply to 99%.`n" +
     "                if (spellEntry->SpellLevel > 1 || spellEntry->Id == 80252 || spellEntry->Id == 80199)`n") `
    'the spell level check on family passives in LoadDBCStores'
