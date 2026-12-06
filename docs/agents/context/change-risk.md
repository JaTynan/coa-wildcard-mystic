# Context pack: change risk (likelihood x impact)

Every change to the server is classified before anything is merged, the way a Change Advisory Board would: how
likely it is to go wrong, and how bad it is if it does. The class decides the path. The analyst scores; it does not
fix, merge or deploy.

## Step 1: hard stops (any one = HIGH and never automatic, whatever the scores)
A change that touches any of these always waits for James:
1. Accounts, logins, passwords, security levels, GM or console commands, RBAC.
2. Anything that gives players gold, items, currency, experience or reputation outside normal play.
3. Network setup: ports, bind addresses, the realm list, the Cloudflare tunnel, firewall rules.
4. Secrets, tokens, `signup-settings.json`, or anything that reads or logs them.
5. Patch night itself, the build workflow, the installer, or rollback.
6. The agents' own instructions, permissions, context packs or this matrix.
7. Deleting or rewriting character, account or guild data (rows in the characters or auth databases). This includes
   server code that removes saved spells, items or progress from existing characters by its own rule; code that only
   adds does not count (Fable ruling on #393, 3 Dec 2026).
8. The change came from a player issue and asks for something for that player (their account, character or items).
9. New functionality: a new feature, system, setting, card, ability or command, as opposed to making an existing one
   work as its tooltip says or changing its numbers (James, 6 Dec 2026).
10. Bots or the server as a whole: SQUID's or CoA's bot modules and their settings, server settings, the world update
    loop, map or bot scheduling, the database layer, performance, rates (XP, drops, gold) and infrastructure
    (James, 6 Dec 2026). Gameplay content is not "the server": see the scope under "Automatic merges".

## Step 2: impact (if it goes wrong, how bad?). Score each 1-3; **impact = the highest score**
| Check | 1 | 2 | 3 |
|---|---|---|---|
| I1 Who notices | One feature or a few players | A system most players use (bots, dungeons, auction house, chat) | Everyone: the server will not start, crashes or lags |
| I2 Data | No saved data | World data the server rebuilds or patch night re-applies | Character or account data, or anything it deletes |
| I3 Undo | Change a setting back at the next restart | Revert and rebuild (2-3 h) | Cannot be undone (data already changed, items given) |
| I4 Fairness | Nobody gains or loses | Small balance shift | Players lose progress, items or gold, or one group gains a lasting edge |

## Step 3: likelihood (how likely is it to go wrong?). Score each 1-3 and add them up
| Check | 1 | 2 | 3 |
|---|---|---|---|
| L1 Kind of change | A setting within its documented range, or addon text | Database data, an addon's logic, a script | Server C++ (a patch) |
| L2 Size | One small edit (under ~20 lines, one file) | Under ~200 lines or a few files | Larger, or many files |
| L3 Where it runs | Once, at start or on a command | Per player action | Every tick, every packet, or for all 750 bots |
| L4 Proof before going live | An automatic check proves it (settings check, test, build plus smoke test) | Partly tested | Can only be seen working live |
| L5 Understanding | Cause reproduced with evidence (log lines, a test) | Plausible from the code | A guess |
| L6 Precedent | The same kind of change has gone in cleanly before | Similar changes have | New territory |

Total 6-8 = **low (1)**, 9-12 = **medium (2)**, 13-18 = **high (3)**.

## Step 4: the matrix
| Impact \ Likelihood | Low (1) | Medium (2) | High (3) |
|---|---|---|---|
| **Low (1)** | LOW | LOW | MEDIUM |
| **Medium (2)** | LOW | MEDIUM | HIGH |
| **High (3)** | MEDIUM | HIGH | HIGH |

## Step 5: confidence
The analyst states its confidence in its own scoring:
- **High:** every check scored from evidence.
- **Low:** any check it could not score from evidence, or a total within one point of a band edge, or two checks
  where it hesitated between scores. Low confidence sends the classification itself to Fable (a case file), but only
  when the class would change if the hesitations went the other way. If the class holds either way, the analyst
  classifies with high confidence and lists the hesitations as evidence (Fable's own ruling, 3 Dec 2026).

## Paths
| Class | Phase 1 (now) | Phase 2 (fully automatic, once the ledger supports it) |
|---|---|---|
| LOW | Automatic: fix, review, checks green, the agent merges and notifies James (see "Automatic merges" below). | Same, plus the build, the smoke test and the 4:37 am check with rollback. |
| MEDIUM | Same as LOW (James, 6 Dec 2026). | Same. |
| HIGH | Fix, then a review (Opus or Fable, see "Which model reviews" below); **James merges**, except an in-scope player-report fix that passes every gate under "Automatic merges". | Automatic only with a Fable "merge" verdict, the build, the smoke test and a staged rollout. Hard stops never become automatic. |
| Low confidence | **Fable classifies** (case file), then the path for its class. | Same. |

### Which model reviews a HIGH change (James, 3 Dec 2026)
A C++ patch scores L1 = 3, so almost every ability fix comes out HIGH from the kind of change alone. That does not make
it hard to judge. **Opus** reviews a HIGH change when all of these hold:
- no hard stop applies;
- it changes how abilities, talents, racials, enchants, pets or items behave, and nothing else;
- it does not change the world update loop, map or bot scheduling, the database layer, patch night or the build.

**Fable** reviews everything else that is HIGH: anything on a hard stop (Opus instead for stops 1, 3 and 4, as
before), lag, crash or core-loop work, and any change where the Opus reviewer or the analyst asks for Fable in
writing, with the reason.

One review run does it all for these pull requests: the reviewer writes the risk block and a ballpark balance view in
the same report (`../review-budget.md`).

### Automatic merges (James, 6 Dec 2026)
James: "low and medium risk changes able to be created and merged without my intervention as long as I am notified.
Small code based mechanics changes where an ability is functionally broken, and number tweaks are fine without my
approval. New functionality and changes to bots or the server should require approval."

James widened it the same day: "as long as a security review passes first to ensure player input is sanitised,
the ask is only gameplay impacting and not server or infrastructure system, and then a final security sense check
then automatic merges for player issues I would be 100% ok with." And: "Items may have effects that are not working
or missing behaviour, dungeons, raids and combat related issues are all in scope for automatic fixes. Changes to npc
or item locations and behaviour are also ok as long as enough information is provided to build a clear fix. E.g. a
vendor is missing items, a quest is bugged, an NPC is in the ground or floating in the sky."

**Scope (gameplay):** abilities, talents, racials, Mystic Enchants, pets; item effects that don't work or are missing;
dungeon, raid and combat mechanics (bosses, creature spells and scripts); quests; vendor inventories; NPC, creature
and object positions, spawns and behaviour. Each fix restores what the tooltip, quest text, the Ascension data or
Wrath of the Lich King behaviour says, or tweaks a number; a missing vendor item is restored only with a source.

**Gates, in order** (the steps are in `player-issues.md`):
1. Triage verdict `confirmed defect` with enough information for a clear fix (`issue-triage`).
2. Fix on its own branch, one issue, small (`review-budget.md`).
3. Security pass 1 on the opened pull request (`security-reviewer`, pass 1), which starts with
   `tools/agents/player_fix_scope.py`.
4. The combined review (`patch-reviewer` for `patches/`, otherwise `change-risk-analyst`) at high confidence with no
   open finding; `balance-reviewer` for a number tweak.
5. Every check green (`patch-preflight` for `patches/`); for C++, before the evening build (about 8:30 pm Sydney).
6. Security pass 2, a final sense check of the head commit by a fresh `security-reviewer` that did not run pass 1.
7. Merge and notify.

The agent merges when every gate passes, no hard stop applies, and the change is in scope, whatever its class from
the matrix: the matrix still goes in the pull request for the record. Any hold, any hard stop, anything out of scope
or any failed check sends it to James. At most three automatic merges a day, each its own small pull request.
Notify James on each: assign him the pull request, comment on the player's issue with the pull request link and
when it goes live, and add a line under "Automatic merges" on the handoff issue. James, or the agent that merged it,
may revert an automatic merge that breaks the build or the 4:37 am check.

Standard changes (pre-approved, always LOW without scoring): a value change to a setting already in
`server-settings.txt`, within the range its comment states; an enchant SQL fix re-applying an existing pattern;
addon text. Add to this list only with James's OK.

## What the analyst returns
```
Change: <PR or issue>
Hard stop: none | <which>
Impact: I1 n, I2 n, I3 n, I4 n -> <low|medium|high>
Likelihood: L1 n, L2 n, L3 n, L4 n, L5 n, L6 n = total -> <low|medium|high>
Class: LOW | MEDIUM | HIGH        Confidence: high | low (why)
Path: <from the table>
Evidence: one line per score that is not 1
```
