# Nat Pagle's Anglers (fishing spec piece 2, James approved 24 Dec 2026). The faction, its Angler Quartermaster in each
# of the six capitals, the rank-gated wares and the reward items are data (client-patch/anglers.py,
# sql/enchants/485-anglers.sql); this patch is the server half:
# - first catch: the first time a character loots each trophy fish it gains Fishing.FirstCatchReputation (250) with
#   the Anglers and a chat line counts the trophies caught so far (saved per character in wcme_angler_catch, which the
#   fish journal of piece 3 reads);
# - hand-in: the Quartermaster's gossip takes every trophy fish in the bags for Fishing.HandInReputation (75 zone,
#   150 conditional, 400 master trophy each);
# - Angler's Bounty: a hand-in with a master trophy makes the Quartermaster yell the catcher's name and fish, and
#   everyone alive in that capital gets Angler's Bounty (5% more experience, 3% more of all stats, 1 hour, lost on
#   death; bots don't get it). Each capital can call it once every Fishing.CityBuffCooldownMinutes (30); during the
#   cooldown the other trophies still go in for reputation and the master trophies stay in the bags for later.
# Bots earn nothing. Fishing.Trophies.Enable (0 = off) turns the hand-in and first catches off; the wares stay.
# Run by the build from the workspace root, after E4-trophy-fish.ps1 (same file). Throws if an anchor is gone. Listed
# in CHANGES.md. Needs the client patch.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Nat Pagle's Anglers (Fishing.Trophies.Enable)"

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache "#include `"Weather.h`"`n" "#include `"Weather.h`"`n#include `"DBCStores.h`"`n#include `"ReputationMgr.h`"`n#include `"ScriptedGossip.h`"`n" 'the Weather.h include (E4)'

$anglers = @'
namespace WcmeAnglers
{
    uint32 const Faction = 2290;
    uint32 const BountySpell = 9990111;
    uint32 const HandInAction = 1;
    uint32 const WaresAction = 2;

    std::unordered_map<uint32, uint8> Kinds; // trophy item -> kind
    std::mutex Lock;
    std::unordered_map<uint32, std::unordered_set<uint32>> Caught; // character guid -> trophies caught
    std::unordered_map<uint32, uint32> BountyAt; // capital zone -> when its Bounty was last called

    int32 HandInReputation(uint8 kind)
    {
        std::istringstream in(sConfigMgr->GetOption<std::string>("Fishing.HandInReputation", "75 150 400"));
        int32 reputation = 0;
        for (uint8 i = 0; i <= kind; ++i)
            if (!(in >> reputation))
                return 0;
        return std::max(0, reputation);
    }

    void Reward(Player* player, int32 reputation)
    {
        if (FactionEntry const* faction = sFactionStore.LookupEntry(Faction); faction && reputation > 0)
            player->GetReputationMgr().ModifyReputation(faction, float(reputation));
    }

    char const* CityName(uint32 zone)
    {
        switch (zone)
        {
            case 1519: return "Stormwind";
            case 1537: return "Ironforge";
            case 1657: return "Darnassus";
            case 1637: return "Orgrimmar";
            case 1497: return "the Undercity";
            case 1638: return "Thunder Bluff";
            default: return "this city";
        }
    }

    void Load()
    {
        Kinds.clear();
        if (QueryResult result = WorldDatabase.Query("SELECT `item`, `kind` FROM `wcme_trophy_fish`"))
            do
                Kinds[result->Fetch()[0].Get<uint32>()] = result->Fetch()[1].Get<uint8>();
            while (result->NextRow());
        if (!sFactionStore.LookupEntry(Faction))
            LOG_ERROR("server.loading", "Nat Pagle's Anglers: faction {} is missing (sql/enchants/485)", Faction);
    }

    bool Earns(Player* player)
    {
        return WcmeTrophy::Enabled() && player->GetSession() && !player->GetSession()->IsBot();
    }

    void Discover(Player* player, uint32 item)
    {
        if (!Kinds.count(item) || !Earns(player))
            return;
        uint32 const guid = player->GetGUID().GetCounter();
        std::size_t caught = 0;
        {
            std::lock_guard<std::mutex> guard(Lock);
            auto const known = Caught.find(guid);
            if (known == Caught.end() || !known->second.insert(item).second)
                return;
            caught = known->second.size();
        }
        CharacterDatabase.Execute("INSERT IGNORE INTO wcme_angler_catch (guid, item) VALUES ({}, {})", guid, item);
        int32 const reputation = std::max(0, sConfigMgr->GetOption<int32>("Fishing.FirstCatchReputation", 250));
        Reward(player, reputation);
        if (ItemTemplate const* proto = sObjectMgr->GetItemTemplate(item))
            ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                "|cff66ccffFirst catch:|r {}, {} of {} trophies. +{} reputation with Nat Pagle's Anglers.",
                proto->Name1, caught, Kinds.size(), reputation));
    }

    bool HasTrophies(Player* player)
    {
        return std::any_of(Kinds.begin(), Kinds.end(), [player](auto const& trophy)
        {
            return player->HasItemCount(trophy.first, 1, false);
        });
    }

    uint32 BountyWait(uint32 zone)
    {
        uint32 const now = uint32(GameTime::GetGameTime().count());
        uint32 const cooldown =
            60 * uint32(std::max(0, sConfigMgr->GetOption<int32>("Fishing.CityBuffCooldownMinutes", 30)));
        std::lock_guard<std::mutex> guard(Lock);
        auto const last = BountyAt.find(zone);
        return last != BountyAt.end() && now < last->second + cooldown ? last->second + cooldown - now : 0;
    }

    void CallBounty(Player* player, Creature* quartermaster, uint32 master)
    {
        uint32 const zone = quartermaster->GetZoneId();
        {
            std::lock_guard<std::mutex> guard(Lock);
            BountyAt[zone] = uint32(GameTime::GetGameTime().count());
        }
        ItemTemplate const* proto = sObjectMgr->GetItemTemplate(master);
        quartermaster->Yell(Acore::StringFormat("{} has landed {}! Angler's Bounty for everyone in {}!",
            player->GetName(), proto ? proto->Name1 : "a master trophy", CityName(zone)), LANG_UNIVERSAL);
        quartermaster->GetMap()->DoForAllPlayers([zone](Player* target)
        {
            if (target->IsAlive() && target->GetZoneId() == zone && target->GetSession() &&
                !target->GetSession()->IsBot())
                target->CastSpell(target, BountySpell, true);
        });
    }

    void HandIn(Player* player, Creature* quartermaster)
    {
        uint32 const wait = BountyWait(quartermaster->GetZoneId());
        uint32 count = 0;
        uint32 kept = 0;
        int32 reputation = 0;
        uint32 master = 0;
        for (auto const& [item, kind] : Kinds)
        {
            uint32 const have = player->GetItemCount(item, false);
            if (!have)
                continue;
            if (kind == WcmeTrophy::Master && wait)
            {
                kept += have;
                continue;
            }
            player->DestroyItemCount(item, have, true);
            count += have;
            reputation += int32(have) * HandInReputation(kind);
            if (kind == WcmeTrophy::Master && !master)
                master = item;
        }
        if (kept)
            ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                "|cff66ccffAngler's Bounty|r can be called again in {} in {} min: keep your {} master trophy fish "
                "until then.", CityName(quartermaster->GetZoneId()), (wait + 59) / 60, kept));
        if (!count)
        {
            if (!kept)
                ChatHandler(player->GetSession()).SendSysMessage("You have no trophy fish with you.");
            return;
        }
        Reward(player, reputation);
        ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
            "|cff66ccffNat Pagle's Anglers|r take {} trophy fish: +{} reputation.", count, reputation));
        if (master)
            CallBounty(player, quartermaster, master);
    }
}

class wcme_angler_quartermaster : public CreatureScript
{
public:
    wcme_angler_quartermaster() : CreatureScript("wcme_angler_quartermaster") { }

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        ClearGossipMenuFor(player);
        if (WcmeAnglers::Earns(player) && WcmeAnglers::HasTrophies(player))
            AddGossipItemFor(player, GOSSIP_ICON_CHAT, "I have trophy fish to hand in.", GOSSIP_SENDER_MAIN,
                WcmeAnglers::HandInAction);
        AddGossipItemFor(player, GOSSIP_ICON_VENDOR, "Show me the Anglers' wares.", GOSSIP_SENDER_MAIN,
            WcmeAnglers::WaresAction);
        SendGossipMenuFor(player, DEFAULT_GOSSIP_MESSAGE, creature->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        CloseGossipMenuFor(player);
        if (action == WcmeAnglers::HandInAction && WcmeAnglers::Earns(player))
            WcmeAnglers::HandIn(player, creature);
        else if (action == WcmeAnglers::WaresAction)
            player->GetSession()->SendListInventory(creature->GetGUID());
        return true;
    }
};

class wcme_angler_player : public PlayerScript
{
public:
    wcme_angler_player() : PlayerScript("wcme_angler_player",
        {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LOGOUT, PLAYERHOOK_ON_LOOT_ITEM}) { }

    void OnPlayerLogin(Player* player) override
    {
        if (!player->GetSession() || player->GetSession()->IsBot())
            return;
        std::unordered_set<uint32> caught;
        if (QueryResult result = CharacterDatabase.Query("SELECT item FROM wcme_angler_catch WHERE guid = {}",
            player->GetGUID().GetCounter()))
            do
                caught.insert(result->Fetch()[0].Get<uint32>());
            while (result->NextRow());
        std::lock_guard<std::mutex> guard(WcmeAnglers::Lock);
        WcmeAnglers::Caught[player->GetGUID().GetCounter()] = std::move(caught);
    }

    void OnPlayerLogout(Player* player) override
    {
        std::lock_guard<std::mutex> guard(WcmeAnglers::Lock);
        WcmeAnglers::Caught.erase(player->GetGUID().GetCounter());
    }

    void OnPlayerLootItem(Player* player, Item* item, uint32 /*count*/, ObjectGuid /*lootguid*/) override
    {
        if (item)
            WcmeAnglers::Discover(player, item->GetEntry());
    }
};

class wcme_angler_world : public WorldScript
{
public:
    wcme_angler_world() : WorldScript("wcme_angler_world", {WORLDHOOK_ON_STARTUP}) { }

    void OnStartup() override
    {
        CharacterDatabase.DirectExecute("CREATE TABLE IF NOT EXISTS wcme_angler_catch (guid INT UNSIGNED NOT NULL, "
            "item INT UNSIGNED NOT NULL, caught TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, "
            "PRIMARY KEY (guid, item)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
        WcmeAnglers::Load();
    }
};

'@
Edit-Core $cache "class wcme_mastery_player : public PlayerScript`n" ($anglers + "class wcme_mastery_player : public PlayerScript`n") 'the wcme_mastery_player class (patch 51)'
Edit-Core $cache "    new wcme_trophy_world();`n" "    new wcme_trophy_world();`n    new wcme_angler_quartermaster();`n    new wcme_angler_player();`n    new wcme_angler_world();`n" 'the trophy fish script registration (E4)'
