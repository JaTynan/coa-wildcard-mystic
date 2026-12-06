## 3. The kit
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


All four files live in `server-settings/` in the repository and `C:\Games\CoA Server\server-settings\` on the VM.
The PowerShell could not be run where this skill was written; the description below is from reading it.

| Run this (on the VM) | It does | Changes |
|---|---|---|
| `Apply-Settings.cmd` | Sets every listed setting (except `?`) in its config file; adds the line at the end of the file if it is missing. | Config files, after a backup |
| `Save-Current.cmd` | (`-Capture`) Fills each `?` with the value the active realm's config file has now. | Only `server-settings.txt` on the VM |
| `Save-From-CoA-Realm.cmd` | (`-Capture -Realm coa`) Fills each `?` from the CoA realm's saved profile `Settings\realm-profiles\coa.json`. | Only `server-settings.txt` on the VM |
| `powershell -File Apply-ServerSettings.ps1 -Server <path> -Unattended` | What patch night calls: same as Apply, no "Press Enter". | as Apply |

Running any of these on the VM changes the server's configuration: classify with **wildcard-change-control** first.
The Save commands write the VM copy of the list, which the next patch night overwrites from GitHub, so their result
must be copied into a pull request to survive.

What Apply does, in order (Apply-ServerSettings.ps1):

1. Realm guard (line 192). Wrong realm: stop, nothing changed.
2. For each line: find the setting in each target file through an index built once per file (line 63-81; added
   22 Nov in `d802f8c` after applying 261 settings took about 3 minutes of patch-night downtime). Every existing
   line for the setting is rewritten; if there is none, the line is appended.
3. Each changed file is first copied to `Core\configs\settings-backup\<yyyy-MM-dd_HHmmss>\`, then written without a
   byte-order mark in the encoding it was read in (line 239-245).
4. Backups of the **newest 20 runs that changed something** are kept; older folders are deleted (line 246-248).
5. The settings check (section 5) is written to `server-settings\settings-report.txt`.
6. Final line: `Changed N setting(s), M already right, K skipped.`

### When settings are applied

| Trigger | Where | Notes |
|---|---|---|
| Patch night (daily task or by hand) | PatchNight.ps1:930 | During the countdown, with the server still up ("The servers read their configs only when they start"). Applied a second time straight after a new build is installed, because the installer sets a value itself (line 966-967). |
| `patch-night\Start-Server.cmd` (`-StartOnly`) | PatchNight.ps1:824 | Downloads `main` first like every run, applies, then starts. Use this instead of the manager's Start button (section 9, trap 3). |
| `patch-night\Rebuild-WildcardBots.cmd` | PatchNight.ps1:806 | One-off tool; applies the settings before its final start. |
| `Apply-Settings.cmd` by hand | kit | Writes the files; the running server does not notice until a restart or `.reload config`. |

Every patch-night run first downloads `main` (`FetchRepo`). A kit script from GitHub that PowerShell cannot parse is
not copied; the VM keeps its current copy and the log says so (PatchNight.ps1:233-236). If GitHub cannot be reached
the local copies are used.

### Two things that are written after the kit, by patch night itself

- `AuctionHouseBot.DisabledCustomItemIDs`: `SkipUnusedAuctionItems` (PatchNight.ps1:490-555) rebuilds this line
  in `mod_ahbot.conf` at every start from the world database (unused, PvP, Burning Crusade and Wrath items) and
  **prepends** the ids from the line in `server-settings.txt`. So the live value is longer than the one in the file,
  by design. Consequence worked out from the code, not seen on the VM: the kit finds a difference on this line at
  every run, so every run "changes 1 setting" and takes one of the 20 backup slots.
- `mod_ollama_chat.conf`: `PrepareOllamaChat` (PatchNight.ps1:368) copies `ollama-chat/mod_ollama_chat.conf.dist`
  into `Core\configs\modules` at every start and, if there is no `mod_ollama_chat.conf` yet, creates one with
  `OllamaChat.Enable = 0`. The settings list then turns it on.

The auction prices have a follow-up too: when any `AuctionHouseBot.Price*` or `EquipItemUseOrEquipLevelRestrict*`
line changes, `RepriceAuctionsWhenPricesChange` removes the Auctioneer's unbid listings once so they are relisted at
the new prices (PatchNight.ps1:557). That deletes rows in the characters database: mention it when classifying an
auction price change.
