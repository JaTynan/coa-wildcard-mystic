# Standing decisions

What James has decided that every session must follow and that is not a balance ruling. This is the only home for
these: the handoff issue, skills and context packs link here and do not repeat them. Correct a row in place, with
its date; a decision that has its own page keeps it and gets one pointer row here.

| Date | Decision | Home, if it has one |
|---|---|---|
| 10 Dec 2026 | Patch scripts after 99 are named A0-, A1- ... A9-, then B0-: they sort after 99 and nothing is renamed. | `.claude/skills/wildcard-patch-authoring/references/sections/5-order-numbers-and-names.md` |
| 10 Dec 2026 | For the wave 2 ability and talent review round only: Fable (claude-fable-5-2) makes the balance and tooltip calls in place of James, and after a final conflict check (mergeable, CI green, no other file owns the same rows) the data PRs and their paired code PRs merge automatically, code after its data. Fable's calls are recorded in docs/balance/rulebook.md and listed in each PR; merged code PRs that need a build are listed in the handoff issue. |
| 6 Dec 2026 | James merges every pull request, except the automatic merges for player-reported gameplay fixes. | `docs/agents/context/player-issues.md`, "Automatic merges" |
| by 6 Dec 2026 | Only one thread at a time changes the repository (pull requests, SQL, patches, the ledger, the handoff issue). Other threads do read-only work. | |
| 9 Dec 2026 | Ability and talent batches ship as a pair: the data PR, and a code PR that fixes the same batch's entries that need C++ while the investigation is fresh. Entries are no longer parked as skipped; an unclear expectation goes to James at once. | `docs/agents/context/ability-fix-playbook.md` |
| 3 Dec 2026 | Reviews are batched and paid for once, across the whole project. | `docs/agents/review-budget.md` |
| by 6 Dec 2026 | The bot economy is off for good (#405). | |
| by 6 Dec 2026 | Leveling: about 30x a stock solo kill as the baseline, 45x in the Dungeons event; revisit after the broken skills and talents are fixed. | |
| by 6 Dec 2026 | Epic and Legendary scrolls are never listed at the Auctioneer. | |
| 5 Dec 2026 | Optional addons go off on fresh installs only; existing installs never change. | |
| 10 Dec 2026 | Website example builds are guidelines, not full builds (stats, starting abilities, key talents, a few picks to explore, known problems), so players can experiment and own the build. Bot builds stay separate and prescriptive. One standard at-a-glance format for every build. | `docs/website-guidelines.md`, "Example build guides" |
| 9 Dec 2026 | Agent usage: no new fix batch is started once James's weekly or session usage reaches 80%; the batch in progress is finished. James reported the weekly reset on 9 Dec, so the 6 Dec week's 10-entry cap no longer applies. | |
| 17 Dec 2026 | Ability and talent fixes ship complete: no clause of a tooltip is left broken for a later PR, and no balance call is made on an ability that is still partly broken. A gap a review finds is closed in the same PR before merge (or the entry waits); only a real design fork goes to James. | #606 |
| 23 Dec 2026 | The website has a wiki with a page for every ability, talent, enchant, race and pet, each with its dated change history, plus guides to the server's systems. The Build Planner (was My build) is the search and build page; the separate list pages are gone. Navigation is grouped by what a page is for. | `docs/website-guidelines.md`, "The wiki" |
| 24 Dec 2026 | A Mystic Enchant whose text says it teaches a spell "if you know X" teaches it only while the player knows X, even though some characters lose a spell. | `sql/enchants/481-enchant-know-first.sql` |

Balance rulings (what an ability should do, bands, build power): `docs/balance/rulebook.md`.
Rows marked "by 6 Dec 2026" were moved from the handoff issue, which did not record their dates.
