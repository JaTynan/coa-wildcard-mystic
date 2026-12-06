## B4. One change at a time, baseline first, reversible first
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Proposed practice (not yet adopted by James).** *Purpose:* be able to say which change did what.
*Incidents:* 61a5be9 changed the MySQL buffer pool, redo log, flush rate and map threads in one commit while
the VM also went from 8 to 10 cores; ff00757 changed view distance and bot count together. Neither effect can
now be separated.

1. Take a baseline with the same instrument, same time of day and player count where possible, long enough to
   contain the thing you are chasing (for a once-a-minute spike, at least an hour).
2. Change one thing.
3. Order of preference, cheapest and most reversible first: read-only measurement; a setting in
   `server-settings.txt` (undo at the next restart: I3 = 1 in the matrix); SQL that `000-reset.sql` or a
   deleted file removes; an addon; a C++ patch (undo is revert and rebuild, about 3½ hours: I3 = 2).
4. If a C++ change is unavoidable, give it a setting (doctrine) so the experiment after the build is a toggle.
