## Traps that cost real time
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Short versions. The full stories are in wildcard-failure-archaeology.

**1. "It compiled for me" (21 Nov, e0cc2f5, #210).** A patch script inserted two `#include` lines from a text block
with no final line break. The last one ran into the file's next line, the compiler ignored that line with only a
warning, and a class was "undeclared" hours into the build. The local check had passed because it added the line
break itself. *Lesson: a local check must run the real script on the real source, not a tidied copy.*

**2. The build that passed and could not start (19 Nov, 01159e2, #187).** Build57 compiled, passed its only check
(`worldserver.exe --version`) and stopped while loading with "Duplicate blank sub-command": a new SQUID version and a
core module both registered the same commands. The official build quietly patches SQUID; ours had not. *Lesson: a green
build proves the program runs, not that the world loads. When a new upstream release arrives, read what the official
build repository changed, not only the core.*

**3. The config file that grew to 22 MB (found 22 Nov, ba59783, #229).** Each settings run read UTF-8 files as
Windows-1252 and wrote them back as UTF-8. Every non-English character multiplied. Nothing failed for 16 runs; then
one bot setting with a Cyrillic prefix stopped matching and `playerbots.conf` was 22 MB. *Lesson: a file that only
ever grows is a symptom. In Windows PowerShell 5.1, say the encoding on every read and write.*

**4. The 40-second character list (8 Nov, #82, #84, #86).** Guessing would have blamed the bots or the disk. A
temporary slow-query log (queries over 1 s) showed one delete scanning about 1.7 million rows at every login. One index
fixed it: 40 s to under 1 s. The log was then removed. *Lesson: add a temporary measurement, find the fact, remove the
measurement.*

**5. The update that kept our program (1 Nov, f83171d, 0736bae).** The manager updated to a new core but left the
world server alone because it saw it had been changed. Patch night read the old revision from it and thought nothing
had happened. *Lesson: the auth server is always the manager's own; its revision is the truth about what is installed.*

**6. The wrong realm's characters (19 Nov, d5412a9, #186).** A manager release changed its start script to write the
default databases every time. The manager app corrects that itself; patch night starts the server another way and
brought Wildcard up on the other realm's characters. *Lesson: anything that starts the server outside the manager
must check which databases the config points at. Patch night now logs them and refuses a mismatch.*

**7. Merged, but not there (21 Nov, d9aa1b0).** A branch set a new value in `server-settings.txt`, then merged `main`
to catch up. The merge kept `main`'s copy of the file and the new line vanished without a conflict. *Lesson: after
merging `main` into a branch, re-read the diff of the files you changed.* The same family: a C++ fix that is merged
but not in the installed build (experiment 3).

**8. Twice the bonus (17-18 Nov, #178).** Several restored enchants worked in testing and were later found to give
their bonus twice: the core already implemented them (a bonus table, a proc rule, or hard-coded) and our script added
the same thing. A review of every enchant we touch against the core found 56 overlaps on 18 Nov (`d8f9215`;
`enchants/core-overlap-review.csv` has 64 rows on 22 Nov, 4 still queued). *Lesson: before writing behaviour for an enchant, search the core for its spell id.*

**9. The optimisation that froze the bots (8 Nov, e608f61 then c02ba12).** Waking only bots within 300 yards of a
player, instead of the whole zone, was meant to save work. Bots near players then walked a few steps and stood still
for 20 minutes or more, "although the radius check reads correctly". Zone waking went back on the same day and the
cause is still not known. *Lesson: this is an OPEN question, not a free performance lever. Do not repeat it without a
new idea; see wildcard-lag-spike-campaign.*

**10. The rule that lives in the client (20 Nov, b4f61e9, #200).** The Wildcard window refused purchases with plenty of
runes owned. The server was right; the client counts only the currency tab, not bags. *Lesson: when the server's
numbers look right and the interface still refuses, the client has its own copy of the rule.*
