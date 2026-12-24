# Zone lures, bait and fish schools (fishing spec piece 4, James approved 24 Dec 2026). The items come from
# client-patch/angler_tackle.py (sql/enchants/487-angler-tackle.sql, table wcme_angler_tackle); this patch adds:
# - zone lures: using one (spell 9990115) gives +50 fishing for 10 min, only in its own zone; it can't be used
#   elsewhere and ends on leaving the zone. A zone's "lure" trophies now need its own lure, not any pole lure;
# - Prepare Bait (spell 9990117), taught at login to every character: in a trophy zone, 5 of its common fish
#   become its bait;
# - bait (spell 9990116, 10 min cooldown): used within 20 yards of open water in its zone, it raises a fish school
#   for 3 min or 5 catches: Teeming (60%, every catch gives 2 fish), Glimmering (30%, trophy chances x2) or
#   Ancient (10%, master trophy chance x3). Anyone fishing within 25 yards of it gets the bonus.
# Bots get no school bonus, as they roll no trophies. Fishing.Trophies.Enable (0 = off) turns this off with the rest.
# Run by the build from the workspace root, after E6-angler-journal.ps1 (same file). Throws if an anchor is gone.
# Listed in CHANGES.md. Needs the client patch (the items and spells).
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: zone lures, bait and fish schools (Fishing.Trophies.Enable)"

$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'

$declarations = @'
namespace WcmeTackle
{
    bool Lured(Player* player);
    uint8 Fished(Loot* loot, Player* player);
    float Bonus(uint8 school, uint8 kind);
}

namespace WcmeTrophy
{
'@
Edit-Core $cache "namespace WcmeTrophy`n{`n" ($declarations + "`n") 'the WcmeTrophy namespace (E4)'

$poleLure = @'
    bool Lured(Player* player)
    {
        Item* pole = player->GetItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_MAINHAND);
        return pole && pole->GetTemplate()->Class == ITEM_CLASS_WEAPON &&
            pole->GetTemplate()->SubClass == ITEM_SUBCLASS_WEAPON_FISHING_POLE &&
            pole->GetEnchantmentId(TEMP_ENCHANTMENT_SLOT);
    }
'@
$zoneLure = @'
    bool Lured(Player* player)
    {
        return WcmeTackle::Lured(player);
    }
'@
Edit-Core $cache $poleLure $zoneLure 'the pole lure check in WcmeTrophy (E4)'

$junk = @'
        if (junk)
            return;
        uint32 const zone = player->GetZoneId();
        uint32 const guid = player->GetGUID().GetCounter();
'@
Edit-Core $cache $junk ($junk + "`n        uint8 const school = WcmeTackle::Fished(loot, player);`n") 'the junk check in WcmeTrophy::Catch (E4)'
Edit-Core $cache "roll_chance_f(Chance(trophy.kind) * multiplier)" "roll_chance_f(Chance(trophy.kind) * multiplier * WcmeTackle::Bonus(school, trophy.kind))" 'the trophy roll in WcmeTrophy::Catch (E4)'

$tackle = @'
namespace WcmeTackle
{
    enum Kind : uint8 { LureItem = 0, BaitItem = 1 };
    enum School : uint8 { NoSchool = 0, Teeming = 1, Glimmering = 2, Ancient = 3 };

    uint32 const ZoneLure = 9990115;
    uint32 const PrepareBait = 9990117;
    uint32 const Schools[] = { 9770001, 9770002, 9770003 };
    uint32 const FishPerBait = 5;
    uint32 const SchoolCatches = 5;
    uint32 const SchoolSeconds = 180;
    float const SchoolReach = 25.0f;
    float const WaterReach = 20.0f;

    struct ZoneBait
    {
        uint32 fish;
        uint32 bait;
    };

    std::unordered_map<uint32, uint32> LureZone;
    std::unordered_map<uint32, uint32> BaitZone;
    std::unordered_map<uint32, ZoneBait> BaitFor;

    void Load()
    {
        LureZone.clear();
        BaitZone.clear();
        BaitFor.clear();
        if (QueryResult result = WorldDatabase.Query("SELECT `item`, `kind`, `zone`, `fish` FROM `wcme_angler_tackle`"))
            do
            {
                Field* fields = result->Fetch();
                uint32 const item = fields[0].Get<uint32>();
                uint32 const zone = fields[2].Get<uint32>();
                if (!sObjectMgr->GetItemTemplate(item))
                    continue;
                if (fields[1].Get<uint8>() == LureItem)
                    LureZone[item] = zone;
                else if (sObjectMgr->GetItemTemplate(fields[3].Get<uint32>()))
                {
                    BaitZone[item] = zone;
                    BaitFor[zone] = { fields[3].Get<uint32>(), item };
                }
            } while (result->NextRow());
        LOG_INFO("server.loading", ">> Loaded {} zone lures and {} baits", LureZone.size(), BaitZone.size());
    }

    bool InZone(std::unordered_map<uint32, uint32> const& zones, uint32 item, Player* player)
    {
        auto const found = zones.find(item);
        return found != zones.end() && found->second == player->GetZoneId();
    }

    uint32 LureOf(Player* player, Aura const* aura)
    {
        if (uint32 const entry = aura->GetCastItemEntry())
            return entry;
        Item const* lure = player->GetItemByGuid(aura->GetCastItemGUID());
        return lure ? lure->GetEntry() : 0;
    }

    bool Lured(Player* player)
    {
        Aura const* aura = player->GetAura(ZoneLure);
        return aura && InZone(LureZone, LureOf(player, aura), player);
    }

    GameObject* SchoolNear(Player* player)
    {
        GameObject* nearest = nullptr;
        for (uint32 entry : Schools)
            if (GameObject* school = player->FindNearestGameObject(entry, SchoolReach, true))
                if (!nearest || player->GetDistance(school) < player->GetDistance(nearest))
                    nearest = school;
        return nearest;
    }

    uint8 Fished(Loot* loot, Player* player)
    {
        GameObject* school = SchoolNear(player);
        if (!school)
            return NoSchool;
        uint8 const kind = uint8(Teeming + (school->GetEntry() - Schools[0]));
        if (kind == Teeming)
            for (LootItem& entry : loot->items)
            {
                ItemTemplate const* proto = sObjectMgr->GetItemTemplate(entry.itemid);
                if (proto && !entry.needs_quest && proto->GetMaxStackSize() > 1 &&
                    (proto->Class == ITEM_CLASS_CONSUMABLE || proto->Class == ITEM_CLASS_TRADE_GOODS))
                    entry.count = uint8(std::min<uint32>(entry.count * 2u, proto->GetMaxStackSize()));
            }
        school->AddUse();
        if (school->GetUseCount() >= SchoolCatches)
            school->DespawnOrUnsummon();
        return kind;
    }

    float Bonus(uint8 school, uint8 kind)
    {
        if (school == Glimmering)
            return 2.0f;
        if (school == Ancient && kind == WcmeTrophy::Master)
            return 3.0f;
        return 1.0f;
    }

    bool FindWater(Player* player, Position& spot)
    {
        Map* map = player->GetMap();
        uint32 const phase = player->GetPhaseMask();
        float const facing = player->GetOrientation();
        for (float distance = 4.0f; distance <= WaterReach; distance += 4.0f)
            for (int32 turn = 0; turn < 8; ++turn)
            {
                float const angle = facing + float(M_PI) / 4.0f * float(turn);
                float const x = player->GetPositionX() + distance * std::cos(angle);
                float const y = player->GetPositionY() + distance * std::sin(angle);
                LiquidData const water = map->GetLiquidData(phase, x, y, player->GetPositionZ(),
                    player->GetCollisionHeight(), MAP_LIQUID_TYPE_WATER | MAP_LIQUID_TYPE_OCEAN);
                if (water.Status == LIQUID_MAP_NO_WATER || water.Level == INVALID_HEIGHT ||
                    std::fabs(water.Level - player->GetPositionZ()) > 10.0f ||
                    map->GetHeight(phase, x, y, water.Level) > water.Level - 1.0f)
                    continue;
                spot.Relocate(x, y, water.Level, angle);
                return true;
            }
        return false;
    }
}

class spell_wcme_zone_lure : public SpellScript
{
    PrepareSpellScript(spell_wcme_zone_lure);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Item* lure = GetCastItem();
        if (!player || !lure || !WcmeTackle::InZone(WcmeTackle::LureZone, lure->GetEntry(), player))
            return SPELL_FAILED_INCORRECT_AREA;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_zone_lure::CheckCast);
    }
};

class spell_wcme_toss_bait : public SpellScript
{
    PrepareSpellScript(spell_wcme_toss_bait);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Item* bait = GetCastItem();
        if (!player || !bait || !WcmeTackle::InZone(WcmeTackle::BaitZone, bait->GetEntry(), player))
            return SPELL_FAILED_INCORRECT_AREA;
        if (!WcmeTackle::FindWater(player, _spot))
            return SPELL_FAILED_NOT_FISHABLE;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;
        uint32 const roll = urand(0, 99);
        uint32 const school = WcmeTackle::Schools[roll < 60 ? 0 : roll < 90 ? 1 : 2];
        if (GameObject* raised = player->SummonGameObject(school, _spot.GetPositionX(), _spot.GetPositionY(),
            _spot.GetPositionZ(), _spot.GetOrientation(), 0.0f, 0.0f, 0.0f, 0.0f, WcmeTackle::SchoolSeconds, false,
            GO_SUMMON_TIMED_DESPAWN))
        {
            raised->SetSpawnedByDefault(false);
            raised->UpdateObjectVisibility();
            ChatHandler(player->GetSession()).SendSysMessage(Acore::StringFormat(
                "|cff66ccffA {} rises.|r Fish within 25 yards of it: 3 min or 5 catches.", raised->GetGOInfo()->name));
        }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_toss_bait::CheckCast);
        OnEffectHit += SpellEffectFn(spell_wcme_toss_bait::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }

    Position _spot;
};

class spell_wcme_prepare_bait : public SpellScript
{
    PrepareSpellScript(spell_wcme_prepare_bait);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return SPELL_FAILED_DONT_REPORT;
        auto const found = WcmeTackle::BaitFor.find(player->GetZoneId());
        if (found == WcmeTackle::BaitFor.end())
            return SPELL_FAILED_INCORRECT_AREA;
        if (!player->HasItemCount(found->second.fish, WcmeTackle::FishPerBait))
            return SPELL_FAILED_REAGENTS;
        ItemPosCountVec space;
        InventoryResult const fits = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, space, found->second.bait, 1);
        if (fits != EQUIP_ERR_OK)
        {
            player->SendEquipError(fits, nullptr, nullptr, found->second.bait);
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;
        auto const found = WcmeTackle::BaitFor.find(player->GetZoneId());
        if (found == WcmeTackle::BaitFor.end() || !player->HasItemCount(found->second.fish, WcmeTackle::FishPerBait))
            return;
        player->DestroyItemCount(found->second.fish, WcmeTackle::FishPerBait, true);
        player->AddItem(found->second.bait, 1);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_prepare_bait::CheckCast);
        OnEffectHit += SpellEffectFn(spell_wcme_prepare_bait::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

class wcme_angler_tackle_player : public PlayerScript
{
public:
    wcme_angler_tackle_player() : PlayerScript("wcme_angler_tackle_player",
        {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_UPDATE_ZONE}) { }

    void OnPlayerLogin(Player* player) override
    {
        if (WcmeAnglers::Earns(player) && !player->HasSpell(WcmeTackle::PrepareBait))
            player->learnSpell(WcmeTackle::PrepareBait);
    }

    void OnPlayerUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        Aura const* aura = player->GetAura(WcmeTackle::ZoneLure);
        if (!aura)
            return;
        auto const found = WcmeTackle::LureZone.find(WcmeTackle::LureOf(player, aura));
        if (found == WcmeTackle::LureZone.end() || found->second != newZone)
            player->RemoveAurasDueToSpell(WcmeTackle::ZoneLure);
    }
};

class wcme_angler_tackle_world : public WorldScript
{
public:
    wcme_angler_tackle_world() : WorldScript("wcme_angler_tackle_world", {WORLDHOOK_ON_STARTUP}) { }

    void OnStartup() override
    {
        WcmeTackle::Load();
    }
};

'@
Edit-Core $cache "class wcme_mastery_player : public PlayerScript`n" ($tackle + "class wcme_mastery_player : public PlayerScript`n") 'the wcme_mastery_player class (patch 51)'
Edit-Core $cache "    new wcme_angler_journal_world();`n" "    new wcme_angler_journal_world();`n    new wcme_angler_tackle_player();`n    new wcme_angler_tackle_world();`n    RegisterSpellScript(spell_wcme_zone_lure);`n    RegisterSpellScript(spell_wcme_toss_bait);`n    RegisterSpellScript(spell_wcme_prepare_bait);`n" 'the fish journal script registration (E6)'
