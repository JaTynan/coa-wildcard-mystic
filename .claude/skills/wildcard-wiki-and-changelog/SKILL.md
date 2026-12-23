---
name: wildcard-wiki-and-changelog
description: Keep the website's wiki and its dated change histories right - Changelog lines, names that match no page, wiki guides, status files, the archive. Use when writing Changelog lines, changing a player-facing system, or refreshing the wiki.
---


# Wildcard: the wiki and the change logs
<!-- checked: 2026-12-23 c255a4a3 -->

The wiki (`wiki.html`) gives every ability, talent, Mystic Enchant, race, pet family and guide its own page. The
part players come for is the dated history on it, and **that history is only as good as the `Changelog:` lines in
our pull requests**. Nobody writes it separately.

For a full refresh, or a check of a big pull request, use the `wiki-keeper` agent. For how the pages look, read
`docs/website-guidelines.md`. For wording, read the `Changelog:` notes in
`.claude/skills/wildcard-docs-and-publishing/references/templates.md`.

## Where each part comes from

| On the page | Source you edit | Made by |
|---|---|---|
| Tooltip, ranks, cost, cooldown | nothing: the server's spell data and our client patch | `launcher/tooltips/build_spell_data.py` and `launcher/tooltips/wiki_details.py`, nightly on the VM |
| Change history | `Changelog:` lines; `launcher/changelog-notes.txt` corrects merged ones | `launcher/Changelog.ps1`, then `launcher/tooltips/wiki_history.py`, nightly |
| Older history | `launcher/tooltips/change-archive.jsonl`, never by hand | `launcher/Update-ChangeArchive.ps1` |
| Ability and talent status | `docs/audits/ability-ledger.csv` | `scripts/ability_status.py`, committed |
| Enchant status | `enchants/tracker.csv` and the tier history files | `scripts/enchant_status.py`, committed |
| Races | `launcher/tooltips/racials.json` | nightly |
| Guides | `docs/wiki/*.md` (rules in `docs/wiki/README.md`) | `scripts/wiki_articles.py`, committed |

## In every pull request that changes something players see

1. One `Changelog:` line per ability, talent, enchant or system. Start with its **exact name**; tag the ledger's
   class, or `[Mystic Enchants]`. A name shared by an ability and an enchant is told apart by that tag.
2. Say what changed for the player. For a number, give before and after, so the page shows a rebalance:
   `Changelog: balance: [Mage] Frostbolt | Damage | 20% -> 30%`.
3. Check where the lines land. Any `NO PAGE` is a misspelt name or a wrong tag; fix it before opening:

       python3 -I launcher/tooltips/wiki_history.py --lines <description file>

4. Ledger or enchant files changed? Run the matching status script and commit its JSON.
5. A system changed (level scaling, a challenge mode, Manastorm, bots, experience, prestige, drops)? Update its
   guide in the same pull request, change its `updated` line, run `python3 -I scripts/wiki_articles.py`.
6. A new race passive or racial: `racials.json`, with the words that name it in `words`.

## Correcting a published line

Edit `launcher/changelog-notes.txt` (its header has the format); never edit the archive. The next publish shows a
correction for a recent change. For one already in the archive, also rerun the archive with `-All`.

## Monthly refresh

1. `pwsh -NoProfile -File launcher/Update-ChangeArchive.ps1`. From a cloud session PowerShell may not reach
   GitHub: fetch closed pull requests and releases with `gh api` and pass `-PullsFile` and `-ReleasesFile`.
   Running late loses nothing; the archive only keeps the nightly read short.
2. `python3 -I launcher/tooltips/wiki_history.py --site <copy of the site folder> --unmatched` lists lines that
   name no page. Correct typos in `changelog-notes.txt`. A named part of a bigger ability goes in `PART_OF`.
   Lines about many things at once are fine to leave.
3. `python3 -I scripts/ability_status.py --check`, `python3 -I scripts/wiki_articles.py --check` and
   `python3 -m unittest discover -s tests/website`.
4. Read each guide's `facts` line against the settings it names, and fix what moved.

## Rules that are easy to break

- "Confirmed working" is for a recorded in-game test. Never raise a status because the code reads right.
- Our own words. The tooltip text on the page is made on the VM and is never committed; do not paste it in a
  guide, a line or a test.
- Rows with `number: 0` in the archive are the 23 Dec 2026 backfill of early batch repairs. Their dates are the
  dates of our repair files, not of a single pull request, so their wording stays general.
- Page links use ids (`wiki.html#ability/<id>`). Do not renumber or reuse an id.
- History starts on 30 Oct 2026. Do not state how often something changed before that.
