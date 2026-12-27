# War Mage (Mystic Enchant 81408): Blink never set off its Arcane Explosion, because the code asked for the talent of the
# same name (281939) only. Now the enchant does it too: your highest known Arcane Explosion goes off where you land, and
# each enemy in it takes 5 sec off Blink, 15 at most (the talent keeps its 1.5 sec, 9 at most). With both, the enchant's
# numbers count. As its text says, it does nothing next to another enchant that changes Blink: Explosive Entrance
# (983043) keeps the Blink, and Arugal's Blink (997270) stands back for War Mage, as it does for the others.
# sql/enchants/550-war-mage-demonic-influence.sql takes away the cut that every Arcane Explosion gave.
# Glyph of Eternal Water: the lasting Water Elemental comes with its Waterbolt switched on. The core switched on the
# Waterbolt of the 45 second one (31707), which the lasting one (37994) does not have; its own is 72898.
# No setting. Run by the build from the workspace root, after patch 55. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: War Mage, the enchant; the lasting Water Elemental casts Waterbolt"

$enchants = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $enchants @'
// The server moves a player only when the client confirms the teleport: look again every 50 ms, for 2 sec at most.
static void ExplodeOnLanding(
'@ @'
// The Mystic Enchant (81408, patch K1) does nothing next to Explosive Entrance (983043).
static bool HasWarMageEnchant(Unit const* caster)
{
    return caster->HasAura(81408) && !caster->HasAura(983043);
}

// The server moves a player only when the client confirms the teleport: look again every 50 ms, for 2 sec at most.
static void ExplodeOnLanding(
'@ 'the War Mage landing'
Edit-Core $enchants @'
    int32 const cut = int32(WcmeEnemiesNear(player, player, radius, 6).size()) * 1500;
'@ @'
    bool const enchant = HasWarMageEnchant(player);
    int32 const cut = int32(WcmeEnemiesNear(player, player, radius, enchant ? 3 : 6).size()) * (enchant ? 5000 : 1500);
'@ 'the War Mage cooldown cut'
Edit-Core $enchants @'
        if (player && WcmeB91B::IsBlink(info) && caster->HasAura(281939))
'@ @'
        if (player && WcmeB91B::IsBlink(info) && (caster->HasAura(281939) || WcmeB91B::HasWarMageEnchant(caster)))
'@ 'the War Mage Blink'
Edit-Core $enchants @'
!WcmeHasAnyAura(caster, { 281939, 285076, 983043, 1588914 })
'@ @'
!WcmeHasAnyAura(caster, { 281939, 81408, 285076, 983043, 1588914 })
'@ "the enchants Arugal's Blink stands back for"

Edit-Core 'core/src/server/scripts/Spells/spell_mage.cpp' @'
                SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(31707);
                pet->GetCharmInfo()->ToggleCreatureAutocast(spellInfo, true);
'@ @'
                // Wildcard (patch K1): the lasting elemental (Glyph of Eternal Water) has a Waterbolt of its own
                bool const lasting = pet->GetEntry() == NPC_WATER_ELEMENTAL_PERM && pet->ToPet();
                SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(lasting ? 72898 : 31707);
                if (lasting)
                    pet->ToPet()->ToggleAutocast(spellInfo, true);
                pet->GetCharmInfo()->ToggleCreatureAutocast(spellInfo, true);
'@ 'the Waterbolt of the Water Elemental'
