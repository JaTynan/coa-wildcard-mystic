# Ability and talent review

James asked on 29 November 2026 for every current ability and talent to be reviewed for function, in a form that
misses nothing. Earlier passes recorded statuses without a full check, and abilities and talents had no status
record at all (the trackers under `enchants/` cover Mystic Enchants only).

## The ledger

`ability-ledger.csv` has one row for each of the 2,874 abilities and talents a Wildcard character can roll. It is
the single record: nothing is "reviewed" unless its row says so.

| Column | Meaning |
|---|---|
| `entry`, `name`, `kind`, `class`, `tab`, `level`, `first_spell`, `ranks` | What it is. `entry` is the Character Advancement id the build files use. |
| `stock` | `yes` if every rank is an original Wrath of the Lich King spell. |
| `scan` | What the automatic scan found (below). |
| `priority` | 1 = audit first, 4 = last. |
| `code` | Where the scan found code or data for it, if anywhere. |
| `why` | The scan's reason, in its own words. |
| `audit`, `audit_date`, `audit_note` | The `ability-auditor` agent's verdict, once it has one: complete (untested), partial, broken, doubled, cannot tell. In-game results are recorded as `tested <date>`. |

## Stage 1: the scan (done, all 2,874)

`scripts/ability_scan.py` reads every rank of every entry from the server's own spell data and the core's code.

| `scan` | Count | Meaning |
|---|---|---|
| missing | 12 | A spell it needs is not in the server's data. |
| hook | 3 | It casts a hook spell that casts more spells with no condition (how Flamestrike gave everyone a heal and a shield). |
| needs code, none found | 141 | It has an effect that only works with server code, and no binding or mention of it was found. |
| needs code, found | 993 | The same, and something mentions it. That does not prove it is complete. |
| data only | 1,725 | Every effect is plain data (793 of them original Wrath spells). |

What the scan cannot see: whether the numbers are right, whether a passive talent reaches the Conquest of Azeroth
version of an ability as well as the original, original abilities the core handles by family and not by id (so some
"none found" rows are false alarms), and anything that only shows in a fight.

## Stage 2: the audit (in progress)

The `ability-auditor` agent takes batches of 25, eight checks each, and writes one verdict per entry.

1. Priority 1: 156 entries, 7 batches. Started 29 Nov.
2. Priority 2: 993 entries, 40 batches.
3. Priority 3 (932 custom, data only) and 4 (793 original, data only): a one-in-ten sample of each, widened if the
   sample finds faults.

## Stage 3: review with James

Partial, broken, doubled and cannot-tell rows are grouped by class for his decisions, with the in-game test for
each. Fixes follow as their own pull requests; number changes go through `balance-reviewer` first.
