# Stone Shard counts as Earth Shock for our enchant scripts (James, 2 Dec 2026: "Stone Shard should count as Earth
# Shock, that is exactly the intent of the ability, otherwise it is borderline useless"; ability audit of the same day).
# Stone Shard's own description says it uses Earth Shock's modifiers, and every modifier aimed at Earth Shock by class
# flag already reaches it. But about ten enchant effects in WcmeEnchantScripts.cpp pick Earth Shock out by its name
# (Elemental Assassin, Elemental Lord's aftershock, the shock cooldown cuts, Stormbound Instinct, Verdant Convergence
# and others), so Stone Shard, a different name, missed them all. The name check now treats Stone Shard as Earth Shock.
# Companion SQL sql/enchants/204-stone-shard-is-earth-shock.sql adds rules of our own so the two core enchant rules that
# list Earth Shock by spell id (Elemental Fusion, Ungrounded) count Stone Shard too. Builds on mystic-enchants-
# scripts.patch (WcmeEnchantScripts.cpp). Tesla Coil Collar (patch 27) tests the name too, but only for Nature spells,
# so it reaches the two Nature copies of Stone Shard (983049, 1588938) and not the Physical Wildcard one (285085).
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Stone Shard counts as Earth Shock for the enchant scripts"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' @'
bool WcmeNamed(SpellInfo const* spell, char const* name)
{
    return spell && spell->SpellName[0] && std::strcmp(spell->SpellName[0], name) == 0;
}
'@ @'
bool WcmeNamed(SpellInfo const* spell, char const* name)
{
    if (!spell || !spell->SpellName[0])
        return false;
    if (std::strcmp(spell->SpellName[0], name) == 0)
        return true;
    // Stone Shard counts as Earth Shock (patch 33), when it has a cooldown: the copy with none (983049-983058, taught by
    // the Stone Shard enchant) would fire Earth Shock effects twice a second.
    return std::strcmp(name, "Earth Shock") == 0 && std::strcmp(spell->SpellName[0], "Stone Shard") == 0 &&
        (spell->RecoveryTime || spell->CategoryRecoveryTime);
}
'@ 'WcmeNamed in WcmeEnchantScripts.cpp'
