---
name: wildcard-settings-and-flags
description: Every configuration axis of the Wildcard server. Covers server-settings/server-settings.txt (line format, which config file each line targets, the realm guard), the settings kit (Apply-ServerSettings.ps1, Apply-Settings.cmd, Save-Current.cmd, Save-From-CoA-Realm.cmd), when settings are applied (every start), settings-report.txt and its Missing property and Bad value warnings, and a generated catalogue of every option the patches add (CoA.MysticEnchants.*, Wildcard.*, Racials.*, WeekendBonus.*, AiPlayerbot.Wildcard*, OllamaChat.*Pct) with code default, live value, patch and first build, plus upstream options set on purpose (bot counts, bot chat, rates) and the performance settings with their history. Load it for "add a setting", "change the XP rate", "turn that feature off", "what does this setting do", "why did the value reset itself", when settings-report lists unknown names, or when a settings PR needs a risk class. For a performance experiment load wildcard-lag-spike-campaign first.
---


# Wildcard settings and flags

Checked on 2026-11-22 at `fcfee51` (PR #232: `62a26e4`, the #230 merge, plus two commits adding `.claude/agents/`
and `docs/agents/`) and at `origin/main` `d3e030f` (#231, which adds only `signup/WildcardConsole.py` and three
lines of `signup/WildcardSignup.py`), and against the upstream sources at the commits the build pins. Nothing was
re-checked on the server VM that day. `docs/agents/*` is cited below; it
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and is on `main`: what rests on it is **DOCTRINE**. Status words: `wildcard-change-control`, section 1.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Decide the risk class, path or who merges; the hard stops in full | wildcard-change-control |
| Write or port the C++ patch that reads a setting; pre-flight a patch | wildcard-patch-authoring |
| Understand what an upstream option does inside AzerothCore, CoA or the bots | azerothcore-coa-reference |
| Run, stop or roll back the server; patch night function by function | wildcard-run-and-operate |
| Measure tick times, read Timing.log or the perf CSVs | wildcard-diagnostics-and-tooling |
| Work the lag spikes as a campaign (which lever to try next and why) | wildcard-lag-spike-campaign |
| Diagnose a symptom that might or might not be a setting | wildcard-debugging-playbook |
| Find the full story of a past incident | wildcard-failure-archaeology |
| Fix or tune a Mystic Enchant (SQL under `sql/enchants/`) | ascension-restoration |
| Launcher, website, sign-up and their settings files | wildcard-client-and-web |
| Decide what counts as tested | wildcard-validation-and-qa |

## Start here
- Change a value: section 8b. Add a setting: 8a. Retire one: 8c. Risk class: 8d (then `wildcard-change-control`).
- What one option is and does: `references/settings-catalogue.md` (section 6 says how to read it).
- A value "did not take" or the report lists unknown names: sections 4, 5 and the traps in section 9.

**Words used here**

| Word | Meaning |
|---|---|
| setting / option | One `Name = value` line the server reads from a config file. |
| config file | A `.conf` text file under `C:\Games\CoA Server\Core\configs` on the VM (`worldserver.conf`, `authserver.conf`, `modules\*.conf`). |
| `.dist` | The template of a config file that ships with the server (`worldserver.conf.dist`): every option that version knows, with its default. |
| the kit | `server-settings/Apply-ServerSettings.ps1` and its three `.cmd` wrappers. |
| the manager | CF-Server-Manager, the desktop program that installs and starts the CoA server. |
| patch night | `patch-night/PatchNight.ps1`: the scheduled script that restarts the server every night (countdown from 3:30 am) and installs any new build. |
| the build | Our patched `worldserver.exe`, made by GitHub Actions in about 3½ hours, the evening a patch is merged. |
| `GetOption` | `sConfigMgr->GetOption<T>("Name", default)`: how C++ code reads a setting. |
| any other term | `.claude/skills/azerothcore-coa-reference/references/glossary.md` |

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [1. The one-page model](references/sections/1-the-one-page-model.md) | GitHub main: server-settings/server-settings.txt (the only place a value is changed) |
| [2. The file format (`server-settings/server-settings.txt`)](references/sections/2-the-file-format-server-settings-server-setting.md) | As of 2026-11-24 (ed97e40): 669 lines, of which 282 are not comments or blank: 279 settings plus 3 special lines (realm, Covers: Which config file each line targets (counts as of 2026-11-22); The three special lines (not config options). |
| [3. The kit](references/sections/3-the-kit.md) | All four files live in server-settings/ in the repository and C:\Games\CoA Server\server-settings\ on the VM. Covers: When settings are applied; Two things that are written after the kit, by patch night itself. |
| [4. Start-only or live?](references/sections/4-start-only-or-live.md) | .reload config (a GM console command) makes the world server read the config files again (upstream |
| [5. How unknown and removed options are detected (`settings-report.txt`)](references/sections/5-how-unknown-and-removed-options-are-detected-s.md) | Location on the VM: C:\Games\CoA Server\server-settings\settings-report.txt. |
| [6. The catalogue](references/sections/6-the-catalogue.md) | Read references/settings-catalogue.md when you need a specific option: its type, default in code, live value, Covers: Production or experimental; Mismatches found on 2026-11-22 (catalogue section 4). |
| [7. Performance-relevant settings](references/sections/7-performance-relevant-settings.md) | Current values and where they came from. |
| [8. Checklists](references/sections/8-checklists.md) | Every one of these changes server behaviour: classify with wildcard-change-control first, respect the hard Covers: 8a. Add a new setting (for a new or changed patch); 8b. Change a value; 8c. Retire a setting; 8d. Risk class of a settings change. |
| [9. Known traps](references/sections/9-known-traps.md) | # Trap Story and evidence Guard |
| [10. Other configuration that is not in server-settings.txt](references/sections/10-other-configuration-that-is-not-in-server-set.md) | Launcher settings, the secrets file on the VM, the AI chat template, MySQL settings applied as SQL, the scheduled |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository at fcfee51, with upstream at the pins resolve_release.py latest printed |
