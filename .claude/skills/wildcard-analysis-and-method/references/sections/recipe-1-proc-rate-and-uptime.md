## Recipe 1. Proc rate and uptime
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** an enchant fires on every hit, never fires, or you must pick or check a chance.

**Background you need.** Ascension kept each enchant's proc rules (which ability sets it off, the chance, the
internal cooldown) in its own server database; the spell data that survives has them blanked
(`docs/enchant-restoration.md`, Lessons). So on this core:

| What the aura has | What happens |
|---|---|
| Proc flags, no `spell_proc` row | Fires on every qualifying hit, no ability filter, no cooldown: a **runaway** |
| No proc flags, no `spell_proc` row | Never fires: a **dead trigger**. A twin can look fine and be dead |
| A `spell_proc` row | Fires as the row says (chance, cooldown in ms, family mask) |

**Steps**
1. Write down what the tooltip says in your own words: which abilities, what chance, what cooldown, what the buff
   lasts. Never paste tooltip text into the repo.
2. Read what the data says: the aura's proc flags and whether a `spell_proc` row exists (see
   `azerothcore-coa-reference` for the columns).
3. Estimate triggers per minute for a realistic player (count casts in a rotation; if unknown, say so and give
   a low and a high case).
4. Compute, then compare with the tooltip's intent:
   - procs per minute with no cooldown = triggers per minute x chance
   - with a cooldown: one proc every `cooldown + 1 / (chance x triggers per second)` seconds on average
   - ceiling from the cooldown alone = 60 / cooldown
   - uptime of a buff that each proc refreshes: use `wcalc.py proc --duration`
5. State the expected count for the in-game test before testing ("about 8 procs in a minute of hitting a
   dummy, never two within 4 seconds").

**Worked example (file 015).** Rows such as `(965505, ... Chance 33, Cooldown 4000)` in
`sql/enchants/015-runaway-procs.sql`. Take 60 qualifying hits a minute as an illustrative input (not measured):
before the fix the enchant fired on all 60; with 33% and 4 s it fires about 8.5 times a minute and can never
exceed 15. That is a 7-fold drop from one database row, with no build. Where the tooltip states no cooldown the
file uses 0.1 s (100 ms), which caps nothing in normal play but stops one hit setting off a chain (cde036b).
File 016 is the mirror case: no flags and no row, so zero procs however good the chance looked on paper.
