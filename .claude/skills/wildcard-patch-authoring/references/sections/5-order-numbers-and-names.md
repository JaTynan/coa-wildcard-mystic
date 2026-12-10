## 5. Order, numbers and names
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- Name: `NN-lower-case-words.ps1`, two digits. Order is `Sort-Object Name`.
- As practised: 10 mod-ollama-chat, 20 bots, 30 Wildcard rewards, 40 battlegrounds, then 45 to 96 in the order the
  scripts were written. No number is used twice on `main`. CHANGES.md lists them in no particular order.
- **Take the next free name at the top and never renumber** (PRACTICE: no script on `main` has ever been
  renamed). 10 to 99 are all used. After 99 come `A0-` to `A9-`, then `B0-` and so on (James, 10 Dec 2026,
  `docs/agents/decisions.md`): a capital letter sorts after the digits in both `Sort-Object Name` and the
  pre-flight (tested with pwsh 7.4.6). A three-digit name does not work: `100-new.ps1` sorts straight after
  `10-...ps1`. The first is `A0-raid-wide-buffs.ps1`.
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
