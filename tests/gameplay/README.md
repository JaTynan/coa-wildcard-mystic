# Gameplay scenarios (automated in-game tests)

These files are tests for our own fixes, written for the gameplay test runner that is already built into the CoA
core (`src/server/coa/CoAGameplayTest.cpp`, off by default). The runner starts a real worldserver with no network
clients, creates throwaway characters, plays out each scenario's steps (learn a spell, equip an item, cast at a
target dummy, wait) and checks its assertions (an aura is on, a cooldown is this long, a spell hit this target).
It is the only way our fixes can become "verified" without someone testing them by hand.

Status, 28 Dec 2026: they have run on every scheduled patch night since 4 Dec with enough free disk, before the live
world starts (James chose this: no players are expected from 3:30 to 5:30 am). Nobody was told that some failed each
night: 4 of 27 on 27 Dec. All four were mistakes in the tests, not in the abilities, and are repaired. The same run
also checks every ability, talent and Mystic Enchant; see "Nightly ability checks" below.

## What is here

| Scenario | Checks | From |
|---|---|---|
| `wcme-rapid-killing-cooldown` | Rapid Killing rank 1 makes Rapid Fire's cooldown 210 sec | sql 148, PR #271 (live) |
| `wcme-temple-guardian-inner-fire` | Temple Guardian's block bonus comes and goes with Inner Fire | sql 148, PR #271 (live) |
| `wcme-twisted-mind-penalty` | Twisted Mind's healing penalty comes and goes with the form | sql 148, PR #271 (live) |
| `wcme-single-minded-fury-follow-up` | two one-handers keep the companion on; Mortal Strike is followed by its off-hand twin | PR #275 |
| `wcme-spider-bomb-factory` | the factory is built, a bomb leaves it and its explosion hits the target | PR #276 |
| `wcme-empowering-frostbolt-cast-time` | rank 3 makes Frostbolt 300 ms faster; Fireball unchanged | sql 151, PR #273 (live) |
| `wcme-rising-flames-fire-nova` | rank 2 adds 20% to Fire Nova damage; Lightning Bolt unchanged | sql 151, PR #273 (live) |
| `wcme-sinister-calling-gloomblade` | rank 3 makes the Gloomblade buff 3 sec longer; Slice and Dice unchanged | sql 151, PR #273 (live) |
| `wcme-improved-blood-presence-damage` | rank 5 adds 8 to Blood Presence's damage bonus; Frost Presence unchanged | sql 151, PR #273 (live) |
| `wcme-fiery-payback-low-health` | the below-35% half starts off at full health, switches on below 35% (Pyroblast 3.5 sec faster, 5 sec longer cooldown) and off again | sql 152, PR #274 |
| `wcme-fanaticism-execution-sentence` | Crusader Strike and Judgement of Light +20% against a target with your Execution Sentence; Exorcism and no debuff unchanged | sql 152, PR #274 |
| `wcme-authority-shield-of-righteousness` | Shield of Righteousness turns 3 Authority stacks on the target into 3 stacks of damage reduction | sql 149, PR #272 |
| `wcme-improved-blood-presence-heal-scope` | the capstone heal share is 5 in Blood Presence and held at 2 in Frost Presence | sql 152, PR #274 |
| `wcme-improved-kick-energy` | a Kick that interrupts a hostile mage's Frostbolt gives 40 energy | sql 152, PR #274 |
| `wcme-corrupted-bear-paw` | over 20 sec of bear melee, Corrupted Paw deals 20-30% of the melee damage | sql 147, PR #270 |
| `wcme-fierce-block-multiplier` | 800 Fierce Blows without and 800 with Righteous Fury: with it, about 0.74 times as many strikes land (bounds 0.61-0.85); a blocked one is absorbed whole and not counted | sql 153, PRs #275 and #279 |
| `wcme-shadow-bolt-cast-time-buffs-stock`, `-coa`, `-waste` | Backdraft (stock and CoA), Molten Core 1576331 and Backdraft with Gul'dan's Chosen make stock Shadow Bolt, CoA Shadow Bolt and Shadow Waste Bolt cast faster, calculated and real, for a Hero; a player saw them cast slower (7 Dec). One version per scenario so five real casts fit in a full mana bar | PR #468, split in #469 (reproduction, no fix yet) |
| `wcme-enchants-follow-stance` | Bitter Cold and Violent Combo, applied from their scrolls, are on in their stances only, each time the stance is entered, under Stealth and after logging in again; Glimmer of Light never goes off | patch K3 |
| `wcme-enchants-follow-gear` | Phalanx Strike is on only with a shield, Elemental Daggers only with a dagger, also after the item went off and on, a disarm and a new login; Divine Fury and Glimmer of Light never go off | patch K3 |
| `wcme-enchants-stay-off` | a shield and a dagger enchant replaced together with the enchant that taught the current form stay off | patch K3 |

The four `sql 151` rows measure the change itself: they read the value before learning the talent and check the difference
after, so they do not depend on the exact base numbers in our data. Each also checks one similar spell that must not
change.

The format is the core's scenario schema 1. Each file says in `contract` what it expects, from the tooltip and our
fix, independent of how the fix is written.

The seven fight tests (25 Nov 2026) set up a real situation: a hostile creature or player, a debuff placed by the
right caster, health dropped below a threshold. Each starts with `SETUP:` checks (the companion is linked, the cast
went through, enough strikes landed), so a broken fixture fails as a setup problem, not as a false verdict on the
fix. Only Fierce Block is statistical; its scenario file is written by `tools/fierce_block_scenario.py`. Not covered
yet: Explosive Charge's splash (needs a hunter with a ranged weapon and ammunition), Fiery Payback's disarm chance,
Beacon of Virtue, Holy Concentration, Pack Leader, Flare Strike and Bloodletting.

## Check the files without a server

The core's runner can validate a scenario's structure. From a core checkout at the pinned commit:

```sh
python3 apps/coa-gameplay-test/run.py validate /path/to/coa-wildcard-mystic/tests/gameplay/scenarios/<file>.json
```

Validation does not prove a scenario will pass, or that it
tests the right thing: only a run does.

## What a run needs

From the core's own guide (`apps/coa-gameplay-test/README.md`, `docs/coa/verification.md`):

- a worldserver built with our patches (every release build is one), its config, and the client data folder;
- a MySQL 8 server with `mysql` and `mysqldump`; the runner copies the world database for each run, so the copy
  must be the Wildcard world database with our SQL applied (patch night already applies it);
- Python 3.11 or later, and the runner scripts from a core checkout at the release's pinned commit;
- memory: the core measured up to about 5 GB per test worldserver.

The VM has the first two. The world copy and the test server's memory are why a run should not overlap with play.

## Where and when they run

Decided by James on 25 Nov 2026: inside the scheduled patch night, after the new build and tonight's SQL are in
place and before the live world starts (PR #278, `patch-night/Run-GameplayTests.ps1`). The results go to
`patch-night.log` and `gameplay-tests\latest.txt` on the VM. A by-hand run of the same script works too, while the
live world is stopped.

## Nightly ability checks

`nightly/` tests every ability, talent and Mystic Enchant a Hero can get, about 7,700 pieces, in the same test world
server. Nothing is listed by hand: `ability_plan.py` reads the server's own DBC files and `spell_dbc` table each
night, so a new piece is tested the night it goes live.

Which pieces run on a night (James, 28 Dec 2026: only what we patch or plan to patch, and everything once a week).
`ability_scope.py` picks:

- what our changes name: a spell id in a line of `sql/`, `patches/` or `client-patch/` that is new or gone since the
  piece's own last test. An id counts for every piece whose test it can reach: the piece itself in any rank, the
  abilities it works on, what those trigger, and the spells their texts take numbers from. For a changed line without
  a spell id, the ids in the five lines before and after it count;
- pieces whose spell data on the server changed, whoever changed it;
- what the C++ patches of the last 14 days name, once more on the night a new server build is installed;
- what our open pull requests are about to change, once, so that there is a fresh reading from before;
- new pieces, broken ones, and ones that moved without time for a second look;
- everything, seven days after the last such round began, when a new core release is installed, or when a `Wildcard.`
  setting that can matter in a fight changes in `server-settings/server-settings.txt`. What does not fit in
  one night follows on the next.

What this can miss until the weekly round: a changed number deep inside a C++ function with no spell id near it, and
side effects on pieces that no changed line names.

What each piece gets:

- An ability is read on a level 60 hero in fitting gear (cost, cast time, duration, cooldown, effect sizes, and its
  damage, healing and critical chance with flat spell and attack power), then cast twice in a short fight: whether it
  can be cast, what it does to health, which auras, creatures and further spells follow.
- A talent or enchant is read the same way through up to three abilities it names or works on, before and after the
  hero gains it, together with the hero's own stats. The difference is what the piece adds. Then the first of those
  abilities is cast.

`ability_report.py` compares the readings with the piece's own earlier tests. A piece that moved is tested three more times the same
night, and only what those agree on is reported. Readings that vary by themselves (dice, procs, damage in the fight)
are judged only after three tests of the piece, and then against the range seen so far. The report has:

- **Stopped working**: it can't be cast or learned, adds nothing, or is gone from the data. It stays on the report until
  it works again; after 14 nights the new state counts as meant. A piece that is gone from the data is named once.
- **Changed, and we did not change it**: none of its spell ids is in a line of `sql/`, `patches/` or `client-patch/`
  that is new or gone since the piece's last test.
- A count of the pieces that changed because of our own updates. Details are in `report.md` on the server.

A quiet report means that nothing moved. It does not mean that a piece is balanced or matches its tooltip: a fault that
was there on the first night is part of the baseline. Pieces that need a pet, a special target or another buff are read
but not cast. Heroes fight one monster; other players, groups and dungeons are not covered.

Where it goes: `gameplay-tests\abilities` on the VM (`report.md`, and the history), lines in `patch-night.log`, and the
GitHub issue "Nightly ability checks", whose text is always the last night's report. A comment is added only when
there is something to look at: a piece broke or changed without us, a fight test newly fails or did not finish, pieces moved and there was
no time to test them again, or the run was skipped or gave few results. It uses the in-game bug reports' token
(`signup-settings.json`); without one, nothing is posted.

If the window is too short, as many run as fit at the last measured pace: first what a change calls for, then the
longest untested. The notes on what changed when are in `scope.json`, next to the history.
`Run-GameplayTests.ps1 -NoAbilityChecks` leaves them out and `-NoPost` keeps the report on the server.

Tests of the comparison itself: `python3 -B -m unittest discover -s tests/gameplay/nightly`.
