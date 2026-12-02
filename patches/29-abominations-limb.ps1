# Abomination's Limb did nothing (James, 2 Dec 2026: pet talents and abilities work for every permanent pet kind;
# pet audit of 2 Dec, fix group 6). The Wildcard ability (288830) is meant to have your pet drag nearby enemy monsters
# to itself. Its only effect is a dummy with no script, and its helper spell (288831: dummies aimed at enemies within
# 15 yards of the caster) is never cast, so pressing it used the 2 minute cooldown and nothing happened.
# This adds the script: the ability needs a living permanent pet (any kind; a timed summon does not count, James's rule
# of 2 Dec) and fails with "You do not have a pet" otherwise. When cast, the pet grips up to 8 of the nearest enemy
# monsters within 15 yards of it that it can see and attack, using the core's own Death Grip pull (49560: the monster
# jumps to the spot in front of the pet and is taunted by it for a moment). Players, anything a player owns or
# controls, world and dungeon bosses, creatures flagged immune to knockback, rooted creatures and creatures immune to
# grips are left where they are; a neutral monster is only pulled if it is already fighting. A stunned, feared or
# confused pet cannot grip.
# Companion SQL: sql/enchants/199-abominations-limb.sql binds the script to 288830.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Abomination's Limb makes your pet grip nearby enemy monsters to itself"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Abomination's Limb (Wildcard ability 288830; patch 29): your permanent pet (any kind) grips up to 8 of the nearest
// enemy monsters within 15 yards of it (the radius of the unused helper 288831) to itself with the core's Death Grip
// pull (49560). Monsters only; bosses, knockback-immune and grip-immune creatures stay put.
class spell_wcme_abominations_limb : public SpellScript
{
    PrepareSpellScript(spell_wcme_abominations_limb);

    static constexpr uint32 DEATH_GRIP_PULL = 49560;
    static constexpr float RADIUS = 15.0f;
    static constexpr size_t MAX_TARGETS = 8;

    static Pet* PermanentPet(Unit* caster)
    {
        Player* player = caster ? caster->ToPlayer() : nullptr;
        Pet* pet = player ? player->GetPet() : nullptr;
        return pet && pet->IsAlive() && pet->IsInWorld() && !pet->isTemporarySummoned() ? pet : nullptr;
    }

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ DEATH_GRIP_PULL });
    }

    SpellCastResult CheckPet()
    {
        Pet* pet = PermanentPet(GetCaster());
        if (!pet)
            return SPELL_FAILED_NO_PET;
        // A stunned, feared or confused pet cannot grip (as patch 25 does for Fetch!).
        return pet->HasUnitState(UNIT_STATE_LOST_CONTROL) ? SPELL_FAILED_DONT_REPORT : SPELL_CAST_OK;
    }

    void HandleGrip(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Pet* pet = PermanentPet(player);
        if (!pet)
            return;
        SpellInfo const* grip = sSpellMgr->GetSpellInfo(DEATH_GRIP_PULL);
        size_t gripped = 0;
        // Ask for extra candidates: some near ones may be skipped below, and the cap counts only the ones gripped.
        for (Unit* enemy : WcmeEnemiesNear(pet, pet, RADIUS, MAX_TARGETS * 3))
        {
            if (gripped >= MAX_TARGETS)
                break;
            Creature* monster = enemy->ToCreature();
            if (!monster || monster->GetCharmerOrOwnerPlayerOrPlayerItself() || monster->isWorldBoss() ||
                monster->IsDungeonBoss() || monster->IsImmuneToKnockback() || monster->IsInEvadeMode() ||
                monster->HasUnitState(UNIT_STATE_JUMPING | UNIT_STATE_ROOT) || monster->IsImmunedToSpellEffect(grip, EFFECT_0) ||
                !pet->IsWithinLOSInMap(monster) ||
                !(monster->IsHostileTo(pet) || monster->IsInCombatWith(pet) || monster->IsInCombatWith(player)))
                continue;
            pet->CastSpell(monster, DEATH_GRIP_PULL, true);
            ++gripped;
        }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_abominations_limb::CheckPet);
        OnEffectHit += SpellEffectFn(spell_wcme_abominations_limb::HandleGrip, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_abominations_limb); // patch 29

'@ 'the start of AddSC_WcmeEnchantScripts'
