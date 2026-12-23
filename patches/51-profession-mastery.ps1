# Profession Mastery: past skill 300, gathering and crafting keep earning Mastery levels that raise yields and rolls.
# Run by the build (step "Apply our patch scripts") from the workspace root, after 40-battlegrounds.ps1 and
# 48-bonus-stats.ps1, whose code this builds on (same file and script loader). Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

Write-Host "Patch: Profession Mastery (Mastery.Enabled)"
& {
$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
$text = (Get-Content $file -Raw) -replace "`r`n", "`n"
$include = "#include `"PlayerScript.h`"`n"
$register = "    new world_pvp_kill_xp();`n"
$loader = "void AddSC_AscensionAdventurerCache()`n{`n"
$chance = @'
        if (urand(1, 100) > sConfigMgr->GetOption<uint32>("BonusStats.ChancePercent", 25))
            return;
        uint32 const bonuses = urand(1, 100) <= sConfigMgr->GetOption<uint32>("BonusStats.SecondStatPercent", 25) ? 2 : 1;
'@
$chance = $chance.Replace("`r`n", "`n")
$socketShare = "        uint32 const socketShare = sConfigMgr->GetOption<uint32>(`"BonusStats.SocketSharePercent`", 33);`n"
$budget = "        float const budget = float(level) * sConfigMgr->GetOption<float>(`"BonusStats.PointsPerItemLevel`", 0.25f);`n"
$jitter = "budget * Weight(stat) * frand(0.8f, 1.2f)"
foreach ($anchor in @($include, $register, $loader, $chance, $socketShare, $budget, $jitter)) {
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 40/48 did not run): AscensionAdventurerCache.cpp has no single: $($anchor.Trim().Split("`n")[0])" }
}
# Once a profession's skill reaches Mastery.StartSkill (300), every gather or craft with it earns a Mastery point, even
# grey ones. Points fill Mastery levels up to Mastery.MaxLevel (50); level L+1 costs FirstLevelPoints (10) x (1 +
# L x Growth (0.1)) points, about 1,700 in all. Saved per character in wcme_profession_mastery.
#   Gathering (Mining, Herbalism, Skinning, Fishing; Jewelcrafting for prospecting, Inscription for milling): the
#     materials from each node, skin, catch, prospect or mill rise in step to Mastery.GatherYieldMax (3x) at max level.
#     Players (not bots) on the High Risk ruleset multiply that by Mastery.HighRiskYield (1 = off), at any skill.
#     A gameobject counts only as a herb or mining node (its lock needs that skill) or a fishing pool, not a chest.
#   Crafting (Blacksmithing, Leatherworking, Tailoring, Engineering): earns Mastery, which raises the bonus-stat
#     chances on gear made with that profession (see "Crafted gear bonus curve" below).
# Crafted gear bonus curve: gear made from a profession recipe loses its random "of the ..." affix and instead rolls
# 0 to 5 bonuses from the crafter's skill in that profession. BonusStats.CraftCurve lists "skill chance1 chance2
# chance3 [chance4 chance5]" points (the chance of at least 1 to 5 bonuses, in percent), straight lines between them. From the last point up, Mastery in that profession moves the
# chances to BonusStats.CraftMasteryChances at Mastery.MaxLevel. An empty curve keeps the old rule (ChancePercent and
# SecondStatPercent, times Mastery.CraftRollMax). Gear created by other spells keeps the old rule too.
# Crafted bonus size: with BonusStats.CraftBonusSharePercent above 0, each curve bonus on crafted gear is that share
# of the item's own stats (counted in rating-equivalents with the patch 48 stat weights), with no +-20% jitter and no
# gem socket, so 5 bonuses at 4 add +20% (about +11% on average at Mastery 50; at least 1 point each, so low-level
# gear still shows its bonuses). Gear with no stats of its own (all DPS or armour) gets the item-level size times
# share/25 (a bonus used to be about a quarter of an item's stats). 0 = item-level size for all.
# Level-ups are announced to the player; .mastery lists every Mastery; the WildcardMastery addon shows it in the Skills
# tab and profession windows (sent as addon whispers). Bots never earn it.
$class = @'
namespace WcmeMastery
{
    std::mutex Lock;
    std::unordered_map<uint32, std::map<uint32, uint32>> Points; // character guid -> skill -> points

    bool Enabled() { return sConfigMgr->GetOption<bool>("Mastery.Enabled", false); }
    uint32 MaxLevel() { return std::min<uint32>(sConfigMgr->GetOption<uint32>("Mastery.MaxLevel", 50), 1000); }

    bool Gathering(uint32 skill)
    {
        return skill == SKILL_MINING || skill == SKILL_HERBALISM || skill == SKILL_SKINNING || skill == SKILL_FISHING ||
            skill == SKILL_JEWELCRAFTING || skill == SKILL_INSCRIPTION;
    }

    bool Crafting(uint32 skill)
    {
        return skill == SKILL_BLACKSMITHING || skill == SKILL_LEATHERWORKING || skill == SKILL_TAILORING ||
            skill == SKILL_ENGINEERING;
    }

    bool CraftsGear(uint32 skill)
    {
        return Crafting(skill) || skill == SKILL_JEWELCRAFTING || skill == SKILL_INSCRIPTION;
    }

    uint32 LevelFor(uint32 points)
    {
        float const first = std::max(1.0f, sConfigMgr->GetOption<float>("Mastery.FirstLevelPoints", 10.0f));
        float const growth = std::max(0.0f, sConfigMgr->GetOption<float>("Mastery.Growth", 0.1f));
        uint32 const max = MaxLevel();
        float needed = 0.0f;
        uint32 level = 0;
        while (level < max)
        {
            needed += first * (1.0f + float(level) * growth);
            if (float(points) < needed)
                break;
            ++level;
        }
        return level;
    }

    uint32 PointsToNext(uint32 points)
    {
        float const first = std::max(1.0f, sConfigMgr->GetOption<float>("Mastery.FirstLevelPoints", 10.0f));
        float const growth = std::max(0.0f, sConfigMgr->GetOption<float>("Mastery.Growth", 0.1f));
        uint32 const level = LevelFor(points);
        if (level >= MaxLevel())
            return 0;
        float needed = 0.0f;
        for (uint32 l = 0; l <= level; ++l)
            needed += first * (1.0f + float(l) * growth);
        return uint32(std::ceil(needed - float(points)));
    }

    // (points into the current level, points the current level needs); (0, 0) at the max level.
    std::pair<uint32, uint32> Progress(uint32 points)
    {
        float const first = std::max(1.0f, sConfigMgr->GetOption<float>("Mastery.FirstLevelPoints", 10.0f));
        float const growth = std::max(0.0f, sConfigMgr->GetOption<float>("Mastery.Growth", 0.1f));
        uint32 const level = LevelFor(points);
        if (level >= MaxLevel())
            return {0, 0};
        float start = 0.0f;
        for (uint32 l = 0; l < level; ++l)
            start += first * (1.0f + float(l) * growth);
        float const span = first * (1.0f + float(level) * growth);
        return {uint32(std::max(0.0f, float(points) - start)), uint32(std::ceil(span))};
    }

    uint32 Level(Player* player, uint32 skill)
    {
        std::lock_guard<std::mutex> guard(Lock);
        auto const found = Points.find(player->GetGUID().GetCounter());
        if (found == Points.end())
            return 0;
        auto const entry = found->second.find(skill);
        return entry == found->second.end() ? 0 : LevelFor(entry->second);
    }

    // 1 at no Mastery, rising in step to `top` at the max level.
    float Scale(uint32 level, float top)
    {
        uint32 const max = std::max<uint32>(1, MaxLevel());
        return 1.0f + (std::max(1.0f, top) - 1.0f) * float(std::min(level, max)) / float(max);
    }

    float GatherYield(Player* player, uint32 skill)
    {
        if (!Enabled())
            return 1.0f;
        float const mastery = Scale(Level(player, skill), sConfigMgr->GetOption<float>("Mastery.GatherYieldMax", 3.0f));
        bool const highRisk = player->GetSession() && !player->GetSession()->IsBot() &&
            AscensionRulesets::Has(player, AscensionRulesets::Ruleset::HighRisk);
        return highRisk ? mastery * std::max(1.0f, sConfigMgr->GetOption<float>("Mastery.HighRiskYield", 1.0f)) : mastery;
    }

    float CraftBoost(Player* player)
    {
        if (!Enabled() || !player)
            return 1.0f;
        uint32 best = 0;
        for (uint32 skill : {SKILL_BLACKSMITHING, SKILL_LEATHERWORKING, SKILL_TAILORING, SKILL_ENGINEERING})
            best = std::max(best, Level(player, skill));
        return Scale(best, sConfigMgr->GetOption<float>("Mastery.CraftRollMax", 2.0f));
    }

    std::unordered_map<uint32, uint32> const& RecipeSkills()
    {
        static std::unordered_map<uint32, uint32> const table = []
        {
            std::unordered_map<uint32, uint32> built;
            for (uint32 row = 0; row < sSkillLineAbilityStore.GetNumRows(); ++row)
            {
                SkillLineAbilityEntry const* ability = sSkillLineAbilityStore.LookupEntry(row);
                if (!ability || !CraftsGear(ability->SkillLine))
                    continue;
                SpellInfo const* spell = sSpellMgr->GetSpellInfo(ability->Spell);
                if (!spell)
                    continue;
                for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
                    if ((spell->Effects[i].Effect == SPELL_EFFECT_CREATE_ITEM ||
                        spell->Effects[i].Effect == SPELL_EFFECT_CREATE_ITEM_2) && spell->Effects[i].ItemType)
                        built.emplace(spell->Effects[i].ItemType, ability->SkillLine);
            }
            return built;
        }();
        return table;
    }

    using Chances = std::array<float, 5>;

    std::vector<std::pair<float, Chances>> CraftCurve()
    {
        std::vector<std::pair<float, Chances>> points;
        std::istringstream in(sConfigMgr->GetOption<std::string>("BonusStats.CraftCurve", ""));
        std::string entry;
        while (std::getline(in, entry, ','))
        {
            std::istringstream fields(entry);
            float skill = 0.0f;
            Chances chances{};
            if (fields >> skill >> chances[0] >> chances[1] >> chances[2])
            {
                fields >> chances[3] >> chances[4];
                points.emplace_back(skill, chances);
            }
        }
        std::sort(points.begin(), points.end(), [](auto const& a, auto const& b) { return a.first < b.first; });
        return points;
    }

    Chances CraftChances(std::vector<std::pair<float, Chances>> const& curve, float skill, uint32 level)
    {
        Chances chances = curve.back().second;
        for (std::size_t i = 1; i < curve.size(); ++i)
            if (skill < curve[i].first)
            {
                auto const& [from, low] = curve[i - 1];
                auto const& [to, high] = curve[i];
                float const t = skill <= from ? 0.0f : (skill - from) / (to - from);
                for (std::size_t k = 0; k < chances.size(); ++k)
                    chances[k] = low[k] + (high[k] - low[k]) * t;
                break;
            }
        std::istringstream top(sConfigMgr->GetOption<std::string>("BonusStats.CraftMasteryChances", ""));
        Chances best{};
        if (Enabled() && skill >= curve.back().first && (top >> best[0] >> best[1] >> best[2]))
        {
            top >> best[3] >> best[4];
            float const t = float(std::min(level, MaxLevel())) / float(std::max<uint32>(1, MaxLevel()));
            for (std::size_t k = 0; k < chances.size(); ++k)
                chances[k] += (best[k] - chances[k]) * t;
        }
        return chances;
    }

    int32 CraftedBonuses(Player* player, uint32 itemId)
    {
        auto const curve = CraftCurve();
        auto const recipe = RecipeSkills().find(itemId);
        if (curve.empty() || !player || recipe == RecipeSkills().end())
            return -1;
        Chances const chances = CraftChances(curve, float(player->GetPureSkillValue(recipe->second)),
            Level(player, recipe->second));
        float const roll = frand(0.0f, 100.0f);
        return int32(std::count_if(chances.begin(), chances.end(), [roll](float chance) { return roll < chance; }));
    }

    std::string SkillName(uint32 skill)
    {
        SkillLineEntry const* entry = sSkillLineStore.LookupEntry(skill);
        return entry && entry->name[0] && *entry->name[0] ? entry->name[0] : "Profession " + std::to_string(skill);
    }

    std::string Describe(uint32 skill, uint32 level)
    {
        if (Crafting(skill))
            if (auto const curve = CraftCurve(); !curve.empty())
            {
                Chances const chances = CraftChances(curve, curve.back().first, level);
                return Acore::StringFormat("crafted gear at full skill: {:.0f}% for 1 bonus stat, {:.0f}% for 2, {:.0f}% for 3, {:.0f}% for 4, {:.0f}% for 5",
                    chances[0], chances[1], chances[2], chances[3], chances[4]);
            }
        if (Crafting(skill))
            return Acore::StringFormat("bonus-roll chance x{:.2f} on crafted gear",
                Scale(level, sConfigMgr->GetOption<float>("Mastery.CraftRollMax", 2.0f)));
        return Acore::StringFormat("x{:.2f} materials", Scale(level, sConfigMgr->GetOption<float>("Mastery.GatherYieldMax", 3.0f)));
    }

    // The WildcardMastery addon (addon/WildcardMastery) gets every Mastery as an addon whisper from the player to
    // themselves: "WCMM", "M:<skill>,<level>,<max>,<into level>,<level needs>,<bonus x100>,<G|C>;..." (one entry per
    // profession the character has that earns Mastery). It asks again with "WCMM", "REQ" after loading.
    void Send(Player* player)
    {
        if (!Enabled() || !player || !player->GetSession() || player->GetSession()->IsBot())
            return;
        std::map<uint32, uint32> mine;
        {
            std::lock_guard<std::mutex> guard(Lock);
            auto const found = Points.find(player->GetGUID().GetCounter());
            if (found != Points.end())
                mine = found->second;
        }
        std::string message = "WCMM\tM:";
        bool first = true;
        for (uint32 skill : {SKILL_MINING, SKILL_HERBALISM, SKILL_SKINNING, SKILL_FISHING, SKILL_JEWELCRAFTING,
            SKILL_INSCRIPTION, SKILL_BLACKSMITHING, SKILL_LEATHERWORKING, SKILL_TAILORING, SKILL_ENGINEERING})
        {
            if (!player->HasSkill(skill))
                continue;
            uint32 const points = mine.count(skill) ? mine[skill] : 0;
            uint32 const level = LevelFor(points);
            auto const [into, span] = Progress(points);
            float const bonus = Crafting(skill) ? Scale(level, sConfigMgr->GetOption<float>("Mastery.CraftRollMax", 2.0f)) :
                Scale(level, sConfigMgr->GetOption<float>("Mastery.GatherYieldMax", 3.0f));
            message += Acore::StringFormat("{}{},{},{},{},{},{},{}", first ? "" : ";", skill, level, MaxLevel(), into, span,
                uint32(bonus * 100.0f + 0.5f), Crafting(skill) ? "C" : "G");
            first = false;
        }
        WorldPacket data;
        ChatHandler::BuildChatPacket(data, CHAT_MSG_WHISPER, LANG_ADDON, player, player, message);
        player->SendDirectMessage(&data);
    }

    void Earn(Player* player, uint32 skill)
    {
        if (!Enabled() || !player || !player->GetSession() || player->GetSession()->IsBot() ||
            player->GetSkillValue(skill) < sConfigMgr->GetOption<uint32>("Mastery.StartSkill", 300))
            return;
        uint32 const guid = player->GetGUID().GetCounter();
        uint32 before = 0, after = 0;
        {
            std::lock_guard<std::mutex> guard(Lock);
            uint32& points = Points[guid][skill];
            before = points;
            if (LevelFor(points) < MaxLevel())
                ++points;
            after = points;
        }
        if (after == before)
            return;
        CharacterDatabase.Execute("REPLACE INTO wcme_profession_mastery (guid, skill, points) VALUES ({}, {}, {})",
            guid, skill, after);
        uint32 const level = LevelFor(after);
        if (level > LevelFor(before))
            ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                "|cffffd000{} Mastery {}!|r Now {}.", SkillName(skill), level, Describe(skill, level)));
        Send(player);
    }

    // The profession a gathering loot belongs to, from where it came and what it holds (0 = none).
    uint32 GatherSkill(Loot const& loot, LootStore const& store, Player* owner)
    {
        if (&store == &LootTemplates_Skinning)
            return SKILL_SKINNING;
        if (&store == &LootTemplates_Fishing)
            return SKILL_FISHING;
        if (&store == &LootTemplates_Prospecting)
            return SKILL_JEWELCRAFTING;
        if (&store == &LootTemplates_Milling)
            return SKILL_INSCRIPTION;
        if (&store != &LootTemplates_Gameobject)
            return 0;
        if (GameObject const* go = owner ? ObjectAccessor::GetGameObject(*owner, loot.sourceWorldObjectGUID) : nullptr)
        {
            if (go->GetGoType() == GAMEOBJECT_TYPE_FISHINGHOLE)
                return SKILL_FISHING;
            if (LockEntry const* lock = sLockStore.LookupEntry(go->GetGOInfo()->GetLockId()))
                for (uint8 i = 0; i < MAX_LOCK_CASE; ++i)
                    if (lock->Type[i] == LOCK_KEY_SKILL &&
                        (lock->Index[i] == LOCKTYPE_HERBALISM || lock->Index[i] == LOCKTYPE_MINING))
                        return SkillByLockType(LockType(lock->Index[i]));
            return 0;
        }
        for (LootItem const& entry : loot.items)
            if (ItemTemplate const* proto = sObjectMgr->GetItemTemplate(entry.itemid))
            {
                if (proto->Class == ITEM_CLASS_TRADE_GOODS && proto->SubClass == ITEM_SUBCLASS_HERB)
                    return SKILL_HERBALISM;
                if ((proto->Class == ITEM_CLASS_TRADE_GOODS && proto->SubClass == ITEM_SUBCLASS_METAL_STONE) ||
                    proto->Class == ITEM_CLASS_GEM)
                    return SKILL_MINING;
            }
        return 0;
    }

    bool CountsFor(uint32 skill, ItemTemplate const* proto)
    {
        if (skill == SKILL_HERBALISM)
            return proto->Class == ITEM_CLASS_TRADE_GOODS && proto->SubClass == ITEM_SUBCLASS_HERB;
        if (skill == SKILL_MINING)
            return (proto->Class == ITEM_CLASS_TRADE_GOODS && proto->SubClass == ITEM_SUBCLASS_METAL_STONE) ||
                proto->Class == ITEM_CLASS_GEM;
        return true;
    }
}

class wcme_mastery_gathering : public MiscScript
{
public:
    wcme_mastery_gathering() : MiscScript("wcme_mastery_gathering", {MISCHOOK_ON_AFTER_LOOT_TEMPLATE_PROCESS}) { }

    void OnAfterLootTemplateProcess(Loot* loot, LootTemplate const* /*tab*/, LootStore const& store, Player* owner,
        bool /*personal*/, bool /*noEmptyError*/, uint16 /*lootMode*/) override
    {
        if (!loot || !owner || !WcmeMastery::Enabled())
            return;
        uint32 const skill = WcmeMastery::GatherSkill(*loot, store, owner);
        if (!skill)
            return;
        float const yield = WcmeMastery::GatherYield(owner, skill);
        if (yield > 1.0f)
            for (LootItem& entry : loot->items)
            {
                ItemTemplate const* proto = sObjectMgr->GetItemTemplate(entry.itemid);
                if (!proto || entry.needs_quest || !WcmeMastery::CountsFor(skill, proto))
                    continue;
                float const scaled = float(entry.count) * yield;
                uint32 whole = uint32(scaled);
                if (frand(0.0f, 1.0f) < scaled - float(whole))
                    ++whole;
                entry.count = uint8(std::min<uint32>({whole, proto->GetMaxStackSize(), 255u}));
            }
        WcmeMastery::Earn(owner, skill);
    }
};

class wcme_mastery_player : public PlayerScript
{
public:
    wcme_mastery_player() : PlayerScript("wcme_mastery_player",
        {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LOGOUT, PLAYERHOOK_ON_UPDATE_CRAFTING_SKILL,
        PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT}) { }

    using PlayerScript::OnPlayerCanUseChat;

    // The WildcardMastery addon asks for its data after it loads (it can miss the login send).
    bool OnPlayerCanUseChat(Player* player, uint32 type, uint32 language, std::string& msg, Player* receiver) override
    {
        if (language != LANG_ADDON || type != CHAT_MSG_WHISPER || receiver != player || msg.rfind("WCMM\tREQ", 0) != 0)
            return true;
        WcmeMastery::Send(player);
        return false;
    }

    void OnPlayerLogin(Player* player) override
    {
        if (!WcmeMastery::Enabled())
            return;
        std::map<uint32, uint32> loaded;
        if (QueryResult result = CharacterDatabase.Query("SELECT skill, points FROM wcme_profession_mastery WHERE guid = {}",
            player->GetGUID().GetCounter()))
            do
            {
                Field* fields = result->Fetch();
                loaded[fields[0].Get<uint32>()] = fields[1].Get<uint32>();
            } while (result->NextRow());
        {
            std::lock_guard<std::mutex> guard(WcmeMastery::Lock);
            WcmeMastery::Points[player->GetGUID().GetCounter()] = std::move(loaded);
        }
        WcmeMastery::Send(player);
    }

    void OnPlayerLogout(Player* player) override
    {
        std::lock_guard<std::mutex> guard(WcmeMastery::Lock);
        WcmeMastery::Points.erase(player->GetGUID().GetCounter());
    }

    void OnPlayerUpdateCraftingSkill(Player* player, SkillLineAbilityEntry const* skill, uint32 /*current*/,
        uint32& /*gain*/) override
    {
        if (skill && (WcmeMastery::Crafting(skill->SkillLine) || skill->SkillLine == SKILL_JEWELCRAFTING ||
            skill->SkillLine == SKILL_INSCRIPTION))
            WcmeMastery::Earn(player, skill->SkillLine);
    }
};

class wcme_mastery_world : public WorldScript
{
public:
    wcme_mastery_world() : WorldScript("wcme_mastery_world", {WORLDHOOK_ON_STARTUP}) { }

    void OnStartup() override
    {
        CharacterDatabase.DirectExecute("CREATE TABLE IF NOT EXISTS wcme_profession_mastery (guid INT UNSIGNED NOT NULL, "
            "skill SMALLINT UNSIGNED NOT NULL, points INT UNSIGNED NOT NULL DEFAULT 0, PRIMARY KEY (guid, skill)) "
            "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
    }
};

class wcme_mastery_command : public CommandScript
{
public:
    wcme_mastery_command() : CommandScript("wcme_mastery_command") { }

    Acore::ChatCommands::ChatCommandTable GetCommands() const override
    {
        static Acore::ChatCommands::ChatCommandTable commands =
            { { "mastery", HandleMastery, SEC_PLAYER, Acore::ChatCommands::Console::No } };
        return commands;
    }

    static bool HandleMastery(ChatHandler* handler)
    {
        Player* player = handler->GetSession() ? handler->GetSession()->GetPlayer() : nullptr;
        if (!player)
            return false;
        std::map<uint32, uint32> mine;
        {
            std::lock_guard<std::mutex> guard(WcmeMastery::Lock);
            auto const found = WcmeMastery::Points.find(player->GetGUID().GetCounter());
            if (found != WcmeMastery::Points.end())
                mine = found->second;
        }
        uint32 const start = sConfigMgr->GetOption<uint32>("Mastery.StartSkill", 300);
        handler->SendSysMessage(Acore::StringFormat("|cffffd000Profession Mastery|r (earned past skill {}):", start));
        bool any = false;
        for (uint32 skill : {SKILL_MINING, SKILL_HERBALISM, SKILL_SKINNING, SKILL_FISHING, SKILL_JEWELCRAFTING,
            SKILL_INSCRIPTION, SKILL_BLACKSMITHING, SKILL_LEATHERWORKING, SKILL_TAILORING, SKILL_ENGINEERING})
        {
            if (!player->HasSkill(skill))
                continue;
            any = true;
            uint32 const points = mine.count(skill) ? mine[skill] : 0;
            uint32 const level = WcmeMastery::LevelFor(points);
            uint32 const next = WcmeMastery::PointsToNext(points);
            handler->SendSysMessage(Acore::StringFormat("  {}: Mastery {} of {} ({}), {}", WcmeMastery::SkillName(skill),
                level, WcmeMastery::MaxLevel(), WcmeMastery::Describe(skill, level),
                next ? Acore::StringFormat("{} more to the next level", next) : std::string("maxed")));
        }
        if (!any)
            handler->SendSysMessage("  You have no profession that earns Mastery.");
        return true;
    }
};

'@
$text = $text.Replace($include, $include + "#include `"ChatCommand.h`"`n#include `"CommandScript.h`"`n#include `"DBCStores.h`"`n#include `"MiscScript.h`"`n#include `"WorldPacket.h`"`n#include `"WorldScript.h`"`n#include <utility>`n#include <cmath>`n#include <string>`n#include <unordered_map>`n#include `"SpellInfo.h`"`n#include `"SpellMgr.h`"`n#include `"AscensionRulesets.h`"`n#include <sstream>`n`nnamespace WcmeMastery { float CraftBoost(Player* player); int32 CraftedBonuses(Player* player, uint32 itemId); } // defined below`n")
$text = $text.Replace($chance, @'
        // Crafted gear: the skill curve and Profession Mastery (patches/51-profession-mastery.ps1) set the chances.
        uint32 bonuses = 0;
        bool craftShare = false;
        float craftBudget = 0.0f;
        float craftFallback = 1.0f;
        if (int32 const curved = source == 1 ? WcmeMastery::CraftedBonuses(player, item->GetEntry()) : -1; curved >= 0)
        {
            if (item->GetItemRandomPropertyId())
            {
                for (uint32 slot = PROP_ENCHANTMENT_SLOT_0; slot < MAX_ENCHANTMENT_SLOT; ++slot)
                    item->SetEnchantment(EnchantmentSlot(slot), 0, 0, 0);
                item->SetInt32Value(ITEM_FIELD_RANDOM_PROPERTIES_ID, 0);
                item->SetUInt32Value(ITEM_FIELD_PROPERTY_SEED, 0);
                item->SetState(ITEM_CHANGED, player);
            }
            if (!curved)
                return;
            bonuses = uint32(curved);
            float const share = sConfigMgr->GetOption<float>("BonusStats.CraftBonusSharePercent", 0.0f);
            if (share > 0.0f)
            {
                float own = 0.0f;
                for (uint8 i = 0; i < proto->StatsCount && i < MAX_ITEM_PROTO_STATS; ++i)
                    if (proto->ItemStat[i].ItemStatValue > 0 && proto->ItemStat[i].ItemStatType != ITEM_MOD_MANA &&
                        proto->ItemStat[i].ItemStatType != ITEM_MOD_HEALTH &&
                        proto->ItemStat[i].ItemStatType != ITEM_MOD_SPELL_HEALING_DONE &&
                        proto->ItemStat[i].ItemStatType != ITEM_MOD_SPELL_DAMAGE_DONE)
                        own += float(proto->ItemStat[i].ItemStatValue) / Weight(proto->ItemStat[i].ItemStatType);
                craftShare = true;
                craftBudget = own * share / 100.0f;
                craftFallback = share / 25.0f;
            }
        }
        else
        {
            float const boost = source == 1 ? WcmeMastery::CraftBoost(player) : 1.0f;
            if (frand(0.0f, 100.0f) >= float(sConfigMgr->GetOption<uint32>("BonusStats.ChancePercent", 25)) * boost)
                return;
            bonuses = frand(0.0f, 100.0f) < float(sConfigMgr->GetOption<uint32>("BonusStats.SecondStatPercent", 25)) * boost ? 2 : 1;
        }
'@.Replace("`r`n", "`n"))
$text = $text.Replace($socketShare, $socketShare.Replace("socketShare = s", "socketShare = craftShare ? 0u : s"))
$text = $text.Replace($budget, $budget.Replace("budget = f", "budget = craftShare && craftBudget > 0.0f ? craftBudget : (craftShare ? craftFallback : 1.0f) * f"))
$text = $text.Replace($jitter, "(craftShare ? std::max(1.0f, budget * Weight(stat)) : budget * Weight(stat) * frand(0.8f, 1.2f))")
$text = $text.Replace($loader, $class.Replace("`r`n", "`n") + $loader)
$text = $text.Replace($register, $register + "    new wcme_mastery_gathering();`n    new wcme_mastery_player();`n    new wcme_mastery_world();`n    new wcme_mastery_command();`n")
Set-Content $file $text -NoNewline
}
