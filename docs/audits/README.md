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
| `audit`, `audit_date`, `audit_note` | The `ability-auditor` agent's verdict, once it has one: complete (untested), partial, broken, doubled, cannot tell, and the deciding evidence. In-game results are recorded as `tested <date>`. |
| `fix`, `test`, `for_james` | The recipe that would fix it, the in-game test, and anything that needs James's decision or a record that disagrees. |
| `builds`, `bot_builds` | How many example builds on the website (`launcher/site/builds.json`) use it, counting its core and support picks, and how many bot build documents name its entry id. Used to rank the fix batches: the builds players copy come first. |

## Stage 1: the scan (done, all 2,874)

`scripts/ability_scan.py` reads every rank of every entry from the server's own spell data and the core's code.

| `scan` | Count | Meaning |
|---|---|---|
| missing | 11 | A spell it needs is not in the server's data. |
| hook | 3 | It casts a hook spell that casts more spells with no condition (how Flamestrike gave everyone a heal and a shield). |
| needs code, none found | 171 | It has an effect that only works with server code, and no binding or mention of it was found. |
| needs code, found | 519 | The same, and something mentions it. That does not prove it is complete. |
| data only | 2,170 | Every effect is plain data (948 of them original Wrath spells). |

The first scan misread the rank table and joined unrelated abilities into one chain; an auditor caught it and the
counts above are from the corrected scan. What the scan cannot see: whether the numbers are right, whether a
description's clauses all have an effect behind them, whether a passive talent reaches the Conquest of Azeroth
version of an ability as well as the original, original abilities the core handles by family and not by id, and
anything that only shows in a fight. The audit showed how much that matters (below).

## Stage 2: the audit (2,111 of 2,874 done on 30 Nov)

The `ability-auditor` agent takes batches of 25, eight checks each, and writes one verdict per entry, with the
deciding evidence, the fix recipe, the in-game test and anything for James in the ledger's last columns.

| Group | Audited | Complete (untested) | Partial | Broken | Doubled | Cannot tell |
|---|---|---|---|---|---|---|
| Flagged by the scan | 856 of 856 | 473 | 236 | 135 | 5 | 7 |
| Scan-cleared, one-in-ten sample, custom | 111 | 51 | 48 | 11 | 0 | 1 |
| Scan-cleared, one-in-ten sample, original Wrath | 94 | 71 | 19 | 3 | 0 | 1 |

The sample found faults in 54% of the custom entries the scan had cleared and 24% of the original ones, so the
sample was not enough: the remaining 1,813 are being audited in full (73 batches).

Running total on 30 Nov, all groups (batches 001 to 086, and a re-check of empty class masks):

| Kind | Audited | Complete (untested) | Partial | Broken | Doubled | Cannot tell |
|---|---|---|---|---|---|---|
| Original Wrath | 447 | 343 | 77 | 19 | 2 | 6 |
| Custom (CoA) | 1,664 | 668 | 684 | 300 | 3 | 9 |
| All | 2,111 | 1011 | 761 | 319 | 5 | 15 |

Faults that keep coming back: "next X" buffs with no charge or consume rule, so they last their full duration; proc
auras with flags and no `spell_proc` row (fire on every hit) or no flags at all (never fire); custom abilities whose
description gives an attack power or spell power term with no coefficient row; rules and scripts bound only to the
stock id (Riposte's parry state, Killing Spree, "must be behind", the healing-reduction group, the cooldown-shortening effect) so the CoA copy misses out; and refresh effects (effect 173 with no
second value) that set a damage-over-time effect to 1 sec instead of extending it (Perforation). The enchant tracker's
"working (audit)" is wrong for many of the same spells.

An empty class mask on a modifier (with no SpellAffect.dbc row) does not mean "applies to nothing": in this core it
applies to every spell of that class (`SpellInfo.cpp`, `IsAffected`). 18 entries in the pool have one, among them the
"Reach" talents (Holy, Shadow, Grim, Elemental, Nature's, Destructive and Medivh's Reach, Flame Throwing), which add
2/4/6 to the first value of every spell of the class where extra range was meant, and Tidal Force, which drops every
shaman direct heal and damage to zero for its 20 sec.

Nothing here is verified: every verdict is read from data and code, and "complete (untested)" still needs its
in-game test.

## Stage 3: review with James

Partial, broken, doubled and cannot-tell rows are grouped by class for his decisions, with the in-game test for
each. Fixes follow as their own pull requests; number changes go through `balance-reviewer` first.
