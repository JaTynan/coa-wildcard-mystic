# Fel Corruption's weapon flames, balance cut (26 Dec 2026, James approved): Fel Infused Flames (984170) deals 25 at level
# 60 plus 5% of attack and spell power on a melee ability hit (it was 265 and 47%), and a melee ability takes 1 sec off
# the cooldown of Chaos Bolt, Chaos Burn and Chaos Meteor (it was the Emberstorm capstone's 3 sec). The capstone itself
# (411119) keeps its 3 sec for Searing Pain and Incinerate. Rising Chaos's own numbers are data (client-patch/tuning_rows.py). No setting. Run by
# the build from the workspace root, after mystic-enchants-scripts.patch and H2. Throws if an anchor is gone. Listed in
# CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Fel Infused Flames cut"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
                owner->CastSpell(owner, EMBERSTORM_CDR, true);
                AddStack(owner, RISING_CHAOS);
'@ @'
                // Wildcard (patch H4): 1 sec here, not the Emberstorm capstone's own 3 sec.
                WcmeCutCooldownByName(owner, "Chaos Bolt", 1000);
                WcmeCutCooldownByName(owner, "Chaos Burn", 1000);
                WcmeCutCooldownByName(owner, "Chaos Meteor", 1000);
                AddStack(owner, RISING_CHAOS);
'@ 'the cooldown cut of Fel Infused Flames'

Edit-Core $file @'
                WcmeExtraDamage(owner, target, flames, int64(265.0f * owner->GetLevel() / 60.0f +
                    0.47f * WcmeAttackPower(owner) + 0.47f * WcmeSpellPower(owner)));
'@ @'
                // Wildcard (patch H4): was 265 at level 60 and 47% of both.
                WcmeExtraDamage(owner, target, flames, int64(25.0f * owner->GetLevel() / 60.0f +
                    0.05f * WcmeAttackPower(owner) + 0.05f * WcmeSpellPower(owner)));
'@ 'the damage of Fel Infused Flames'
