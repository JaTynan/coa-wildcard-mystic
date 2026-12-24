# The fish journal and its titles (fishing spec piece 3, James approved 24 Dec 2026). Every trophy a character has
# looted is in wcme_angler_catch (E5); this patch adds:
# - the two capital legends, Old Ironjaw and Old Crafty, to that record (a bonus page, no reputation);
# - titles: catching all 3 trophies of a zone grants that zone's title ("Angler of Elwynn"), every zone of Eastern
#   Kingdoms or Kalimdor grants that continent's ("Master Angler of Kalimdor"), and both continents grant the stock
#   "Salty". The titles come from wcme_angler_title (client-patch/angler_journal.py, sql/enchants/486-angler-titles.sql)
#   and are granted the moment the last fish is looted, with a chat line; a login grants any that were missed;
# - the WildcardAngler addon's data, an addon whisper to the player: "WCAJ", "B", then "C:<item>,..." (trophies and
#   legends caught), "F:<zone>=<catches>,..." (familiarity), "R:<familiarity rank thresholds>",
#   "K:<fishing skill with gear>" and "E". The addon asks with "WCAJ", "REQ"; the server also sends it at login
#   and after each new catch;
# - .angler, the same journal in chat for players without the addon.
# Bots earn no titles. Fishing.Trophies.Enable (0 = off) turns this off with the rest. Run by the build from the
# workspace root, after E5-anglers.ps1 (same file). Throws if an anchor is gone. Listed in CHANGES.md. Needs the client
# patch (the titles) and the addon.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: fish journal and angler titles (Fishing.Trophies.Enable)"

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'

$journal = @'
namespace WcmeJournal
{
    enum Continent : uint32 { EasternKingdoms = 0, Kalimdor = 1, Both = 2 };
    uint32 const Legends[] = { 34484, 34486 };

    std::map<uint32, std::vector<uint32>> ZoneItems;
    std::unordered_map<uint32, uint32> ZoneTitles;
    std::unordered_map<uint32, uint32> ContinentTitles;
    std::unordered_map<uint32, std::string> TitleNames;

    bool IsLegend(uint32 item)
    {
        return std::find(std::begin(Legends), std::end(Legends), item) != std::end(Legends);
    }

    uint32 ContinentOf(uint32 zone)
    {
        AreaTableEntry const* area = sAreaTableStore.LookupEntry(zone);
        return area && area->mapid == 1 ? Kalimdor : EasternKingdoms;
    }

    std::string ZoneName(Player* player, uint32 zone)
    {
        AreaTableEntry const* area = sAreaTableStore.LookupEntry(zone);
        return area ? area->area_name[player->GetSession()->GetSessionDbcLocale()] : std::to_string(zone);
    }

    void Load()
    {
        ZoneItems.clear();
        ZoneTitles.clear();
        ContinentTitles.clear();
        TitleNames.clear();
        if (QueryResult result = WorldDatabase.Query("SELECT `item`, `zone` FROM `wcme_trophy_fish` ORDER BY `item`"))
            do
                ZoneItems[result->Fetch()[1].Get<uint32>()].push_back(result->Fetch()[0].Get<uint32>());
            while (result->NextRow());
        if (QueryResult result = WorldDatabase.Query(
            "SELECT `zone`, `continent`, `title`, `name` FROM `wcme_angler_title`"))
            do
            {
                Field* fields = result->Fetch();
                if (!sCharTitlesStore.LookupEntry(fields[2].Get<uint32>()))
                    continue;
                auto& titles = fields[1].Get<uint8>() ? ContinentTitles : ZoneTitles;
                titles[fields[0].Get<uint32>()] = fields[2].Get<uint32>();
                TitleNames[fields[2].Get<uint32>()] = fields[3].Get<std::string>();
            } while (result->NextRow());
        LOG_INFO("server.loading", ">> Loaded {} angler zone titles and {} continent titles", ZoneTitles.size(),
            ContinentTitles.size());
    }

    std::unordered_set<uint32> CaughtBy(Player* player)
    {
        std::lock_guard<std::mutex> guard(WcmeAnglers::Lock);
        auto const found = WcmeAnglers::Caught.find(player->GetGUID().GetCounter());
        return found == WcmeAnglers::Caught.end() ? std::unordered_set<uint32>() : found->second;
    }

    bool Complete(std::unordered_set<uint32> const& caught, uint32 zone)
    {
        auto const found = ZoneItems.find(zone);
        return found != ZoneItems.end() && std::all_of(found->second.begin(), found->second.end(),
            [&caught](uint32 item) { return caught.count(item) != 0; });
    }

    void Grant(Player* player, uint32 title)
    {
        CharTitlesEntry const* entry = sCharTitlesStore.LookupEntry(title);
        if (!entry || player->HasTitle(entry))
            return;
        player->SetTitle(entry);
        auto const known = TitleNames.find(title);
        std::string name = known != TitleNames.end() ? known->second
            : std::string(entry->nameMale[player->GetSession()->GetSessionDbcLocale()]);
        if (std::size_t const at = name.find("%s"); at != std::string::npos)
            name.replace(at, 2, player->GetName());
        ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat("|cff66ccffNew title:|r {}", name));
    }

    void GrantTitles(Player* player)
    {
        if (!WcmeAnglers::Earns(player))
            return;
        std::unordered_set<uint32> const caught = CaughtBy(player);
        bool done[2] = { true, true };
        bool any[2] = { false, false };
        for (auto const& [zone, items] : ZoneItems)
        {
            bool const complete = Complete(caught, zone);
            any[ContinentOf(zone)] = true;
            done[ContinentOf(zone)] = done[ContinentOf(zone)] && complete;
            if (auto const title = ZoneTitles.find(zone); complete && title != ZoneTitles.end())
                Grant(player, title->second);
        }
        done[EasternKingdoms] = done[EasternKingdoms] && any[EasternKingdoms];
        done[Kalimdor] = done[Kalimdor] && any[Kalimdor];
        for (uint32 continent : { EasternKingdoms, Kalimdor })
            if (auto const title = ContinentTitles.find(continent); done[continent] && title != ContinentTitles.end())
                Grant(player, title->second);
        if (auto const title = ContinentTitles.find(Both); done[EasternKingdoms] && done[Kalimdor]
            && title != ContinentTitles.end())
            Grant(player, title->second);
    }

    void Whisper(Player* player, std::string const& body)
    {
        WorldPacket data;
        ChatHandler::BuildChatPacket(data, CHAT_MSG_WHISPER, LANG_ADDON, player, player, "WCAJ\t" + body);
        player->SendDirectMessage(&data);
    }

    void SendList(Player* player, char const* tag, std::vector<std::string> const& entries)
    {
        std::string line;
        for (std::string const& entry : entries)
        {
            if (!line.empty() && line.size() + entry.size() > 200)
            {
                Whisper(player, Acore::StringFormat("{}:{}", tag, line));
                line.clear();
            }
            line += (line.empty() ? "" : ",") + entry;
        }
        if (!line.empty())
            Whisper(player, Acore::StringFormat("{}:{}", tag, line));
    }

    void Send(Player* player)
    {
        if (!WcmeAnglers::Earns(player))
            return;
        std::vector<std::string> caught;
        for (uint32 item : CaughtBy(player))
            caught.push_back(std::to_string(item));
        std::vector<std::string> familiarity;
        {
            std::lock_guard<std::mutex> guard(WcmeTrophy::Lock);
            auto const found = WcmeTrophy::Catches.find(player->GetGUID().GetCounter());
            if (found != WcmeTrophy::Catches.end())
                for (auto const& [zone, catches] : found->second)
                    familiarity.push_back(Acore::StringFormat("{}={}", zone, catches));
        }
        Whisper(player, "B");
        SendList(player, "C", caught);
        SendList(player, "F", familiarity);
        std::vector<std::string> ranks;
        for (uint32 rank : WcmeTrophy::Ranks())
            ranks.push_back(std::to_string(rank));
        SendList(player, "R", ranks);
        Whisper(player, Acore::StringFormat("K:{}", player->GetSkillValue(SKILL_FISHING)));
        Whisper(player, "E");
    }

    void Record(Player* player, uint32 item)
    {
        if (!IsLegend(item) || !WcmeAnglers::Earns(player))
            return;
        uint32 const guid = player->GetGUID().GetCounter();
        {
            std::lock_guard<std::mutex> guard(WcmeAnglers::Lock);
            auto const known = WcmeAnglers::Caught.find(guid);
            if (known == WcmeAnglers::Caught.end() || !known->second.insert(item).second)
                return;
        }
        CharacterDatabase.Execute("INSERT IGNORE INTO wcme_angler_catch (guid, item) VALUES ({}, {})", guid, item);
        if (ItemTemplate const* proto = sObjectMgr->GetItemTemplate(item))
            ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                "|cff66ccffLegend caught:|r {}. It is on the journal's bonus page.", proto->Name1));
    }

    std::string Describe(Player* player, std::unordered_set<uint32> const& caught, uint32 item)
    {
        ItemTemplate const* proto = sObjectMgr->GetItemTemplate(item);
        std::string text = proto ? proto->Name1 : std::to_string(item);
        for (auto const& [zone, list] : WcmeTrophy::ByZone)
            for (WcmeTrophy::Trophy const& trophy : list)
                if (trophy.item == item && trophy.kind == WcmeTrophy::Conditional)
                    text += trophy.condition == WcmeTrophy::AtNight ? " (night)" :
                        trophy.condition == WcmeTrophy::InRainOrSnow ? " (rain)" : " (lure)";
                else if (trophy.item == item && trophy.kind == WcmeTrophy::Master)
                    text += Acore::StringFormat(" ({} fishing, you {})", trophy.gate,
                        player->GetSkillValue(SKILL_FISHING));
        return (caught.count(item) ? "|cff40ff40" : "|cff808080") + text + "|r";
    }
}

class wcme_angler_journal_player : public PlayerScript
{
public:
    wcme_angler_journal_player() : PlayerScript("wcme_angler_journal_player",
        {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LOOT_ITEM, PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT}) { }

    using PlayerScript::OnPlayerCanUseChat;

    void OnPlayerLogin(Player* player) override
    {
        WcmeJournal::GrantTitles(player);
        WcmeJournal::Send(player);
    }

    void OnPlayerLootItem(Player* player, Item* item, uint32 /*count*/, ObjectGuid /*lootguid*/) override
    {
        if (!item || (!WcmeAnglers::Kinds.count(item->GetEntry()) && !WcmeJournal::IsLegend(item->GetEntry())))
            return;
        WcmeJournal::Record(player, item->GetEntry());
        WcmeJournal::GrantTitles(player);
        WcmeJournal::Send(player);
    }

    bool OnPlayerCanUseChat(Player* player, uint32 type, uint32 language, std::string& msg, Player* receiver) override
    {
        if (language != LANG_ADDON || type != CHAT_MSG_WHISPER || receiver != player || msg.rfind("WCAJ\tREQ", 0) != 0)
            return true;
        WcmeJournal::Send(player);
        return false;
    }
};

class wcme_angler_journal_command : public CommandScript
{
public:
    wcme_angler_journal_command() : CommandScript("wcme_angler_journal_command") { }

    Acore::ChatCommands::ChatCommandTable GetCommands() const override
    {
        static Acore::ChatCommands::ChatCommandTable commands =
            { { "angler", HandleAngler, SEC_PLAYER, Acore::ChatCommands::Console::No } };
        return commands;
    }

    static bool HandleAngler(ChatHandler* handler)
    {
        Player* player = handler->GetSession() ? handler->GetSession()->GetPlayer() : nullptr;
        if (!player)
            return false;
        std::unordered_set<uint32> const caught = WcmeJournal::CaughtBy(player);
        std::unordered_map<uint32, uint32> catches;
        {
            std::lock_guard<std::mutex> guard(WcmeTrophy::Lock);
            auto const found = WcmeTrophy::Catches.find(player->GetGUID().GetCounter());
            if (found != WcmeTrophy::Catches.end())
                catches = found->second;
        }
        std::vector<uint32> const ranks = WcmeTrophy::Ranks();
        handler->SendSysMessage(Acore::StringFormat("|cff66ccffFish journal|r: {} of {} trophies caught.",
            std::count_if(caught.begin(), caught.end(),
                [](uint32 item) { return WcmeAnglers::Kinds.count(item) != 0; }),
            WcmeAnglers::Kinds.size()));
        for (uint32 continent : { WcmeJournal::EasternKingdoms, WcmeJournal::Kalimdor })
        {
            handler->SendSysMessage(continent == WcmeJournal::Kalimdor ? "|cffffd000Kalimdor|r" :
                "|cffffd000Eastern Kingdoms|r");
            for (auto const& [zone, items] : WcmeJournal::ZoneItems)
            {
                if (WcmeJournal::ContinentOf(zone) != continent)
                    continue;
                uint32 const count = catches.count(zone) ? catches[zone] : 0;
                std::string line = Acore::StringFormat("  {} ({}, {} catches):", WcmeJournal::ZoneName(player, zone),
                    WcmeTrophy::RankName(WcmeTrophy::Rank(ranks, count)), count);
                for (uint32 item : items)
                    line += " " + WcmeJournal::Describe(player, caught, item);
                handler->SendSysMessage(line);
            }
        }
        std::string legends = "|cffffd000Legends|r:";
        for (uint32 item : WcmeJournal::Legends)
            legends += " " + WcmeJournal::Describe(player, caught, item);
        handler->SendSysMessage(legends);
        return true;
    }
};

class wcme_angler_journal_world : public WorldScript
{
public:
    wcme_angler_journal_world() : WorldScript("wcme_angler_journal_world", {WORLDHOOK_ON_STARTUP}) { }

    void OnStartup() override
    {
        WcmeJournal::Load();
    }
};

'@
Edit-Core $cache "class wcme_mastery_player : public PlayerScript`n" ($journal + "class wcme_mastery_player : public PlayerScript`n") 'the wcme_mastery_player class (patch 51)'
Edit-Core $cache "    new wcme_angler_world();`n" "    new wcme_angler_world();`n    new wcme_angler_journal_player();`n    new wcme_angler_journal_command();`n    new wcme_angler_journal_world();`n" 'the Anglers script registration (E5)'
