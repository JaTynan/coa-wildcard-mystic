# Fetch Me Their Bones! enchant charges too (James, 3 Dec 2026: "fix the leftover enchant copies of fetch me their
# bones"). Patch 25 made the talent (284454) send the pet to charge on Kill Command (Fetch!, 1587368: 400% of its attack
# damage to the target and enemies near it). The Epic enchant 1587364 promises the same charge for 300% to the target
# only, and nothing cast it. This widens patch 25's script: a holder of the enchant also triggers it, and casts our copy
# 1587371 (Fetch! with the damage on the target alone, 300%; sql/enchants/209-fetch-me-their-bones-enchants.sql). A
# holder of both gets the talent's version. The rest of the enchant fix is data, in file 209.
# Also (3 Dec, James: "fix these now as they are lost functionality"): Beastmaster's Gambit now tears the wound open
# (Open Wound on the target, from your pet), and the enchant's Fetch! deals its promised extra damage to such a target.
# Builds on 25-fetch-me-their-bones.ps1 (and so on mystic-enchants-scripts.patch).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed (or 25-fetch-me-their-bones.ps1 did not run): $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the Fetch Me Their Bones! enchant makes your pet charge on Kill Command; Beastmaster's Gambit opens the wound"
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'

Edit-Core $file "        if (!player || !player->HasAura(284454))`n" @'
        // Patch 37: the enchant (1587364) charges too, for 300% to the target only (1587371).
        bool const wcmeTalent = player && player->HasAura(284454);
        if (!player || (!wcmeTalent && !player->HasAura(1587364)))

'@ "patch 25's talent check in wcme_fetch_me_their_bones"

Edit-Core $file "        pet->CastSpell(target, 1587368, true);`n" @'
        if (wcmeTalent)
            pet->CastSpell(target, 1587368, true);
        else
        {
            // The enchant's Fetch! deals 180% more (Open Wound Fetch Damage, 2304690) to a target your pet has torn
            // open with Beastmaster's Gambit (Open Wound, 2304689): 300% becomes 840% of the pet's attack damage.
            int32 const weaponPct = target->HasAura(2304689, pet->GetGUID()) ? 839 : 299;
            pet->CastCustomSpell(target, 1587371, nullptr, &weaponPct, nullptr, true);
        }

'@ "patch 25's Fetch! cast in wcme_fetch_me_their_bones"

# Beastmaster's Gambit (1180510): the core's rule rolls 20% per Barbed Shot stack when Arcane Shot hits and casts its
# cooldown reset (1180512), but never tears the wound open (Open Wound, 2304689: your pet does 20% more to the target
# for its duration). When the reset is cast, the pet now applies Open Wound to your target if your Barbed Shot is on it,
# so the wound counts as the pet's own (the "damage from caster" aura only counts its caster's damage).
Edit-Core $file "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Beastmaster's Gambit (1180510; patch 37): its proc (1180512) also lets your pet tear open the wound.
class wcme_beastmasters_gambit_wound : public AllSpellScript
{
public:
    wcme_beastmasters_gambit_wound() : AllSpellScript("wcme_beastmasters_gambit_wound", {ALLSPELLHOOK_ON_CAST}) { }

    void OnSpellCast(Spell* /*spell*/, Unit* caster, SpellInfo const* spellInfo, bool /*skipCheck*/) override
    {
        if (!caster || !spellInfo || spellInfo->Id != 1180512)
            return;
        Player* player = caster->ToPlayer();
        if (!player)
            return;
        Pet* pet = player->GetPet();
        Unit* target = player->GetSelectedUnit();
        if (!pet || !pet->IsAlive() || !pet->IsInWorld() || !target || !target->IsAlive() ||
            !target->HasAura(2304587, player->GetGUID()) || !pet->IsValidAttackTarget(target))
            return;
        pet->AddAura(2304689, target);
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_beastmasters_gambit_wound(); // patch 37

'@ 'the start of AddSC_WcmeEnchantScripts'
