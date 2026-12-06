## 10. Remaining work
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


From `docs/enchant-restoration.md`, "Next candidates". **This table was written on 2026-11-01** and has not been
updated since; the Legendary and Epic batches of 15-18 Nov fixed some of what it counts, so treat the counts as
upper bounds and recount from the tracker before planning. Counts are for the whole realm list, with the
Area 52 part in brackets.

| Group | Count | What it needs |
|---|---|---|
| Extra damage under a condition (target has your aura, health above or below a mark, stealth, a form) | 32 (18) | One generic C++ handler: a table of enchant, spells or school, condition, percent, applied in the damage hooks |
| Melee auto attacks deal extra damage as a school | 6 (6) | The same handler with an auto-attack rule |
| Cooldown cut or reset on an event the action table cannot see (aura ending, stance change) | about 20 (12) | New triggers for the action handler |
| Teaches or transforms into an ability we do not have | 43 (32) | Client patch (new spells) or a namesake, case by case |
| Procs with a chance | 62 (24) | Action table rows, read by hand from each tooltip |
| Everything else | about 360 (94) | One-off C++; many have tooltips made only of variables and need research first |
| Missing, not simple | 11 (11) | Read by hand |

Also open on 2026-11-22, and not in that table:

- **Testing.** 526 of 561 checklist rows have no result. This is the cheapest progress available and needs no build.
- **Review queues:** 261 core rules missing a learnable version, 54 taught-spell doubles (decision made, work
  queued), 21 "refresh aura" spells, 19 tooltip swaps whose own effect may also fire, 7 core rule gaps.
- **Tracker catch-up** for files 015-054, and a regeneration of the history files from `main`.
- **New Death Knight enchants** are a proposal only (`docs/dk-enchant-proposal.md`): twenty hybrid and nine pure
  drafts with first-guess numbers. They are new designs, not restoration, and need new client data.
