## 9. Client side
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Fact | Why it matters |
|---|---|
| The client reads `DBFilesClient\*.dbc` from MPQ archives in its `Data` folder; the server reads files in `DataDir/dbc/` plus `*_dbc` tables | Two copies of every table. A server-only spell has no name, icon or tooltip for the player |
| Spell list archives: `Data/area-52/patch-D.MPQ` (Area 52 only), `Data/patch-T.MPQ` (everywhere else, us included), `Data/patch-ZZW.MPQ` (ours; sorts after `patch-T` and wins) | 1,206 enchant spells existed only in the Area 52 list until our patch copied them over |
| The client checks cooldowns, the global cooldown, range and cost from **its own** data before sending a cast | A server-only change to those leaves the button greyed out: `52-racials.ps1` has a client twin in `client-patch/racials.py` |
| Copied enchant spells carry no class family or flags in the client copy | With them the character-creation screen crashed (fixed 7 Nov 2026) |
| Our own spells (IDs from 9990001) must exist in both `patch-ZZW.MPQ` and `spell_dbc` | `client-patch/custom_spells.py` writes both; `sql/enchants/150-custom-spells.sql` is generated |
| Addons declare `## Interface: 30300` (client 3.3.5); only that era's Lua API exists | Assume later-version functions are absent |
| The client hides the Mystic Enchant tab for Wildcard characters | The `WildcardEnchants` addon restores it; every player needs it (README.md) |
| `patch-ZZW.MPQ` is the client's own data | Built locally, never published in this public repository |
