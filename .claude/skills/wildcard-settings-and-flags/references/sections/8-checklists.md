## 8. Checklists
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Every one of these changes server behaviour: **classify with wildcard-change-control first**, respect the hard
stops, and James merges.

### 8a. Add a new setting (for a new or changed patch)

1. **Default in code.** Write `sConfigMgr->GetOption<T>("Family.Knob", default)` in the patch. Existing patches are
   split: the earlier ones default to off and the file turns them on (`BonusStats.Enabled`, `false`); the racials
   and several later ones default to on (`Racials.*`, `true`; `Wildcard.RestingManaRate`, `3.0f`).
   **Proposed practice (not yet adopted by James):** default to stock behaviour in code and switch the feature on in
   `server-settings.txt`. Purpose: the file is applied only while the Wildcard realm is active (realm guard), so the
   default in code is what any other realm run by the same program gets. Motivating facts: the realm guard
   (kit line 192) and roadmap item on per-realm switches (docs/roadmap.md:44).
2. **Name.** Follow the families in use: `Wildcard.<Thing>` for Wildcard-realm features, `Racials.<Name>`,
   `<Feature>.Enabled` plus `<Feature>.<Knob>` (`Mastery.*`, `BonusStats.*`, `PlayTimeRewards.*`), and the module's
   own prefix when patching a module (`AiPlayerbot.Wildcard<Thing>`, `OllamaChat.<Thing>`, `DungeonClear.<Thing>`).
   Put the unit in the name: `Pct`, `Percent`, `PerMille`, `Seconds`, `Minutes`.
   **Proposed practice (not yet adopted by James):** pass the whole name as one string literal. Purpose: the kit
   recognises our options by finding the name inside `worldserver.exe`; a name glued together at run time can never
   be found, so it shows as "unknown" for ever (the 28 predicted in section 5).
3. **Third argument.** Pass `false` only if a missing line is a normal state; otherwise leave it out so a missing
   line shows up as "Missing property" in the report.
4. **Hot paths.** Do not call `GetOption` in code that runs every tick, every packet or for all 750 bots
   (docs/agents/context/patches.md, fault 3). Read it once in a config-load hook into a variable (the pattern at
   wildcard-ability-pool.patch:113-114), or check the cheap conditions (race, timer, `IsBot()`) first.
5. **Add the line to `server-settings.txt`** in the fitting section, with a comment giving: what it does for
   players, date and who asked, the off or stock value, **the allowed range**, and "needs the build with the patch"
   (docs/agents/context/patches.md: "any setting it reads is listed ... with a comment saying which build it needs").
   Choose the config file of the module the code lives in; for core patches use `worldserver.conf`. Keep the file
   ASCII (section 9, trap 6).
6. **CHANGES.md.** Add or extend the patch's row and put the option name in the "Setting" column, every name, not
   "and the ones after it".
7. **Check before pushing** (seconds, instead of finding out after a 3½ hour build):
   ```
   python3 -I .claude/skills/wildcard-settings-and-flags/scripts/settings_catalogue.py --lint
   ```
   Expect: your option absent from "Read by a patch, no line in server-settings.txt", absent from "Patch options
   CHANGES.md never names", and "Hard problems: 0". Do not regenerate the catalogue in the settings PR (see the
   maintenance rule at the end). For the patch itself use the pre-flight in wildcard-patch-authoring.
8. **After the build is installed** (VM): `settings-report.txt` shows the option under "Read by our patched server
   only", no new name under "Unknown", and no "Bad value".

### 8b. Change a value

1. Read the comment above the line: is the new value inside the range it states?
2. Edit the value **and** the comment (date, who, "was X", why). The history table in the catalogue is built from
   these commits.
3. Report what the branch changes:
   ```
   python3 -I .claude/skills/wildcard-settings-and-flags/scripts/settings_change_report.py origin/main my-branch
   ```
4. Classify (section 8d), open the PR, James merges. It applies at the next patch night.
5. Auction prices and level limits: expect the relisting side effect (section 3).

### 8c. Retire a setting

1. Decide what should remain. Removing the line from `server-settings.txt` does **not** remove it from the config
   files on the VM: the kit only sets and appends, so the old value stays in force until the manager regenerates
   the file or someone removes it. To switch a feature off, set the off value and leave the line in for at least
   one restart.
2. If the patch that read it is being deleted, remove the line in the same PR as the patch and the CHANGES.md row.
   A leftover line is harmless to the server but will be listed as "Unknown" by the settings check once the new
   build is installed.
3. Run `--lint`.

### 8d. Risk class of a settings change

From docs/agents/context/change-risk.md, quoted: "Standard changes (pre-approved, always LOW without scoring): a
value change to a setting already in `server-settings.txt`, within the range its comment states".

| The change is | Class |
|---|---|
| A new value for a line already in the file, inside the range the comment states | **Standard change: LOW**, no scoring |
| A new value where the comment states no range, or outside it | Not pre-approved. Score it with wildcard-change-control; James merges. **This includes every bot-count change**: the comment on `AiPlayerbot.MinRandomBots` / `MaxRandomBots` records history and states no range (2026-11-22). |
| A new line, a removed line, a different config file | Classify with wildcard-change-control |
| Anything touching a hard-stop area: `realm`, `realmlist`, `BindIP`, `RealmID`, `CoA.AllowRemoteClients`, ports, database connection lines, GM or console options | **HIGH, never automatic, waits for James** (hard stops 1 and 3) |
| `CoABugReport.*` (feeds the relay that holds a GitHub token), `OllamaChat.Url` (an address on the home network) | Possibly hard stops 4 and 3: the document does not name them. Flag and let change control decide |
| The kit itself (`Apply-ServerSettings.ps1`, the `.cmd` files) | Treat as hard stop 5 ("Patch night itself, the build workflow, the installer, or rollback"): the kit runs inside patch night. This reading is ours; change control has the final word |

Open question, stated not resolved: hard stop 2 covers "anything that gives players gold, items, currency,
experience or reputation outside normal play". The document does not say whether moving a rate such as
`Rate.XP.Global` inside its documented range is a standard change or a hard stop. `settings_change_report.py`
points such lines out; change control or James decides.

Why a value change usually scores low when it is scored: impact check I3 "Undo: change a setting back at the next
restart" = 1, likelihood check L1 "a setting within its documented range" = 1. A setting that can stop the server
from starting or make it lag for everyone (thread counts, bot counts, logging) still scores I1 = 3.

`settings_change_report.py` exits 0 only for "value changes only, no hard-stop area matched", and says the range
check is still to do. It decides nothing.
