## 7. Reading the slow query log
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`slow_query_summary.py` groups statements by shape (values replaced by `?`). Read the columns like this:

| Pattern | Likely meaning |
|---|---|
| High "rows read", few "rows sent" | A scan: probably a missing index. Precedent: the 40-second character list, fixed by an index on `character_spell.spell` (`EnsureCharacterSpellIndexes`) |
| "rows read" tiny but slow, or high "lock s" | Waiting, not searching: a lock or a flush |
| Rows read = rows sent in the hundreds of thousands, user `acore`, just after a start | The world loading a whole table: normal at start-up |
| User `root` | Patch night's own helper queries, not the game |

- Times are **UTC**; pass `--utc-offset-hours 11` to match the other logs.
- An empty time range is a finding: on 22 Nov there was no slow query at all during the spike period, which
  rules out a single slow statement and nothing more (many fast statements do not appear here, and mysqld was
  busy while the bots logged in).
- Only statements over 0.5 s are logged. No adopted threshold for count or total - propose via
  wildcard-validation-and-qa.
