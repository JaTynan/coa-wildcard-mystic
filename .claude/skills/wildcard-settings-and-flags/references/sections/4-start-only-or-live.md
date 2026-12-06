## 4. Start-only or live?
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`.reload config` (a GM console command) makes the world server read the config **files** again (upstream
`World::LoadConfigSettings(true)` calls `sConfigMgr->Reload()`). Whether a new value then takes effect depends on
how the code reads it.

| How the code reads it | Effect of `.reload config` | Examples (verified in the patch named) |
|---|---|---|
| `GetOption` at the moment of use | New value used from the next use | `GroupXP.*` (93), `Wildcard.WorldforgedDropChance` (78), `Wildcard.QuestCache*Percent` (40), `WeekendBonus.*` (45), the `Racials.*` switches during play, `AiPlayerbot.Wildcard*` (20), `Wildcard.RestingManaRate` (77, read in `Player::UpdateManaRegen`) |
| Read in a config-load hook | New value used after the reload | `Wildcard.AbilityPool`, `Wildcard.FreeScrolls` (`OnAfterConfigLoad`, wildcard-ability-pool.patch:113-114) |
| Read once while spell data loads | **Restart needed** | The spell-data part of three racials: War Stomp castable while moving (`Racials.Plainsrunning`, 54:58), Arcane Torrent's 1 min cooldown (`Racials.ArcaneHunger`, 75:40), Cannibalize's channel (`Racials.GraveDefiance`, 72:320) |
| Stated start-only in the file's comment | Restart needed | `DungeonClear.Enable` |
| Thread counts and logging set-up | Assume restart needed (UNVERIFIED in upstream code; check `World.cpp` and `Log.cpp` if it matters) | `MapUpdate.Threads`, `*Database.WorkerThreads`, `Log.Async.Enable` |
| SQUID's own `AiPlayerbot.*` options | UNVERIFIED: SQUID copies them into its own structure; check `PlayerbotAIConfig` in `Zyth45/mod-playerbots` before promising a live change | `AiPlayerbot.MinRandomBots`, `BotActiveAlone` |

One comment in the file disagrees with the code: `Wildcard.RestingManaRate` says "Read at server start", but
77-resting-mana-regen.ps1:20 reads it inside the regeneration update. Trust the code.

The safe default, and the only path the pipeline uses: change the file on GitHub and let the next patch night apply
it. Applying by hand plus `.reload config` on the live server is James's call (GM and console commands are a hard
stop in docs/agents/context/change-risk.md).
