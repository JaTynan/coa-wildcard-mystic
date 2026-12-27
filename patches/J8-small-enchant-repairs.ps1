# Two small repairs.
# 1. An enchant that gives an ability takes everything it brought back when it is removed. The six elemental Mangles
#    (Mystic Enchants 850068 to 850073) teach a hidden transform, and that teaches the Cat and Bear abilities. The core
#    does not announce the loss of a temporary hidden spell, so those abilities, and ranks bought at a trainer, stayed
#    with the character for good. A rank bought at a trainer brought its Cat and Bear versions only at the next login,
#    because the core announces no rank that replaces a lower one: now it brings them at once.
#    An ability of the specialization you change to, or of a build you apply, stays when an enchant that lent it comes
#    off.
# 2. Devastating Pound deals 5% more per stack of your Lacerate, as its text says. Data:
#    sql/enchants/543-devastating-pound.sql.
# No setting. Run by the build from the workspace root, after patch I4. Throws if an
# anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: abilities from an enchant leave with it, and Devastating Pound counts Lacerate"

Edit-Core 'core/src/server/coa/AscensionWildcard.h' @'
bool TrainsHigherRanks(std::uint32_t spellId);
'@ @'
bool TrainsHigherRanks(std::uint32_t spellId);
void ForgetLinkedSpells(Player* player, std::uint32_t spellId);
'@ "the declaration of TrainsHigherRanks"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
    void OnPlayerForgotSpell(Player* player, uint32 spellId) override
    {
        if (!IsRealmHero(player) && !IsWildcardHero(player))
            return;
        if (Loaded.RankRoots.contains(spellId))
            RememberTrainedRank(player, spellId);
        for (EntrySpells const& entry : ENTRY_SPELLS)
            if (entry.EntrySpell == spellId)
                for (uint32 spell : entry.Spells)
                    if (spell)
                        player->removeSpell(spell, SPEC_MASK_ALL, false);
        if (auto const ladder = Loaded.RankLadders.find(spellId); ladder != Loaded.RankLadders.end())
            for (uint32 rankSpellId : ladder->second)
                if (rankSpellId && rankSpellId != spellId && player->HasSpell(rankSpellId))
                    player->removeSpell(rankSpellId, SPEC_MASK_ALL, false);
    }
'@ @'
    void OnPlayerForgotSpell(Player* player, uint32 spellId) override
    {
        AscensionWildcard::ForgetLinkedSpells(player, spellId);
    }
'@ "what goes with a forgotten spell"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
bool UnlearnForReroll(Player* player, std::uint32_t entryId)
'@ @'
// Wildcard (patch J8): also called when an enchant takes its ability back, see WcmeSyncTaught
void ForgetLinkedSpells(Player* player, std::uint32_t spellId)
{
    if (!IsRealmHero(player) && !IsWildcardHero(player))
        return;
    if (Loaded.RankRoots.contains(spellId))
        RememberTrainedRank(player, spellId);
    for (EntrySpells const& entry : ENTRY_SPELLS)
        if (entry.EntrySpell == spellId)
            for (uint32 spell : entry.Spells)
                if (spell)
                    player->removeSpell(spell, SPEC_MASK_ALL, false);
    if (auto const ladder = Loaded.RankLadders.find(spellId); ladder != Loaded.RankLadders.end())
        for (uint32 rankSpellId : ladder->second)
            if (rankSpellId && rankSpellId != spellId && player->HasSpell(rankSpellId))
                player->removeSpell(rankSpellId, SPEC_MASK_ALL, false);
}

bool UnlearnForReroll(Player* player, std::uint32_t entryId)
'@ "the start of UnlearnForReroll"

Edit-Core 'core/src/server/coa/AscensionMysticEnchant.cpp' @'
    if (!teach && player->HasSpell(taught))
        player->removeSpell(taught, SPEC_MASK_ALL, true);
    if (wanted
'@ @'
    if (!teach && player->HasSpell(taught))
    {
        player->removeSpell(taught, SPEC_MASK_ALL, true);
        // Wildcard (patch J8): the core does not announce the loss of a temporary hidden spell
        if (!player->HasSpell(taught))
            AscensionWildcard::ForgetLinkedSpells(player, taught);
    }
    if (wanted
'@ "the removal of an enchant's ability"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
            PLAYERHOOK_ON_BEFORE_GUARDIAN_INIT_STATS_FOR_LEVEL, PLAYERHOOK_ON_LEVEL_CHANGED })
    {
    }

    Optional<bool> OnPlayerIsClass(
'@ @'
            PLAYERHOOK_ON_BEFORE_GUARDIAN_INIT_STATS_FOR_LEVEL, PLAYERHOOK_ON_LEVEL_CHANGED,
            PLAYERHOOK_ON_LEARN_TRAINER_SPELL })
    {
    }

    // Wildcard (patch J8): the core announces no rank that replaces a lower one, so its Cat and Bear versions come here
    void OnPlayerLearnTrainerSpell(Player* player, Creature*, uint32) override
    {
        GrantEntrySpells(player);
    }

    Optional<bool> OnPlayerIsClass(
'@ "the hooks of the Wildcard player script"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
        if ((IsRealmHero(player) || IsWildcardHero(player)) && Loaded.RankLadders.contains(spellId))
            RestoreTrainedRanks(player, spellId);
'@ @'
        if ((IsRealmHero(player) || IsWildcardHero(player)) && Loaded.RankLadders.contains(spellId))
        {
            RestoreTrainedRanks(player, spellId);
            GrantEntrySpells(player);
        }
'@ "the return of the ranks bought before"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
        for (auto const& [firstSpellId, ladder] : Loaded.RankLadders)
            RestoreTrainedRanks(player, firstSpellId);
    }
'@ @'
        for (auto const& [firstSpellId, ladder] : Loaded.RankLadders)
            RestoreTrainedRanks(player, firstSpellId);
        GrantEntrySpells(player);
    }
'@ "the ranks that come back with a level"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
// Go for the Throat going off with Frenzied Swipe: 2 sec off its cooldown.
'@ @'
// Devastating Pound (997121, 1590440, talent 285769): the target takes 5% more from it per stack of your Lacerate, so
// the hidden effect always has as many stacks as Lacerate itself (its first rank stops at 3, the later ones at 5).
class spell_wcme_devastating_pound_lacerate : public SpellScript
{
    PrepareSpellScript(spell_wcme_devastating_pound_lacerate);

    void MatchLacerate()
    {
        Unit* target = GetHitUnit();
        Aura* bonus = target ? target->GetAura(GetSpellInfo()->Id, GetCaster()->GetGUID()) : nullptr;
        AuraEffect const* lacerate = target ? target->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_DRUID, 0,
            0x100, 0, GetCaster()->GetGUID()) : nullptr;
        if (bonus && lacerate)
            bonus->SetStackAmount(lacerate->GetBase()->GetStackAmount());
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_wcme_devastating_pound_lacerate::MatchLacerate);
    }
};

// Go for the Throat going off with Frenzied Swipe: 2 sec off its cooldown.
'@ "the comment above spell_wcme_frenzied_swipe_throat"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
    RegisterSpellScript(spell_wcme_frenzied_swipe_throat);
'@ @'
    RegisterSpellScript(spell_wcme_frenzied_swipe_throat);
    RegisterSpellScript(spell_wcme_devastating_pound_lacerate);
'@ "the registration of spell_wcme_frenzied_swipe_throat"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
bool SwitchSpecialization(Player* player, uint32 spec)
{
'@ @'
// Wildcard (patch J8): what an enchant only lent becomes the character's own, or it would go with the enchant
void LearnOwnSpell(Player* player, uint32 spellId)
{
    PlayerSpellMap const& known = player->GetSpellMap();
    if (auto const held = known.find(spellId); held != known.end() && held->second->State == PLAYERSPELL_TEMPORARY)
        player->removeSpell(spellId, SPEC_MASK_ALL, true);
    if (!player->HasSpell(spellId))
        player->learnSpell(spellId);
}

bool SwitchSpecialization(Player* player, uint32 spec)
{
'@ "the start of SwitchSpecialization"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
    for (auto const& [entryId, spellId] : after)
        if (!player->HasSpell(spellId))
            player->learnSpell(spellId);

    LoadActionBars(player, spec, released);
'@ @'
    for (auto const& [entryId, spellId] : after)
        LearnOwnSpell(player, spellId);

    LoadActionBars(player, spec, released);
'@ "the abilities learned on a change of specialization"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
        if (!player->HasSpell(spellId))
            player->learnSpell(spellId);
        ++appliedCount;
'@ @'
        LearnOwnSpell(player, spellId);
        ++appliedCount;
'@ "the abilities of an applied build"

Edit-Core 'core/src/server/coa/AscensionWildcard.cpp' @'
    for (auto const& [entryId, spellId] : RankSpells(slots, PrimaryStat(player, spec)))
        if (!player->HasSpell(spellId))
            player->learnSpell(spellId);
'@ @'
    for (auto const& [entryId, spellId] : RankSpells(slots, PrimaryStat(player, spec)))
        LearnOwnSpell(player, spellId);
'@ "the abilities of a drafted build"
