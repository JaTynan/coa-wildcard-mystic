# Second and Third Companion (Epic Mystic Enchants, cards 1725443 and 1725444, spells 9990099 and 9990100; James,
# 16 Dec 2026): a build that trades damage for more pets. While your pet is out, the pet in stable slot 1 (Second) or 2
# (Third) follows you as a guardian copy. Spells and cards: client-patch/custom_spells.py and custom_cards.py (files
# 150 and 184); no other SQL.
# - The copy is a controllable guardian (summon category ally, type pet, flag 0x200 so Map::SummonCreature makes a
#   Guardian), so it never takes the pet slot (Minion::setDeathState's handover skips it too) and is never
#   saved: the stable row is only read. It takes the stabled pet's creature, model and level (at most yours), hunter
#   pet base stats, the hunter pet scaling auras (34902-34904, 61017: the same owner shares as your pet) and pet
#   avoidance. Its learned spells are read once per summon from pet_spell (asynchronous): passives and talents are
#   applied, and the abilities the stabled pet had on autocast (up to 4) are cast by its pet AI. The wild creature's own
#   spells are cleared at summon. Focus refills 6 a second. Unit::SetMinion never hands the pet bar to a copy, and the
#   check gives the bar back to the pet if anything else left it elsewhere.
# - It comes and goes with your pet: Call Pet calls it, Dismiss Pet sends it away, mounting and flights hold it like
#   the pet. A dead copy stays down until Revive Pet brings your pet back to life, or you dismiss and call your pet.
#   Swapping the stabled pet replaces the copy. A copy more than 60 yards away is summoned again beside you.
# - Pet bar commands and stances (attack, follow, stay, passive, defensive, aggressive) reach the copies too
#   (WorldSession::HandlePetAction). Abandon does not, except for a copy of the same creature as your pet, which the
#   stock same-entry branch already includes (it is sent away and called back a second later). Copies run pet AI
#   whatever script or SmartAI the wild creature has (CreatureAISelector).
# - While a copy is out you have Divided Focus (9990102 for slot 1, 9990103 for slot 2): 30% less damage and healing
#   done each, multiplied (both: 49% less). The number is spell data in client-patch/custom_spells.py.
# - Real players only: the check returns at once for bots (a bot that rolls a card gets nothing, and no penalty).
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Second and Third Companion (stabled pets as guardians)"

$anchor = "    explicit Player(WorldSession* session);`n"
$replacement = @'
    explicit Player(WorldSession* session);
    // Wildcard (patch D3): Second and Third Companion, one entry per stable slot.
    ObjectGuid WcmeCompanionGuid[2];
    uint32 WcmeCompanionPetNumber[2] = {0, 0};
    bool WcmeCompanionDown[2] = {false, false};
    bool WcmeCompanionPetWasDead = false;
    uint32 WcmeCompanionTimer = 0;

'@
Edit-Core 'core/src/server/game/Entities/Player/Player.h' $anchor $replacement 'the Player constructor declaration'

$anchor = @'
            // xinef: mirror image blizzard
            else if (GetStockPetEntry((*itr)->GetEntry()) == NPC_MIRROR_IMAGE && flag == ACT_COMMAND && spellId == COMMAND_FOLLOW)
'@
$replacement = @'
            // Wildcard (patch D3): stable companions (Second and Third Companion) take the pet bar's commands and stances.
            else if (pet->GetGUID() == GetPlayer()->GetPetGUID() && (flag == ACT_COMMAND || flag == ACT_REACTION) &&
                     spellId != COMMAND_ABANDON && (*itr)->IsAlive() &&
                     ((*itr)->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 9990099 ||
                      (*itr)->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 9990100))
                controlled.push_back(*itr);
            // xinef: mirror image blizzard
            else if (GetStockPetEntry((*itr)->GetEntry()) == NPC_MIRROR_IMAGE && flag == ACT_COMMAND && spellId == COMMAND_FOLLOW)
'@
Edit-Core 'core/src/server/game/Handlers/PetHandler.cpp' $anchor $replacement 'the controlled units loop in WorldSession::HandlePetAction'

$anchor = "                    if ((*itr)->IsAlive() && (*itr)->GetEntry() == GetEntry())`n"
$replacement = @'
                    // Wildcard (patch D3): a stable companion of the same creature never takes over the pet slot.
                    if ((*itr)->IsAlive() && (*itr)->GetEntry() == GetEntry() &&
                        (*itr)->GetUInt32Value(UNIT_CREATED_BY_SPELL) != 9990099 &&
                        (*itr)->GetUInt32Value(UNIT_CREATED_BY_SPELL) != 9990100)

'@
Edit-Core 'core/src/server/game/Entities/Creature/TemporarySummon.cpp' $anchor $replacement 'the pet handover in Minion::setDeathState'

$anchor = @'
                    if (!(*itr)->HasUnitTypeMask(UNIT_MASK_CONTROLLABLE_GUARDIAN))
                        continue;

'@
$replacement = @'
                    if (!(*itr)->HasUnitTypeMask(UNIT_MASK_CONTROLLABLE_GUARDIAN))
                        continue;
                    // Wildcard (patch D3): the pet bar is never handed to a stable companion.
                    if ((*itr)->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 9990099 ||
                        (*itr)->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 9990100)
                        continue;

'@
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $anchor $replacement 'the pet bar handover in Unit::SetMinion'

$anchor = "        // scriptname in db`n        if (CreatureAI* scriptedAI = sScriptMgr->GetCreatureAI(creature))`n"
$replacement = @'
        // Wildcard (patch D3): a stable companion runs pet AI, not the wild creature's script or SmartAI.
        if (creature->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 9990099 ||
            creature->GetUInt32Value(UNIT_CREATED_BY_SPELL) == 9990100)
            return ASSERT_NOTNULL(sCreatureAIRegistry->GetRegistryItem("PetAI"))->Create(creature);

        // scriptname in db
        if (CreatureAI* scriptedAI = sScriptMgr->GetCreatureAI(creature))

'@
Edit-Core 'core/src/server/game/AI/CreatureAISelector.cpp' $anchor $replacement 'the scripted AI choice in FactorySelector::SelectAI'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'

$anchor = "void AddSC_AscensionAdventurerCache()`n{`n"
$replacement = @'
// Wildcard: Second and Third Companion, stabled pets that follow you beside your pet (patches/D3-stable-companions.ps1).
#include "CharmInfo.h"
#include "DatabaseEnv.h"
#include "MotionMaster.h"
#include "Pet.h"
#include "SpellMgr.h"
#include "TemporarySummon.h"
#include "WorldSession.h"

namespace WcmeCompanions
{
    constexpr uint32 Cards[2] = {9990099, 9990100};
    constexpr uint32 Tolls[2] = {9990102, 9990103};
    constexpr uint32 Scaling[] = {34902, 34903, 34904, 61017, SPELL_PET_AVOIDANCE};
    constexpr uint32 CheckMs = 1000;
    constexpr uint32 MaxFocus = 100;
    constexpr int32 FocusPerCheck = 6;
    constexpr float LeashYards = 60.0f;
    constexpr float FollowAngles[2] = {float(M_PI), float(M_PI * 1.5)};
    SummonPropertiesEntry const Properties = {0, SUMMON_CATEGORY_ALLY, 0, SUMMON_TYPE_PET, 0, 0x200};

    inline bool IsCompanionSpell(uint32 spellId)
    {
        return spellId == Cards[0] || spellId == Cards[1];
    }

    PetStable::PetInfo const* StabledPet(Player* player, uint8 slot)
    {
        PetStable* stable = player->GetPetStable();
        if (!stable || slot >= stable->MaxStabledPets || !stable->StabledPets[slot])
            return nullptr;
        PetStable::PetInfo const& info = *stable->StabledPets[slot];
        if (info.Type != HUNTER_PET || !info.Health || !sObjectMgr->GetCreatureTemplate(info.CreatureId))
            return nullptr;
        return &info;
    }

    void Dismiss(Player* player, uint8 slot)
    {
        if (Creature* companion = ObjectAccessor::GetCreature(*player, player->WcmeCompanionGuid[slot]))
            if (TempSummon* summon = companion->ToTempSummon())
                summon->UnSummon();
        player->WcmeCompanionGuid[slot].Clear();
        player->WcmeCompanionPetNumber[slot] = 0;
    }

    void ForgetTemplateSpells(Creature* companion)
    {
        for (uint32 spellId : companion->m_spells)
            if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId))
                if (spellInfo->IsPassive())
                    companion->RemoveAurasDueToSpell(spellId);
        std::fill(std::begin(companion->m_spells), std::end(companion->m_spells), 0);
        companion->GetCharmInfo()->InitCharmCreateSpells();
    }

    void LearnStabledSpells(ObjectGuid playerGuid, ObjectGuid companionGuid, PreparedQueryResult result)
    {
        Player* player = ObjectAccessor::FindPlayer(playerGuid);
        if (!player || !result)
            return;
        Creature* companion = ObjectAccessor::GetCreature(*player, companionGuid);
        if (!companion || !companion->IsAlive() || !companion->GetCharmInfo())
            return;
        uint8 actives = 0;
        do
        {
            Field* fields = result->Fetch();
            uint32 const spellId = fields[0].Get<uint32>();
            SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId);
            if (!spellInfo)
                continue;
            if (spellInfo->IsPassive())
            {
                if (!companion->HasAura(spellId))
                    companion->AddAura(spellId, companion);
            }
            else if (ActiveStates(fields[1].Get<uint8>()) == ACT_ENABLED && actives < MAX_SPELL_CHARM)
                companion->m_spells[actives++] = spellId;
        } while (result->NextRow());
        companion->GetCharmInfo()->InitCharmCreateSpells();
        for (uint8 i = 0; i < actives; ++i)
            if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(companion->m_spells[i]))
                if (spellInfo->IsAutocastable())
                    companion->GetCharmInfo()->ToggleCreatureAutocast(spellInfo, true);
    }

    void Summon(Player* player, Pet* pet, uint8 slot, PetStable::PetInfo const& info)
    {
        Position const pos = player->GetNearPosition(PET_FOLLOW_DIST, FollowAngles[slot]);
        TempSummon* summon = player->GetMap()->SummonCreature(info.CreatureId, pos, &Properties, 0, player, Cards[slot]);
        if (!summon)
            return;
        if (!summon->IsGuardian() || !summon->GetCharmInfo())
        {
            summon->UnSummon();
            return;
        }
        Guardian* companion = static_cast<Guardian*>(summon);
        ForgetTemplateSpells(companion);
        uint8 const level = std::clamp<uint8>(info.Level, 1, player->GetLevel());
        if (level != companion->GetLevel())
            companion->InitStatsForLevel(level);
        if (info.DisplayId)
        {
            companion->SetDisplayId(info.DisplayId);
            companion->SetNativeDisplayId(info.DisplayId);
        }
        companion->setPowerType(POWER_FOCUS);
        companion->SetMaxPower(POWER_FOCUS, MaxFocus);
        companion->SetPower(POWER_FOCUS, MaxFocus);
        for (uint32 aura : Scaling)
            if (!companion->HasAura(aura))
                companion->AddAura(aura, companion);
        companion->UpdateAllStats();
        companion->SetFullHealth();
        companion->SetReactState(pet->GetReactState());
        companion->SetFollowAngle(FollowAngles[slot]);
        companion->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, FollowAngles[slot]);
        player->WcmeCompanionGuid[slot] = companion->GetGUID();
        player->WcmeCompanionPetNumber[slot] = info.PetNumber;

        CharacterDatabasePreparedStatement* stmt = CharacterDatabase.GetPreparedStatement(CHAR_SEL_PET_SPELL);
        stmt->SetData(0, info.PetNumber);
        ObjectGuid const playerGuid = player->GetGUID();
        ObjectGuid const companionGuid = companion->GetGUID();
        player->GetSession()->GetQueryProcessor().AddCallback(CharacterDatabase.AsyncQuery(stmt).WithPreparedCallback(
            [playerGuid, companionGuid](PreparedQueryResult result)
            {
                LearnStabledSpells(playerGuid, companionGuid, std::move(result));
            }));
    }

    void Check(Player* player)
    {
        bool const busy = player->HasAura(Cards[0]) || player->HasAura(Cards[1]) || player->HasAura(Tolls[0]) ||
            player->HasAura(Tolls[1]) || player->WcmeCompanionGuid[0] || player->WcmeCompanionGuid[1];
        if (!busy)
            return;

        Pet* pet = player->GetPet();
        bool const petOut = pet && pet->IsInWorld();
        bool const petAlive = petOut && pet->IsAlive();
        if ((petAlive && player->WcmeCompanionPetWasDead) || (!petOut && !player->GetTemporaryUnsummonedPetNumber()))
            player->WcmeCompanionDown[0] = player->WcmeCompanionDown[1] = false;
        if (petOut)
            player->WcmeCompanionPetWasDead = !petAlive;
        if (petOut && !player->GetCharmGUID() && player->GetMinionGUID() != pet->GetGUID())
        {
            player->SetMinionGUID(pet->GetGUID());
            player->PetSpellInitialize();
        }
        bool const canSummon = petOut && player->IsAlive() && !player->IsInFlight() && !player->GetVehicle() &&
            !player->IsBeingTeleported();

        for (uint8 slot = 0; slot < 2; ++slot)
        {
            Creature* companion = player->WcmeCompanionGuid[slot] ?
                ObjectAccessor::GetCreature(*player, player->WcmeCompanionGuid[slot]) : nullptr;
            if (companion && !companion->IsAlive())
            {
                player->WcmeCompanionDown[slot] = true;
                Dismiss(player, slot);
                companion = nullptr;
            }
            PetStable::PetInfo const* info = player->HasAura(Cards[slot]) ? StabledPet(player, slot) : nullptr;
            bool const wanted = petOut && info && !player->WcmeCompanionDown[slot];
            if (player->WcmeCompanionGuid[slot] && (!companion || !wanted ||
                info->PetNumber != player->WcmeCompanionPetNumber[slot] || !companion->IsWithinDistInMap(player, LeashYards)))
            {
                Dismiss(player, slot);
                companion = nullptr;
            }
            if (!companion && wanted && canSummon)
                Summon(player, pet, slot, *info);
            else if (companion && companion->GetPower(POWER_FOCUS) < MaxFocus)
                companion->ModifyPower(POWER_FOCUS, FocusPerCheck);

            bool const out = bool(player->WcmeCompanionGuid[slot]);
            if (out && !player->HasAura(Tolls[slot]))
                player->AddAura(Tolls[slot], player);
            else if (!out && player->HasAura(Tolls[slot]))
                player->RemoveAurasDueToSpell(Tolls[slot]);
        }
    }
}

class wcme_stable_companions : public PlayerScript
{
public:
    wcme_stable_companions() : PlayerScript("wcme_stable_companions",
        {PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_BEFORE_GUARDIAN_INIT_STATS_FOR_LEVEL}) { }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        player->WcmeCompanionTimer += diff;
        if (player->WcmeCompanionTimer < WcmeCompanions::CheckMs)
            return;
        player->WcmeCompanionTimer = 0;
        if (!player->GetSession() || player->GetSession()->IsBot() || !player->IsInWorld())
            return;
        WcmeCompanions::Check(player);
    }

    void OnPlayerBeforeGuardianInitStatsForLevel(Player* /*player*/, Guardian* guardian, CreatureTemplate const* /*cinfo*/,
        PetType& petType) override
    {
        if (!guardian->IsPet() && WcmeCompanions::IsCompanionSpell(guardian->GetUInt32Value(UNIT_CREATED_BY_SPELL)))
            petType = HUNTER_PET;
    }
};

void AddSC_AscensionAdventurerCache()
{

'@
Edit-Core $file $anchor $replacement 'the AddSC_AscensionAdventurerCache loader'

Edit-Core $file "    new world_pvp_kill_xp();`n" "    new world_pvp_kill_xp();`n    new wcme_stable_companions();`n" 'the world_pvp_kill_xp registration'
