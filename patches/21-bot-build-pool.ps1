# Cheap bot rebuilds (James, 9 Dec 2026; thread "Make bot rebuilds cheap", handoff #412 lag item). Each level-bracket
# rebuild of a Wildcard Hero bot drafted its whole build from scratch on the world thread: 1,024 draws of starting
# abilities, every roll of every level one by one (each saved and logged), then up to 8 rerolls of misfits, each
# followed by a full draft again. That costs about 1 s a rebuild (5 Dec finding; the 9 Dec monitor table was cut off).
#
# Now a full rebuild (PlayerbotFactory::Randomize, not a level-up) of a bot with no build left (a new bot, or one moved
# below the level of its rolls, where the old code drafted everything) copies a pooled build instead. A bot moved up
# keeps its rolls, starting abilities included, as before. Each archetype and
# build of SQUID's table (CoaWildcardPicks.cpp, the example builds on the website) keeps up to
# AiPlayerbot.WildcardBuildPool variants, drafted the way a bot levels from 1 to 80 with the server's own roll rules
# (RollStartingAbilities and RollLevelEntry, the realm's synergy settings), each roll the best of a few draws for the
# build. A variant fixes the build's core picks; the rest come from the draws, so two bots of one build differ in a
# few slots (James, 9 Dec). The pool lives in memory: it is drafted again after every restart, so new abilities join
# it by themselves. A build's first rebuild drafts a variant (one draft without saves); later ones copy a random
# variant in one save, and while it has fewer than the setting one rebuild in four drafts another. 0 = off.
#
# Gear is pooled the same way (part 4, AiPlayerbot.WildcardGearPool): sets of what the regular search gave bots of
# the same stat path, style, level and faction, copied on later rebuilds.
#
# Every full rebuild also logs its time per step to the `playerbots.rebuild` logger (Rebuilds.log): the build step
# (pool copy or draft), gear and the whole rebuild, plus every other step's ms (part 5), so the next fix rests on
# numbers.
#
# Needs 20-bots.ps1 first (runs before 22-99; 43 and 44 anchor on DraftWildcardBuild and TakeDueWildcardPath, left
# whole here). Settings in server-settings.txt. Run by the build from the workspace root. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "SQUID changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bot rebuilds copy a pooled Wildcard build (AiPlayerbot.WildcardBuildPool) and log their step times"

# 1. Core: what a draft outside a player needs, and writing a drafted build in one go.
$header = 'core/src/server/coa/AscensionWildcard.h'
Edit-Core $header @'
void DraftBuild(Player* player, StarterPick const& pickStarters = {}, std::uint32_t starterDraws = 1);
'@ @'
void DraftBuild(Player* player, StarterPick const& pickStarters = {}, std::uint32_t starterDraws = 1);
// Wildcard (patch 21): the bots' pooled builds are drafted without a player, then written in one go.
SynergySettings DraftSynergy();
bool CanDraft(std::uint32_t spellId, std::unordered_set<std::uint32_t> const& knownSpells);
void ApplyDraftedSlots(Player* player, std::vector<Slot> const& slots);
'@ 'the DraftBuild declaration in AscensionWildcard.h'

$source = 'core/src/server/coa/AscensionWildcard.cpp'
Edit-Core $source @'
void DraftBuild(Player* player, StarterPick const& pickStarters, std::uint32_t starterDraws)
{
'@ @'
// Wildcard (patch 21): the synergy settings a roll uses, for a draft made without a player.
SynergySettings DraftSynergy()
{
    return CurrentSynergy();
}

// Wildcard (patch 21): CanTake for a draft without a player: the spells it has learned stand in for the player's.
bool CanDraft(std::uint32_t spellId, std::unordered_set<std::uint32_t> const& knownSpells)
{
    SpellInfo const* spell = sSpellMgr->GetSpellInfo(spellId);
    if (!spell || knownSpells.count(spellId) || !InAbilityPool(spellId))
        return false;
    if (!spell->Stances || (spell->Stances & ~FERAL_FORM_MASK) ||
        spell->CheckShapeshift(FORM_NONE) == SPELL_CAST_OK)
        return true;
    return ((spell->Stances & (1u << (FORM_CAT - 1))) && knownSpells.count(CAT_FORM_SPELL)) ||
        ((spell->Stances & (1u << (FORM_BEAR - 1))) && knownSpells.count(BEAR_FORM_SPELL)) ||
        ((spell->Stances & (1u << (FORM_DIREBEAR - 1))) && knownSpells.count(DIRE_BEAR_FORM_SPELL));
}

// Wildcard (patch 21): a build drafted elsewhere, written in one save as the rolls of a player who has none.
void ApplyDraftedSlots(Player* player, std::vector<Slot> const& slots)
{
    uint32 const spec = ActiveSpec(player);
    ClearSetting(player, SpecSettingSource(SLOTS_SETTING, spec));
    Save(player, spec, slots);
    for (auto const& [entryId, spellId] : RankSpells(slots, PrimaryStat(player, spec)))
        if (!player->HasSpell(spellId))
            player->learnSpell(spellId);
    SendKnownEntries(player, slots);
}

void DraftBuild(Player* player, StarterPick const& pickStarters, std::uint32_t starterDraws)
{
'@ 'the DraftBuild definition in AscensionWildcard.cpp'

# 2. SQUID: the pool, used by DraftWildcardBuild while a full rebuild runs.
$wcHeader = 'core/modules/mod-playerbots/src/Ai/Class/Coa/CoaWildcard.h'
Edit-Squid $wcHeader @'
bool CoaBotCasts(SpellInfo const* info);
'@ @'
bool CoaBotCasts(SpellInfo const* info);

// Wildcard (patch 21): while one lives on this thread, DraftWildcardBuild gives a random bot a copy of a pooled build
// of its archetype and build (AiPlayerbot.WildcardBuildPool) instead of drafting one roll by roll.
class WildcardBuildPoolScope
{
public:
    explicit WildcardBuildPoolScope(bool active);
    ~WildcardBuildPoolScope();
    WildcardBuildPoolScope(WildcardBuildPoolScope const&) = delete;
    WildcardBuildPoolScope& operator=(WildcardBuildPoolScope const&) = delete;

    // "pool copy", "pool draft" or "draft": how the last build of this scope was made.
    static char const* LastSource();

private:
    bool previous;
};
'@ 'the CoaBotCasts declaration in CoaWildcard.h'

$wc = 'core/modules/mod-playerbots/src/Ai/Class/Coa/CoaWildcard.cpp'
Edit-Squid $wc @'
// Rolls of a higher level than the bot has: it was rebuilt at a lower level.
'@ @'
// Wildcard (patch 21): pooled builds. A variant is one draft of a bot levelling from 1 to POOL_MAX_LEVEL, each roll
// with the level it came due at, so the build of any level is the rolls due by then.
constexpr uint32 POOL_MAX_LEVEL = 80;
constexpr uint32 POOL_STARTER_DRAWS = 64;
constexpr uint32 POOL_ROLL_DRAWS = 4;

struct PooledRoll
{
    AscensionWildcard::Slot slot;
    uint32 level;
};

using PooledBuild = std::vector<PooledRoll>;

std::mutex BuildPoolLock;
std::unordered_map<uint32, std::vector<PooledBuild>> BuildPool;
thread_local bool BuildPoolActive = false;
thread_local char const* BuildPoolSource = "draft";

uint32 BuildPoolSize()
{
    static uint32 const size = sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardBuildPool", 0);
    return size;
}

void LearnDrafted(std::unordered_set<uint32>& known, AscensionWildcard::Slot const& slot)
{
    std::vector<uint32> const* ranks = RankSpellsOf(slot.EntryId);
    if (ranks && slot.Rank >= 1 && slot.Rank <= ranks->size())
        known.insert((*ranks)[slot.Rank - 1]);
}

// One variant: starting abilities picked for the build among batches of draws until they have what the archetype
// cannot do without (at most STARTER_DRAWS, as DraftWildcardBuild), then every roll the best of a few draws by the
// score misfit rerolls use, so the build's core picks come up as often as the dice allow and off-style rolls rarely.
PooledBuild DraftPooledBuild(WildcardArchetype archetype, uint8 build)
{
    AscensionWildcard::Tables const& tables = AscensionWildcard::LoadedTables();
    AscensionWildcard::SynergySettings const synergy = AscensionWildcard::DraftSynergy();
    AscensionWildcard::RandomBelow const random = [](uint32 bound) { return urand(0, bound - 1); };
    std::unordered_set<uint32> known;
    AscensionWildcard::SpellFilter const available = [&known](uint32 spellId)
    { return AscensionWildcard::CanDraft(spellId, known); };

    std::vector<AscensionWildcard::Slot> slots;
    for (uint32 drawn = 0; drawn < STARTER_DRAWS; drawn += POOL_STARTER_DRAWS)
    {
        std::vector<std::vector<AscensionWildcard::Slot>> starters;
        if (!slots.empty())
            starters.push_back(slots);
        for (uint32 draw = 0; draw < POOL_STARTER_DRAWS; ++draw)
            starters.push_back(AscensionWildcard::RollStartingAbilities({}, random, available));
        slots = starters[PickStarters(starters, archetype, build)];
        StarterFit const fit = FitOf(slots, archetype, build);
        if (std::get<0>(fit) && std::get<1>(fit))
            break;
    }

    PooledBuild pooled;
    for (AscensionWildcard::Slot const& slot : slots)
    {
        pooled.push_back({ slot, 1 });
        LearnDrafted(known, slot);
    }
    for (uint32 level = 1; level <= POOL_MAX_LEVEL; ++level)
        for (uint32 roll = 0; roll < AscensionWildcard::DRAFT_ROLL_LIMIT; ++roll)
        {
            std::optional<AscensionWildcard::Slot> best;
            int32 bestWeight = 0;
            for (uint32 draw = 0; draw < POOL_ROLL_DRAWS; ++draw)
            {
                std::optional<AscensionWildcard::Slot> const drawn =
                    AscensionWildcard::RollLevelEntry(tables, slots, level, 0, random, available, {}, synergy);
                if (!drawn)
                    break;
                int32 const weight = ArchetypeScore(drawn->EntryId, archetype, build);
                if (!best || weight > bestWeight)
                {
                    best = drawn;
                    bestWeight = weight;
                }
            }
            if (!best)
                break;
            AscensionWildcard::Place(slots, *best);
            pooled.push_back({ *best, level });
            LearnDrafted(known, *best);
        }
    return pooled;
}

// A copy of a pooled build of the bot's archetype and build for its level, written over its old build. A build with
// no variant drafts one; one with fewer than the setting drafts another at one rebuild in four, so copies start from
// the first variant. Only for a bot with no build left, where the old code drafted everything from scratch (a new bot,
// or one moved below the level of its rolls): a bot moved up keeps its rolls, starting abilities included, and rolls
// the new ones as before. False when the pool is off, not in a full rebuild, or for a self-found bot.
bool DraftFromPool(Player* bot, CoaRole target, WildcardArchetype& archetype, uint8& build)
{
    if (!BuildPoolActive || !BuildPoolSize() || PlayerbotFactory::IsSelfFoundBot(bot))
        return false;
    std::vector<AscensionWildcard::Slot> const old = AscensionWildcard::Slots(bot);
    if (std::any_of(old.begin(), old.end(), [](AscensionWildcard::Slot const& slot) { return slot.EntryId; }))
        return false;

    archetype = ArchetypeOf(target, DpsStyleOf(bot));
    build = WildcardBuildFor(bot->GetGUID().GetCounter(), archetype, {});
    uint32 const key = (uint32(archetype) << 8) | build;

    PooledBuild chosen;
    bool drafted = false;
    {
        std::lock_guard<std::mutex> lock(BuildPoolLock);
        std::vector<PooledBuild> const& variants = BuildPool[key];
        if (!variants.empty() && (variants.size() >= BuildPoolSize() || urand(1, 4) > 1))
            chosen = variants[urand(0, variants.size() - 1)];
    }
    if (chosen.empty())
    {
        chosen = DraftPooledBuild(archetype, build);
        drafted = true;
        std::lock_guard<std::mutex> lock(BuildPoolLock);
        std::vector<PooledBuild>& variants = BuildPool[key];
        if (variants.size() < BuildPoolSize())
            variants.push_back(chosen);
    }

    std::vector<AscensionWildcard::Slot> slots;
    for (PooledRoll const& roll : chosen)
        if (roll.level <= bot->GetLevel())
            slots.push_back(roll.slot);
    if (slots.empty())
        return false;

    // The stat path is set again after the copy, from the role: it is kept for that, as RedraftWildcardBot does.
    {
        std::lock_guard<std::mutex> lock(BuildStateLock);
        ChosenRoles.insert_or_assign(bot->GetGUID().GetCounter(), target);
    }
    AscensionWildcard::ApplyDraftedSlots(bot, slots);
    BuildPoolSource = drafted ? "pool draft" : "pool copy";
    return true;
}

// Rolls of a higher level than the bot has: it was rebuilt at a lower level.
'@ 'the BuildAboveLevel comment in CoaWildcard.cpp'

Edit-Squid $wc @'
    CoaRole const target = TargetRoleOf(bot);
    WildcardArchetype const starterArchetype = DraftArchetypeOf(bot, target);
    uint8 const starterBuild = WildcardBuildFor(bot->GetGUID().GetCounter(), starterArchetype, StarterEntriesOf(bot));
    AscensionWildcard::DraftBuild(bot,
        [starterArchetype, starterBuild](std::vector<std::vector<AscensionWildcard::Slot>> const& candidates)
        { return PickStarters(candidates, starterArchetype, starterBuild); },
        STARTER_DRAWS);
    WildcardArchetype const archetype = DraftArchetypeOf(bot, target);
    uint8 const build = WildcardBuildFor(bot->GetGUID().GetCounter(), archetype, StarterEntriesOf(bot));
    RerollMisfits(bot, archetype, build);
    TrainRanks(bot);
'@ @'
    CoaRole const target = TargetRoleOf(bot);
    WildcardArchetype archetype = WildcardArchetype::Melee;
    uint8 build = NO_WILDCARD_BUILD;
    BuildPoolSource = "draft";
    if (!DraftFromPool(bot, target, archetype, build))
    {
        WildcardArchetype const starterArchetype = DraftArchetypeOf(bot, target);
        uint8 const starterBuild =
            WildcardBuildFor(bot->GetGUID().GetCounter(), starterArchetype, StarterEntriesOf(bot));
        AscensionWildcard::DraftBuild(bot,
            [starterArchetype, starterBuild](std::vector<std::vector<AscensionWildcard::Slot>> const& candidates)
            { return PickStarters(candidates, starterArchetype, starterBuild); },
            STARTER_DRAWS);
        archetype = DraftArchetypeOf(bot, target);
        build = WildcardBuildFor(bot->GetGUID().GetCounter(), archetype, StarterEntriesOf(bot));
        RerollMisfits(bot, archetype, build);
    }
    TrainRanks(bot);
'@ 'the draft in DraftWildcardBuild in CoaWildcard.cpp'

Edit-Squid $wc @'
bool TakeDueWildcardPath(Player const* bot)
{
'@ @'
WildcardBuildPoolScope::WildcardBuildPoolScope(bool active) : previous(BuildPoolActive)
{
    BuildPoolActive = active;
    BuildPoolSource = "draft";
}

WildcardBuildPoolScope::~WildcardBuildPoolScope()
{
    BuildPoolActive = previous;
}

char const* WildcardBuildPoolScope::LastSource()
{
    return BuildPoolSource;
}

bool TakeDueWildcardPath(Player const* bot)
{
'@ 'the start of TakeDueWildcardPath in CoaWildcard.cpp'

# 3. SQUID: a full rebuild uses the pool and logs its step times.
$factory = 'core/modules/mod-playerbots/src/Bot/Factory/PlayerbotFactory.cpp'
Edit-Squid $factory @'
#include "PlayerbotFactory.h"
'@ @'
#include "PlayerbotFactory.h"

#include <chrono>
'@ 'the PlayerbotFactory.h include in PlayerbotFactory.cpp'

Edit-Squid $factory @'
    CoaQuietAchievements::Scope quietAchievements(bot);
'@ @'
    CoaQuietAchievements::Scope quietAchievements(bot);
    // Wildcard (patch 21): a full rebuild copies a pooled build and logs how long each step took.
    WildcardBuildPoolScope buildPool(!incremental);
    using RebuildClock = std::chrono::steady_clock;
    auto const rebuildStart = RebuildClock::now();
    auto const msSince = [](RebuildClock::time_point from)
    { return std::chrono::duration_cast<std::chrono::milliseconds>(RebuildClock::now() - from).count(); };
    long long buildMs = 0;
    long long gearMs = 0;
    std::string gearSource = "search";
'@ 'the achievement scope at the start of PlayerbotFactory::Randomize'

Edit-Squid $factory @'
    // A Wildcard Hero rolls its build up to the new level instead, before its gear is picked for it.
    DraftWildcardBuild(bot);
'@ @'
    // A Wildcard Hero rolls its build up to the new level instead, before its gear is picked for it.
    auto const buildStart = RebuildClock::now();
    DraftWildcardBuild(bot);
    buildMs = msSince(buildStart);
'@ 'the Wildcard draft in PlayerbotFactory::Randomize'

Edit-Squid $factory @'
        InitEquipment(incremental, incremental ? false : sPlayerbotAIConfig.twoRoundsGearInit);
'@ @'
        auto const gearStart = RebuildClock::now();
        uint32 gearSearched = 0;
        bool const gearCopied = !incremental && EquipPooledGear(gearSearched);
        if (gearCopied)
            gearSource = gearSearched ? "pool copy, " + std::to_string(gearSearched) + " searched" : "pool copy";
        else
            InitEquipment(incremental, incremental ? false : sPlayerbotAIConfig.twoRoundsGearInit);
        if (!incremental && !gearCopied && PoolGear())
            gearSource = "search, pooled";
        gearMs = msSince(gearStart);
'@ 'the gear step in PlayerbotFactory::Randomize'

Edit-Squid $factory @'
    LOG_DEBUG("playerbots", "Initialization Done.");
'@ @'
    LOG_DEBUG("playerbots", "Initialization Done.");
    if (!incremental && IsWildcardHeroBot(bot))
        LOG_INFO("playerbots.rebuild", "Rebuild of {} to level {} (from {}): build {} ms ({}), gear {} ms ({}), total {} ms",
                 bot->GetName(), bot->GetLevel(), oldLevel, buildMs, WildcardBuildPoolScope::LastSource(), gearMs,
                 gearSource, msSince(rebuildStart));
'@ 'the end of PlayerbotFactory::Randomize'

# 4. SQUID: pooled gear (James, 10 Dec: "can't we pre-bake gear"). A full rebuild of a random Wildcard bot copies one of
# up to AiPlayerbot.WildcardGearPool gear sets that bots of the same stat path, fighting style, level, faction, PvP
# spec and gear limits ended up wearing after the regular search, instead of searching the item tables again. A set
# grows the same way as the builds: the first rebuild of a kind searches and records, later ones copy a random set,
# and one in four searches again while there are fewer sets than the setting. A piece the bot cannot wear (a weapon its
# build cannot use, say) is searched for that slot alone. 0 = off.
$factoryHeader = 'core/modules/mod-playerbots/src/Bot/Factory/PlayerbotFactory.h'
Edit-Squid $factoryHeader @'
    void InitEquipment(bool incremental, bool second_chance = false, int32 onlySlot = -1);
'@ @'
    void InitEquipment(bool incremental, bool second_chance = false, int32 onlySlot = -1);
    // Wildcard (patch 21): a full rebuild of a random Wildcard bot wears a pooled gear set (EquipPooledGear, false when
    // none is taken; `searched` counts the slots it had to search alone) or adds what the search gave it to the pool
    // (PoolGear, true when it did).
    bool EquipPooledGear(uint32& searched);
    bool PoolGear();
'@ 'the InitEquipment declaration in PlayerbotFactory.h'

Edit-Squid $factory @'
void PlayerbotFactory::InitEquipment(bool incremental, bool second_chance, int32 onlySlot)
{
'@ @'
// Wildcard (patch 21): pooled gear sets, by what decides the search's result for a Hero.
namespace
{
struct PooledPiece
{
    uint8 slot;
    uint32 item;
    int32 randomProperty;
};

using PooledGear = std::vector<PooledPiece>;
using GearPoolKey = std::tuple<uint8, uint8, uint32, uint32, bool, bool, uint32, uint32>;

std::mutex GearPoolLock;
std::map<GearPoolKey, std::vector<PooledGear>> GearPool;

uint32 GearPoolSize()
{
    static uint32 const size = sConfigMgr->GetOption<uint32>("AiPlayerbot.WildcardGearPool", 0);
    return size;
}

bool UsesGearPool(Player* bot)
{
    return GearPoolSize() && IsWildcardHeroBot(bot) && sRandomPlayerbotMgr.IsRandomBot(bot) &&
           !PlayerbotFactory::IsSelfFoundBot(bot) && !PlayerbotFactory::SelfFoundAt(bot->GetLevel()) &&
           bot->GetLevel() >= 5;
}

GearPoolKey GearPoolKeyOf(Player* bot, uint32 itemQuality, uint32 gearScoreLimit)
{
    return { GetWildcardPrimaryStats(bot), uint8(GetWildcardStyle(bot)), bot->GetLevel(), uint32(bot->GetTeamId()),
             sRandomPlayerbotMgr.IsSpecPvp(bot->GetGUID().GetCounter(), bot->getClass()), bot->CanTitanGrip(),
             itemQuality, gearScoreLimit };
}
}

bool PlayerbotFactory::EquipPooledGear(uint32& searched)
{
    if (!UsesGearPool(bot))
        return false;

    PooledGear chosen;
    {
        std::lock_guard<std::mutex> lock(GearPoolLock);
        auto const found = GearPool.find(GearPoolKeyOf(bot, itemQuality, gearScoreLimit));
        if (found == GearPool.end() || found->second.empty() ||
            (found->second.size() < GearPoolSize() && urand(1, 4) == 1))
            return false;
        chosen = found->second[urand(0, found->second.size() - 1)];
    }

    for (PooledPiece const& piece : chosen)
    {
        Item* oldItem = bot->GetItemByPos(INVENTORY_SLOT_BAG_0, piece.slot);
        if (oldItem && oldItem->GetEntry() == piece.item)
            continue;
        ItemTemplate const* proto = sObjectMgr->GetItemTemplate(piece.item);
        uint16 dest;
        if (!proto || !CanEquipItem(proto) || !CanEquipUnseenItem(piece.slot, dest, piece.item))
        {
            InitEquipment(false, false, piece.slot);
            ++searched;
            continue;
        }
        if (oldItem)
        {
            WorldPacket packet(CMSG_AUTOSTORE_BAG_ITEM, 3);
            packet << oldItem->GetBagSlot() << oldItem->GetSlot() << uint8(NULL_BAG);
            WorldPackets::Item::AutoStoreBagItem nicePacket(std::move(packet));
            nicePacket.Read();
            bot->GetSession()->HandleAutoStoreBagItemOpcode(nicePacket);
            if (bot->GetItemByPos(INVENTORY_SLOT_BAG_0, piece.slot))
                continue;
            if (!CanEquipUnseenItem(piece.slot, dest, piece.item))
                continue;
        }
        if (Item* equipped = bot->EquipNewItem(dest, piece.item, true))
            SetRandomProperty(bot, equipped, piece.randomProperty);
        bot->AutoUnequipOffhandIfNeed();
    }
    return true;
}

bool PlayerbotFactory::PoolGear()
{
    if (!UsesGearPool(bot))
        return false;

    // Only what the search could have chosen: a piece kept from before (a looted drop above the quality limit, a weapon
    // the build no longer uses) stays this bot's own.
    PooledGear gear;
    for (int32 slot : initSlotsOrder)
        if (Item* item = bot->GetItemByPos(INVENTORY_SLOT_BAG_0, slot))
        {
            ItemTemplate const* proto = item->GetTemplate();
            bool const armorSlot = slot == EQUIPMENT_SLOT_HEAD || slot == EQUIPMENT_SLOT_SHOULDERS ||
                                   slot == EQUIPMENT_SLOT_CHEST || slot == EQUIPMENT_SLOT_WAIST ||
                                   slot == EQUIPMENT_SLOT_LEGS || slot == EQUIPMENT_SLOT_FEET ||
                                   slot == EQUIPMENT_SLOT_WRISTS || slot == EQUIPMENT_SLOT_HANDS;
            if (proto->Quality > itemQuality || (proto->Class == ITEM_CLASS_WEAPON && !CanEquipWeapon(proto)) ||
                (proto->Class == ITEM_CLASS_ARMOR && armorSlot && !CanEquipArmor(proto)))
                continue;
            gear.push_back({ uint8(slot), item->GetEntry(), item->GetItemRandomPropertyId() });
        }
    if (gear.empty())
        return false;

    std::lock_guard<std::mutex> lock(GearPoolLock);
    std::vector<PooledGear>& sets = GearPool[GearPoolKeyOf(bot, itemQuality, gearScoreLimit)];
    if (sets.size() >= GearPoolSize())
        return false;
    sets.push_back(std::move(gear));
    return true;
}

void PlayerbotFactory::InitEquipment(bool incremental, bool second_chance, int32 onlySlot)
{
'@ 'the InitEquipment definition in PlayerbotFactory.cpp'

Edit-Squid $factory @'
#include <chrono>
'@ @'
#include <chrono>
#include <map>
#include <mutex>
#include <tuple>
'@ 'the chrono include added above in PlayerbotFactory.cpp'

# 5. SQUID: every step of a full rebuild is timed into the same Rebuilds.log line (James, 11 Dec: the build and gear
# steps took about 35 ms of a 570 ms rebuild, and the rest "does not make sense given the server resources"). A rebuild
# runs on the world thread (RandomBotLevelMgr's WorldScript OnUpdate -> AdjustBotToRange -> Randomize), so every map
# waits for it however many cores are idle. Each SQUID PerfMon step in Randomize (PlayerbotFactory_Reset, _Talents,
# _Save and the rest) closes the previous step's clock and starts its own; the large Reset and Talents steps, pet
# removal and the save itself get marks of their own. The line also gives the thread's CPU time for the whole rebuild:
# far less CPU than wall time means it waited (database, locks, disk), not computed. Steps under 1 ms are left out.
Edit-Squid $factory @'
void PlayerbotFactory::Randomize(bool incremental)
{
'@ @'
#ifdef _WIN32
#ifndef _WINDOWS_
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif
#else
#include <time.h>
#endif

// Wildcard (patch 21): CPU time this thread has used, for the rebuild log (Windows counts it in scheduler ticks).
static long long RebuildThreadCpuMs()
{
#ifdef _WIN32
    FILETIME created, exited, kernel, user;
    if (!GetThreadTimes(GetCurrentThread(), &created, &exited, &kernel, &user))
        return 0;
    ULARGE_INTEGER k, u;
    k.LowPart = kernel.dwLowDateTime;
    k.HighPart = kernel.dwHighDateTime;
    u.LowPart = user.dwLowDateTime;
    u.HighPart = user.dwHighDateTime;
    return static_cast<long long>((k.QuadPart + u.QuadPart) / 10000);
#else
    timespec now{};
    clock_gettime(CLOCK_THREAD_CPUTIME_ID, &now);
    return static_cast<long long>(now.tv_sec) * 1000 + now.tv_nsec / 1000000;
#endif
}

void PlayerbotFactory::Randomize(bool incremental)
{
'@ 'the PlayerbotFactory::Randomize definition'

Edit-Squid $factory @'
    std::string gearSource = "search";
'@ @'
    std::string gearSource = "search";
    long long const rebuildCpuStart = RebuildThreadCpuMs();
    std::string rebuildSteps;
    char const* rebuildStepName = "Start";
    auto rebuildStepStart = RebuildClock::now();
    auto const rebuildMark = [&](char const* next)
    {
        long long const ms = msSince(rebuildStepStart);
        if (ms > 0)
            rebuildSteps += (rebuildSteps.empty() ? "" : ", ") + std::string(rebuildStepName) + " " + std::to_string(ms);
        rebuildStepName = next;
        rebuildStepStart = RebuildClock::now();
    };
    auto const rebuildStep = [&](char const* next)
    {
        rebuildMark(next);
        return sPerfMonitor.start(PERF_MON_RNDBOT, std::string("PlayerbotFactory_") + next);
    };
'@ 'the gear source declared above in PlayerbotFactory::Randomize'

$factoryText = (Get-Content $factory -Raw) -replace "`r`n", "`n"
$randomizeStart = $factoryText.IndexOf('void PlayerbotFactory::Randomize(bool incremental)')
$randomizeEnd = $factoryText.IndexOf("`n}`n", $randomizeStart)
if ($randomizeStart -lt 0 -or $randomizeEnd -lt 0) { throw 'SQUID changed: PlayerbotFactory::Randomize was not found' }
$randomizeBody = $factoryText.Substring($randomizeStart, $randomizeEnd - $randomizeStart)
$stepPattern = '(?m)^(\s*)pmo = sPerfMonitor\.start\(PERF_MON_RNDBOT, "PlayerbotFactory_(\w+)"\)'
$stepCount = ([regex]::Matches($randomizeBody, $stepPattern)).Count
if ($stepCount -lt 20) { throw "SQUID changed: only $stepCount PerfMon steps found in PlayerbotFactory::Randomize" }
$randomizeBody = [regex]::Replace($randomizeBody, $stepPattern, '$1pmo = rebuildStep("$2")')
$randomizeBody = $randomizeBody.Replace('PerfMonitorOperation* pmo = sPerfMonitor.start(PERF_MON_RNDBOT, "PlayerbotFactory_Reset")',
    'PerfMonitorOperation* pmo = rebuildStep("Reset")')
foreach ($mark in @(
        @("        ClearSpells();`n", 'ClearSpells'),
        @("        ResetQuests();`n", 'ResetQuests'),
        @("            ClearAllItems();`n", 'ClearAllItems'),
        @("    if (!selfFound)`n        ClearInventory();`n", 'ClearInventory'),
        @("    bot->GiveLevel(level);`n", 'GiveLevel'),
        @("    bot->InitStatsForLevel(true);`n    UnequipAboveLevel(bot);`n", 'InitStats'),
        @("    CancelAuras();`n", 'CancelAuras'),
        @("        PlayerbotRepository::instance().Reset(botAI);`n", 'StrategyReset'),
        @("    if (bot->GetLevel() >= sPlayerbotAIConfig.minEnchantingBotLevel)`n", 'Enchants'),
        @("    LOG_DEBUG(`"playerbots`", `"Initializing glyphs...`");`n", 'Glyphs'),
        @("        bot->RemovePet(nullptr, PET_SAVE_AS_CURRENT, true);`n", 'PetRemove'),
        @("    bot->SaveToDB(false, false);`n    LOG_DEBUG(`"playerbots`", `"Initialization Done.`");`n", 'SaveToDB'))) {
    if (([regex]::Matches($randomizeBody, [regex]::Escape($mark[0]))).Count -ne 1) { throw "SQUID changed: the $($mark[1]) step was not found exactly once in PlayerbotFactory::Randomize" }
    $indent = [regex]::Match($mark[0], '^ *').Value
    $randomizeBody = $randomizeBody.Replace($mark[0], "$indent" + "rebuildMark(`"$($mark[1])`");`n" + $mark[0])
}
$factoryText = $factoryText.Substring(0, $randomizeStart) + $randomizeBody + $factoryText.Substring($randomizeEnd)
Set-Content $factory $factoryText -NoNewline

Edit-Squid $factory @'
    if (!incremental && IsWildcardHeroBot(bot))
        LOG_INFO("playerbots.rebuild", "Rebuild of {} to level {} (from {}): build {} ms ({}), gear {} ms ({}), total {} ms",
                 bot->GetName(), bot->GetLevel(), oldLevel, buildMs, WildcardBuildPoolScope::LastSource(), gearMs,
                 gearSource, msSince(rebuildStart));
'@ @'
    rebuildMark("End");
    if (!incremental && IsWildcardHeroBot(bot))
        LOG_INFO("playerbots.rebuild",
                 "Rebuild of {} to level {} (from {}): build {} ms ({}), gear {} ms ({}), total {} ms (thread CPU {} ms); "
                 "steps ms: {}",
                 bot->GetName(), bot->GetLevel(), oldLevel, buildMs, WildcardBuildPoolScope::LastSource(), gearMs,
                 gearSource, msSince(rebuildStart), RebuildThreadCpuMs() - rebuildCpuStart, rebuildSteps);
'@ 'the rebuild log line in PlayerbotFactory::Randomize'
