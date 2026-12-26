# "More damage against monsters" and "against players" (26 Dec 2026): the client's spell modifier types 38 and 36, which the
# core drops because they are past the end of its modifier table. The buffs named in wcme_against_bonus (created by
# sql/enchants/000-reset.sql, filled by 509-against-monsters.sql) now add their amounts when the damage is dealt, and a
# "your next ..." buff can end shortly after the cast. No table or an empty one: nothing changes. No setting. Run by the
# build from the workspace root, after G1. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: bonuses against monsters and against players"

$file = 'core/src/server/coa/AscensionMysticEnchantBonus.cpp'
Edit-Core $file @'
std::vector<BonusRule> Rules;
'@ @'
std::vector<BonusRule> Rules;

// Wildcard (patch H2): wcme_against_bonus. The spell modifiers "more damage against monsters" (38) and "against players"
// (36) have no place in the core's modifier table, so it drops them. The effects listed here count when the damage is
// dealt: on the spells of their class mask, or on the ones the row names. Effects a script adds itself are not listed.
constexpr int32 MOD_AGAINST_PLAYERS = 36;
constexpr int32 MOD_AGAINST_MONSTERS = 38;
struct AgainstBonus
{
    std::unordered_set<uint32> Spells;
    Milliseconds UsedUp = 0ms;
};
std::unordered_map<uint32, std::array<Optional<AgainstBonus>, MAX_SPELL_EFFECTS>> Against;

bool AgainstCovers(AgainstBonus const& bonus, AuraEffect const* effect, SpellInfo const* spellInfo)
{
    return bonus.Spells.empty() ? effect->IsAffectedOnSpell(spellInfo) : bonus.Spells.contains(spellInfo->Id);
}

float AgainstPct(Unit const* owner, Unit const* target, SpellInfo const* spellInfo)
{
    if (!target || !spellInfo || Against.empty())
        return 0.0f;
    int32 const wanted = target->IsControlledByPlayer() ? MOD_AGAINST_PLAYERS : MOD_AGAINST_MONSTERS;
    float total = 0.0f;
    for (AuraEffect const* effect : owner->GetAuraEffectsByType(SPELL_AURA_ADD_PCT_MODIFIER))
    {
        if (effect->GetMiscValue() != wanted)
            continue;
        auto const itr = Against.find(effect->GetId());
        if (itr == Against.end() || !itr->second[effect->GetEffIndex()])
            continue;
        if (AgainstCovers(*itr->second[effect->GetEffIndex()], effect, spellInfo))
            total += float(effect->GetAmount());
    }
    return total;
}
'@ 'the bonus rules'

Edit-Core $file @'
class AscensionMysticEnchantBonusWorld final : public WorldScript
'@ @'
// Wildcard (patch H2): "your next Steel Wind" - an area ability uses its buff up shortly after the cast, once every target
// has been hit. Buffs for a single target use a spell_proc row with a charge instead.
class AscensionMysticEnchantBonusUsedUp final : public AllSpellScript
{
public:
    AscensionMysticEnchantBonusUsedUp() : AllSpellScript("AscensionMysticEnchantBonusUsedUp", { ALLSPELLHOOK_ON_CAST }) { }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* spellInfo, bool /*skipCheck*/) override
    {
        if (!spell || !caster || !spellInfo || !caster->IsPlayer() || spell->IsTriggered() || Against.empty())
            return;
        for (AuraEffect const* effect : caster->GetAuraEffectsByType(SPELL_AURA_ADD_PCT_MODIFIER))
        {
            if (effect->GetMiscValue() != MOD_AGAINST_MONSTERS)
                continue;
            auto const itr = Against.find(effect->GetId());
            if (itr == Against.end() || !itr->second[effect->GetEffIndex()])
                continue;
            AgainstBonus const& bonus = *itr->second[effect->GetEffIndex()];
            if (bonus.UsedUp > 0ms && AgainstCovers(bonus, effect, spellInfo))
                caster->m_Events.AddEventAtOffset([caster, id = effect->GetId(), held = effect->GetBase()->GetStackAmount()]()
                {
                    if (Aura* aura = caster->GetAura(id))
                        aura->ModStackAmount(-int32(held)); // a stack gained since the cast stays
                }, bonus.UsedUp);
        }
    }
};

class AscensionMysticEnchantBonusWorld final : public WorldScript
'@ 'the world script'

Edit-Core $file @'
    new AscensionMysticEnchantBonusCrit();
'@ @'
    new AscensionMysticEnchantBonusCrit();
    new AscensionMysticEnchantBonusUsedUp();
'@ 'the script list'

Edit-Core $file @'
    float total = 0.0f;
    for (std::size_t index = 0; index < Rules.size(); ++index)
'@ @'
    float total = kind == BonusKind::Damage ? AgainstPct(owner, target, spellInfo) : 0.0f;
    for (std::size_t index = 0; index < Rules.size(); ++index)
'@ 'the bonus of a hit'

Edit-Core $file @'
        LOG_INFO("server.loading", ">> Loaded {} Mystic Enchant bonus rules", Rules.size());
    }
'@ @'
        LOG_INFO("server.loading", ">> Loaded {} Mystic Enchant bonus rules", Rules.size());
    }

    void LoadAgainst()
    {
        Against.clear();
        if (!WorldDatabase.Query("SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() "
            "AND TABLE_NAME = 'wcme_against_bonus'"))
            return;
        uint32 count = 0;
        if (QueryResult result = WorldDatabase.Query("SELECT spell, effect, spells, used_up_ms FROM wcme_against_bonus"))
            do
            {
                Field* fields = result->Fetch();
                uint32 const spell = fields[0].Get<uint32>();
                uint8 const index = fields[1].Get<uint8>();
                std::vector<uint32> const ids = Ids(fields[2].Get<std::string>());
                SpellInfo const* info = sSpellMgr->GetSpellInfo(spell);
                SpellEffectInfo const* effect = info && index < MAX_SPELL_EFFECTS ? &info->Effects[index] : nullptr;
                if (!effect || effect->ApplyAuraName != SPELL_AURA_ADD_PCT_MODIFIER ||
                    (effect->MiscValue != MOD_AGAINST_MONSTERS && effect->MiscValue != MOD_AGAINST_PLAYERS) ||
                    (ids.empty() && !effect->SpellClassMask))
                {
                    LOG_ERROR("sql.sql", "wcme_against_bonus: spell {} effect {} is no such bonus or names no spells",
                        spell, index);
                    continue;
                }
                AgainstBonus& bonus = Against[spell][index].emplace();
                bonus.Spells.insert(ids.begin(), ids.end());
                bonus.UsedUp = Milliseconds(fields[3].Get<uint32>());
                ++count;
            } while (result->NextRow());
        LOG_INFO("server.loading", ">> Loaded {} bonuses against monsters or players", count);
    }
'@ 'the end of the rule loader'

Edit-Core $file @'
        Rules.clear();
        QueryResult result
'@ @'
        LoadAgainst();
        Rules.clear();
        QueryResult result
'@ 'the start of the rule loader'

Edit-Core $file @'
#include "SpellInfo.h"
'@ @'
#include "SpellInfo.h"
#include "SpellMgr.h"
'@ 'the spell headers'

Edit-Core $file @'
#include <algorithm>
'@ @'
#include <algorithm>
#include <array>
'@ 'the standard headers'
