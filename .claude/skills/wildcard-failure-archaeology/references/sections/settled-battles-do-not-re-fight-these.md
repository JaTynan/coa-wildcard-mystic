## Settled battles: do not re-fight these

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each line is a thing that looks like a good idea and has a recorded outcome. Read the entry before going there
again. "Settled" means history has an answer, not that the answer can never change: bring new evidence.

| Idea | Outcome on record | Entry |
|---|---|---|
| Merge `main` and `for-083` (or any branch built for another core) | Wiped the old-core patches; undone. README forbids it | B-04 |
| Turn zone waking off and rely on the 300 yard radius | Bots near players stood still for 20 minutes or more | F-07 |
| Raise the bot count above 1,250 | 1,500 gave 300 ms peaks on this host | F-02 |
| Edit `mysql\my.ini` | The manager rewrites it at every start; use `SET PERSIST` in `090-mysql-tuning.sql` | F-05 |
| Write a setting only to the live `worldserver.conf` | The manager regenerates it from a template | P-01 |
| Start the server with the manager's Start button | Bots go off on Wildcard | P-02 |
| Erase or select bots by character name | Two-word names and carriage returns; use the character number | P-06 |
| Trust the world server's revision for "which release is installed" | A manager update can keep our patched one; trust the auth server | P-07 |
| Link any twin that has a proc aura | Some twins never fire | E-02 |
| Teach a same-named spell in place of a broken one, by name alone | 24 turned out to be effect pieces | E-06 |
| Move Arcane Charge's damage to an area around the Charge target | Broke the whole helper, mana part included | E-07 |
| Add a `spell_proc` row at 100% for an enchant the core runs | Makes the core's rule fire every time | E-13 |
| Script an enchant from its tooltip without searching the core first | Effects doubled for dozens of enchants; two days of review | E-13 |
| Watch a talent in an aura link | The bonus becomes permanent | E-13 |
| Copy Area 52 spell rows into the client patch unchanged | Character creation crashed | C-01 |
| Publish the client folder as it stands | Shipped the host's `realmlist.wtf` and IIS's `web.config` | C-03 |
| Hook an item's `OnUse` without checking how it opens | Loot-container items never call it | G-02 |
| Take the build's sources from the release list and stop there | The official build also patches modules and passes its own CMake flags | B-13, B-14 |
| Check a patch script locally with a "tidied" copy of its output | The real output failed the build | B-16 |
| Read config files with `Get-Content` and no encoding (PowerShell 5.1) | A 240 KB file became 22 MB | P-14 |
| Push one more commit to a branch after its PR merged | Four changes are missing from `main` today | U-03 to U-06 |

Not settled, though they may look it:

| Idea | Why it is still open |
|---|---|
| View distance 75 yards | written on a branch, never merged, never measured (F-06) |
| View distance 150 or 125 yards | 150 was backed out before it went live; 125 never tried (F-08) |
| "The logging change fixed the spikes" | no after-measurement; 2 to 5 second ticks were reported the next day (F-10, F-11) |
| "750 bots is the right number" | the commit calls it temporary: "while we find the cause" (F-11) |
| Kill XP 15% lower; bots take no group XP | both written, neither merged, no reason recorded (U-01, U-02) |

---
