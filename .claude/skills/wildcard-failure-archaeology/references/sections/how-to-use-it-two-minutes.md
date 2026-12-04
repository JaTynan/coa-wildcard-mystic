## How to use it (two minutes)

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. Find the theme in the table below and open that one reference file. Do not read all seven.
2. Search the file for your keyword (a setting name, an enchant name, a branch, a build number).
3. Read the entry's **Status** first, then **Tried and rejected**, then **Lesson**.
4. Open the evidence yourself before relying on it:
   ```bash
   git show <hash>                          # the commit, message and change
   git show origin/<branch>:<path>          # a file on another branch (never check out)
   python3 -I .claude/skills/wildcard-failure-archaeology/scripts/chronicle_scan.py pr <hash>   # which PR merged it
   ```
5. If the entry is `open` or says "status unknown - ask James", say so in your answer. Do not present your own
   theory as the recorded cause.

| Theme | File | Read this when |
|---|---|---|
| Builds and core updates | `references/build-and-core-updates.md` | a build failed, a core release changed something, or you need the `for-083` story |
| Patch night, settings kit, bot rebuild | `references/patch-night-and-settings.md` | touching `PatchNight.ps1` or `Apply-ServerSettings.ps1`, or a start went wrong |
| Performance and bots | `references/performance-and-bots.md` | anything about lag, bot count, view distance, MySQL, map threads, logging |
| Enchants and spells | `references/enchants-and-spells.md` | writing or reviewing an enchant fix; an enchant fires twice, never, or always |
| Client patch, launchers, site | `references/client-launcher-site.md` | a client crash, a launcher or site failure |
| Other game code and bots | `references/game-code-and-bots.md` | items, battlegrounds, whispers, pets, the one recorded server stop |
| Unmerged, lost, reversed | `references/unmerged-and-abandoned.md` | a branch, a merged PR whose change is missing, or a value that was tuned back |
