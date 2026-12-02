# Mystic Enchant buttons did nothing on alts (James, 29 November: works on Zor, on his other characters no currency is
# spent and the buttons do nothing). The core queues each Mystic Enchant request (reforge, apply, extract...) under the
# ACCOUNT, and on the world thread the first character of that account to update takes the whole queue. James's alts
# run as bots on his own account, each with its own session carrying his account id, so a bot could take his request;
# it then failed for the bot (no altar, no scroll) and any error went to the bot.
# Fix: a bot's session never takes the queue, and a bot logging out never clears it. A real account has only one
# client-driven character online, so the account key then always means that character. The queue itself is left as
# it is: it is filled on the network thread, where reading the character is not safe (patch-reviewer, PR #325).
# Not caused by our patches: the core's own design since the 19 Nov core. The Wildcard roll queue (AscensionWildcard.cpp,
# Enqueue) and the ticket queue (CoAPlayerTicket.cpp) are keyed the same way and are not changed here.
# Number 11 (a free slot before the others): it depends on no other script and no other script edits these lines.
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

$file = 'core/src/server/coa/AscensionMysticEnchant.cpp'
Write-Host "Patch: bots never take their owner's Mystic Enchant requests"

$anchor = "        if (!AnyPending)`n            return;`n        std::deque<WorldPacket> requests;"
Edit-Core $file $anchor ("        if (!AnyPending)`n            return;`n" +
    "        // Wildcard (patch 11): an alt bot shares its owner's account id; only the owner's own session takes the queue.`n" +
    "        if (player->GetSession()->IsBot())`n            return;`n" +
    "        std::deque<WorldPacket> requests;") 'the queue hand-out in OnPlayerUpdate'

$anchor = "        States.erase(player->GetGUID().GetCounter());`n        std::lock_guard<std::mutex> lock(PendingLock);"
Edit-Core $file $anchor ("        States.erase(player->GetGUID().GetCounter());`n" +
    "        if (player->GetSession()->IsBot())  // Wildcard (patch 11): a bot logging out keeps its owner's requests`n" +
    "            return;`n" +
    "        std::lock_guard<std::mutex> lock(PendingLock);") 'the queue cleanup in OnPlayerLogout'
