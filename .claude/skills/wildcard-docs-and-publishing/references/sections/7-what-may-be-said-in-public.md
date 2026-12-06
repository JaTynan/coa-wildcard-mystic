## 7. What may be said in public
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**What this project is** (README, first paragraph): a personal build of the world server the CF-Server-Manager
installs, with changes on top, for James and a few friends. "Shared as-is. Not supported, use at your own risk, and
keep backups." Keep that sentence, or its meaning, on anything public that describes the project.

**What it is not:** not an official Conquest of Azeroth, Ascension, SQUID or AzerothCore release; not endorsed by
them; not a supported product; not a place to get the game client (the repository does not hold it).

**Claims need proof first.** Use the weakest word the evidence supports.

| Word | Means | Proof needed |
|---|---|---|
| "should work" | The audit classes it as built from standard effects | `audit` / `status` column in `enchants/tracker.csv` |
| "restored" / "fixed" | A fix is merged and applied on the server | tracker `fix file`; for patch changes also the build number (history CSV, "first build with the change") |
| "tested" | Someone tried it in game and wrote down what happened, with a date | tracker `tested` column or checklist `result`. A recorded result can be a failure: read it |
| "verified" | Tested and passed | tracker status `verified` |

Do not write "N enchants restored" without counting from the tracker on the day, and never let "restored" stand in for
"tested". On 2026-11-22 the tracker held 6,440 rows; 27 had status `verified`; 49 had anything in `tested`; 35 of 561
checklist rows had a result; the legendary history listed 180 copies as "changed, awaiting in-game test" and 5 as
tested. Recount before quoting (section 10).

The same goes for speed: quote a row of `docs/performance.md` or a commit that states its numbers and conditions, with
the date. Do not say "lag fixed". Lag spikes were still an open problem on 2026-11-22
(`server-settings.txt` line 506).

**Anything shared must be reproducible.** Every release zip carries `BUILD-INFO.txt`, repeated as the release notes:
the manager release, the exact commit of each upstream part, the checksums of the official module patches, this
repository's commit and the build time. When you tell someone outside "this fixes X", give the release tag
(`wcme-server-<release>-build<N>`) and the patch file name, so they can see exactly what was built.

**Sensitive points, stated neutrally (this is not legal advice; legal questions go to James):**

- This is a private server for a game mode whose original home, Ascension, is gone; intended behaviour is rebuilt
  from what remains. Say that plainly; do not argue about whether it is allowed.
- Client files are never put in the repository, and nor is the link to them. Since PR #242 (23 Nov 2026) the
  first-install archive link lives in `launcher-local.json` on the VM, not in `launcher/launcher-settings.json`.
  The old link is still in git history: leave the history alone (James) and never paste either link into a file,
  PR or issue. `launcher/README.md` says the site is not behind a login; that is James's decision.
- The repository has **no licence file of its own** (as of 2026-11-22). Do not tell anyone they may reuse it under
  some licence, and do not add one yourself. Upstream licence files on that date: the CoA core and SQUID's playerbots
  carry GPL v2 text (SQUID also ships an AGPL-3 file); CF-Server-Manager and mod-dungeon-clear carry AGPL-3.0.
- Do not use another project's name to suggest they back this one.
