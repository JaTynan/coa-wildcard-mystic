# Pet talents and abilities reach every permanent pet, part 2 (James, 2 Dec 2026: "all pets benefit from all pet talents
# and abilities where possible", temporary pets excluded; pet audit of 2 Dec, fix group 4):
# 1. Improved Demonic Tactics gave its crit only to warlock demons (their crit passive 35695). It now also raises the crit
#    passive of beasts and of tamed demons, undead, elementals and dragonkin. Their passive splits melee and spell crit:
#    on CoA's ranks the share lands on melee crit only (the talent's modifier is positional).
# 2. Tenacious Companion (a health-for-damage trade) and Endurance Training (pet health) changed only the beast passives.
#    They now change the same passives of tamed demons, undead, elementals and dragonkin.
#    (1 and 2 use the same spell-modifier check as patch 22, and the same setting.)
# 3. Pack Tactics buffed only a tamed pet or a demon. Any permanent pet now counts (the Master of Ghouls ghoul, the
#    Glyph of Eternal Water elemental).
# 4. Necromancer's Touch counted only demons, undead and ghouls. Any permanent pet now counts, as before for the rest.
# 5. Soul Harvest's pet share worked only for the Mystic Enchant copy. The talent itself (86395) now shares it too, the pet
#    gets the all-schools version (the talent's own raises magic damage only and pets mostly hit in melee), and an
#    enslaved creature (beast, demon, undead, dragonkin or elemental; never a player or a vehicle) counts. Its duration
#    now also counts enemies with your Shadow Word: Pain or Devouring Plague, as the tooltip says (James, 2 Dec). Companion SQL: sql/enchants/191-soul-harvest-pet.sql binds the script to 86395.
# Setting: Wildcard.PetTalentsAllKinds (1 = on, 0 = stock) for parts 1 and 2, read once at the first check after start.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp). Works with or without patch 22.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Improved Demonic Tactics, Tenacious Companion, Endurance Training, Pack Tactics, Necromancer's Touch and Soul Harvest reach every permanent pet"

# 1 and 2: the spell-modifier check.
$affect = 'core/src/server/coa/AscensionProfessionSpellAffect.cpp'
Edit-Core $affect "#include <unordered_set>`n" "#include <unordered_map>`n#include <unordered_set>`n#include <vector>`n" 'the unordered_set include'
if (-not ((Get-Content $affect -Raw).Contains("#include `"Config.h`""))) {
    Edit-Core $affect "#include `"DBCStores.h`"`n" "#include `"Config.h`"`n#include `"DBCStores.h`"`n" 'the DBCStores include'
}

$class = @'
// Wildcard (patch 23): Improved Demonic Tactics, Tenacious Companion and Endurance Training change the matching passive of every pet kind,
// not only the warlock demons' crit passive or the beasts' passives. Wildcard.PetTalentsAllKinds = 0: stock.
class wcme_pet_passives_all_kinds : public GlobalScript
{
public:
    wcme_pet_passives_all_kinds()
        : GlobalScript("wcme_pet_passives_all_kinds", {GLOBALHOOK_ON_IS_AFFECTED_BY_SPELL_MOD_CHECK}) { }

    bool OnIsAffectedBySpellModCheck(SpellInfo const* affectSpell, SpellInfo const* checkSpell,
        SpellModifier const* mod) override
    {
        struct Rule { std::vector<uint32> modifiers; flag96 mask; std::vector<uint32> targets; };
        static std::unordered_map<uint64, flag96> const pairs = []
        {
            std::vector<Rule> const rules = {
                // Improved Demonic Tactics (the mask spell_warl_improved_demonic_tactics gives its modifier): the crit
                // passive 06 of beasts and of tamed demons, undead, elementals and dragonkin
                {{54347, 54348, 54349, 1154347, 1154348, 1154349, 1254347, 1254348, 1254349}, flag96(0, 0x2000, 0),
                    {19591, 80242, 80260, 106927, 109375}},
                // Tenacious Companion, health: passive 03 of tamed demons, undead, elementals and dragonkin
                {{970087, 970088, 970089, 970090, 970091, 1210390, 1210391, 1210392, 1210393, 1210394},
                    flag96(0x8000000, 0, 0), {80245, 80263, 106930, 109378}},
                // Endurance Training: the same health passive 03 of the tamed kinds
                {{19583, 19584, 19585, 19586, 19587, 919585, 1319587}, flag96(0x8000000, 0, 0),
                    {80245, 80263, 106930, 109378}},
                // Tenacious Companion, damage: passive 01 of the same kinds
                {{970087, 1210390, 1210391, 1210392, 1210393, 1210394}, flag96(0x2000000, 0, 0),
                    {80247, 80265, 106932, 109380}}};
            std::unordered_map<uint64, flag96> result;
            for (Rule const& rule : rules)
                for (uint32 modifier : rule.modifiers)
                    for (uint32 target : rule.targets)
                        result[PairKey(modifier, target)] = rule.mask;
            return result;
        }();
        auto const found = pairs.find(PairKey(affectSpell->Id, checkSpell->Id));
        if (!mod || found == pairs.end() || mod->type != SPELLMOD_FLAT || mod->mask != found->second)
            return true;
        static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.PetTalentsAllKinds", true);
        return !enabled; // false = this passive is affected
    }
};

class ascension_khazgoroths_blessing : public AllSpellScript

'@
Edit-Core $affect "class ascension_khazgoroths_blessing : public AllSpellScript`n" $class 'the Khazgoroth''s Blessing class'
Edit-Core $affect "    new ascension_khazgoroths_blessing();`n" "    new ascension_khazgoroths_blessing();`n    new wcme_pet_passives_all_kinds(); // Wildcard (patch 23)`n" 'the Khazgoroth''s Blessing registration'

# 3: Pack Tactics.
Edit-Core 'core/src/server/coa/AscensionWildcardReconstruction.cpp' `
    "        if (candidate->getPetType() == HUNTER_PET || candidate->GetCreatureType() == CREATURE_TYPE_DEMON)`n" `
    "        if (candidate->getPetType() == HUNTER_PET || candidate->GetCreatureType() == CREATURE_TYPE_DEMON ||`n            !candidate->isTemporarySummoned()) // Wildcard (patch 23): any permanent pet`n" `
    'the pet check in PackTacticsPet'

# 4: Necromancer's Touch.
$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $enchants "            if (WcmeNamedAny(made, { `"Dominate Undead`", `"Enslave Demon`", `"Raise Dead`", `"Summon Ghoul`" }))`n                return true;`n" @'
            if (WcmeNamedAny(made, { "Dominate Undead", "Enslave Demon", "Raise Dead", "Summon Ghoul" }))
                return true;
        if (Pet* pet = attacker->ToPet()) // Wildcard (patch 23): any permanent pet counts
            if (!pet->isTemporarySummoned())
                return true;

'@ 'the pet check in Necromancer''s Touch (NecromancerPet)'

# 5: Soul Harvest.
Edit-Core $enchants "        Unit* owner = GetTarget();`n        if (owner->IsPet())`n            return;`n        int32 duration = 6000;" @'
        Unit* owner = GetTarget();
        if (owner->IsPet() || (owner->IsCreature() && owner->IsCharmed()))
            return;
        int32 duration = 6000;
'@ 'the start of Soul Harvest''s HandleApply'
Edit-Core $enchants "        if (Player* player = owner->ToPlayer())`n            if (Pet* pet = player->GetPet())`n                if (Aura* petAura = owner->AddAura(GetId(), pet))" @'
        // Wildcard (patch 23): the talent (86395) shares too, the pet gets the all-schools copy 1436395, and an enslaved
        // demon counts as the pet.
        Unit* pet = owner->ToPlayer() ? static_cast<Unit*>(owner->ToPlayer()->GetPet()) : nullptr;
        if (!pet)
            if (Unit* charm = owner->GetCharm(); charm && charm->IsCreature() && !charm->IsVehicle() &&
                charm->GetCharmerGUID() == owner->GetGUID())
                switch (charm->GetCreatureType())
                {
                    case CREATURE_TYPE_BEAST: case CREATURE_TYPE_DEMON: case CREATURE_TYPE_UNDEAD:
                    case CREATURE_TYPE_DRAGONKIN: case CREATURE_TYPE_ELEMENTAL: pet = charm; break;
                    default: break;
                }
        if (pet)
                if (Aura* petAura = owner->AddAura(1436395, pet))
'@ 'the pet share in Soul Harvest''s HandleApply'

Edit-Core $enchants @'
        for (AuraEffect const* dot : enemy->GetAuraEffectsByType(SPELL_AURA_PERIODIC_DAMAGE))
            if (dot->GetCasterGUID() == warlock->GetGUID() &&
                WcmeNamedAny(dot->GetSpellInfo(), { "Corruption", "Curse of Agony", "Immolate" }))
                return true;
'@ @'
        // Wildcard (patch 23): Shadow Word: Pain and Devouring Plague count too, as the tooltip says (Devouring Plague
        // is a leech, not a periodic damage aura).
        for (AuraType const type : { SPELL_AURA_PERIODIC_DAMAGE, SPELL_AURA_PERIODIC_LEECH })
            for (AuraEffect const* dot : enemy->GetAuraEffectsByType(type))
                if (dot->GetCasterGUID() == warlock->GetGUID() && WcmeNamedAny(dot->GetSpellInfo(),
                    { "Corruption", "Curse of Agony", "Immolate", "Shadow Word: Pain", "Devouring Plague" }))
                    return true;
'@ 'the afflicted check in Soul Harvest (spell_wcme_soul_harvest::Afflicted)'
