# Quality tiers for crafted consumables and enchants (James, 20-24 Dec 2026). A potion, elixir, flask, food or bandage
# made with Alchemy, Cooking or First Aid, and an enchant put on with Enchanting, can come out Uncommon, Rare, Epic or
# Legendary: a copy of the recipe's item or enchant whose effect is Quality.TierPercents (5 10 15 20) percent stronger.
# - The tier is picked by the crafter's skill in that profession on the crafted gear curve (patch 51,
#   BonusStats.CraftCurve and CraftMasteryChances): the chance of tier N is the chance of N gear bonuses, Legendary
#   the chance of 4 or more. Alchemy, Cooking, First Aid and Enchanting now earn Mastery past skill 300 like the gear
#   professions, which moves those chances up (Legendary 25% at Mastery 50).
# - The copies (client-patch/quality_tiers.py, sql/enchants/483-quality-tiers.sql): item copies keep the base item's
#   spell, cooldown and Well Fed rules; the spell cast from one (and Well Fed or anything else its aura triggers) has
#   its effect numbers raised by the tier. Enchant copies are made here at start-up from the base enchant: damage,
#   resistance and stat amounts are scaled in the copy, and an equip, proc or use spell keeps its spell and proc rate
#   but casts (and triggers) with its numbers raised. A proc enchant copy uses its base enchant's proc data.
# - Not changed: enchants from a scroll (vellum) go on at the scroll's own (base) tier; quests and recipes that ask for
#   a base item do not take a copy; the client's spell tooltip shows the base number (the item says its tier); feasts
#   have no tiers; a tier buff cast on a low-level target is not ranked down to its level.
# Quality.Enabled (0 = no new tiers are crafted; existing copies keep working). Run by the build from the workspace
# root, after 51-profession-mastery.ps1. Throws if an anchor is gone. Listed in CHANGES.md. Needs the client patch.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: quality tiers for crafted consumables and enchants (Quality.Enabled)"

$header = @'
#ifndef WCME_QUALITY_H
#define WCME_QUALITY_H

#include "Config.h"
#include "DatabaseEnv.h"
#include "DBCStores.h"
#include "Item.h"
#include "Log.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <sstream>
#include <unordered_map>

// Quality tiers (patches/E3-quality-tiers.ps1): copies of crafted consumables and enchants, tier 1 (Uncommon) to
// 4 (Legendary), listed in wcme_quality_item and wcme_quality_enchant (client-patch/quality_tiers.py).
namespace WcmeQuality
{
    constexpr uint8 MaxTier = 4;

    struct Copy
    {
        uint32 base;
        uint8 tier;
    };

    inline std::unordered_map<uint32, Copy> Items;                            // copy item -> base, tier
    inline std::unordered_map<uint32, std::array<uint32, MaxTier>> ItemTiers; // base item -> copy per tier
    inline std::unordered_map<uint32, Copy> Enchants;
    inline std::unordered_map<uint32, std::array<uint32, MaxTier>> EnchantTiers;
    // The tier (0 = the recipe's own) a craft with this profession comes out at; set by patch 51's script loader.
    inline uint8 (*PickTier)(Player* player, uint32 skill) = nullptr;

    inline float Percent(uint8 tier)
    {
        std::istringstream in(sConfigMgr->GetOption<std::string>("Quality.TierPercents", "5 10 15 20"));
        float percent = 0.0f;
        for (uint8 i = 0; i < tier; ++i)
            if (!(in >> percent))
                break;
        return std::max(0.0f, percent);
    }

    // The same rounding as quality_tiers.py, so the client's enchant text matches what the server applies.
    inline int32 Scaled(int32 value, uint8 tier)
    {
        if (!tier)
            return value;
        return int32(std::floor(double(value) * (100.0 + double(Percent(tier))) / 100.0 + 0.5));
    }

    inline uint32 BaseEnchant(uint32 enchant)
    {
        auto const found = Enchants.find(enchant);
        return found == Enchants.end() ? enchant : found->second.base;
    }

    inline uint8 ItemTier(uint32 entry)
    {
        auto const found = Items.find(entry);
        return found == Items.end() ? 0 : found->second.tier;
    }

    // The tier of the permanent enchant on the item when that enchant equips, procs or uses this spell.
    inline uint8 EnchantTier(Item const* item, uint32 spellId)
    {
        if (!item)
            return 0;
        uint32 const enchant = item->GetEnchantmentId(PERM_ENCHANTMENT_SLOT);
        auto const found = Enchants.find(enchant);
        SpellItemEnchantmentEntry const* entry = found == Enchants.end() ? nullptr :
            sSpellItemEnchantmentStore.LookupEntry(enchant);
        if (!entry)
            return 0;
        for (uint8 s = 0; s < MAX_SPELL_ITEM_ENCHANTMENT_EFFECTS; ++s)
            if (entry->spellid[s] == spellId && (entry->type[s] == ITEM_ENCHANTMENT_TYPE_COMBAT_SPELL ||
                entry->type[s] == ITEM_ENCHANTMENT_TYPE_EQUIP_SPELL || entry->type[s] == ITEM_ENCHANTMENT_TYPE_USE_SPELL))
                return found->second.tier;
        return 0;
    }

    // The tier a spell is cast at: from the tier copy it is cast from, the tier enchant on the item it is cast with,
    // or, for a triggered spell, the same for the aura that triggered it.
    inline uint8 CastTier(SpellInfo const* spell, Item const* castItem, AuraEffect const* triggeredByAura)
    {
        if (castItem)
            return std::max(ItemTier(castItem->GetEntry()), EnchantTier(castItem, spell->Id));
        if (!triggeredByAura)
            return 0;
        Aura const* aura = triggeredByAura->GetBase();
        if (uint8 const tier = ItemTier(aura->GetCastItemEntry()))
            return tier;
        if (!aura->GetCastItemGUID() || Enchants.empty())
            return 0;
        Unit const* caster = aura->GetCaster();
        Player const* owner = caster ? caster->ToPlayer() : nullptr;
        return owner ? EnchantTier(owner->GetItemByGuid(aura->GetCastItemGUID()), aura->GetId()) : 0;
    }

    inline bool ScalesWithTier(SpellEffectInfo const& effect)
    {
        switch (effect.Effect)
        {
            case SPELL_EFFECT_SCHOOL_DAMAGE:
            case SPELL_EFFECT_HEAL:
            case SPELL_EFFECT_ENERGIZE:
            case SPELL_EFFECT_HEALTH_LEECH:
            case SPELL_EFFECT_WEAPON_DAMAGE:
            case SPELL_EFFECT_WEAPON_DAMAGE_NOSCHOOL:
                return true;
            default:
                break;
        }
        if (!effect.IsAura())
            return false;
        switch (effect.ApplyAuraName)
        {
            case SPELL_AURA_DUMMY:
            case SPELL_AURA_PERIODIC_DUMMY:
            case SPELL_AURA_PERIODIC_TRIGGER_SPELL:
            case SPELL_AURA_PROC_TRIGGER_SPELL:
            case SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE:
            case SPELL_AURA_PROC_TRIGGER_SPELL_WITH_VALUE:
            case SPELL_AURA_MOD_SHAPESHIFT:
            case SPELL_AURA_TRANSFORM:
            case SPELL_AURA_MOUNTED:
            case SPELL_AURA_MECHANIC_IMMUNITY:
            case SPELL_AURA_EFFECT_IMMUNITY:
            case SPELL_AURA_STATE_IMMUNITY:
            case SPELL_AURA_SCHOOL_IMMUNITY:
            case SPELL_AURA_DAMAGE_IMMUNITY:
            case SPELL_AURA_DISPEL_IMMUNITY:
            case SPELL_AURA_ADD_FLAT_MODIFIER:
            case SPELL_AURA_ADD_PCT_MODIFIER:
                return false;
            default:
                return true;
        }
    }

    // Raises the spell's effect numbers by its tier, around the middle of the random range: with the usual one-point
    // die the value (base points + 1) is scaled as a whole, so "+5" at 10% shows and gives "+6" (see quality_tiers.py);
    // a wide range (a 2700-4500 heal) moves up by the tier's share of its average. A trigger "with value" passes its
    // already raised amount on, so those auras are not raised twice.
    inline void ApplyCastTier(SpellInfo const* spell, int32* basePoints, Item const* castItem,
        AuraEffect const* triggeredByAura)
    {
        if (Items.empty() && Enchants.empty())
            return;
        uint8 const tier = CastTier(spell, castItem, triggeredByAura);
        if (!tier)
            return;
        for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
        {
            SpellEffectInfo const& effect = spell->Effects[i];
            if (!basePoints[i] || !ScalesWithTier(effect))
                continue;
            int32 const die = effect.DieSides <= 1 ? effect.DieSides : (effect.DieSides + 1) / 2;
            basePoints[i] = Scaled(basePoints[i] + die, tier) - die;
        }
    }

    inline uint32 RecipeSkill(SpellInfo const* spell)
    {
        auto const bounds = sSpellMgr->GetSkillLineAbilityMapBounds(spell->Id);
        return bounds.first == bounds.second ? 0 : bounds.first->second->SkillLine;
    }

    // The copy a craft of `base` with this recipe comes out as, or `base`.
    inline uint32 Crafted(std::unordered_map<uint32, std::array<uint32, MaxTier>> const& tiers, Player* player,
        SpellInfo const* spell, uint32 base)
    {
        auto const found = tiers.find(base);
        if (found == tiers.end() || !PickTier || !player || !sConfigMgr->GetOption<bool>("Quality.Enabled", false))
            return base;
        uint32 const skill = RecipeSkill(spell);
        uint8 const tier = skill ? std::min(PickTier(player, skill), MaxTier) : 0;
        return tier && found->second[tier - 1] ? found->second[tier - 1] : base;
    }

    inline void Load()
    {
        Items.clear();
        ItemTiers.clear();
        Enchants.clear();
        EnchantTiers.clear();
        uint32 skipped = 0;
        if (QueryResult result = WorldDatabase.Query("SELECT `item`, `base`, `tier` FROM `wcme_quality_item`"))
            do
            {
                Field* fields = result->Fetch();
                uint32 const item = fields[0].Get<uint32>();
                uint32 const base = fields[1].Get<uint32>();
                uint8 const tier = fields[2].Get<uint8>();
                if (!tier || tier > MaxTier || item == base || !sObjectMgr->GetItemTemplate(item) ||
                    !sObjectMgr->GetItemTemplate(base))
                {
                    ++skipped;
                    continue;
                }
                Items[item] = {base, tier};
                ItemTiers[base][tier - 1] = item;
            } while (result->NextRow());
        if (QueryResult result = WorldDatabase.Query("SELECT `enchant`, `base`, `tier` FROM `wcme_quality_enchant` ORDER BY `enchant` DESC"))
            do
            {
                Field* fields = result->Fetch();
                uint32 const enchant = fields[0].Get<uint32>();
                uint32 const base = fields[1].Get<uint32>();
                uint8 const tier = fields[2].Get<uint8>();
                SpellItemEnchantmentEntry const* source = sSpellItemEnchantmentStore.LookupEntry(base);
                if (!tier || tier > MaxTier || enchant == base || !source || Enchants.count(base) ||
                    sSpellItemEnchantmentStore.LookupEntry(enchant))
                {
                    ++skipped;
                    continue;
                }
                auto* copy = new SpellItemEnchantmentEntry(*source);
                copy->ID = enchant;
                for (uint8 s = 0; s < MAX_SPELL_ITEM_ENCHANTMENT_EFFECTS; ++s)
                    if (copy->type[s] == ITEM_ENCHANTMENT_TYPE_DAMAGE || copy->type[s] == ITEM_ENCHANTMENT_TYPE_RESISTANCE ||
                        copy->type[s] == ITEM_ENCHANTMENT_TYPE_STAT)
                        copy->amount[s] = uint32(std::max(0, Scaled(int32(copy->amount[s]), tier)));
                sSpellItemEnchantmentStore.SetEntry(enchant, copy);
                Enchants[enchant] = {base, tier};
                EnchantTiers[base][tier - 1] = enchant;
            } while (result->NextRow());
        LOG_INFO("server.loading", ">> Loaded {} quality tier items and {} quality tier enchants ({} skipped)",
            Items.size(), Enchants.size(), skipped);
    }
}

#endif
'@
Set-Content 'core/src/server/game/Spells/WcmeQuality.h' $header.Replace("`r`n", "`n") -NoNewline

# 1. Load the copies once items are loaded (the enchant copies join the DBC store).
$world = 'core/src/server/game/World/World.cpp'
Edit-Core $world "#include `"World.h`"`n" "#include `"World.h`"`n#include `"WcmeQuality.h`"`n" 'the World.h include'
Edit-Core $world "    sObjectMgr->LoadItemTemplates();`n" @'
    sObjectMgr->LoadItemTemplates();

    LOG_INFO("server.loading", "Loading Quality Tiers...");
    WcmeQuality::Load();
'@ 'LoadItemTemplates'

# 2. A spell cast from a tier copy, or by a tier enchant (or triggered by either), has its numbers raised.
$spell = 'core/src/server/game/Spells/Spell.cpp'
Edit-Core $spell "#include `"Spell.h`"`n" "#include `"Spell.h`"`n#include `"WcmeQuality.h`"`n" 'the Spell.h include'
Edit-Core $spell "    InitExplicitTargets(*targets);`n" @'
    InitExplicitTargets(*targets);

    WcmeQuality::ApplyCastTier(m_spellInfo, m_spellValue->EffectBasePoints, m_CastItem, triggeredByAura);
'@ 'InitExplicitTargets in Spell::prepare'

# 3. Crafting picks the tier: the created item, and the enchant put on (not from a scroll).
$effects = 'core/src/server/game/Spells/SpellEffects.cpp'
Edit-Core $effects "#include `"Battleground.h`"`n" "#include `"Battleground.h`"`n#include `"WcmeQuality.h`"`n" 'the Battleground.h include'
Edit-Core $effects @'
    uint32 newitemid = itemId;

    ItemTemplate const* pProto = sObjectMgr->GetItemTemplate(newitemid);
'@ @'
    uint32 newitemid = WcmeQuality::Crafted(WcmeQuality::ItemTiers, player, m_spellInfo, itemId);

    ItemTemplate const* pProto = sObjectMgr->GetItemTemplate(newitemid);
'@ 'the item id in Spell::DoCreateItem'
Edit-Core $effects @'
        uint32 enchant_id = m_spellInfo->Effects[effIndex].MiscValue;
        if (!enchant_id)
            return;

        SpellItemEnchantmentEntry const* pEnchant = sSpellItemEnchantmentStore.LookupEntry(enchant_id);
        if (!pEnchant)
            return;

        // item can be in trade slot and have owner diff. from caster
'@ @'
        uint32 enchant_id = m_spellInfo->Effects[effIndex].MiscValue;
        if (!enchant_id)
            return;

        if (!m_CastItem)
            enchant_id = WcmeQuality::Crafted(WcmeQuality::EnchantTiers, p_caster, m_spellInfo, enchant_id);

        SpellItemEnchantmentEntry const* pEnchant = sSpellItemEnchantmentStore.LookupEntry(enchant_id);
        if (!pEnchant)
            return;

        // item can be in trade slot and have owner diff. from caster
'@ 'the enchant id in Spell::EffectEnchantItemPerm'

# 4. A proc enchant copy procs like its base enchant.
$player = 'core/src/server/game/Entities/Player/Player.cpp'
Edit-Core $player "#include `"Player.h`"`n" "#include `"Player.h`"`n#include `"WcmeQuality.h`"`n" 'the Player.h include'
Edit-Core $player "            SpellEnchantProcEntry const* entry = sSpellMgr->GetSpellEnchantProcEvent(enchant_id);`n" "            SpellEnchantProcEntry const* entry = sSpellMgr->GetSpellEnchantProcEvent(WcmeQuality::BaseEnchant(enchant_id));`n" 'the enchant proc lookup in CastItemCombatSpell'

# 5. Patch 48's bonus stats pick from the store's own stat enchants, never a tier copy.
Edit-Core $cache @'
                if (!entry || entry->type[0] != ITEM_ENCHANTMENT_TYPE_STAT || entry->type[1] || entry->type[2] ||
'@ @'
                if (!entry || WcmeQuality::Enchants.count(id) || entry->type[0] != ITEM_ENCHANTMENT_TYPE_STAT ||
                    entry->type[1] || entry->type[2] ||
'@ 'the stat enchant table in WcmeBonusStats (patch 48)'

# 6. Patch 51: Alchemy, Cooking, First Aid and Enchanting earn Mastery and pick the tier on the gear curve.
$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache "#include `"AscensionAdventurerCachePolicy.h`"`n" "#include `"AscensionAdventurerCachePolicy.h`"`n#include `"WcmeQuality.h`"`n" 'the AscensionAdventurerCachePolicy.h include'
Edit-Core $cache @'
    bool CraftsGear(uint32 skill)
'@ @'
    bool MakesTiers(uint32 skill)
    {
        return skill == SKILL_ALCHEMY || skill == SKILL_COOKING || skill == SKILL_FIRST_AID || skill == SKILL_ENCHANTING;
    }

    bool CraftsGear(uint32 skill)
'@ 'CraftsGear (patch 51)'
Edit-Core $cache @'
    std::string SkillName(uint32 skill)
'@ @'
    uint8 QualityTier(Player* player, uint32 skill)
    {
        auto const curve = CraftCurve();
        if (curve.empty() || !player || !MakesTiers(skill))
            return 0;
        Chances const chances = CraftChances(curve, float(player->GetPureSkillValue(skill)), Level(player, skill));
        float const roll = frand(0.0f, 100.0f);
        return uint8(std::min<std::ptrdiff_t>(WcmeQuality::MaxTier,
            std::count_if(chances.begin(), chances.end(), [roll](float chance) { return roll < chance; })));
    }

    std::string SkillName(uint32 skill)
'@ 'SkillName (patch 51)'
Edit-Core $cache @'
    std::string Describe(uint32 skill, uint32 level)
    {
'@ @'
    std::string Describe(uint32 skill, uint32 level)
    {
        if (MakesTiers(skill))
            if (auto const curve = CraftCurve(); !curve.empty())
            {
                Chances const chances = CraftChances(curve, curve.back().first, level);
                return Acore::StringFormat("crafts at full skill: {:.0f}% Uncommon or better, {:.0f}% Rare or better, {:.0f}% Epic or better, {:.0f}% Legendary",
                    chances[0], chances[1], chances[2], chances[3]);
            }
'@ 'Describe (patch 51)'
$skills = "            SKILL_INSCRIPTION, SKILL_BLACKSMITHING, SKILL_LEATHERWORKING, SKILL_TAILORING, SKILL_ENGINEERING})`n"
$more = "            SKILL_INSCRIPTION, SKILL_BLACKSMITHING, SKILL_LEATHERWORKING, SKILL_TAILORING, SKILL_ENGINEERING,`n            SKILL_ALCHEMY, SKILL_COOKING, SKILL_FIRST_AID, SKILL_ENCHANTING})`n"
Edit-Core $cache "        bool first = true;`n        for (uint32 skill : {SKILL_MINING, SKILL_HERBALISM, SKILL_SKINNING, SKILL_FISHING, SKILL_JEWELCRAFTING,`n$skills" "        bool first = true;`n        for (uint32 skill : {SKILL_MINING, SKILL_HERBALISM, SKILL_SKINNING, SKILL_FISHING, SKILL_JEWELCRAFTING,`n$more" 'the skill list in Send (patch 51)'
Edit-Core $cache "        bool any = false;`n        for (uint32 skill : {SKILL_MINING, SKILL_HERBALISM, SKILL_SKINNING, SKILL_FISHING, SKILL_JEWELCRAFTING,`n$skills" "        bool any = false;`n        for (uint32 skill : {SKILL_MINING, SKILL_HERBALISM, SKILL_SKINNING, SKILL_FISHING, SKILL_JEWELCRAFTING,`n$more" 'the skill list in .mastery (patch 51)'
Edit-Core $cache @'
            float const bonus = Crafting(skill) ? Scale(level, sConfigMgr->GetOption<float>("Mastery.CraftRollMax", 2.0f)) :
'@ @'
            float const bonus = MakesTiers(skill) ? 1.0f : Crafting(skill) ? Scale(level, sConfigMgr->GetOption<float>("Mastery.CraftRollMax", 2.0f)) :
'@ 'the Send bonus (patch 51)'
Edit-Core $cache @'
                uint32(bonus * 100.0f + 0.5f), Crafting(skill) ? "C" : "G");
'@ @'
                uint32(bonus * 100.0f + 0.5f), Crafting(skill) || MakesTiers(skill) ? "C" : "G");
'@ 'the Send kind (patch 51)'
Edit-Core $cache @'
        if (skill && (WcmeMastery::Crafting(skill->SkillLine) || skill->SkillLine == SKILL_JEWELCRAFTING ||
            skill->SkillLine == SKILL_INSCRIPTION))
'@ @'
        if (skill && (WcmeMastery::Crafting(skill->SkillLine) || skill->SkillLine == SKILL_JEWELCRAFTING ||
            skill->SkillLine == SKILL_INSCRIPTION || WcmeMastery::MakesTiers(skill->SkillLine)))
'@ 'the crafting Mastery hook (patch 51)'
Edit-Core $cache "    new wcme_mastery_gathering();`n" "    WcmeQuality::PickTier = &WcmeMastery::QualityTier;`n    new wcme_mastery_gathering();`n" 'the Mastery script registration (patch 51)'
