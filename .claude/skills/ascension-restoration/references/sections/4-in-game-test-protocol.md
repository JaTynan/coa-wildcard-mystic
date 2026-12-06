## 4. In-game test protocol
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


GM character, target yourself (`docs/enchant-restoration.md`):

| Command | Use |
|---|---|
| `.aura <enchant spell>` | Puts the enchant on you without a scroll. It also teaches the enchant's spell. |
| `.list auras` | Lists your auras; a linked twin shows up here. |
| `.unaura <spell>` | Removes it. |
| `.learn <spell>` | Gives you an ability to set the enchant off. |
| `.lookup spell id <spell>` | Clickable link, to read the tooltip. |
| `.additem <scroll item>` | The full path through the altar; scroll ids are in the tracker. |

**These are for James's GM test character.** A session does not send GM or console commands on the live realm
(including `additem` through the console) without his say-so: hard stops 1 (GM or console commands) and 2 (gives
items outside normal play), DOCTRINE.

| Test type (checklist column) | Do this | Pass means |
|---|---|---|
| `twin` | `.aura <ours>`; `.list auras` | The twin's id is listed, and the twin's tooltip effect happens. |
| `teach` | `.aura <ours>`; open the spellbook. Once per family use the scroll and altar instead. | The taught spell is there **and works when cast** (several "taught" spells were icon-only). |
| `school pair` | `.aura`; deal damage with each school | Each school gives the other's buff, and it stacks. |
| `action`, `proc` | `.aura`; use the named ability | The named effect happens at about the stated chance and no faster than the stated cooldown. |
| `aura link`, `link` | `.aura`; gain the watched buff | The granted buff is on only while the watched buff is. |
| `new spell`, `new spell (named targets)`, `modifier` | In the client first: `/run print(GetSpellInfo(<id>))` (nil = the client lacks the spell); `.aura`; use the named spell and one other spell of the same class | The named spell changes by the stated amount; the other does not. |
| `hook`, `kit`, `script`, `core...` | Follow the row's `commands` | What the row's `expected` says. |

A fix **passes when it does what its tooltip says** (the doc's definition). Record the result in the checklist's
`result`, then in the tracker's `tested` column as `YYYY-MM-DD pass: <what you saw>`. A failure is recorded the
same way and the status goes back to `broken` or `partly working`.

*Proposed practice (not yet adopted by James):* for every proc-type fix also run one negative check (an ability
the tooltip does not name must not set it off) and one check with the other learnable version of the ability.
Purpose: catch the two failures found only in review. Incidents: runaway procs (`7a1f7a8`), version gaps
(`enchants/core-rule-version-gaps.csv`, 261 rows to review).

What counts as evidence beyond this, and the tested inventory as a whole: **wildcard-validation-and-qa**.
