# Tactical Mastery (12295, 12676, 12677; James, 28 Dec 2026). It worked in Defensive Stance and Righteous Fury; now
# also in Frost Presence. With a shield in the off hand it gives nothing: the armor, Stamina and Devastate parts (812295,
# 812676, 812677) drop to 0 and rank 3's stagger stops, also when a shield is put on in the middle of a fight, and all of
# it comes back when the shield is taken off. Any other set of weapons works: one two-hander, one one-hander, two
# one-handers. A broken shield, which blocks nothing, does not count.
# The script is bound in sql/enchants/553-tactical-mastery-shield.sql; the text is in client-patch/spell_texts.py.
# No setting. Run by the build from the workspace root, after patch 55. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Tactical Mastery works in Frost Presence and gives nothing with a shield"

$mechanics = 'core/src/server/coa/AscensionMysticEnchantMechanics.cpp'
Edit-Core $mechanics @'
#include "GameTime.h"
'@ @'
#include "GameTime.h"
#include "GlobalScript.h"
'@ 'the includes'

Edit-Core $mechanics @'
static bool OneHandedEmptyOffHand(Player const* player)
{
'@ @'
// Tactical Mastery's armor, Stamina and Devastate damage, a spell for each rank (patch K2)
static constexpr std::array<uint32, 3> TacticalMastery = { 812295, 812676, 812677 };

static bool IsShield(Item const* item)
{
    return item && item->GetTemplate()->InventoryType == INVTYPE_SHIELD;
}

static bool HasShield(Player const* player)
{
    return IsShield(player->GetUseableItemByPos(INVENTORY_SLOT_BAG_0, EQUIPMENT_SLOT_OFFHAND));
}

static void UpdateTacticalMastery(Player* player, bool shield)
{
    for (uint32 rank : TacticalMastery)
        if (Aura* aura = player->GetAura(rank))
            for (uint8 i = 0; i < MAX_SPELL_EFFECTS; ++i)
                if (AuraEffect* effect = aura->GetEffect(i))
                    effect->ChangeAmount(shield ? 0 : aura->GetSpellInfo()->Effects[i].CalcValue(player));
}

static bool OneHandedEmptyOffHand(Player const* player)
{
'@ 'the weapon checks of review batch 30'

Edit-Core $mechanics @'
    static bool Excluded(Player const* player)
    {
        return player->HasAura(WcmeB30A::TitansGrip) || player->HasAura(WcmeB30A::PathOfHealing) ||
'@ @'
    static bool Excluded(Player const* player)
    {
        return WcmeB30A::HasShield(player) ||
            player->HasAura(WcmeB30A::TitansGrip) || player->HasAura(WcmeB30A::PathOfHealing) ||
'@ 'what stops the stagger of Tactical Mastery'

Edit-Core $mechanics @'
// Stagger (20232): each second deals its share as it was taken
'@ @'
// Tactical Mastery's other parts (812295, 812676, 812677; patch K2): worth nothing while you have a shield. This sets
// them when they come up (login, learning, a new stance); the player script below follows the off hand.
class spell_wcme_tactical_mastery : public AuraScript
{
    PrepareAuraScript(spell_wcme_tactical_mastery);

    void NoShield(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        Player const* player = GetUnitOwner() ? GetUnitOwner()->ToPlayer() : nullptr;
        if (player && WcmeB30A::HasShield(player))
            amount = 0;
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wcme_tactical_mastery::NoShield, EFFECT_ALL, SPELL_AURA_ANY);
    }
};

// The talent and rank 3's stagger ask for Defensive Stance or Righteous Fury; Frost Presence (form 11) joins them.
class wcme_tactical_mastery_stances : public GlobalScript
{
public:
    wcme_tactical_mastery_stances() : GlobalScript("wcme_tactical_mastery_stances",
        { GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR }) { }

    void OnLoadSpellCustomAttr(SpellInfo* info) override
    {
        if (info->Id == 12295 || info->Id == 12676 || info->Id == 12677 || info->Id == 20231)
            info->Stances |= uint64(1) << 10;
    }
};

// An item put on or taken off, broken or repaired. A shield that leaves is still in its slot when the core tells us, so
// the call itself says whether it counts. At login items come without that call, hence OnPlayerEquip.
class wcme_tactical_mastery_off_hand : public PlayerScript
{
public:
    wcme_tactical_mastery_off_hand() : PlayerScript("wcme_tactical_mastery_off_hand",
        { PLAYERHOOK_ON_AFTER_APPLY_ITEM_MODS, PLAYERHOOK_ON_EQUIP }) { }

    void OnPlayerAfterApplyItemMods(Player* player, Item* item, uint8 slot, bool apply) override
    {
        if (slot == EQUIPMENT_SLOT_OFFHAND && WcmeB30A::IsShield(item))
            WcmeB30A::UpdateTacticalMastery(player, apply);
    }

    void OnPlayerEquip(Player* player, Item* item, uint8 bag, uint8 slot, bool /*update*/) override
    {
        if (bag == INVENTORY_SLOT_BAG_0 && slot == EQUIPMENT_SLOT_OFFHAND && WcmeB30A::IsShield(item))
            WcmeB30A::UpdateTacticalMastery(player, WcmeB30A::HasShield(player));
    }
};

// Stagger (20232): each second deals its share as it was taken
'@ 'the Stagger damage script'

Edit-Core $mechanics @'
    RegisterSpellScript(spell_wcme_b30a_stagger);
'@ @'
    RegisterSpellScript(spell_wcme_b30a_stagger);
    RegisterSpellScript(spell_wcme_tactical_mastery);
    new wcme_tactical_mastery_off_hand();
    new wcme_tactical_mastery_stances();
'@ 'the registration of the stagger script'
