# Agent tools

Small scripts that save agents from rediscovering facts (4 Dec 2026, James: "lists of where to look for things to save
agents trawling"). Standard library plus the system MariaDB; nothing here touches the server.

| Script | Use |
|---|---|
| `wcme_index.py` | Build a local fact index once (`build --dbc <client dbc folder> --core <core checkout>`, about 90 s; `refresh` after a pull, about 1 s), then `card <entry>`, `where <spell>`, `name "<name>"`, `related <spell>` (triggers both ways, linking rows, scripts, class-mask changers), `similar <spell>` (built the same way, with triage), `symbol <name>` (C++ defined / bound / used), `stats` (is it paying for itself). Output is capped; see playbook section 6. |
| `sqlcheck.py` | `--core <core> <sql files>`: a throwaway MariaDB in strict mode proves the files run twice the same and that `000-reset` takes back what they add. Seconds, not a 170k-token replay. `--all` replays every file. |
| `budget_check.py` | Words in everything agents load (CLAUDE.md, skill front pages and sections, agent files, context packs) against a budget; exit 1 if over. Run it in any PR that edits those. Rules: `docs/agents/review-budget.md`. |
| `pick.py` | Pick the next fix batch from the ledger by triage call (`--call DATA-PROC --count 25 --out /tmp/b.csv`). |
| `player_fix_scope.py` | `--base origin/main --head HEAD --issue <n>`: the mechanical gate for an automatic player-report fix: gameplay paths only, no bot, server or account code, no SQL outside the world database, no player text copied into the diff. Exit 1 on any finding. |

Inputs a new session needs:
- the client DBC folder: stage `C:\Games\CoA Server\Data\dbc` (or `F:\CoAClient\Data\...`) from the VM, or use the copy
  already staged at `/mnt/user-data/uploads/CoA Server/Data/dbc`;
- the core at the release the server runs: `.claude/skills/wildcard-patch-authoring/scripts/preflight.py running --keep`
  leaves it in `/tmp/wildcard-preflight-*/core` (delete the workspace when done).

When the index cannot answer a "where" question, use the `locator` agent (`.claude/agents/locator.md`, Haiku): it
returns only `file:line` lines.

Cards print client tooltip text: read it, never paste it into the repository.
How these fit the fix workflow: `docs/agents/context/ability-fix-playbook.md` and `mechanics-map.md`.
