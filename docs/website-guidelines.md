# Website guidelines (wildcard.jtlab.cc and join.jtlab.cc)

Read this before changing anything under `launcher/site/` or the page in `signup/WildcardSignup.py`. These rules are
James's decisions from the 4 Dec 2026 redesign (PRs 417 to 421) plus what went wrong that day. Change them only
when James agrees, and update this file in the same pull request.

## Theme: Dusk, one job per colour

Every colour comes from the names in `:root` in `style.css`. Don't put hex values in pages.

| Name | Job | Use it for | Don't use it for |
| --- | --- | --- | --- |
| `--text`, `--bright` | Reading | Body text, headings, change subjects | |
| `--muted` | Secondary text | Notes, captions, inactive links | Anything a player must read to act |
| `--accent` (lavender) | Things you click | Links, buttons, the current page, `summary`, focus on inputs | Headings, numbers, labels, plain text |
| `--gold` | Small headings and labels | Eyebrows, day headings, names, step numbers, the top rank | Long text |
| `--blue` | Numbers and values | Stats, settings values, counts, numbers in change notes | Links (they would look clickable) |
| `--sunset` | New | "New" headings and tags | Errors |
| `--good`, `--bad` | Good and bad | Online and offline, confirmed, known issues | Decoration |

- Text should be neutral off-white. Lavender text everywhere was too much (James, 4 Dec), so colour marks a role and
  never fills a whole paragraph.
- Use at most three colours in one card. If a fourth seems needed, one of the roles above is being misused.
- Contrast is at least 4.5:1 for text on `--panel` and `--bg` (aim for 6:1), and 3:1 for borders and icons that carry
  meaning. Check a new colour with any contrast checker before adding it to `:root`.
- Keep the dark-only declarations: `color-scheme: dark` in `:root`, and `<meta name="color-scheme" content="dark">` plus
  `<meta name="darkreader-lock">` in every page's `<head>`. Without them, Brave's Night mode and Chromium's auto dark
  repaint the site on some loads.

## Layout

- Content width is one number, 1,120 px, for `main`, the header and the footer.
- Spacing uses `--space-1` to `--space-7` (4, 8, 12, 16, 24, 32, 48 px), and corners use `--radius` and
  `--radius-sm`. No one-off pixel values.
- A page's own `<style>` holds only rules for things that exist on that page alone. Anything two pages share goes in
  `style.css`.
- The navigation has five entries (James, 23 Dec 2026): Home, How to play, and three menus grouped by what a page is
  for: Server info, Wiki and Tools. A new page goes into one of the menus (`NAV` in `site.js`), never as a new
  top-level link.
- Phones: check the page at 375 px wide. Nothing should scroll sideways, and grids drop to one column (reuse the existing
  `@media` breakpoints, mostly 900, 860, 720, 620 and 520 px).

## Behaviour and accessibility

- The header is built by `Wildcard.header()` from an inline script right after `<body>`. Every new page needs that
  line, and `site.js` belongs in `<head>`. Building it later makes the page jump on every load.
- Nothing may move after the page first draws. Give anything filled in later (status pill, counts, tables) its space
  up front, with a minimum width or height or a "Loading..." line of the same size.
- Tap targets are at least 44 px high for buttons and 36 px for links in lists. Keep `:focus-visible` rings (gold
  outline). Never remove an outline without replacing it.
- Animation: small transitions only, and nothing that runs on its own. Everything respects `prefers-reduced-motion`
  (the rule in `style.css` covers transitions; check any new animation against it).
- Text goes in with `textContent` or `el()`, never `innerHTML` with data. Tooltips and changelog text come from
  generated files.
- Every page works without the generated JSON: show "not available right now", never a blank card.

## Caching and publishing

- Publish (`launcher/Publish-WildcardSite.ps1`) stamps `site.js` and `style.css` with `?v=<hash>`. Pages link them as
  plain `site.js` and `style.css`, and Publish adds the rest. Don't add version numbers by hand.
- Pages and JSON go out with `Cache-Control: no-cache` (Publish writes it into `web.config`). `/client/`, `site.js` and
  `style.css` keep their own caching. If a new kind of file needs different caching, change it there, not in the page.
- After a site change, check it the next morning in a fresh browser: `curl -I https://wildcard.jtlab.cc/<page>`
  shows `Cache-Control: no-cache`, and nothing jumps on load.

## Changelog (What's new and the Changes page)

James's decision (10 Dec 2026): patch notes follow the structure of a large live game's hotfix notes: dot points,
grouped by area, a short plain description of each change.

- Each PR body carries one `Changelog:` line per player-visible change, as
  `<type>: [<class or area>] <subject> | <what changed>`. The templates and areas are at the top of
  `launcher/Changelog.ps1`; the types are `new`, `balance`, `fix`, `server`, `site`, `known` and `internal`
  (`internal` is only counted). `Changelog: skip` leaves the PR out. A batch PR lists every changed entry, never one
  "25 more talents" summary. A merged PR's lines are corrected or backfilled in `launcher/changelog-notes.txt`.
- Every entry reads `<name>: <what changed>` under exactly one area heading. The script maps off-template type
  words (`feature`, `change`, `settings`, ...) to the seven types, drops a type word it does not know when a `[tag]`
  follows it, and files an unknown `[tag]` by its words, so no prefix or bracket text reaches the page. A `[With the
  next server build]` tag may sit after the class tag or at the end of the line. `[Pets]` files under Abilities and
  talents, `[Crafting]` under Items and cards, `[Battlegrounds]` under Dungeons and raids, and `[Tools]` is
  internal. Settings and patch-night PRs without a `Changelog:` line count as internal.
- The Changes page shows each day by area in a fixed order, abilities and talents under their class (the ability
  ledger's class; General for Wildcard's own), sorted by name, with a jump list of areas and counts. A list with
  more than 25 changes shows its first 25, then a button for the rest (James, 10 Dec). The home page's
  What's new shows one line per area: short areas in full, long ones as a count and the first names.
- Write for players: name the ability or system first, then what it does now, in plain words ("now scales with
  spell power", not coefficients). No PR numbers, file names, ids or code. A change that waits for a build carries
  the tag `[With the next server build]`. The page does not show that tag: it lists the change on the day the build
  reaches players, the patch night after the first build of the installed core that contains it, or the expected
  night while it is still waiting (James, 18 Dec 2026). "... and client patch" shows as "Needs the client patch
  update"; any other condition tag is shown in italics.
- A balance change gives the before and after (`<before> -> <after>`), so the page can show the new value highlighted
  with an arrow and the old one muted; the optional fourth part is a developers' note. Numbers in any entry are drawn
  in `--blue`.
- Area heading colours: New `--sunset`, Known issues `--bad`, Server and Website `--muted`, the rest `--gold`.

## The wiki

James's decision (23 Dec 2026): the Build Planner is where players search and pick; the wiki is where they read. It
replaced the Abilities and talents, Mystic Enchants, Racials and Tameable pets pages, whose old links still work.

- Every ability, talent, Mystic Enchant, race, pet family and guide has its own page and link
  (`wiki.html#ability/<id>-<name>`). Ids come from the game data, so a link survives a rename.
- An ability, talent, enchant, race or guide page always shows its dated change history, and how often it changed. The
  history is the Changelog lines of merged pull requests, matched by name, so a line must name its ability exactly.
- Every ability, talent and enchant shows its status (the four the enchants use, and "Needs a test" where our checks could not tell); `docs/wiki/mystic-enchants.md` tells players what
  they mean. "Confirmed working" needs an in-game test.
- Guides are written in `docs/wiki/` in our own words (rules in its README). A change to how a system works updates
  its guide in the same pull request.
- How to do all of this: the `wildcard-wiki-and-changelog` skill.

## Example build guides (Build Planner page)

James's decision (10 Dec 2026): the example builds on the website are guidelines, not full builds, so players have room
to experiment and own the build. The bots' builds stay separate and prescriptive (`scripts/bot_builds.py`).

- Every guide has the same parts, in this order: a one-line description of how it plays, stats in priority order,
  up to 4 starting abilities (only ones that can start), key talents, at most 3 "How it plays" tips, "Worth
  exploring" picks, one open "Try" question, and "Heads up" for known problems. No full rotations or full card lists.
- "Load this build" fills the starting slots, the core picks and key talents. Worth exploring picks and enchants
  go on the planning list.
- Never recommend a pick our records mark broken without saying so. The generator adds a heads-up line for every
  broken or partly working pick from the ability ledger and enchant statuses.
- Guides are written by name in `docs/build-guides/<build>.md` (layout in `scripts/build_guides.py`) and follow
  our server's data where videos or forum guides disagree. Run `python3 -I scripts/build_guides.py --tooltips
  <site>/wildcard-tooltips.json` after changing a guide, the ledger or enchant statuses, and commit
  `launcher/site/build-guides.json` with it. `--check` checks without writing.
