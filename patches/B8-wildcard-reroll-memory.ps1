# Rerolls stop bringing the same talents back (James, 11 Dec 2026: "I rolled the same talent 6 times in 30 rerolls
# when I had 0 spells that benefited from it", and core talents for his builds did not come up in 100 rerolls).
# Two causes in RollLevelEntry (AscensionWildcard.cpp):
#   - A Scroll of Fortune reroll excludes only the one entry it just removed (core.wildcard.unlearned, index 0), so the
#     entry removed one reroll earlier is back in the pool at once and rerolls bounce between two or three entries.
#   - 62% of rolls draw by synergy score, and one talent can hold most of it: a tooltip match is worth 40 (settings, 2
#     Dec) against 1 to 3 for the other links, and the tooltip links are found by name in the tooltip text, so a
#     mechanic word ("Fear", "Silence", "Disarm") links a talent to an ability it does nothing for.
# Now:
#   - Wildcard.RerollMemory: the last N talents and the last N abilities you rerolled away with a Scroll of Fortune,
#     per specialization, are not rolled at all (level-up rolls included) until they drop off that list (player settings
#     core.wildcard.rerolled.talents/.abilities: only core.* settings are saved, so it survives logout; a prestige
#     clears it). A skill card for one of them still rolls it, rapid rolling skips them too (never the entries or tags
#     asked for) and remembers every entry it skips, and when the memory would leave nothing to roll, the roll ignores
#     it. Random bots reroll misfits through the same unlearn (CoaWildcard.cpp RerollMisfits), so their drafts keep
#     those out too; a rebuild's prestige clears it. 0 = off, at most 50.
#   - Wildcard.Synergy.MaxSharePercent: in a synergy draw no entry takes more than this share of the draw; the share
#     it loses goes to an even draw from the whole pool. 0 or 100 = off (the old draw, the same random numbers).
# Read at each roll (a player action, or a bot draft).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Wildcard rerolls remember what you rerolled away; one entry's share of a synergy draw is capped"
$source = 'core/src/server/coa/AscensionWildcard.cpp'

Edit-Core $source @'
    std::vector<std::uint32_t> const build(known.begin(), known.end());
    std::vector<std::uint32_t> weights;
    std::uint32_t total = 0;
    for (Entry const* candidate : candidates)
        total += weights.emplace_back(SynergyScore(tables, candidate->EntryId, build, synergy));
    std::size_t index = 0;
    bool const synergyRoll = total && random(100) < synergy.ChancePercent;
    if (synergyRoll)
    {
        std::uint32_t roll = random(total);
        while (roll >= weights[index])
            roll -= weights[index++];
    }
    else
        index = random(std::uint32_t(candidates.size()));
'@ @'
    std::vector<std::uint32_t> const build(known.begin(), known.end());
    std::vector<std::uint32_t> weights;
    std::uint32_t total = 0;
    for (Entry const* candidate : candidates)
        total += weights.emplace_back(SynergyScore(tables, candidate->EntryId, build, synergy));
    // Wildcard (patch B8): no entry takes more than Wildcard.Synergy.MaxSharePercent of a synergy draw; the share it
    // loses goes to an even draw from the whole pool.
    std::uint32_t const drawn = total;
    std::uint32_t const maxShare = std::min<std::uint32_t>(100,
        sConfigMgr->GetOption<uint32>("Wildcard.Synergy.MaxSharePercent", 0));
    if (maxShare && maxShare < 100 && total)
    {
        std::uint32_t const cap = std::max<std::uint32_t>(1, std::uint32_t(std::uint64_t(total) * maxShare / 100));
        total = 0;
        for (std::uint32_t& weight : weights)
            total += weight = std::min(weight, cap);
    }
    std::size_t index = 0;
    bool synergyRoll = total && random(100) < synergy.ChancePercent;
    if (synergyRoll)
    {
        std::uint32_t roll = random(drawn);
        synergyRoll = roll < total;
        if (synergyRoll)
            while (roll >= weights[index])
                roll -= weights[index++];
        else
            index = random(std::uint32_t(candidates.size()));
    }
    else
        index = random(std::uint32_t(candidates.size()));
'@ 'the synergy draw in RollLevelEntry'

Edit-Core $source "char const* RapidRollAbilities(Player* player, Request const& request)`n{`n" @'
// Wildcard (patch B8): the entries a Scroll of Fortune rerolled away, newest first, per specialization and kind.
constexpr std::uint32_t REROLL_MEMORY_LIMIT = 50;

constexpr char REROLLED_TALENTS_SETTING[] = "core.wildcard.rerolled.talents";
constexpr char REROLLED_ABILITIES_SETTING[] = "core.wildcard.rerolled.abilities";

std::string RerolledSource(Player const* player, bool talent)
{
    return SpecSource(player, talent ? REROLLED_TALENTS_SETTING : REROLLED_ABILITIES_SETTING);
}

std::uint32_t RerollMemory()
{
    return std::min(REROLL_MEMORY_LIMIT, sConfigMgr->GetOption<uint32>("Wildcard.RerollMemory", 0));
}

void RememberReroll(Player* player, uint32 entryId, bool talent)
{
    std::uint32_t const memory = RerollMemory();
    if (!memory || !entryId)
        return;
    std::string const source = RerolledSource(player, talent);
    std::vector<uint32> kept{ entryId };
    for (std::size_t index = 0; index < REROLL_MEMORY_LIMIT && kept.size() < memory; ++index)
        if (uint32 const stored = SettingAt(player, source, index); stored && stored != entryId)
            kept.push_back(stored);
    for (std::size_t index = 0; index < REROLL_MEMORY_LIMIT; ++index)
        if (index < kept.size() || SettingAt(player, source, index))
            player->UpdatePlayerSetting(source, uint32(index), index < kept.size() ? kept[index] : 0);
}

std::unordered_set<uint32> RecentlyRerolledSpells(Player const* player, std::vector<Slot> const& carded)
{
    std::unordered_set<uint32> spells;
    std::uint32_t const memory = RerollMemory();
    for (bool talent : { false, true })
    {
        std::string const source = RerolledSource(player, talent);
        for (std::size_t index = 0; index < memory; ++index)
            if (uint32 const entryId = SettingAt(player, source, index))
                if (std::none_of(carded.begin(), carded.end(),
                        [entryId](Slot const& card) { return card.EntryId == entryId; }))
                    if (std::vector<std::uint32_t> const ranks = RankSpellsOf(entryId); !ranks.empty())
                        spells.insert(ranks.front());
    }
    return spells;
}

char const* RapidRollAbilities(Player* player, Request const& request)
{

'@ 'the start of RapidRollAbilities'

Edit-Core $source @'
    std::optional<Slot> const rolled = RollLevelEntry(Loaded, slots, player->GetLevel(),
        FirstSetting(player, SpecSource(player, UNLEARNED_SETTING)),
        [](uint32 bound) { return urand(0, bound - 1); },
        [player](uint32 spellId) { return InAbilityPool(spellId) && CanTake(player, spellId); },
        CardedEntries(Loaded, cards, player->GetLevel()), synergy, &trace);
'@ @'
    // Wildcard (patch B8): what Scrolls of Fortune rerolled away lately is left out while anything else can roll.
    std::vector<Slot> const carded = CardedEntries(Loaded, cards, player->GetLevel());
    std::unordered_set<uint32> const recent = RecentlyRerolledSpells(player, carded);
    auto const roll = [&](bool skipRecent)
    {
        return RollLevelEntry(Loaded, slots, player->GetLevel(),
            FirstSetting(player, SpecSource(player, UNLEARNED_SETTING)),
            [](uint32 bound) { return urand(0, bound - 1); },
            [player, &recent, skipRecent](uint32 spellId)
            {
                return InAbilityPool(spellId) && CanTake(player, spellId) && !(skipRecent && recent.contains(spellId));
            },
            carded, synergy, &trace);
    };
    std::optional<Slot> rolled = roll(true);
    if (!rolled && !recent.empty())
        rolled = roll(false);

'@ 'the roll in RollAbilities'

Edit-Core $source "    player->UpdatePlayerSetting(SpecSource(player, UNLEARNED_SETTING), 0, entryId);`n" @'
    player->UpdatePlayerSetting(SpecSource(player, UNLEARNED_SETTING), 0, entryId);
    RememberReroll(player, entryId, talent); // Wildcard (patch B8)

'@ 'the unlearned entry in UnlearnWithScroll'

Edit-Core $source "        *trace = { synergyRoll ? RollSource::Synergy : RollSource::Random, weights[index], total,`n" @'
        *trace = { synergyRoll ? RollSource::Synergy : RollSource::Random, weights[index], drawn, // patch B8

'@ 'the roll trace in RollLevelEntry'

Edit-Core $source @'
    RapidRoll const rapid = AscensionWildcard::RollRapidly(Loaded, slots, level,
        FirstSetting(player, SpecSource(player, UNLEARNED_SETTING)), request.Rapid, scrolls, RandomBelowBound,
        [player](uint32 spellId) { return InAbilityPool(spellId) && CanTake(player, spellId); }, synergy, &trace);
'@ @'
    // Wildcard (patch B8): rapid rolls respect the reroll memory too, never for the entries asked for.
    std::vector<Slot> desired;
    for (std::uint32_t entryId : request.Rapid.DesiredIds)
        desired.push_back(Slot{ entryId });
    std::unordered_set<uint32> recent = RecentlyRerolledSpells(player, desired);
    std::erase_if(recent, [&request](uint32 spellId)
    {
        auto const tags = Loaded.SpellTags.find(spellId);
        return tags != Loaded.SpellTags.end() && std::any_of(tags->second.begin(), tags->second.end(),
            [&request](std::uint32_t tag)
            {
                return std::find(request.Rapid.DesiredTags.begin(), request.Rapid.DesiredTags.end(), tag) !=
                    request.Rapid.DesiredTags.end();
            });
    });
    auto const rollRapidly = [&](bool skipRecent)
    {
        return AscensionWildcard::RollRapidly(Loaded, slots, level,
            FirstSetting(player, SpecSource(player, UNLEARNED_SETTING)), request.Rapid, scrolls, RandomBelowBound,
            [player, &recent, skipRecent](uint32 spellId)
            {
                return InAbilityPool(spellId) && CanTake(player, spellId) && !(skipRecent && recent.contains(spellId));
            },
            synergy, &trace);
    };
    RapidRoll rapid = rollRapidly(true);
    if (!rapid.Rolled && !recent.empty())
        rapid = rollRapidly(false);

'@ 'the rapid roll in RapidRollAbilities'

Edit-Core $source "        player->UpdatePlayerSetting(SpecSource(player, UNLEARNED_SETTING), 0, rapid.LastSkipped);`n" @'
        player->UpdatePlayerSetting(SpecSource(player, UNLEARNED_SETTING), 0, rapid.LastSkipped);
    for (std::uint32_t skippedEntry : rapid.Skipped)
        RememberReroll(player, skippedEntry, talent); // Wildcard (patch B8)

'@ 'the last skipped entry in RapidRollAbilities'

Edit-Core 'core/src/server/coa/AscensionWildcard.h' "    std::uint32_t LastSkipped = 0;`n" @'
    std::uint32_t LastSkipped = 0;
    std::vector<std::uint32_t> Skipped; // Wildcard (patch B8): every entry a rapid roll passed over, in order

'@ 'LastSkipped in RapidRoll'

Edit-Core $source "        rapid.LastSkipped = entry->EntryId;`n" @'
        rapid.LastSkipped = entry->EntryId;
        rapid.Skipped.push_back(entry->EntryId); // Wildcard (patch B8)

'@ 'the skipped entry in RollRapidly'

Edit-Core $source "    player->UpdatePlayerSetting(SpecSettingSource(CLAIMED_REWARDS_SETTING, spec), LEVELING_CLAIMS, 0);`n" @'
    player->UpdatePlayerSetting(SpecSettingSource(CLAIMED_REWARDS_SETTING, spec), LEVELING_CLAIMS, 0);
    for (char const* source : { REROLLED_TALENTS_SETTING, REROLLED_ABILITIES_SETTING }) // Wildcard (patch B8)
        ClearSetting(player, SpecSettingSource(source, spec));

'@ 'the setting reset in the prestige of a specialization'
