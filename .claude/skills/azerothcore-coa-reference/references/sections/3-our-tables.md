## 3. Our tables
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Details, columns and the reset rules: [references/wcme-tables.md](../wcme-tables.md). Current list:
`python3 -I .claude/skills/azerothcore-coa-reference/scripts/repo_facts.py tables`.

| Table | Database | Created by | Purpose |
|---|---|---|---|
| `wcme_owned` | world | `000-reset.sql` | Ledger of IDs we added to core tables (`spell_dbc`, `spell_proc`, `aura_link`), so the next start can remove them |
| `wcme_backup_spell_proc`, `wcme_backup_spell_linked_spell` | world | `000-reset.sql` | One-off copies of the original tables |
| `wcme_enchant_teach` | world | `000-reset.sql` | An extra spell an enchant teaches (SQL cannot change what the client data says) |
| `wcme_enchant_need` | world | `000-reset.sql` | The spells one of which a player must know before an enchant teaches its spell |
| `wcme_enchant_override` | world | `000-reset.sql` | Force an enchant into (1) or out of (0) scroll rolls |
| `wcme_enchant_action` | world | `000-reset.sql` | The action table read by `spell_wcme_enchant_action` |
| `wcme_proc_target_cooldown` | world | `000-reset.sql` | Per-target proc cooldowns (`63-enchant-target-cooldowns.ps1`) |
| `wcme_spellaffect_dbc` | world | `000-reset.sql` | Named targets for mask-less modifiers |
| `wcme_rune_original_quest`, `wcme_rune_original_loot` | world | `100-rune-rates.sql` | Stock rune amounts, so rates are recomputed, never compounded |
| `wcme_new_spell` | world (TEMPORARY) | `009`, `011`, `012`, `013` | Scratch list so we only claim spells we created |
| `wcme_prestige_legendary` | characters | `49-prestigious-legendary.ps1` at start-up | Legendary choices owed per character |
| `wcme_profession_mastery` | characters | `51-profession-mastery.ps1` at start-up | Mastery points per character and profession |
| `wcme_world_pvp_kills`, `wcme_server_firsts` | characters | `47-leaderboards.ps1` at start-up | Leaderboard counters and records |
| `wcme_applied_sql` | characters | `patch-night/PatchNight.ps1` | Which AI chat SQL files have run (those are run-once) |

`000-reset.sql` runs first at every start: it deletes every row we own from core tables and empties our world
tables, then the numbered files rebuild them in name order. Delete a file and its fix is gone after the next
start (README.md). A row we add that the reset cannot recognise is a bug, except the deliberate rider files and
the core rows we change or replace, which deleting the file does **not** undo: the one list is in
`ascension-restoration` (section 5 item 3, `ascension-restoration/references/reset-limits.md`).
