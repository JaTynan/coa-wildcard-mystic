## 4. How a PR title reaches the website
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Verified by reading `launcher/Publish-WildcardSite.ps1` (lines 76-109) and `launcher/site/index.html`,
`changes.html`, `site.js` on 2026-11-22. Not run (no PowerShell there, no access to the live site).

1. Patch night calls the publish script after each start, once the site folder exists (`PatchNight.ps1`, function
   `PublishFriendsSite`). So the list refreshes at each patch night (daily, 4:00 am), at `Start-Server.cmd`, or when someone runs
   `Publish-WildcardSite.cmd` by hand. **Not at the moment of merging.**
2. The script asks GitHub for the 100 most recently updated closed pull requests **whose base is `main`**, keeps the
   merged ones from the last 7 days (today counts as day 1; the server PC's local time), and writes `changelog.json`.
3. For each PR the line shown is the **title**, unless the description has a line that **starts with**
   `Changelog:`. Then:
   - `Changelog: <text>` shows `<text>` instead of the title.
   - `Changelog: skip` leaves the PR out of the public list.
   - Only the first such line counts. It must start at the beginning of a line. Upper or lower case both work
     (PowerShell's `-match` ignores case).
4. The home page shows **only the newest day, first five lines**, then "and N more". The Changes page shows all seven
   days. PR numbers are in the file but not shown.
5. If GitHub cannot be reached, the previous `changelog.json` is kept.

What to do with that. **Proposed practice (not yet adopted by James).** Purpose: the website list is read by
players and is built from PR titles. Incident: titles written for developers (for example #210 and #230) mean
nothing to a player. The mechanism above (items 1 to 5) is fact; when to use the `Changelog:` line is this proposal:

- Player-visible change: make the title the changelog line. No `Changelog:` line needed.
- Title must stay technical: add `Changelog: <one plain sentence for players>`.
- Nothing a player would notice (build fixes, docs, agent files, skills, measuring-only changes, refactors): add
  `Changelog: skip`.
- **Anything you would not want read out to the players** (a security fix before it is live, an exploit, a named
  player's problem): `Changelog: skip`, and keep the title bland too, because the title is still public on GitHub.
- A PR merged into another branch (not `main`) never appears. Its content appears under whichever PR later brings it
  to `main`, so that PR's title must cover it.

Known gap (an inference from the code, not something observed live): the Changes page says its list is what "went
live in the last week", but the list is of **merged** PRs. A change under `patches/` is live only once a build that
contains it is installed: the evening build (since PR #241) and then the next 3:30 am patch night, so normally the
morning after the merge, later if the build started late or failed. The gap is now about a day, not up to a week, so
a note such as "(arrives with the weekly update)" is no longer needed.

Whether any PR has used a `Changelog:` line so far is UNVERIFIED (PR descriptions could not be read on 2026-11-22).
Check: `gh api "repos/JaTynan/coa-wildcard-mystic/pulls?state=closed&per_page=100" --jq '.[] | select(.body // "" | test("(?m)^Changelog:")) | "\(.number) \(.title)"'`.
