## Recipe 6. Query cost
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** a player-facing wait points at the database (character list, login, auction search, mailbox).

**Steps**
1. Turn on a slow-query log for the investigation, with a threshold below the wait you are chasing: a file in
   `sql/enchants/`, applied at every start and removed by deleting the file (a change: classify it first).
2. Read the logged statement. Ask: which column does its `WHERE` use, and is there an index on it? No index
   means the cost is proportional to the rows in the table, every time it runs.
3. Multiply: rows scanned x how often it runs (remember bots log in too) x who waits behind its locks.
4. Predict: with an index the statement drops out of the slow log entirely and the wait falls to under a second.
5. Fix at the narrowest layer (an index is additive and reversible), confirm, then remove the instrument or
   keep it on purpose with a comment that says "measuring only".

**Worked example (8 Nov).** "Retrieving character list" took about 40 s. At 00:43 a fix shipped on a plausible
theory with no measurement: requests queue behind bot logins on one connection, so add connections (0cce098).
The wait was still there at 08:31, when a temporary slow-query log over 1 s went in (cc145e5, PR #82). It
showed the core's delete-by-spell-id on `character_spell` and `character_talent`: CoA teaches every character a
hidden spell at login that the Wildcard world lacks, so every login, bots included, scanned about 1.7 million
rows and held locks. Fix: `EnsureCharacterSpellIndexes` in `patch-night/PatchNight.ps1` adds `idx_spell` once
(257158e, PR #84). Recorded result: 40 s to under 1 s; temporary log removed the same day (ea01588, PR #86).
`EXPLAIN` would show the same thing (full scan before, index lookup after); history does not record it being
run, so use it as a cross-check, not as cited evidence.
