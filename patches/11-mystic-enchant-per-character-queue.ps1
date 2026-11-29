# Mystic Enchant buttons did nothing on alts (James, 29 November: works on Zor, on his other characters no currency is
# spent and the buttons do nothing). The core queues each Mystic Enchant request (reforge, apply, extract...) under the
# ACCOUNT, and the first character of that account to update takes the whole queue. James's alts run as bots on his own
# account, so a bot could take his request; it then failed for the bot (no altar, no scroll) and any error went to the
# bot. This keys the queue by the character that sent the request instead.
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
Write-Host "Patch: Mystic Enchant requests are queued per character, not per account"

Edit-Core $file '    std::deque<WorldPacket>& queue = PendingRequests[session->GetAccountId()];' @'
    // Wildcard (patch 11): one queue per character. Keyed by account, a bot of the same account could take the request.
    Player* const sender = session->GetPlayer();
    if (!sender)
        return true;
    std::deque<WorldPacket>& queue = PendingRequests[sender->GetGUID().GetCounter()];
'@.TrimEnd("`n") 'the account-keyed queue in QueueRequest'

Edit-Core $file '        PendingRequests.erase(player->GetSession()->GetAccountId());' `
    '        PendingRequests.erase(player->GetGUID().GetCounter());  // Wildcard (patch 11)' 'the queue cleanup in OnPlayerLogout'

Edit-Core $file '            auto itr = PendingRequests.find(player->GetSession()->GetAccountId());' `
    '            auto itr = PendingRequests.find(player->GetGUID().GetCounter());  // Wildcard (patch 11)' 'the queue lookup in OnPlayerUpdate'
