# A Mystic Enchant with a stance rule (Bitter Cold, Violent Combo, Improved Berserker Stance, Predatory Instincts) or a
# weapon or shield rule (Phalanx Strike, Elemental Daggers, Sword Specialization and others) did not follow it. The
# server switched the enchant on without looking at the rule, the core switched it off when the stance ended or the item
# came off, and nothing switched it on again before the next login or enchant change: the core brings back learned
# spells, talents and glyphs only. Measured on a test server, 28 Dec 2026.
# Now an enchant is switched on only while its rule is met, and again each time the hero enters a fitting stance or
# puts a fitting item on, gets it back after a disarm, or has it repaired. Switching off stays with the core. An
# enchant that may also work without a form (Glimmer of Light, Transferred Intelligence) is never lost, so nothing
# changes for it.
# Divine Fury and Frozen Power went off whenever any item came off: their data asks for item class 0 (consumables),
# which nobody can wear, and names no item. The core now reads that as no rule, as it does -1.
# No setting, no data. Run by the build from the workspace root, after patch 55. Throws if an anchor is gone.
# Listed in CHANGES.md. Tests: tests/gameplay/scenarios/wcme-enchants-*.json.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Mystic Enchants with a stance, weapon or shield rule follow the stance and the gear"

$enchants = 'core/src/server/coa/AscensionMysticEnchant.cpp'
Edit-Core $enchants @'
void SyncAuras(Player* player, State& state)
{
'@ @'
// Wildcard (patch K3): is the enchant's stance and gear rule met? The stance half covers exactly the auras that the
// core removes when a stance ends (Aura::IsRemovedOnShapeLost). It looks at every active form, because Stealth and
// Shadow Dance lie on top of a stance.
bool WcmeEnchantFits(Player const* player, SpellInfo const* info)
{
    if (info->Stances && !info->HasAttribute(SPELL_ATTR2_ALLOW_WHILE_NOT_SHAPESHIFTED) &&
        !info->HasAttribute(SPELL_ATTR0_NOT_SHAPESHIFTED))
    {
        Unit::AuraEffectList const& forms = player->GetAuraEffectsByType(SPELL_AURA_MOD_SHAPESHIFT);
        if (std::none_of(forms.begin(), forms.end(), [info](AuraEffect const* form)
            { return form->GetMiscValue() > 0 && (info->Stances & (uint64(1) << (form->GetMiscValue() - 1))); }))
            return false;
    }
    return (info->EquippedItemClass != ITEM_CLASS_WEAPON && info->EquippedItemClass != ITEM_CLASS_ARMOR) ||
        player->HasItemFitToSpellRequirements(info);
}

void WcmeSyncEnchantAura(Player* player, uint32 spell, uint32 stacks)
{
    Aura* aura = player->GetAura(spell);
    if (SpellInfo const* info = aura ? nullptr : sSpellMgr->GetSpellInfo(spell); info && WcmeEnchantFits(player, info))
        aura = player->AddAura(spell, player);
    if (aura && aura->GetStackAmount() != stacks)
        aura->SetStackAmount(uint8(std::min<uint32>(stacks, 255)));
}

// The core has just switched off what the last stance or item carried: switch on what fits now.
// Not while SyncAuras is at work, whose lists are half old and half new when a form ends with the enchant that taught it.
void WcmeRestoreAuras(Player* player, State const& state)
{
    if (state.WcmeSyncing)
        return;
    for (auto const& [spell, stacks] : state.Auras)
        if (!state.WcmeIdle.contains(spell))
            if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spell); info && (info->Stances ||
                info->EquippedItemClass >= 0))
                WcmeSyncEnchantAura(player, spell, stacks);
}

void SyncAuras(Player* player, State& state)
{
    state.WcmeSyncing = true;
'@ 'the Mystic Enchant aura sync'
Edit-Core $enchants @'
    state.WcmeSynced = true;
'@ @'
    state.WcmeSynced = true;
    state.WcmeSyncing = false;
    WcmeRestoreAuras(player, state);
'@ 'the end of the Mystic Enchant aura sync'
Edit-Core $enchants @'
    bool WcmeIdleDirty = false;
'@ @'
    bool WcmeIdleDirty = false;
    bool WcmeSyncing = false; // patch K3
'@ 'the Mystic Enchant state'
Edit-Core $enchants @'
        Aura* aura = player->GetAura(spell);
        if (!aura)
            aura = player->AddAura(spell, player);
        if (aura && aura->GetStackAmount() != stacks)
            aura->SetStackAmount(uint8(std::min<uint32>(stacks, 255)));
    }
'@ @'
        WcmeSyncEnchantAura(player, spell, stacks);
    }
'@ 'an enchant being switched on'
Edit-Core $enchants @'
                SyncGrants(player, *enchant, !state->WcmeIdle.contains(spell));
    }
'@ @'
                SyncGrants(player, *enchant, !state->WcmeIdle.contains(spell));
        WcmeRestoreAuras(player, *state);
    }
'@ 'the enchants at a form change'
Edit-Core $enchants @'
bool ApplyGuide(Player* player, std::vector<GuideEnchant> const& guide, bool learnMissing)
{
'@ @'
void WcmeGearChanged(Player* player)
{
    if (State const* state = Ready ? Find(player) : nullptr)
        WcmeRestoreAuras(player, *state);
}

bool ApplyGuide(Player* player, std::vector<GuideEnchant> const& guide, bool learnMissing)
{
'@ 'the Mystic Enchant guide'

# Patch 55 calls this whenever the core puts item-dependent auras back: equipping, a disarm ending, a repair.
$cache = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $cache @'
void WcmeOnItemDependentAurasApplied(Player* player)
{
    if (player && WcmeKnowsGearDependentAbility(player))
        WcmeQueueSpellCompanionSync(player);
}
'@ @'
void WcmeOnItemDependentAurasApplied(Player* player)
{
    if (!player)
        return;
    if (WcmeKnowsGearDependentAbility(player))
        WcmeQueueSpellCompanionSync(player);
    AscensionMysticEnchant::WcmeGearChanged(player); // patch K3
}
'@ 'the item-dependent auras put back (patch 55)'
Edit-Core $cache @'
#include "AscensionAdventurerCachePolicy.h"

'@ @'
#include "AscensionAdventurerCachePolicy.h"
#include "AscensionMysticEnchant.h"

'@ 'the includes'
Edit-Core 'core/src/server/coa/AscensionMysticEnchant.h' @'
uint32 ClearActivePreset(Player* player);
'@ @'
uint32 ClearActivePreset(Player* player);

// Wildcard (patch K3): switches worn enchants on again whose weapon or shield is back.
void WcmeGearChanged(Player* player);
'@ 'the Mystic Enchant functions other files may call'

Edit-Core 'core/src/server/game/Entities/Player/Player.cpp' @'
    if (spellInfo->EquippedItemClass < 0)
        return true;

    // scan other equipped items for same requirements (mostly 2 daggers/etc)
'@ @'
    if (spellInfo->EquippedItemClass <= ITEM_CLASS_CONSUMABLE) // Wildcard (patch K3): 0 is no rule either
        return true;

    // scan other equipped items for same requirements (mostly 2 daggers/etc)
'@ 'the item rule of an ability'
