## 5. Order, numbers and names
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- Name: `NN-lower-case-words.ps1`, two digits. Order is `Sort-Object Name`.
- As practised: 10 mod-ollama-chat, 20 bots, 30 Wildcard rewards, 40 battlegrounds, then 45 to 96 in the order the
  scripts were written. No number is used twice on `main`. CHANGES.md lists them in no particular order.
- **Take the next free number at the top and never renumber** (PRACTICE: no script on `main` has ever been
  renamed; no document states it). As of 2026-11-22 that is **97**; only 97, 98
  and 99 are left. A three-digit name does not sort after 99: PowerShell puts `100-new.ps1` straight after
  `10-...ps1` and before `20-bots.ps1` (tested with pwsh 7.4.6). **Open: what follows 99 is a decision for
  James. Raise it; do not invent a scheme.** The gaps (11-19, 21-29, 31-39, 41-44) are free, but a script placed
  there runs before 45-96 and cannot build on them.
- Check other branches before you take a number. `origin/bot-group-xp` holds `57-bot-group-xp.ps1`, and `main`'s
  57 is `57-racial-ambush.ps1`:
  `for b in $(git branch -r | grep -v HEAD); do git ls-tree --name-only $b patches/; done | sort -u`
- **Dependencies are by position, and the scripts say so.** 21 scripts need `40-battlegrounds.ps1` (it adds the
  includes and the registration line they anchor on in `AscensionAdventurerCache.cpp`); 51 needs 48; 57 and 58
  need 54; 91 needs 45's `WeekendBonus.h`; 87 relies on 83's behaviour; 64 needs two `*.patch` files. When your
  script builds on another, write it in the header comment and in the error text, as they do:
  `"Core changed (or 40-battlegrounds.ps1 did not run): ..."`.
- **Adding to an existing script** is normal for a closely related change (20, 30 and 40 each hold several
  parts). A new, separate feature gets a new script.
- **Removing a change**: delete its part from the script (CHANGES.md, "Code patches"), then run the pre-flight:
  a later script may anchor on what you removed.
