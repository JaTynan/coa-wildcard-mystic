# A dark shadow stayed over the Mystic Enchant window's Active Enchants after saving an enchant to the collection,
# until the window was closed (James, 11 Dec 2026, with screenshots). The client's enchant window expects the save
# result (RE_DISENCHANT_OK) first and then the "enchant learned" message: the result opens the "new enchant learned"
# popup and the learned message plays it and fades it out. The core sent them the other way round (CompleteDisenchant
# learns the enchant, then the handler sends the result), so the result opened the popup a second time after it had
# already played, and nothing closed it again. The popup's large dark backdrop is the shadow.
# Now both save handlers (a scroll from the bags, and an active slot) send the result before the enchant is learned.
# Failed saves are unchanged: they learn nothing and send only the result. Only the message order changes; no setting.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$file = 'core/src/server/coa/AscensionMysticEnchant.cpp'

Write-Host "Patch: saving a Mystic Enchant to the collection sends the result before the enchant is learned"

Edit-Core $file @'
        CompleteDisenchant(player, state, character, spell, bought);
    }
    SendResult(player, SMSG_DISENCHANT_RANDOM_ENCHANT_RESULT, DISENCHANT_RESULTS[result]);

'@ @'
        SendResult(player, SMSG_DISENCHANT_RANDOM_ENCHANT_RESULT, DISENCHANT_RESULTS[result]);
        CompleteDisenchant(player, state, character, spell, bought);
        return;
    }
    SendResult(player, SMSG_DISENCHANT_RANDOM_ENCHANT_RESULT, DISENCHANT_RESULTS[result]);

'@ 'the save result in HandleDisenchantItem'

Edit-Core $file @'
    if (result == DISENCHANT_OK)
        CompleteDisenchant(player, state, character, state.Active()[slot], bought);
    SendResult(player, SMSG_DISENCHANT_RANDOM_ENCHANT_RESULT, DISENCHANT_RESULTS[result]);

'@ @'
    SendResult(player, SMSG_DISENCHANT_RANDOM_ENCHANT_RESULT, DISENCHANT_RESULTS[result]);
    if (result == DISENCHANT_OK)
        CompleteDisenchant(player, state, character, state.Active()[slot], bought);

'@ 'the save result in HandleDisenchantSlot'
