## 8. Mandatory checklists
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Go through every list for every patch. Put the answers in the PR description; the reviewer checks the same
things in the same order (`.claude/agents/patch-reviewer.md`, step 4).

**A. Bots.** About 750 random bots are players as far as the core is concerned: every player hook you write runs
for them.

- [ ] Rewards, mail, whispers, chat lines, leaderboards, database rows: skipped for bots? The guard the patches
      use in core code is `!player->GetSession() || player->GetSession()->IsBot()` (core
      `WorldSession.h:1301`; scripts 40, 45, 46, 47, 48, 49, 51, 90).
- [ ] In mod-playerbots code: `GET_PLAYERBOT_AI(player)` (null for a real player), `IsRealPlayer(player)`
      (`PlayerbotAI.h:84`), `botAI->HasGameClientMaster()` (a bot a real player controls),
      `IsWildcardHeroBot(bot)` (`Ai/Class/Coa/CoaWildcard.h:34`), `IsSelfBot(player)`.
- [ ] Decided on purpose for each of: a real player, a player's own bots and alts, random bots? (Script 93 counts
      bots as group members on purpose and says so.)
- [ ] Runs 750 times? Anything in `OnPlayerUpdate` runs every tick for every bot. Count a timer first, return
      early, then do the work (90, 54, 73, 74).

**B. Wildcard Heroes are class 10.** `CLASS_HERO = 10`; the CoA classes are 12 to 32 (core
`src/server/shared/SharedDefines.h:158-180`).

- [ ] No table, switch or range over classes that has no row for 10. `IsAscensionClass(classId)` is true only for
      12-32, and `GetLegacyClassForCustomClass(CLASS_HERO)` answers `CLASS_DRUID`, so a formula that falls back
      on it treats a Hero as a Druid (`SharedDefines.h:189-206`).
- [ ] No `getClass() == CLASS_X` test that a Hero with that ability should pass. Real example: the core lets
      only `CLASS_GUARDIAN` hold a two-hander with a shield (the anchor of script 67), so a Hero needs the
      enchant's own check.
- [ ] Use `AscensionWildcard::IsWildcardHero(player)` (`AscensionWildcard.h:531`) when you mean "a Wildcard
      character".
- The context pack names "the shield and stance bug of 22 Nov" as the case behind this rule
  (`docs/agents/context/patches.md:25`). No commit, fix or description of it is in the repository as of
  2026-11-22. UNVERIFIED beyond that one line; ask James, or search later:
  `git log --all -i --grep='shield\|stance' --since=2026-11-22`.

**C. Null and lifetime.**

- [ ] Checked before use: `GetSession()`, `GetMap()` / `FindMap()`, `GetGroup()`, `GetPet()`, a spell's caster
      and target, `sObjectMgr->Get...Template(...)`. Script 93's first lines are the model.
- [ ] No pointer kept across a tick, a teleport or a logout. Keep the `ObjectGuid` and look it up again (script 30
      re-finds the item by GUID inside its delayed event).
- [ ] No `ASSERT` on something a bot or a client can cause (script 81 exists because one stopped the server).

**D. Database.**

- [ ] No query per tick, per hit or per packet. Load at login or start-up, keep in memory, write on change (47,
      49, 51).
- [ ] Synchronous `Query` only at start-up or login; writes with `Execute` (queued).
- [ ] Our own tables are named `wcme_...`; a table the core, the auction bot or the manager also writes is not
      ours to change. Deleting or rewriting character or account rows is hard stop 7.

**E. Client and server.** The client has its own copy of spell data, tooltips, cooldown rules and enchant lists.

- [ ] Does the client refuse or show something different? Script 52 (racials off the global cooldown) needed the
      same change in `client-patch/racials.py`. Hand-off: **wildcard-client-and-web**.
- [ ] New spell ids for icons or buffs come from `client-patch/custom_spells.py`, which also writes
      `sql/enchants/150-custom-spells.sql`.

**F. It must compile with MSVC on Windows**, and you cannot compile it here.

- [ ] No identifier that `<windows.h>` defines as a macro: `SYNCHRONIZE`, `DELETE`, `ERROR`, `IGNORE`,
      `OPTIONAL`, `IN`, `OUT`, `min`, `max` ... A constant named `SYNCHRONIZE` failed the build of 16 November
      (commit a4048e7; renamed `SYNCHRONIZE_SPELL`).
- [ ] Every inserted block ends where you think it ends. An include list without a final line break joined the
      next `#include` onto the same line; MSVC ignored it (warning C4067) and the build of 21 November failed
      on an undeclared name (commit e0cc2f5).
- [ ] Names fully qualified and headers included. `ChatCommandTable` lives in `Acore::ChatCommands` (build
      failure of 12 November, commit 0220a49). Add the `#include` for every type you use; a precompiled header may
      hide a missing one in one file and not in another.
- [ ] Nothing that lengthens the compiler's command line: do not add include folders or modules. The compiler's
      include list already passed Windows' limit once ("CreateProcess: The parameter is incorrect", 19 November;
      the workflow now forces response files, lines 255-259). Build settings: **wildcard-build-and-env**.
- [ ] Scripts saved with LF line endings, UTF-8.
