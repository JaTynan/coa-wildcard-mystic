## Words used here
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Term | Meaning |
|---|---|
| Tick | One pass of the world server's main loop. Everything in the world (players, bots, creatures) is updated once per tick. Tick time in milliseconds is how "lag" is measured here. |
| Percentile | "95% under 64 ms" means 95 of every 100 ticks took 64 ms or less. The 99th percentile and the worst tick describe the tail: the rare slow ticks. |
| Proc | An effect that fires by chance when something happens (a hit, a cast). |
| Internal cooldown (ICD) | The shortest time allowed between two procs of the same effect. |
| `spell_proc` | The world-database table that tells the core when an aura may proc: which abilities, what chance, what cooldown. |
| Twin | The same enchant made for another realm type, under a different spell id, that works. Linking a broken enchant to its twin is a standard fix here. |
| Hot path | Code that runs very often: every tick, every packet, or for every bot. |
| Mechanism | A specific, checkable chain of cause and effect ("each login deletes by spell id, with no index, so it scans 1.7 million rows"), as opposed to a label ("the database is slow"). |
| Case file | The two-page form in `docs/agents/case-file-template.md` that carries a question to the Fable model. |

Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.
