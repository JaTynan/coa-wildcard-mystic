## 6. CoA specifics and the module set
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Detail: [references/coa-modules-bots-client.md](../coa-modules-bots-client.md).

| In the build | What it is | State here |
|---|---|---|
| CoA core (`Corfirean/azerothcore-wotlk-coa`) | AzerothCore + `src/server/coa/` (Mystic Enchants, Wildcard, Hero class, Character Advancement, rulesets, Manastorm, scaling) + 38 bundled modules (prestige, challenges, custom races, Manastorm endless, auction bot...) | Base |
| `mod-coa-playerbots` | The CoA bots ("CoA Companions"), for the 21 CoA classes | Compiled in, off (`CoaBots.Enable = 0`) |
| `mod-coa-content-scaling` + `mod-coa-tbc-content`, `mod-coa-wotlk-content` | Run-time scaling of content to level cap and group size, with Outland and Northrend packs | Compiled in |
| SQUID's `mod-playerbots` | Player-like bots, including Wildcard Heroes | On, 750 random bots |
| `mod-dungeon-clear` | A tank bot leads a dungeon run (`dc` in party chat, `.dc`) | On |
| `mod-ollama-chat` | Bot chat through a local language model; pinned by our workflow, fitted by `10-mod-ollama-chat-fit.ps1` | Our addition |

Mystic Enchant code in the core: `AscensionMysticEnchant.cpp` (state, altar, applying auras),
`AscensionMysticEnchantRules.cpp/.h` (catalogue from `MysticEnchant.dbc`, caps, rolls),
`AscensionMysticEnchantProcs.cpp` (the `coa_mystic_enchant_*` tables), and `...Bonus.cpp`, `...Mechanics.cpp`,
`...Scripts.cpp` (hard-coded per-enchant behaviour: grep these before scripting an enchant, the core may already
do it).

Class IDs: 1 to 9 and 11 are the stock classes; **10 is Hero** (`CLASS_HERO`); 12 to 32 are the CoA classes
(Barbarian 12 ... Runemaster 32); `MAX_CLASSES` is 33. Test for a Wildcard Hero with
`AscensionWildcard::IsWildcardHero(player)` in core code and `IsWildcardHeroBot(bot)` in SQUID code.

What makes the realm Wildcard (`server-settings.txt:13-26`): `CoAChallenges.GameModes.Realm = WildCard`,
`CoA.GameModeMask = 64`, `CoA.ClassModel = "hero"`, `CoA.MapClass10ToWarrior = 0`,
`CoA.RealmType = "live seasonal"`. These are realm identity, not tuning.
