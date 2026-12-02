# Fetch Me Their Bones! makes your pet charge (James, 2 Dec 2026: pet talents and abilities work; pet audit of 2 Dec,
# fix group 6). The talent (284454) and its Mystic Enchant versions (1587364, 1587369) say that using Kill Command makes
# your pet charge your current target if it is within 20 yards of it and deal 400% of its attack damage to it and the
# enemies near it (Fetch!, 1587368). Only the Kill Command cooldown part worked: nothing cast Fetch!. This adds a small
# script: when you cast Kill Command (34026 or CoA's 1134026) with one of those auras, your pet (any kind) casts Fetch!
# on your selected target if the target is alive, attackable and within 20 yards of the pet.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Fetch Me Their Bones! makes your pet charge on Kill Command"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Fetch Me Their Bones! (talent 284454; enchants 1587364, 1587369; patch 25): Kill Command makes your pet charge your
// selected target if the pet is within 20 yards of it, dealing 400% of its attack damage to it and nearby enemies
// (Fetch!, 1587368). Any pet kind.
class wcme_fetch_me_their_bones : public AllSpellScript
{
public:
    wcme_fetch_me_their_bones() : AllSpellScript("wcme_fetch_me_their_bones", {ALLSPELLHOOK_ON_CAST}) { }

    void OnSpellCast(Spell* /*spell*/, Unit* caster, SpellInfo const* spellInfo, bool /*skipCheck*/) override
    {
        if (!caster || !spellInfo || (spellInfo->Id != 34026 && spellInfo->Id != 1134026))
            return;
        Player* player = caster->ToPlayer();
        if (!player || !WcmeHasAnyAura(player, { 284454, 1587364, 1587369 }))
            return;
        Pet* pet = player->GetPet();
        Unit* target = player->GetSelectedUnit();
        if (!pet || !pet->IsAlive() || !pet->IsInWorld() || !target || !target->IsAlive() ||
            !pet->IsValidAttackTarget(target) || !pet->IsWithinDistInMap(target, 20.0f))
            return;
        pet->CastSpell(target, 1587368, true);
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_fetch_me_their_bones(); // patch 25

'@ 'the start of AddSC_WcmeEnchantScripts'
