# Every rank of an ability counts for the enchants that change it (26 Dec 2026). Scripts, trigger rules, bonus rules and
# cooldown rules named many abilities by their first rank only, so those enchants did little once you had a higher one.
# Rules now fill in the missing ranks when the server starts, scripts ask "is this a rank of that ability", and enchants
# that teach an ability no trainer has later ranks of teach the rank for your level. Also: Dragon Roar uses up Dragon
# Fury, Bloodbath causes the bleed of its rank, Living Lightning's strike comes from the healer, Lava Sweep's bonus with
# Flametongue is that of its rank, and Warden of Demonreach's barrage hits each enemy once. The script rows are in
# sql/enchants/522-every-rank-counts.sql. No setting. Run by the build from the workspace root, after I1. Throws if an
# anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: every rank of an ability counts for its enchants"

$header = @'
/*
 * This file is part of the Wildcard server's additions to AzerothCore. Released under GNU AGPL v3 or later.
 */

#ifndef WCME_SPELL_RANKS_H
#define WCME_SPELL_RANKS_H

#include "SpellInfo.h"
#include "SpellMgr.h"
#include <cstring>
#include <unordered_set>
#include <vector>

// The spell is this one or a later rank of it.
inline bool WcmeIsRankOf(SpellInfo const* spell, uint32 first)
{
    return spell && (spell->Id == first || spell->GetFirstRankSpell()->Id == first);
}

// Ranks of one ability: some chains go on under another name (Stormstrike to Venomous Fury), which is another ability.
inline bool WcmeSameAbility(SpellInfo const* a, SpellInfo const* b)
{
    return a && b && a->SpellFamilyName == b->SpellFamilyName && a->SpellName[0] && b->SpellName[0] &&
        std::strcmp(a->SpellName[0], b->SpellName[0]) == 0;
}

inline std::vector<uint32> WcmeRanksOf(uint32 id)
{
    std::vector<uint32> ranks;
    SpellInfo const* info = sSpellMgr->GetSpellInfo(id);
    if (!info)
        return ranks;
    for (SpellInfo const* rank = info->GetFirstRankSpell(); rank; rank = rank->GetNextRankSpell())
        if (WcmeSameAbility(info, rank))
            ranks.push_back(rank->Id);
    return ranks;
}

// The highest rank a unit of this level can have. A talent's ranks all share one level: those stay as named.
inline uint32 WcmeRankForLevel(uint32 id, uint32 level)
{
    uint32 best = id;
    for (uint32 rank : WcmeRanksOf(id))
        if (sSpellMgr->GetSpellInfo(rank)->SpellLevel <= level &&
            sSpellMgr->GetSpellInfo(rank)->SpellLevel != sSpellMgr->GetSpellInfo(id)->SpellLevel)
            best = rank;
    return best;
}

// Rules name abilities by id, and many name only some ranks. Adds the ranks that no rule of the same effect names.
inline void WcmeAddMissingRanks(std::vector<std::unordered_set<uint32>*> const& lists)
{
    std::unordered_set<uint32> named;
    for (std::unordered_set<uint32> const* list : lists)
        named.insert(list->begin(), list->end());
    for (std::unordered_set<uint32>* list : lists)
        for (uint32 id : std::vector<uint32>(list->begin(), list->end()))
            for (uint32 rank : WcmeRanksOf(id))
                if (!named.contains(rank))
                    list->insert(rank);
}

// The same for one list of debuffs, which grow with your level (a talent's ranks do not).
inline void WcmeAddLevelRanks(std::vector<uint32>& list)
{
    std::unordered_set<uint32> named(list.begin(), list.end());
    for (uint32 id : std::vector<uint32>(list))
        for (uint32 rank : WcmeRanksOf(id))
            if (sSpellMgr->GetSpellInfo(rank)->SpellLevel != sSpellMgr->GetSpellInfo(id)->SpellLevel &&
                named.insert(rank).second)
                list.push_back(rank);
}

#endif
'@
Set-Content 'core/src/server/coa/WcmeSpellRanks.h' ($header.Replace("`r`n", "`n") + "`n") -NoNewline

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
#include "Unit.h"
'@ @'
#include "Unit.h"
#include "WcmeSpellRanks.h"
'@ 'the include of WcmeSpellRanks.h'

Edit-Core $file @'
    uint32 const wanted = keep ? WcmeRankFor(player, ranks) : 0;
    for (uint32 rank : ranks)
        if (rank != wanted && player->HasSpell(rank))
            player->removeSpell(rank, SPEC_MASK_ALL, true);
'@ @'
    // Wildcard (patch I2): a list of one means that ability at the rank for your level.
    std::vector<uint32> all(ranks.begin(), ranks.end());
    if (all.size() == 1)
        if (std::vector<uint32> known = WcmeRanksOf(all.front()); !known.empty())
            all = std::move(known);
    uint32 const wanted = keep ? WcmeRankFor(player, all) : 0;
    for (uint32 rank : all)
        if (rank != wanted && player->HasSpell(rank))
            player->removeSpell(rank, SPEC_MASK_ALL, true);
'@ 'WcmeSyncTaughtRank'

Edit-Core $file @'
            player->ModifySpellCooldown(SAVAGE_BLADE, -4000);
            player->ModifySpellCooldown(GLAIVE_TOSS, -1000);
'@ @'
            for (uint32 rank : WcmeRanksOf(SAVAGE_BLADE))
                player->ModifySpellCooldown(rank, -4000);
            for (uint32 rank : WcmeRanksOf(GLAIVE_TOSS))
                player->ModifySpellCooldown(rank, -1000);
'@ 'the cooldowns of Savage Blade and Glaive Toss'

Edit-Core $file @'
!target->GetAura(PRISM, GetTarget()->GetGUID())
'@ @'
!target->GetAuraOfRankedSpell(PRISM, GetTarget()->GetGUID())
'@ 'the Ice Prism check'

Edit-Core $file @'
            if (Aura* prism = target->GetAura(PRISM, owner->GetGUID()))
                prism->RefreshDuration();
'@ @'
            uint32 spread = WcmeRankForLevel(PRISM, owner->GetLevel());
            if (Aura* prism = target->GetAuraOfRankedSpell(PRISM, owner->GetGUID()))
            {
                prism->RefreshDuration();
                spread = prism->GetId();
            }
'@ 'the Ice Prism refresh'

Edit-Core $file @'
owner->CastSpell(enemy, PRISM, true);
'@ @'
owner->CastSpell(enemy, spread, true);
'@ 'the Ice Prism spread'

Edit-Core $file @'
target->RemoveAura(PRISM, owner->GetGUID());
'@ @'
if (Aura* prism = target->GetAuraOfRankedSpell(PRISM, owner->GetGUID()))
            prism->Remove();
'@ 'the Ice Prism removal'

Edit-Core $file @'
spellId != SWEEP && WcmeNamed(
'@ @'
!WcmeIsRankOf(sSpellMgr->GetSpellInfo(spellId), SWEEP) &&
                WcmeNamed(
'@ 'the Lava Lash check'

Edit-Core $file @'
(spell->Id == SWEEP || WcmeNamedAny(spell, { "Lava Lash", "Fire Blast" }))
'@ @'
(WcmeIsRankOf(spell, SWEEP) || WcmeNamedAny(spell, { "Lava Lash", "Fire Blast" }))
'@ 'the Lava Sweep check'

Edit-Core $file @'
if (spell->Id == SWEEP)
'@ @'
if (WcmeIsRankOf(spell, SWEEP))
'@ 'the Lava Sweep hit'

Edit-Core $file @'
        if (!spell || !eventInfo.GetActionTarget() || (eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK))
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            return spell->Id == DRAGON_ROAR;
        return WcmeDealtDamage(eventInfo) && (WcmeNamedAny(spell, { "Bloodthirst", "Execute" }) ||
'@ @'
        if (!spell || (eventInfo.GetTypeMask() & PERIODIC_PROC_FLAG_MASK))
            return false;
        if (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST)
            return WcmeIsRankOf(spell, DRAGON_ROAR);
        return eventInfo.GetActionTarget() && WcmeDealtDamage(eventInfo) &&
            (WcmeNamedAny(spell, { "Bloodthirst", "Execute" }) ||
'@ 'Dragon Roar'

Edit-Core $file @'
(spell->Id == 1760202 || spell->Id == 1760204)
'@ @'
(WcmeIsRankOf(spell, 1760202) || WcmeIsRankOf(spell, 1760204))
'@ 'Wind Lash'

Edit-Core $file @'
        if (spell->Id == FIRE_HEAL)
'@ @'
        if (WcmeIsRankOf(spell, FIRE_HEAL))
'@ 'the Cauterizing Fire heal'

Edit-Core $file @'
return WcmeDealtDamage(eventInfo) && (spell->Id == FIRE_DAMAGE || WcmeNamedAny(
'@ @'
return WcmeDealtDamage(eventInfo) &&
            (WcmeIsRankOf(spell, FIRE_DAMAGE) || WcmeNamedAny(
'@ 'the Cauterizing Fire damage'

Edit-Core $file @'
if (spell->Id == FIRE_DAMAGE || spell->Id == FIRE_HEAL)
'@ @'
if (WcmeIsRankOf(spell, FIRE_DAMAGE) || WcmeIsRankOf(spell, FIRE_HEAL))
'@ 'Cauterizing Fire'

Edit-Core $file @'
return spell->Id == BLOOD_ARROW || spell->Id == SHADOW_ARROW ||
'@ @'
return WcmeIsRankOf(spell, BLOOD_ARROW) || WcmeIsRankOf(spell, SHADOW_ARROW) ||
'@ 'the Dark Ranger arrows'

Edit-Core $file @'
        return spell && spell->Id != BLEED && eventInfo.GetActionTarget()
'@ @'
        return spell && !WcmeIsRankOf(spell, BLEED) && eventInfo.GetActionTarget()
'@ 'the Bloodbath check'

Edit-Core $file @'
        PreventDefaultAction();
        Unit* owner = GetTarget();
        SpellInfo const* bleed = sSpellMgr->GetSpellInfo(BLEED);
'@ @'
        PreventDefaultAction();
        Unit* owner = GetTarget();
        // Each rank has a bleed of its own.
        SpellInfo const* bleed = sSpellMgr->GetSpellInfo(GetSpellInfo()->Effects[EFFECT_0].TriggerSpell);
'@ 'the Bloodbath bleed'

Edit-Core $file @'
        int32 const perTick = std::max(1, int32((5 + 0.05f * owner->GetTotalAttackPowerValue(BASE_ATTACK)) / ticks));
        owner->CastCustomSpell(BLEED, 
'@ @'
        float const total = bleed->Effects[EFFECT_0].CalcValue() + 0.05f * owner->GetTotalAttackPowerValue(BASE_ATTACK);
        int32 const perTick = std::max(1, int32(total / ticks));
        owner->CastCustomSpell(bleed->Id, 
'@ 'the Bloodbath damage'

Edit-Core $file @'
return spell->Id == ARTILLERY || spell->Id == SHADOW_ARROW || Empowered(spell) ||
'@ @'
return spell->Id == ARTILLERY || Empowered(spell) ||
'@ 'the Dark Ranger casts'

Edit-Core $file @'
if (spell->Id == SHADOW_ARROW && WcmeHasAnyAura
'@ @'
if (WcmeIsRankOf(spell, SHADOW_ARROW) && WcmeHasAnyAura
'@ 'Shadow Arrow and Nightfall'

Edit-Core $file @'
bool const shot = spell->Id == PISTOL_SHOT || spell->Id == GRAPE_SHOT;
'@ @'
bool const shot = WcmeIsRankOf(spell, PISTOL_SHOT) || spell->Id == GRAPE_SHOT;
'@ 'the Gunslinger shots'

Edit-Core $file @'
return spell->Id == PISTOL_SHOT ||
'@ @'
return WcmeIsRankOf(spell, PISTOL_SHOT) ||
'@ 'the Pistol Shot check'

Edit-Core $file @'
if (spell->Id == PISTOL_SHOT)
'@ @'
if (WcmeIsRankOf(spell, PISTOL_SHOT))
'@ 'the Pistol Shot hit'

Edit-Core $file @'
spell->SpellFamilyName != SPELLFAMILY_WARRIOR && spell->Id != THRUST
'@ @'
spell->SpellFamilyName != SPELLFAMILY_WARRIOR && !WcmeIsRankOf(spell, THRUST)
'@ 'the Hoplite check'

Edit-Core $file @'
        if (spell->Id == THRUST)
            return
'@ @'
        if (WcmeIsRankOf(spell, THRUST))
            return
'@ 'the Thrust check'

Edit-Core $file @'
        if (spell->Id == THRUST)
        {
'@ @'
        if (WcmeIsRankOf(spell, THRUST))
        {
'@ 'the Thrust hit'

Edit-Core $file @'
if (GetSpellInfo()->Id != 978533)
'@ @'
if (!WcmeIsRankOf(GetSpellInfo(), 978533))
'@ 'Shield Strike'

Edit-Core $file @'
if (spell->Id == VOLTAIC_BITE_HIT)
'@ @'
if (WcmeIsRankOf(spell, VOLTAIC_BITE_HIT))
'@ 'the Voltaic Bite check'

Edit-Core $file @'
if (eventInfo.GetSpellInfo()->Id != VOLTAIC_BITE_HIT)
'@ @'
if (!WcmeIsRankOf(eventInfo.GetSpellInfo(), VOLTAIC_BITE_HIT))
'@ 'the Voltaic Bite hit'

Edit-Core $file @'
if (Aura* hide = owner->GetAura(THUNDER_HIDE))
'@ @'
if (Aura* hide = owner->GetAuraOfRankedSpell(THUNDER_HIDE))
'@ 'the charges of Thunder Hide'

Edit-Core $file @'
if (spell->Id == LOCUST_SHOT || spell->Id == TOXIC_SURGE_HIT || spell->Id == WILD_QUIVER_SHOT)
'@ @'
if (WcmeIsRankOf(spell, LOCUST_SHOT) || spell->Id == TOXIC_SURGE_HIT || spell->Id == WILD_QUIVER_SHOT)
'@ 'the Locust Shot check'

Edit-Core $file @'
if (spell->Id == LOCUST_SHOT || spell->Id == TOXIC_SURGE_HIT)
'@ @'
if (WcmeIsRankOf(spell, LOCUST_SHOT) || spell->Id == TOXIC_SURGE_HIT)
'@ 'the Locust Shot hit'

Edit-Core $file @'
        if (attacker->IsControlledByPlayer() && target->HasAura(92815))
'@ @'
        if (attacker->IsControlledByPlayer() && target->GetAuraOfRankedSpell(92815))
'@ 'Thunder Hide against players'

Edit-Core $file @'
        if (target && attacker && damage && attacker->IsControlledByPlayer() && target->HasAura(92815))
'@ @'
        if (target && attacker && damage && attacker->IsControlledByPlayer() && target->GetAuraOfRankedSpell(92815))
'@ 'Thunder Hide against players'

Edit-Core $file @'
    static constexpr uint32 LIVING_LIGHTNING_DAMAGE = 86449;
'@ @'
    static constexpr uint32 LIVING_LIGHTNING_STRIKE = 271162; // spell_wcme_living_lightning_fork
'@ 'the Living Lightning strike'

Edit-Core $file @'
        if (spell->Id == LIVING_LIGHTNING_DAMAGE)
            return WcmeDealtDamage(eventInfo) && target->HasAura(ROD
'@ @'
        if (WcmeIsRankOf(spell, LIVING_LIGHTNING_STRIKE))
            return WcmeDealtDamage(eventInfo) && target->HasAura(ROD
'@ 'the Living Lightning check'

Edit-Core $file @'
if (spell->Id == LIVING_LIGHTNING_DAMAGE)
'@ @'
if (WcmeIsRankOf(spell, LIVING_LIGHTNING_STRIKE))
'@ 'the Living Lightning hit'

Edit-Core $file @'
        if (spell->Id == SUNBURST)
            return target->Is
'@ @'
        if (WcmeIsRankOf(spell, SUNBURST))
            return target->Is
'@ 'the Sunburst check'

Edit-Core $file @'
if (spell->Id == SUNBURST)
'@ @'
if (WcmeIsRankOf(spell, SUNBURST))
'@ 'the Sunburst hit'

Edit-Core $file @'
return (spell->Id == FUEGO || spell->Id == ARCTIS) &&
'@ @'
return (WcmeIsRankOf(spell, FUEGO) || WcmeIsRankOf(spell, ARCTIS)) &&
           
'@ 'the Fuego check'

Edit-Core $file @'
        if (!(eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST))
        {
            bool const fuego = spell->Id == FUEGO;
'@ @'
        if (!(eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST))
        {
            bool const fuego = WcmeIsRankOf(spell, FUEGO);
'@ 'Fuego'

Edit-Core $file @'
            bool const fuego = spell->Id == FUEGO;
'@ @'
            bool const fuego = WcmeIsRankOf(spell, FUEGO);
'@ 'Fuego'

Edit-Core $file @'
if (spell->Id == FUEGO || spell->Id == ARCTIS)
'@ @'
if (WcmeIsRankOf(spell, FUEGO) || WcmeIsRankOf(spell, ARCTIS))
'@ 'the Fuego cast'

Edit-Core $file @'
return spell && spell->Id == LOAS_ASSAULT;
'@ @'
return WcmeIsRankOf(spell, LOAS_ASSAULT);
'@ 'Loa''s Assault'

Edit-Core $file @'
spell->Dispel == DISPEL_DISEASE || spell->Id == 990021;
'@ @'
spell->Dispel == DISPEL_DISEASE || WcmeIsRankOf(spell, 990021);
'@ 'Insect Swarm (Plague)'

Edit-Core $file @'
spell->SpellFamilyName == SPELLFAMILY_PALADIN) || spell->Id == PROMISE[0]);
'@ @'
spell->SpellFamilyName == SPELLFAMILY_PALADIN) ||
                WcmeIsRankOf(spell, PROMISE[0]));
'@ 'the Crusader''s Promise check'

Edit-Core $file @'
        if (spell->Id == PROMISE[0])
        {
'@ @'
        if (WcmeIsRankOf(spell, PROMISE[0]))
        {
'@ 'the Crusader''s Promise cast'

Edit-Core $file @'
                WcmeExtraDamage(owner, target, spell, int64(damage->GetDamage() + damage->GetAbsorb()) / 2);
            }
            owner->m_Events.AddEventAtOffset([owner]() { owner->RemoveAurasDueToSpell(SWEEPER); }, 200ms);
'@ @'
                // Wildcard (patch I2): each rank says how much more.
                WcmeExtraDamage(owner, target, spell, int64(damage->GetDamage() + damage->GetAbsorb()) *
                    spell->Effects[EFFECT_1].CalcValue() / 100);
            }
            owner->m_Events.AddEventAtOffset([owner]() { owner->RemoveAurasDueToSpell(SWEEPER); }, 200ms);
'@ 'Lava Sweep''s bonus with Flametongue'

Edit-Core $file @'
// (997429): 3 blows of 225% weapon damage over a second. Mongoose Bite
'@ @'
// (997429): 3 blows of weapon damage over a second. Mongoose Bite
'@ 'the note on Pirate''s Flurry'

Edit-Core $file @'
damage = int32(int64(damage) * (100 + pvp * stacks) / (100 + pve * stacks));
'@ @'
// Wildcard (patch I2): takes out what the buff really adds, so a change of its number needs none here.
        damage = int32(int64(damage) * (100 + pvp * stacks) / (100 + effect->GetAmount()));
'@ 'the share taken out against players'

Edit-Core $file @'
uint32 buff, int32 pve, int32 pvp, int32& damage)
'@ @'
uint32 buff, int32 pvp, int32& damage)
'@ 'the player share''s parameters'

Edit-Core $file @'
997050, 30, 5, damage);
'@ @'
997050, 5, damage);
'@ 'Gunslinger''s Strike against players'

Edit-Core $file @'
986138, 25, 15, damage);
'@ @'
986138, 15, damage);
'@ 'Titanic Power against players'

Edit-Core $file @'
997422, 30, 10, damage);
'@ @'
997422, 10, damage);
'@ 'Arugal''s Fury against players'

Edit-Core $file @'
owner->CastCustomSpell(FLURRY, SPELLVALUE_BASE_POINT0, 225, victim, true);
'@ @'
owner->CastSpell(victim, FLURRY, true);
'@ 'the damage of Pirate''s Flurry'

Edit-Core $file @'
WcmeCutCooldownByName(owner, "Dragon Roar", 5000);
'@ @'
WcmeCutCooldownByName(owner, "Dragon Roar", 3000);
'@ 'the time off Dragon Roar'

$file = 'core/src/server/coa/AscensionMysticEnchantProcs.cpp'
Edit-Core $file @'
#include "WorldScript.h"
'@ @'
#include "WcmeSpellRanks.h"
#include "WorldScript.h"
'@ 'the include of WcmeSpellRanks.h'

Edit-Core $file @'
        for (std::size_t index = 0; index < Storage.size(); ++index)
            Rules[keys[index].first][keys[index].second].push_back(&Storage[index]);
'@ @'
        // Wildcard (patch I2): a rule that names one rank of an ability means every rank.
        std::unordered_map<uint64, std::vector<std::unordered_set<uint32>*>> lists;
        for (std::size_t index = 0; index < Storage.size(); ++index)
        {
            Rules[keys[index].first][keys[index].second].push_back(&Storage[index]);
            lists[uint64(keys[index].first) * MAX_SPELL_EFFECTS + keys[index].second].push_back(&Storage[index].Spells);
        }
        for (auto const& [key, spells] : lists)
            WcmeAddMissingRanks(spells);
'@ 'the ranks of the proc rules'

$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
Edit-Core $file @'
#include "WorldScript.h"
'@ @'
#include "WcmeSpellRanks.h"
#include "WorldScript.h"
'@ 'the include of WcmeSpellRanks.h'

Edit-Core $file @'
                bonus.Spells.insert(ids.begin(), ids.end());
'@ @'
                bonus.Spells.insert(ids.begin(), ids.end());
                WcmeAddMissingRanks({ &bonus.Spells }); // Wildcard (patch I2)
'@ 'the ranks of the bonuses against monsters or players'

Edit-Core $file @'
            Rules.push_back(std::move(rule));
        } while (result->NextRow());
'@ @'
            Rules.push_back(std::move(rule));
        } while (result->NextRow());
        // Wildcard (patch I2): a rule that names one rank of an ability means every rank.
        std::unordered_map<uint64, std::vector<std::unordered_set<uint32>*>> lists;
        for (BonusRule& rule : Rules)
        {
            lists[uint64(rule.Enchant) * MAX_SPELL_EFFECTS + rule.Effect].push_back(&rule.Spells);
            WcmeAddLevelRanks(rule.TargetAura);
            WcmeAddLevelRanks(rule.CountAura);
        }
        for (auto const& [key, spells] : lists)
            WcmeAddMissingRanks(spells);
'@ 'the ranks of the bonus rules'

$file = 'core/src/server/coa/WcmeEnchantActions.cpp'
Edit-Core $file @'
#include "Unit.h"
'@ @'
#include "Unit.h"
#include "WcmeSpellRanks.h"
'@ 'the include of WcmeSpellRanks.h'

Edit-Core $file @'
            rule.Amount = fields[8].Get<int32>();
'@ @'
            // Wildcard (patch I2): a cooldown named by one rank means every rank.
            if (rule.Action != WcmeAction::CastTarget && rule.Action != WcmeAction::CastSelf)
            {
                std::unordered_set<uint32> all(rule.ActionSpells.begin(), rule.ActionSpells.end());
                WcmeAddMissingRanks({ &all });
                rule.ActionSpells.assign(all.begin(), all.end());
            }
            rule.Amount = fields[8].Get<int32>();
'@ 'the ranks of the cooldowns'

Edit-Core $file @'
                for (uint32 spellId : rule->ActionSpells)
                {
'@ @'
                for (uint32 firstRank : rule->ActionSpells)
                {
                    uint32 const spellId = WcmeRankForLevel(firstRank, owner->GetLevel());
'@ 'the rank an action casts'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $file @'
        static constexpr std::array<std::pair<uint32, uint32>, 8> ranks = {{
            { 271153, 271162 },
'@ @'
        // Wildcard (patch I2): the Legendary's own ranks (86441-86448) too; their strike came from the healed ally.
        static constexpr std::array<std::pair<uint32, uint32>, 16> ranks = {{
            { 86441, 271162 }, { 86442, 271167 }, { 86443, 271168 }, { 86444, 271169 },
            { 86445, 271170 }, { 86446, 271171 }, { 86447, 271172 }, { 86448, 271173 },
            { 271153, 271162 },
'@ 'the strikes of Living Lightning'

$file = 'core/src/server/coa/AscensionWildcard.h'
Edit-Core $file @'
bool UnlearnForReroll(Player* player, std::uint32_t entryId);
}
'@ @'
bool UnlearnForReroll(Player* player, std::uint32_t entryId);
// Wildcard (patch I2): class trainers sell later ranks of this ability.
bool TrainsHigherRanks(std::uint32_t spellId);
}
'@ 'the end of AscensionWildcard.h'

$file = 'core/src/server/coa/AscensionWildcard.cpp'
Edit-Core $file @'
bool UnlearnForReroll(Player* player, std::uint32_t entryId)
{
'@ @'
bool TrainsHigherRanks(std::uint32_t spellId)
{
    return Loaded.RankLadders.contains(sSpellMgr->GetFirstSpellInChain(spellId));
}

bool UnlearnForReroll(Player* player, std::uint32_t entryId)
{
'@ 'UnlearnForReroll'

$file = 'core/src/server/coa/AscensionMysticEnchant.cpp'
Edit-Core $file @'
#include "WorldPacket.h"
'@ @'
#include "WcmeSpellRanks.h"
#include "WorldPacket.h"
'@ 'the include of WcmeSpellRanks.h'

Edit-Core $file @'
void SyncAuras(Player* player, State& state)
{
'@ @'
// Wildcard (patch I2): teaches an enchant's ability, or takes it back. Trainers sell later ranks only of abilities that
// can be rolled; any other is given at the rank for your level, or it would stay at the first rank for good.
void WcmeSyncTaught(Player* player, uint32 taught, bool teach)
{
    SpellInfo const* info = sSpellMgr->GetSpellInfo(taught);
    uint32 wanted = teach ? taught : 0;
    if (info && !info->IsPassive() && !AscensionWildcard::TrainsHigherRanks(taught))
    {
        if (teach)
            wanted = WcmeRankForLevel(taught, player->GetLevel());
        for (uint32 rank : WcmeRanksOf(taught))
            if (rank != wanted && player->HasSpell(rank))
                player->removeSpell(rank, SPEC_MASK_ALL, true);
    }
    if (!teach && player->HasSpell(taught))
        player->removeSpell(taught, SPEC_MASK_ALL, true);
    if (wanted && !player->HasSpell(wanted))
        player->learnSpell(wanted, true);
}

void SyncAuras(Player* player, State& state)
{
'@ 'SyncAuras'

Edit-Core $file @'
                for (uint32 taught : enchant->Taught)
                    player->removeSpell(taught, SPEC_MASK_ALL, true);
'@ @'
                for (uint32 taught : enchant->Taught)
                    WcmeSyncTaught(player, taught, false);
'@ 'the taught spells taken back'

Edit-Core $file @'
                if (bool const known = player->HasSpell(taught); mayTeach && !known)
                    player->learnSpell(taught, true);
                else if (!mayTeach && known && !mayStay.contains(taught))
                    player->removeSpell(taught, SPEC_MASK_ALL, true);
'@ @'
                if (mayTeach || !mayStay.contains(taught))
                    WcmeSyncTaught(player, taught, mayTeach);
'@ 'the taught spells'

Edit-Core $file @'
            if (Enchant const* enchant = !spell || !state->Auras.contains(spell) || state->WcmeIdle.contains(spell) ?
                nullptr : Loaded.FindSpell(spell))
                for (auto const& [original, replacement] : Replacements(*enchant))
                    if (WcmeRankedReplacement(replacement))
                        WcmeSyncRankedReplacement(player, *state, original, replacement,
                            WcmeMayTeach(player, *enchant));
'@ @'
            if (Enchant const* enchant = !spell || !state->Auras.contains(spell) || state->WcmeIdle.contains(spell) ?
                nullptr : Loaded.FindSpell(spell))
            {
                if (WcmeMayTeach(player, *enchant))
                    for (uint32 taught : enchant->Taught)
                        WcmeSyncTaught(player, taught, true);
                for (auto const& [original, replacement] : Replacements(*enchant))
                    if (WcmeRankedReplacement(replacement))
                        WcmeSyncRankedReplacement(player, *state, original, replacement,
                            WcmeMayTeach(player, *enchant));
            }
'@ 'the ranks at a new level'

Edit-Core $file @'
        for (uint32 taught : enchant->Taught)
            if (!player->HasSpell(taught))
                player->learnSpell(taught, true);
'@ @'
        for (uint32 taught : enchant->Taught)
            WcmeSyncTaught(player, taught, true);
'@ 'the taught spells of a GM aura'

$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'
Edit-Core $file @'
        // Elemental Lord against players (990276-990278): 30%, as agreed with its cut against monsters.
'@ @'
        // Living Lightning (86441-86448, patch I2): the healed ally cast its strike; now the healer does (its script).
        ApplySpellFix({ 86441, 86442, 86443, 86444, 86445, 86446, 86447, 86448 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_1].Effect = 0;
        });

        // Unleashed Fuego and Arctis (302048, 302049, patch I2) carry a finished share of a hit, one missile an
        // enemy: the script picks the enemies, so a missile doesn't jump on. The empowered buffs
        // (997404, 997405) fired them a second time by themselves, beside the enchant's script.
        ApplySpellFix({ 302048, 302049 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_0].DieSides = 0;
            spellInfo->Effects[EFFECT_0].ChainTarget = 0;
            spellInfo->AscensionInheritsResolvedAmount = true;
            spellInfo->AscensionInheritsPowerScaling = true;
            spellInfo->AttributesEx2 |= SPELL_ATTR2_CANT_CRIT;
        });
        ApplySpellFix({ 997404, 997405 }, [](SpellInfo* spellInfo)
        {
            spellInfo->Effects[EFFECT_0].ApplyAuraName = SPELL_AURA_DUMMY;
            spellInfo->Effects[EFFECT_0].TriggerSpell = 0;
        });
        // Elemental Lord against players (990276-990278): 30%, as agreed with its cut against monsters.
'@ 'the strikes of Living Lightning and Unleashed Fuego'
