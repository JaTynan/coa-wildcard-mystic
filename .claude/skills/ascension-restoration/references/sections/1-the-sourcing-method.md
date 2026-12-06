## 1. The sourcing method
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


### Source hierarchy (strongest first)

| # | Source | Where it lives | How to consult it |
|---|---|---|---|
| 1 | **Client tooltip**: what our own game client shows for the spell | The client's `Spell.dbc` | In game as a GM: `.lookup spell id <id>` prints a clickable link; hover it. The description is the first line under the name; a granted buff is shown below it. |
| 2 | **Spell data**: effects, numbers, triggered spells, proc flags | `Spell.dbc` and `MysticEnchant.dbc` in the server's DBC folder | `python3 enchants/export_spell_data.py <dbc folder> [output]` writes `enchant-data.json.gz`: every field of each enchant spell and of the spells it teaches, fires or mentions, plus a name index for finding twins and namesakes. |
| 3 | **Archived builder**: Ascension's own enchant list for its Area 52 realm, captured 14 June 2026 | Wayback Machine: `https://web.archive.org/web/20260614222446/https://ascension.gg/en/v2/builder/area-52/mystic-enchant`. A private copy is on the game server at `C:\Games\CoA Server\ascension-mystic-enchants.json`. | Read it; never copy its text here. It shows designer intent, and it is the only text for the 1,206 enchants whose spell our client list lacked. |
| 4 | **The core's own version** of the same ability | Upstream source: `src/server/coa`, `src/server/scripts/Spells`, and `data/sql/updates/pending_db_world` | Search for the spell id. Several enchants copy a class ability the core already scripts; take numbers and behaviour from it. |
| 5 | **Player descriptions** passed on by James | Not written down anywhere a reader can open | Ask James; record what he says in the enchant's notes row (`decisions` or `sources`) or tracker `notes` cell, with the date. Used for Mana Fiend, Steward of Eternity, Grove Ranger. |
| 6 | **Public pages**: the Project Ascension wiki (Enchant Collection page), forum threads, social media, YouTube | The open web | Weakest. Good for a number nobody else gives. Ascension's own database site blocks automated reading. |

Watch out: with the WildcardEnchants addon on, about 200 enchants show their **twin's** text
(`addon/WildcardEnchants/TooltipData.lua`, a list of id pairs). If the id you are reading is in that file, you are
reading the twin's tooltip, not the enchant's own.

### Conflict rule (James's decision)

1. **The client tooltip wins.**
2. Then **designer intent** (the archived builder, the core's own version of the ability).
3. Then **copy a similar ability**: damage from damage, area effect from area effect, heal from heal.
4. Then an **educated guess**, written down as a guess.
5. **Outliers go to James.**

Supporting decisions: a workable best guess beats leaving an enchant missing; prefer a permanent code fix over a
database stopgap; base a missing number on a similar existing spell; where tooltip and mechanics differ, flag it
for review.

### What counts as an outlier (stop and ask James)

**Proposed reading of James's conflict rule (not yet adopted by James).** Purpose: make "outliers go to James" a
list a session can check. Derived from the cases that were put to him (the `decisions` column of the notes files, commit `730ecea`):

- Two sources disagree and the higher one looks wrong (Mana Fiend: client tooltip against two player accounts and the wiki).
- The tooltip gives no chance, cooldown or amount, and no similar spell exists to copy.
- The fix would leave the tooltip saying something different from what the server does.
- The same enchant can be built two ways with different results for players (the "taught spell doubles" choice).
- The result is far stronger or weaker than other enchants of its quality.
- It gives players items, currency or power outside normal play. That is also a hard stop in change control.

### How to record a source and an assumption

James's requirement: every fix is documented with the pull request and build it shipped in, whether it was tested
(with dates), its assumptions and its sources.

| What | Where it goes |
|---|---|
| The logic in plain English, paraphrased | The comment header of the SQL file, and the comment above the script if there is one. The history generator copies these. |
| A guessed number | In the row's own `comment` ("chance assumed"), and under Assumptions. |
| Assumptions, sources, decisions, tooltip differences (Legendary and Epic) | `enchants/legendary-notes.csv` or `enchants/epic-notes.csv`: `spell, verdict, assumptions, sources, decisions, tooltip_review`. |
| The same for Uncommon and Rare | Tracker `fix` and `notes`, plus the pull request description (no notes file exists for those tiers). |
| A decision by James | `decisions`, dated: `2026-11-17 James: fix every known gap.` |
| Tooltip and server differ on purpose | `tooltip_review`; it is listed at the top of the generated notes for every later review. |

Write sources the way the files already do, for example: `Ascension builder tooltip (area-52 archive, 14 Jun 2026);
our client spell data (Spell.dbc)`, or `our client spell data (Spell.dbc); the core`.
