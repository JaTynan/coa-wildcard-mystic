# Pet owners' rolls lean toward pet talents and abilities (James, 11 Dec 2026: with Dominate Undead, Tether
# Elemental or another pet of his, a Scroll of Fortune reroll should favour the Beast Mastery, Demonology and Unholy
# pet talents; he chose a separate, tunable weight over more tooltip-link rows). A Wildcard roll (level-up, Scroll of
# Fortune reroll, rapid roll, bot draft: RollLevelEntry) scores each candidate against the build. Only the four
# taming abilities other than Tame Beast had pet links, and those come from tooltip text
# (ascension_wildcard_tooltip_links, +40). Tame Beast, the warlock summons, Master of Ghouls and Summon Water Elemental
# had none, and about 25 pet talents
# and abilities were linked to no pet at all, so they came up only in the random share of rolls.
# Now a new synergy kind, "pet", adds Wildcard.Synergy.PetWeight for each pair of a known permanent-pet ability and a
# candidate pet talent or ability, once per candidate however many pets the build has; while the build has no pet,
# its pet talents pull each pet ability the same way, also once. Pet owners: Tame Beast Abilities, Dominate Undead, Tame
# Dragonkin, Enslave Demon, Tether Elemental, Summon Imp, Voidwalker, Succubus, Felhunter and Felguard, and Raise Dead
# only together with Master of Ghouls (the permanent ghoul). Summon Water Elemental is left out: without Glyph of
# Eternal Water, which is never rolled, it is a timed summon, and patch 19 keeps those out. Pet talents that work on any
# permanent pet (patch 19) pair with every owner; Improved Imp, Empowered Imp, Improved Succubus, Demonic Brutality,
# Improved Felhunter, Master Summoner, Demonic Empowerment, Master Demonologist (its bonus depends on the demon) and
# Dark Pact and Mana Feed (a demon's mana; tamed pets use focus) only with their own summons. A pair the tooltip links
# already score is not scored twice. With talents needing a target (Wildcard.Synergy.TalentsNeedTarget), a pet talent
# also counts a known pet owner as its target, and one with no other target needs a pet owner, so builds without a pet
# no longer roll talents that do nothing for them; talents that also help the player (Serpent's Swiftness, Catlike
# Reflexes, Thick Hide, Endurance Training, Demonic Tactics, Demonic Resilience, Fel Vitality, Ravenous Dead) still do.
# The roll log names the reason "pet talent for your pet".
# 0 = off and exactly the old rolls. Read with the other synergy settings, at start and on .reload config.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Wildcard rolls lean toward pet talents and abilities for pet owners (Wildcard.Synergy.PetWeight)"
$header = 'core/src/server/coa/AscensionWildcard.h'
$source = 'core/src/server/coa/AscensionWildcard.cpp'

Edit-Core $header "    std::uint32_t TooltipWeight = 3;`n    bool TalentsNeedTarget = true;`n" @'
    std::uint32_t TooltipWeight = 3;
    std::uint32_t PetWeight = 0; // Wildcard (patch B5)
    bool TalentsNeedTarget = true;

'@ 'the TooltipWeight setting in SynergySettings'

Edit-Core $header "    Tooltip,`n    Tag`n};`n" @'
    Tooltip,
    Tag,
    Pet // Wildcard (patch B5)
};

'@ 'the SynergyKind values'

Edit-Core $source @'
    settings.TooltipWeight = weight("Wildcard.Synergy.TooltipWeight", settings.TooltipWeight);
    settings.TalentsNeedTarget = sConfigMgr->GetOption<bool>("Wildcard.Synergy.TalentsNeedTarget",
        settings.TalentsNeedTarget);
    settings.LogRolls = sConfigMgr->GetOption<bool>("Wildcard.Synergy.LogRolls", settings.LogRolls);
    LOG_INFO("coa", "Wildcard synergy settings: chance {}%, weights link {}, related {}, specialization {}, school {}, "
        "tooltip {}; talents need a target {}, roll reasons logged {}", settings.ChancePercent, settings.LinkWeight,
        settings.RelatedWeight, settings.SpecTagWeight, settings.SchoolTagWeight, settings.TooltipWeight,
        settings.TalentsNeedTarget, settings.LogRolls);
'@ @'
    settings.TooltipWeight = weight("Wildcard.Synergy.TooltipWeight", settings.TooltipWeight);
    settings.PetWeight = weight("Wildcard.Synergy.PetWeight", settings.PetWeight); // Wildcard (patch B5)
    settings.TalentsNeedTarget = sConfigMgr->GetOption<bool>("Wildcard.Synergy.TalentsNeedTarget",
        settings.TalentsNeedTarget);
    settings.LogRolls = sConfigMgr->GetOption<bool>("Wildcard.Synergy.LogRolls", settings.LogRolls);
    LOG_INFO("coa", "Wildcard synergy settings: chance {}%, weights link {}, related {}, specialization {}, school {}, "
        "tooltip {}, pet {}; talents need a target {}, roll reasons logged {}", settings.ChancePercent,
        settings.LinkWeight, settings.RelatedWeight, settings.SpecTagWeight, settings.SchoolTagWeight,
        settings.TooltipWeight, settings.PetWeight, settings.TalentsNeedTarget, settings.LogRolls);
'@ 'the synergy settings loader (LoadSynergySettings)'

Edit-Core $source "        case SynergyKind::Tooltip:`n            return `"named in talent tooltip`";`n" @'
        case SynergyKind::Tooltip:
            return "named in talent tooltip";
        case SynergyKind::Pet: // Wildcard (patch B5)
            return "pet talent for your pet";

'@ 'the tooltip reason in ReasonName'

Edit-Core $source "namespace`n{`ntemplate <typename Visit>`nvoid VisitSynergy(" @'
namespace
{
// Wildcard (patch B5): pet talents and abilities, and the Wildcard entries that give a permanent pet.
struct OwnPetBoost
{
    std::uint32_t Entry;
    std::array<std::uint32_t, 5> Owners;
};

constexpr std::array<std::uint32_t, 10> PET_OWNER_ENTRIES = { 40308, 41916, 41953, 41963, 42032, 40051, 42113,
    42072, 42071, 42111 };
constexpr std::uint32_t RAISE_DEAD_ENTRY = 41925;
constexpr std::uint32_t MASTER_OF_GHOULS_ENTRY = 41978;

constexpr std::array<std::uint32_t, 36> ANY_PET_BOOSTS = {
    40635, 40638, 40636, 40637, 40639, 40640, 40634, 40825, 40826, 40827, 40828, 40976, 41011, 40977, 40679, 40843,
    40979, 40269, 40632, 40633, 40017, 40286, 40075, 37354,
    40594, 40598, 40599, 40888, 40601, 40721, 40887, 40890, 40726,
    41052, 41985, 41913 };

constexpr std::array<OwnPetBoost, 10> OWN_PET_BOOSTS = { {
    { 40588, { 40051 } },
    { 40935, { 40051 } },
    { 40595, { 42072 } },
    { 40591, { 42113 } },
    { 40882, { 42071 } },
    { 40593, { 40051, 42113, 42072, 42071, 42111 } },
    { 40886, { 40051, 42113, 42072, 42071, 42111 } },
    { 40596, { 40051, 42113, 42072, 42071, 42111 } },
    { 40573, { 40051, 42113, 42072, 42071, 42111 } },
    { 40600, { 40051, 42113, 42072, 42071, 42111 } } } };

constexpr std::array<std::uint32_t, 8> PET_TALENTS_ALSO_FOR_YOU = { 40828, 40827, 40638, 40635, 40721, 40726, 40594,
    41052 };

bool IsPetOwnerEntry(std::uint32_t entryId)
{
    return std::find(PET_OWNER_ENTRIES.begin(), PET_OWNER_ENTRIES.end(), entryId) != PET_OWNER_ENTRIES.end();
}

bool IsPetBoostEntry(std::uint32_t entryId)
{
    return std::find(ANY_PET_BOOSTS.begin(), ANY_PET_BOOSTS.end(), entryId) != ANY_PET_BOOSTS.end() ||
        std::any_of(OWN_PET_BOOSTS.begin(), OWN_PET_BOOSTS.end(),
            [entryId](OwnPetBoost const& boost) { return boost.Entry == entryId; });
}

template <typename Build>
bool OwnsGhoul(Build const& build)
{
    return std::find(build.begin(), build.end(), RAISE_DEAD_ENTRY) != build.end() &&
        std::find(build.begin(), build.end(), MASTER_OF_GHOULS_ENTRY) != build.end();
}

bool PetBoostServes(std::uint32_t boostId, std::uint32_t ownerId, bool ghoulOwned = false)
{
    if (ghoulOwned && ownerId == RAISE_DEAD_ENTRY)
        return std::find(ANY_PET_BOOSTS.begin(), ANY_PET_BOOSTS.end(), boostId) != ANY_PET_BOOSTS.end();
    if (!ownerId || !IsPetOwnerEntry(ownerId))
        return false;
    if (std::find(ANY_PET_BOOSTS.begin(), ANY_PET_BOOSTS.end(), boostId) != ANY_PET_BOOSTS.end())
        return true;
    for (OwnPetBoost const& boost : OWN_PET_BOOSTS)
        if (boost.Entry == boostId)
            return std::find(boost.Owners.begin(), boost.Owners.end(), ownerId) != boost.Owners.end();
    return false;
}

template <typename Visit>
void VisitSynergy(
'@ 'the start of VisitSynergy'

Edit-Core $source "    auto const tags = tables.SynergyTags.find(candidate);`n    for (std::uint32_t known : build)`n" @'
    auto const tags = tables.SynergyTags.find(candidate);
    // Wildcard (patch B5): pet weight once per candidate, and owners pulled only while the build has no pet.
    bool const ghoulOwned = OwnsGhoul(build);
    bool const ownerKnown = ghoulOwned || std::any_of(build.begin(), build.end(), IsPetOwnerEntry);
    bool const petCandidate = synergy.PetWeight && (IsPetBoostEntry(candidate) || IsPetOwnerEntry(candidate));
    bool petScored = false;
    for (std::uint32_t known : build)

'@ 'the build loop in VisitSynergy'

Edit-Core $source @'
        if (mentioned != tables.Mentioned.end() && mentioned->second.contains(known))
            visit(SynergyReason{ known, SynergyKind::Tooltip, 0, synergy.TooltipWeight });

'@ @'
        if (mentioned != tables.Mentioned.end() && mentioned->second.contains(known))
            visit(SynergyReason{ known, SynergyKind::Tooltip, 0, synergy.TooltipWeight });
        else if (petCandidate && !petScored && (PetBoostServes(candidate, known, ghoulOwned) ||
                     (!ownerKnown && PetBoostServes(known, candidate))))
        {
            petScored = true;
            visit(SynergyReason{ known, SynergyKind::Pet, 0, synergy.PetWeight });
        }

'@ 'the tooltip reason in VisitSynergy'

Edit-Core $source @'
        return (!linkedTargets && !namedTargets) || (linkedTargets && anyKnown(links->second)) ||
            (namedTargets && anyKnown(mentioned->second));
'@ @'
        // Wildcard (patch B5): a known pet owner is a pet talent's target too.
        bool const petTalent = synergy.PetWeight && IsPetBoostEntry(entry.EntryId) &&
            std::find(PET_TALENTS_ALSO_FOR_YOU.begin(), PET_TALENTS_ALSO_FOR_YOU.end(), entry.EntryId) ==
                PET_TALENTS_ALSO_FOR_YOU.end();
        bool const petKnown = petTalent && std::any_of(known.begin(), known.end(),
            [&entry, &known](std::uint32_t id) { return PetBoostServes(entry.EntryId, id, OwnsGhoul(known)); });
        return (!linkedTargets && !namedTargets && !petTalent) || (linkedTargets && anyKnown(links->second)) ||
            (namedTargets && anyKnown(mentioned->second)) || petKnown;
'@ 'the talent target check in RollLevelEntry'
