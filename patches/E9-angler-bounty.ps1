# The Anglers' daily board and the Tackle Box (fishing spec piece 7, James approved 24 Dec 2026). The bounties, their
# daily pools, the credit creatures and the box come from client-patch/angler_bounty.py
# (sql/enchants/490-angler-bounty.sql, table wcme_angler_bounty); this patch adds:
# - the count: every catch that is not all junk credits the travel bounty of its zone, and the night, rain or snow
#   and bait school bounties when their condition holds (bots roll no trophies and count nothing);
# - the board: the Angler Quartermaster's menu lists his bounties above his own choices;
# - the Tackle Box (spell 9990137): 3 baits of a random zone 50%, a zone lure you don't have 25%, 5 Aquadynamic Fish
#   Attractors 15%, a sashimi recipe you don't know 6%, the Magical Crawdad 3%, the Riding Turtle 1%. A roll with
#   nothing left to give (every lure, every recipe, the pet or mount already learned) gives the baits;
# - a won Leviathan Tide gives every player with 50 points 1 Tackle Box, 2 from 150 points, 3 from 250.
# Fishing.Trophies.Enable (0 = off) stops the count with the rest. Run by the build from the workspace root, after
# E8-leviathan-tide.ps1 (same file). Throws if an anchor is gone. Listed in CHANGES.md. Needs the client patch (the
# box and its spell).
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Anglers' daily board and the Tackle Box (Fishing.Trophies.Enable)"

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'

$tackleDeclarations = @'
namespace WcmeTackle
{
    bool Lured(Player* player);
    uint8 Fished(Loot* loot, Player* player);
    float Bonus(uint8 school, uint8 kind);
}
'@
$bountyDeclarations = @'

namespace WcmeBounty
{
    uint32 const TackleBox = 9311031;

    void Catch(Player* player, uint32 zone, bool school);
}
'@
Edit-Core $cache $tackleDeclarations ($tackleDeclarations + $bountyDeclarations) 'the WcmeTackle declarations (E7)'

$school = "        uint8 const school = WcmeTackle::Fished(loot, player);`n"
Edit-Core $cache $school ($school + "        WcmeBounty::Catch(player, zone, school != 0);`n") 'the school of a catch (E7)'

$menu = @'
        ClearGossipMenuFor(player);
        if (WcmeAnglers::Earns(player) && WcmeAnglers::HasTrophies(player))
'@
$menuWithQuests = @'
        ClearGossipMenuFor(player);
        if (creature->IsQuestGiver())
            player->PrepareQuestMenu(creature->GetGUID());
        if (WcmeAnglers::Earns(player) && WcmeAnglers::HasTrophies(player))
'@
Edit-Core $cache $menu $menuWithQuests 'the Angler Quartermaster menu (E5)'

$spoils = @'
                if (won && !player->HasItemCount(WcmeTide::StormcallerLure, 1, true) &&
'@
$boxes = @'
                if (won)
                {
                    uint32 const boxes = score >= 250 ? 3 : score >= 150 ? 2 : 1;
                    if (player->AddItem(WcmeBounty::TackleBox, boxes))
                        line += Acore::StringFormat(" {} Tackle Box{}.", boxes, boxes > 1 ? "es" : "");
                    else
                        line += " Tackle Boxes lost: your bags are full.";
                }
'@
Edit-Core $cache $spoils ($boxes + "`n" + $spoils) 'the Tidewrath Spoils roll (E8)'

$bounty = @'
namespace WcmeBounty
{
    enum Condition : uint8 { AnyZone = 0, AtNight = 1, InRainOrSnow = 2, InSchool = 3, Conditions = 4 };

    uint32 const FishAttractor = 6533;
    uint32 const FishAttractors = 5;
    uint32 const BaitsPerBox = 3;
    uint32 const MagicalCrawdad = 27445;
    uint32 const RidingTurtle = 23720;
    uint32 const FirstRecipe = 9311021;
    uint32 const LastRecipe = 9311029;

    std::unordered_map<uint32, uint32> ZoneCredit;
    uint32 ConditionCredit[Conditions] = {};

    void Load()
    {
        ZoneCredit.clear();
        std::fill(std::begin(ConditionCredit), std::end(ConditionCredit), 0);
        uint32 loaded = 0;
        if (QueryResult result = WorldDatabase.Query("SELECT `credit`, `zone`, `condition` FROM `wcme_angler_bounty`"))
            do
            {
                Field* fields = result->Fetch();
                uint32 const credit = fields[0].Get<uint32>();
                uint8 const condition = fields[2].Get<uint8>();
                if (!sObjectMgr->GetCreatureTemplate(credit) || condition >= Conditions)
                    continue;
                if (condition == AnyZone)
                    ZoneCredit[fields[1].Get<uint32>()] = credit;
                else
                    ConditionCredit[condition] = credit;
                ++loaded;
            } while (result->NextRow());
        LOG_INFO("server.loading", ">> Loaded {} angler bounty catches", loaded);
    }

    void Credit(Player* player, uint32 credit)
    {
        if (credit)
            player->KilledMonsterCredit(credit);
    }

    void Catch(Player* player, uint32 zone, bool school)
    {
        auto const found = ZoneCredit.find(zone);
        if (found != ZoneCredit.end())
            Credit(player, found->second);
        if (WcmeTrophy::Night())
            Credit(player, ConditionCredit[AtNight]);
        if (WcmeTrophy::Wet(player))
            Credit(player, ConditionCredit[InRainOrSnow]);
        if (school)
            Credit(player, ConditionCredit[InSchool]);
    }

    template <typename Keep>
    uint32 Pick(std::vector<uint32> const& items, Keep keep)
    {
        std::vector<uint32> left;
        for (uint32 item : items)
            if (keep(item))
                left.push_back(item);
        return left.empty() ? 0 : left[urand(0, uint32(left.size()) - 1)];
    }

    std::vector<uint32> Items(std::unordered_map<uint32, uint32> const& byItem)
    {
        std::vector<uint32> items;
        for (auto const& [item, zone] : byItem)
            items.push_back(item);
        std::sort(items.begin(), items.end());
        return items;
    }

    bool Unknown(Player* player, uint32 teacher)
    {
        ItemTemplate const* proto = sObjectMgr->GetItemTemplate(teacher);
        return proto && proto->Spells[1].SpellId && !player->HasSpell(proto->Spells[1].SpellId) &&
            !player->HasItemCount(teacher, 1, true);
    }

    std::pair<uint32, uint32> Roll(Player* player)
    {
        uint32 const roll = urand(1, 100);
        uint32 item = 0;
        uint32 count = 1;
        if (roll > 50 && roll <= 75)
            item = Pick(Items(WcmeTackle::LureZone),
                [player](uint32 lure) { return !player->HasItemCount(lure, 1, true); });
        else if (roll > 75 && roll <= 90)
        {
            item = FishAttractor;
            count = FishAttractors;
        }
        else if (roll > 90 && roll <= 96)
        {
            std::vector<uint32> recipes;
            for (uint32 recipe = FirstRecipe; recipe <= LastRecipe; ++recipe)
                recipes.push_back(recipe);
            item = Pick(recipes, [player](uint32 recipe) { return Unknown(player, recipe); });
        }
        else if (roll > 96 && roll <= 99 && Unknown(player, MagicalCrawdad))
            item = MagicalCrawdad;
        else if (roll > 99 && Unknown(player, RidingTurtle))
            item = RidingTurtle;
        if (!item || !sObjectMgr->GetItemTemplate(item))
        {
            item = Pick(Items(WcmeTackle::BaitZone), [](uint32) { return true; });
            count = BaitsPerBox;
        }
        return { item, count };
    }
}

class spell_wcme_tackle_box : public SpellScript
{
    PrepareSpellScript(spell_wcme_tackle_box);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return SPELL_FAILED_DONT_REPORT;
        if (!player->GetFreeInventorySpace())
        {
            player->SendEquipError(EQUIP_ERR_INVENTORY_FULL, nullptr, nullptr);
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;
        auto const [item, count] = WcmeBounty::Roll(player);
        if (item && !player->AddItem(item, count))
            ChatHandler(player->GetSession()).SendSysMessage("|cff66ccffTackle Box:|r your bags are full.");
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_tackle_box::CheckCast);
        OnEffectHit += SpellEffectFn(spell_wcme_tackle_box::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

class wcme_angler_bounty_world : public WorldScript
{
public:
    wcme_angler_bounty_world() : WorldScript("wcme_angler_bounty_world", {WORLDHOOK_ON_STARTUP}) { }

    void OnStartup() override
    {
        WcmeBounty::Load();
    }
};

'@
Edit-Core $cache "class wcme_mastery_player : public PlayerScript`n" ($bounty + "class wcme_mastery_player : public PlayerScript`n") 'the wcme_mastery_player class (patch 51)'
Edit-Core $cache "    new wcme_tide_world();`n" "    new wcme_tide_world();`n    new wcme_angler_bounty_world();`n    RegisterSpellScript(spell_wcme_tackle_box);`n" 'the Leviathan Tide script registration (E8)'
