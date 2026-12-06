## 7. Pre-merge checklist
<!-- checked: 2026-12-03 a79a567 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Run through this for every PR. Items marked (P) come from section 9 and are proposals, not rules.

**Every change**
- [ ] One change, one branch, one PR. Not a branch named or based on `for-083`.
- [ ] `change_facts.py facts` run; every hard-stop hint looked at; stops 2 and 8 considered by reading the change.
      (`change_facts.py` is a classification helper, not a check.)
- [ ] The pre-merge check set run for the layers touched: `wildcard-validation-and-qa`, "The pre-merge check set"
      (one authority script per kind of check).
- [ ] Analyst block in the PR description, with an Evidence line for each score that is not 1.
- [ ] The diff contains no secret, token, invite code, client file, verbatim tooltip text or third-party addon code.
- [ ] You know when it goes live (`wildcard-run-and-operate`, go-live table) and have said so in the PR.
- [ ] (P) A rollback line for MEDIUM and above.

**Settings**
- [ ] The setting already exists in `server-settings.txt`, or the PR adds it with a comment (reason, date, and which build it needs).
- [ ] Standard change only if the comment states a range and the value is inside it. Otherwise score it.

**SQL (`sql/enchants/`)**
- [ ] Safe to run again after `000-reset.sql`: rows the repo adds are marked `WCME:` or listed in `wcme_owned`.
- [ ] No statement touches the characters or auth databases (hard stop 7).
- [ ] `enchants/tracker.csv` updated where the fix is an enchant. Method: `ascension-restoration`.

**Patches (`patches/`)**
- [ ] Each anchor matches exactly once in the pinned sources; pre-flight run against them. How: `wildcard-patch-authoring`.
- [ ] `CHANGES.md` row added; any setting the code reads is in `server-settings.txt`.
- [ ] Bots, Wildcard Heroes (class 10), null pointers and hot paths considered (`docs/agents/context/patches.md`).
- [ ] `patch-reviewer` verdict obtained (DOCTRINE: any PR changing `patches/`).
- [ ] James knows the evening build will pick the patch up and the 3:30 am run will install it. A by-hand rebuild is his call, or a session he has told to (`wildcard-build-and-env`: a finished build is a release the next patch night will install).

**Hard-stop areas (`patch-night/`, `.github/`, `vm/`, `signup/`, `.claude/`, `docs/agents/`)**
- [ ] Marked HIGH with the stop number. Security-adjacent: Opus review, not Fable.
- [ ] James has been told plainly what could go wrong at 4 am.
