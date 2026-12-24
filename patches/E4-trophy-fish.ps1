# Trophy fish and zone familiarity (fishing spec piece 1, James approved 24 Dec 2026). Every fishing zone of Eastern
# Kingdoms and Kalimdor (37) has 3 trophy fish (client-patch/trophy_fish.py, sql/enchants/484-trophy-fish.sql), rolled
# by the server on each catch in that zone, open water or pool, on top of the catch:
# - the zone trophy, Fishing.TrophyChances first value (1%) a catch;
# - the conditional trophy, the second value (1%), only at night (9 pm to 5 am server time), in rain or snow (the
#   zone's weather), or with a lure on the fishing pole, as its row says (zone lures replace "any lure" in piece 4);
# - the master trophy, the third value (0.5%), only when the character's fishing skill with gear, lures and buffs
#   reaches the zone's gate (175, 250, 325, 375 or 425 by the zone's fishing level).
# At most one trophy a catch, the rarest first; a failed (junk) cast rolls none. Trophies don't stack, so no yield or
# weekend bonus turns one into several, and they can't be eaten. Zone familiarity: each catch that is not junk counts for the zone; the
# counts of Fishing.FamiliarityRanks (50 150 400 1000) make the ranks Visitor, Regular, Local and Native, and the
# trophy chances rise in step to Fishing.FamiliarityMax (3x) at the last rank. A rank-up says so in chat. Counts are
# saved per character in wcme_fishing_familiarity. Bots neither roll trophies nor earn familiarity.
# Fishing.Trophies.Enable (0 = off). Run by the build from the workspace root, after 51-profession-mastery.ps1 and
# E3-quality-tiers.ps1 (same file). Throws if an anchor is gone. Listed in CHANGES.md. Needs the client patch.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: trophy fish and zone familiarity (Fishing.Trophies.Enable)"

$weather = 'core/src/server/game/Weather/Weather.h'
Edit-Core $weather "private:`n    [[nodiscard]] WeatherState GetWeatherState() const;`n" "    [[nodiscard]] WeatherState GetWeatherState() const;`n`nprivate:`n" 'the private GetWeatherState in Weather'

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache "#include `"WcmeQuality.h`"`n" "#include `"WcmeQuality.h`"`n#include `"Timer.h`"`n#include `"Weather.h`"`n" 'the WcmeQuality.h include (E3)'

$trophies = @'
namespace WcmeTrophy
{
    enum Kind : uint8 { ZoneTrophy = 0, Conditional = 1, Master = 2 };
    enum Condition : uint8 { AtNight = 1, InRainOrSnow = 2, OnLure = 3 };

    struct Trophy
    {
        uint32 item;
        uint8 kind;
        uint8 condition;
        uint32 gate;
    };

    std::unordered_map<uint32, std::vector<Trophy>> ByZone; // zone -> trophies, rarest first
    std::mutex Lock;
    std::unordered_map<uint32, std::unordered_map<uint32, uint32>> Catches; // character guid -> zone -> catches

    bool Enabled() { return sConfigMgr->GetOption<bool>("Fishing.Trophies.Enable", false); }

    std::vector<uint32> Ranks()
    {
        std::vector<uint32> ranks;
        std::istringstream in(sConfigMgr->GetOption<std::string>("Fishing.FamiliarityRanks", "50 150 400 1000"));
        for (uint32 needed = 0; in >> needed;)
            ranks.push_back(needed);
        std::sort(ranks.begin(), ranks.end());
        return ranks;
    }

    uint32 Rank(std::vector<uint32> const& ranks, uint32 catches)
    {
        return uint32(std::upper_bound(ranks.begin(), ranks.end(), catches) - ranks.begin());
    }

    char const* RankName(uint32 rank)
    {
        static char const* const names[] = { "Stranger", "Visitor", "Regular", "Local", "Native" };
        return names[std::min<uint32>(rank, 4)];
    }

    float Multiplier(std::vector<uint32> const& ranks, uint32 rank)
    {
        if (ranks.empty())
            return 1.0f;
        float const top = std::max(1.0f, sConfigMgr->GetOption<float>("Fishing.FamiliarityMax", 3.0f));
        return 1.0f + (top - 1.0f) * float(std::min<std::size_t>(rank, ranks.size())) / float(ranks.size());
    }

    float Chance(uint8 kind)
    {
        std::istringstream in(sConfigMgr->GetOption<std::string>("Fishing.TrophyChances", "1 1 0.5"));
        float chance = 0.0f;
        for (uint8 i = 0; i <= kind; ++i)
            if (!(in >> chance))
                return 0.0f;
        return std::max(0.0f, chance);
    }

    bool Night()
    {
        int const hour = Acore::Time::TimeBreakdown(GameTime::GetGameTime().count()).tm_hour;
        return hour >= 21 || hour < 5;
    }

    bool Wet(Player* player)
    {
        Weather* weather = player->GetMap() ? player->GetMap()->GetOrGenerateZoneDefaultWeather(player->GetZoneId()) : nullptr;
        if (!weather)
            return false;
        switch (weather->GetWeatherState())
        {
            case WEATHER_STATE_LIGHT_RAIN:
            case WEATHER_STATE_MEDIUM_RAIN:
            case WEATHER_STATE_HEAVY_RAIN:
            case WEATHER_STATE_LIGHT_SNOW:
            case WEATHER_STATE_MEDIUM_SNOW:
            case WEATHER_STATE_HEAVY_SNOW:
            case WEATHER_STATE_THUNDERS:
            case WEATHER_STATE_BLACKRAIN:
            case WEATHER_STATE_BLACKSNOW:
                return true;
            default:
                return false;
        }
    }

    bool Lured(Player* player)
    {
        Item* pole = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
        return pole && pole->GetTemplate()->Class == ITEM_CLASS_WEAPON &&
            pole->GetTemplate()->SubClass == ITEM_SUBCLASS_WEAPON_FISHING_POLE &&
            pole->GetEnchantmentId(TEMP_ENCHANTMENT_SLOT);
    }

    bool Bites(Player* player, Trophy const& trophy)
    {
        switch (trophy.kind)
        {
            case Master:
                return player->GetSkillValue(SKILL_FISHING) >= trophy.gate;
            case Conditional:
                return trophy.condition == AtNight ? Night() : trophy.condition == InRainOrSnow ? Wet(player) :
                    trophy.condition == OnLure && Lured(player);
            default:
                return true;
        }
    }

    void Load()
    {
        ByZone.clear();
        if (QueryResult result = WorldDatabase.Query("SELECT `item`, `zone`, `kind`, `condition`, `gate` FROM `wcme_trophy_fish`"))
            do
            {
                Field* fields = result->Fetch();
                Trophy const trophy{fields[0].Get<uint32>(), fields[2].Get<uint8>(), fields[3].Get<uint8>(),
                    fields[4].Get<uint32>()};
                if (trophy.kind > Master || !sObjectMgr->GetItemTemplate(trophy.item))
                    continue;
                ByZone[fields[1].Get<uint32>()].push_back(trophy);
            } while (result->NextRow());
        for (auto& [zone, list] : ByZone)
            std::sort(list.begin(), list.end(), [](Trophy const& a, Trophy const& b) { return a.kind > b.kind; });
        LOG_INFO("server.loading", ">> Loaded trophy fish for {} zones", ByZone.size());
    }

    // A catch in the zone: counts toward familiarity (unless it is all junk) and may add a trophy to the loot.
    void Catch(Loot* loot, Player* player, uint16 lootMode)
    {
        if (!Enabled() || (lootMode & LOOT_MODE_JUNK_FISH) || !player->GetSession() || player->GetSession()->IsBot())
            return;
        bool const junk = std::none_of(loot->items.begin(), loot->items.end(), [](LootItem const& entry)
        {
            ItemTemplate const* proto = sObjectMgr->GetItemTemplate(entry.itemid);
            return proto && proto->Quality >= ITEM_QUALITY_NORMAL;
        });
        if (junk)
            return;
        uint32 const zone = player->GetZoneId();
        uint32 const guid = player->GetGUID().GetCounter();
        uint32 catches = 0;
        {
            std::lock_guard<std::mutex> guard(Lock);
            catches = ++Catches[guid][zone];
        }
        CharacterDatabase.Execute("INSERT INTO wcme_fishing_familiarity (guid, zone, catches) VALUES ({}, {}, 1) "
            "ON DUPLICATE KEY UPDATE catches = catches + 1", guid, zone);
        auto const found = ByZone.find(zone);
        if (found == ByZone.end())
            return;
        std::vector<uint32> const ranks = Ranks();
        uint32 const rank = Rank(ranks, catches);
        if (rank > Rank(ranks, catches - 1))
            ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                "|cff66ccffFishing familiarity:|r you are now a {} of these waters ({} catches). Trophy chances x{:.1f} here.",
                RankName(rank), catches, Multiplier(ranks, rank)));
        float const multiplier = Multiplier(ranks, rank);
        for (Trophy const& trophy : found->second)
            if (Bites(player, trophy) && roll_chance_f(Chance(trophy.kind) * multiplier))
            {
                loot->AddItem(LootStoreItem(trophy.item, 0, 100.0f, false, LOOT_MODE_DEFAULT, 0, 1, 1));
                if (ItemTemplate const* proto = sObjectMgr->GetItemTemplate(trophy.item))
                    ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                        "|cff66ccffTrophy catch!|r {}", proto->Name1));
                break;
            }
    }
}

class wcme_trophy_fishing : public MiscScript
{
public:
    wcme_trophy_fishing() : MiscScript("wcme_trophy_fishing", {MISCHOOK_ON_AFTER_LOOT_TEMPLATE_PROCESS}) { }

    void OnAfterLootTemplateProcess(Loot* loot, LootTemplate const* /*tab*/, LootStore const& store, Player* owner,
        bool /*personal*/, bool /*noEmptyError*/, uint16 lootMode) override
    {
        if (loot && owner && WcmeMastery::GatherSkill(*loot, store, owner) == SKILL_FISHING)
            WcmeTrophy::Catch(loot, owner, lootMode);
    }
};

class wcme_trophy_player : public PlayerScript
{
public:
    wcme_trophy_player() : PlayerScript("wcme_trophy_player", {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LOGOUT}) { }

    void OnPlayerLogin(Player* player) override
    {
        if (!player->GetSession() || player->GetSession()->IsBot())
            return;
        std::unordered_map<uint32, uint32> loaded;
        if (QueryResult result = CharacterDatabase.Query("SELECT zone, catches FROM wcme_fishing_familiarity WHERE guid = {}",
            player->GetGUID().GetCounter()))
            do
                loaded[result->Fetch()[0].Get<uint32>()] = result->Fetch()[1].Get<uint32>();
            while (result->NextRow());
        std::lock_guard<std::mutex> guard(WcmeTrophy::Lock);
        WcmeTrophy::Catches[player->GetGUID().GetCounter()] = std::move(loaded);
    }

    void OnPlayerLogout(Player* player) override
    {
        std::lock_guard<std::mutex> guard(WcmeTrophy::Lock);
        WcmeTrophy::Catches.erase(player->GetGUID().GetCounter());
    }
};

class wcme_trophy_world : public WorldScript
{
public:
    wcme_trophy_world() : WorldScript("wcme_trophy_world", {WORLDHOOK_ON_STARTUP}) { }

    void OnStartup() override
    {
        CharacterDatabase.DirectExecute("CREATE TABLE IF NOT EXISTS wcme_fishing_familiarity (guid INT UNSIGNED NOT NULL, "
            "zone INT UNSIGNED NOT NULL, catches INT UNSIGNED NOT NULL DEFAULT 0, PRIMARY KEY (guid, zone)) "
            "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
        WcmeTrophy::Load();
    }
};

'@
Edit-Core $cache "class wcme_mastery_player : public PlayerScript`n" ($trophies + "class wcme_mastery_player : public PlayerScript`n") 'the wcme_mastery_player class (patch 51)'
Edit-Core $cache "    new wcme_mastery_gathering();`n" "    new wcme_mastery_gathering();`n    new wcme_trophy_fishing();`n    new wcme_trophy_player();`n    new wcme_trophy_world();`n" 'the Mastery script registration (patch 51)'
