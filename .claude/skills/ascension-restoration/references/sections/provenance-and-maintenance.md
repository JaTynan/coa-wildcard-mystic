## Provenance and maintenance
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the checkout at `fcfee51` (PR #232's head: `62a26e4`, the #230 merge, plus two commits
adding `.claude/agents/` and `docs/agents/`; `origin/main` `d3e030f`, #231, differs only under `signup/`) and
the upstream core at `c3f2fd4` (19 Nov 2026). Not re-verified on the VM that day: log line texts and paths come
from `patch-night/PatchNight.ps1` and the docs. Issue titles for #148 to #151 come from one read of the GitHub
issue page on 22 Nov (no API access); the repository itself names only #148 and #149. The scratch-database procedure and `scripts/legendary_history.py` were not executed.

Re-verify what may drift (run from the repository root):

| Fact | Command |
|---|---|
| Tracker and checklist counts, review queues | `python3 -I .claude/skills/ascension-restoration/scripts/tracker_summary.py` |
| SQL folder still re-runnable | `python3 -I .claude/skills/ascension-restoration/scripts/enchant_sql_lint.py` |
| File list and next free number | `ls sql/enchants` |
| What the reset removes | `cat sql/enchants/000-reset.sql` |
| Files the reset cannot undo (section 5, item 3) | `grep -l "SET PERSIST\|item_template\|spell_area\|npc_vendor\|currencytypes_dbc\|loot_template\|quest_template" sql/enchants/*.sql`; `grep -n "44445\|nether_portal\|47258" sql/enchants/*.sql`; `cat enchants/core-proc-row-replacements.csv` |
| How patch night applies the files; failure handling | `grep -n -A16 '^function ApplyEnchantFixes' patch-night/PatchNight.ps1` |
| Branch that is downloaded | `grep -n 'archive/refs/heads' patch-night/PatchNight.ps1` |
| Patch night day and times | `grep -n 'Day =\|Time =' patch-night/Register-PatchNight.ps1` |
| Action table columns and actions | `sed -n 31,46p patches/mystic-enchants-actions.patch` |
| Tables the wildcard patch reads | `grep -n 'wcme_\|CoA.MysticEnchants' patches/mystic-enchants-wildcard.patch` |
| History generator options | `python3 -I scripts/legendary_history.py --help` |
| "Next candidates" table still dated 1 Nov | `git log --format='%h %ad %s' --date=short -- docs/enchant-restoration.md \| head -3` |
| Stale "unmerged" labels | `grep -c 'unmerged branch' enchants/legendary-history.csv enchants/epic-history.csv` |
| Open talent issues | `gh issue list --repo JaTynan/coa-wildcard-mystic --state open` |
| Table keys in the core | `grep -n 'KEY' data/sql/base/db_world/spell_proc.sql` in a clone of `Corfirean/azerothcore-wotlk-coa` |
| Risk class of an enchant SQL fix | `grep -n 'Standard changes' -A3 docs/agents/context/change-risk.md` |

When you change this skill: replace `references/state-2026-11-22.md` with a new dated snapshot rather than editing
numbers in place, and update the "Current state" table from it.
