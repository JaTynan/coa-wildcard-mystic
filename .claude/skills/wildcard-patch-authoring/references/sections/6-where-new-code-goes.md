## 6. Where new code goes
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| You are adding | Put it | Real example |
|---|---|---|
| A script class (PlayerScript, AuraScript ...) for core behaviour | in front of `void AddSC_AscensionAdventurerCache()` in `core/src/server/coa/AscensionAdventurerCache.cpp`, registered after `    new world_pvp_kill_xp();` | 93, 55 |
| Per-player state (a timer, a counter) | public members after `explicit Player(WorldSession* session);` in `Player.h`, named `Wcme...`, with an initial value | 90: `uint32 WcmeDcAutoTimer = 0;` |
| A helper used by one `.cpp` | `static` functions in front of the first function that uses them | 85: `WcmeSpentSystemMail` |
| A header of your own | a new file written whole, next to the files that include it, in a folder already compiled | 45 `WeekendBonus.h`, 96 `WildcardBotCommand.h`, 10 `mod-ollama-chat_quiet.h` |
| A Mystic Enchant's own C++ | `src/server/coa/WcmeEnchantScripts.cpp`, which exists only as `patches/mystic-enchants-scripts.patch` | section 11 |

Write a new header like this (script 96): `Set-Content "$dir/Name.h" $header.Replace("`r`n", "`n") -NoNewline`.
No script adds a `.cpp` file. Names: `Wcme...` or `wcme_...` for our classes, members and functions, a
`// Wildcard:` comment on inserted lines, and `(patch NN)` where another script will want to find you.

**Settings.** Read with `sConfigMgr->GetOption<T>("Group.Name", default)`. Give every new behaviour a setting
where practical (CHANGES.md, "How changes are made"), with a default that keeps the stock behaviour unless James
asked otherwise. Each call builds a name, looks the option up and parses text (core
`src/common/Configuration/Config.cpp:554`), so on a path that runs every tick or every packet, gate it behind a
timer first (script 90 reads its setting once every 2 seconds per player) or read it once. Names, defaults, which
config file, and the checklist for adding one: **wildcard-settings-and-flags**.
