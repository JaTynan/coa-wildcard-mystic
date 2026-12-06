## 2. The file format (`server-settings/server-settings.txt`)
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


As of 2026-11-24 (`ed97e40`): 669 lines, of which 282 are not comments or blank: 279 settings plus 3 special lines (`realm`,
two `realmlist`). Plain ASCII. This is the count rule other skills refer to.

```
# comment
<config file> | <setting> = <value>
```

| Rule | Detail | Source |
|---|---|---|
| One setting per line | Matched by `^\s*([^|#]+?)\s*\|\s*([^=\s]+)\s*=\s*(.*?)\s*$`. Everything after `=` is the value, written to the config file exactly as typed, quotes included. | Apply-ServerSettings.ps1:40 |
| Config file | A path relative to `Core\configs`, with a backslash for module files: `worldserver.conf`, `authserver.conf`, `modules\playerbots.conf`. | file header, line 3-4 |
| Comments | A line starting with `#`. **There are no end-of-line comments**: `x.conf \| A = 1 # note` sets the value to `1 # note`. | the regex above |
| Sections | A comment line of dashes and a title (`# ------- Experience`). Only for people; the kit ignores them. | file |
| `?` value | "Not recorded yet". Apply skips it; Save-Current fills it in. None left as of 2026-11-22. | file header line 5-6; kit line 213 |
| Setting names | Compared without regard to case when the kit looks for the line in a config file. | kit line 63-66 |
| Same setting twice | Both lines are applied in order, so the later one wins. None as of 2026-11-22 (catalogue 4f). | kit line 208-231 |

**The comment above a line is part of the change record.** The house pattern, seen on almost every line: what the
value does in player terms, the date and who asked ("21 Nov, James"), the previous value ("was 1,250"), which build
or patch it needs, and what the off value is ("0 = off", "1 = stock"). The risk rules in section 7 depend on the
comment stating a range, so write one.

### Which config file each line targets (counts as of 2026-11-22)

| Target | Lines | Holds |
|---|---|---|
| `worldserver.conf` | 146 | Core options, and most options our core patches add |
| `modules\mod_ollama_chat.conf` | 37 | AI chat for bots (prompts, pacing, model address) |
| `modules\mod_ahbot.conf` | 27 | Auction House bot stock, prices, item lists |
| `modules\playerbots.conf` | 26 | SQUID's bots: count, waking, world PvP, groups |
| `modules\coa.conf` | 12 | CoA core module: realm type, Mystic Enchant switches, vanity, remote clients |
| `modules\wildcard.conf` | 9 | Wildcard rolls, cards, scrolls |
| `modules\mod_dungeon_clear.conf` | 6 | Dungeon Clear and Smart Rest |
| `modules\mod-coa-challenges.conf`, `modules\dynamicxp.conf` | 2 each | Game mode of the realm; Dynamic XP off |
| `modules\mod_coa_playerbots.conf`, `modules\mod-coa-prestige.conf`, `authserver.conf` | 1 each | CoA's own bots off; prestige XP bonus; bind address |

The server loads `worldserver.conf` and every module config it knows into **one** table of options (upstream
`src/common/Configuration/Config.cpp`, `_configOptions`), so the file a line sits in does not change what the
server reads, as long as that file is one the installed program loads: the list of module config files is compiled
into the program (upstream `modules/CMakeLists.txt`), so the official server never opens `mod_ollama_chat.conf`,
which only our build includes. The file matters for two more reasons: the kit skips a line whose file does not exist on the VM
("no file: ... (skipped ...)"), and for `worldserver.conf` and `authserver.conf` the kit also writes the manager's
master copy `Settings\<file>.template`, because the manager rebuilds the live file from it (kit line 55-61).

### The three special lines (not config options)

| Line | What it does | Read by |
|---|---|---|
| `realm \| active = wildcard` | **Realm guard.** The whole list is for one realm. If the manager's `Settings\realm-profile.json` says another realm is active, the kit changes nothing and exits with an error. No file means realm `coa`. | kit line 192-201 |
| `realmlist \| address = wow.jtlab.cc` | The address other computers use. Written to the `realmlist` table of the auth database after every start, not to a config file. | `RestoreRealmAddress`, PatchNight.ps1:611 |
| `realmlist \| local = <home address>/<mask>` | Home-network address and mask (the LAN address in server-settings), so computers at home connect directly. | same function |

**Realm-specific values**: there is one list and it belongs to the Wildcard realm. The manager keeps each inactive
realm's config files in `Settings\realm-profiles\<realm>.json`; the kit never writes those. A patched server that
runs another realm therefore gets the **defaults in code** for our options, not this file (see the proposed
practice in section 8, step 1).
