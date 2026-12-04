# Mechanics map: where things are, for ability, talent and enchant fixes

One page so an agent does not trawl the core to find these. Written 4 Dec 2026 from fix waves 1 and 2; core c3f2fd4
(server-0.261119.114). When a line here is wrong, fix it here.

## Look things up with the index first

`tools/agents/wcme_index.py` (build once per session, then `card <entry>`): ledger row, tooltip, rank chain, every
same-name spell with effects, class masks, proc flags and where a player can get it, triggered spells, and every line
in the core and repo that names the ids. `tools/agents/sqlcheck.py`: proves sql/enchants files are safe twice and
taken back by the reset. Read the card before any grep; grep only what the card does not answer.

## Copies of one ability

| Kind | How to spot | Note |
|---|---|---|
| Stock | low id (under 100000) | `Unit::HasAura(id)` also matches id + 1100000 |
| CoA copy | id + 1100000 (for example 1134026), or 9xxxxx/1xxxxxx with the same name | often the version cards give |
| Reborn | 11xxxxx with the same name | many already carry their own effect |
| Enchant copy | MysticEnchant.dbc field 1 | the card shows "from: MysticEnchant" |
| Unobtainable | no CharacterAdvancement, SkillLineAbility or MysticEnchant row | the card shows "from: none found"; NPC and test copies |

A fix covers every copy a player can get. Ranks: SpellRank.dbc (field 1 first rank, 2 spell, 3 rank); a negative
first-rank id in `spell_proc` covers the chain.

## Which table fixes which fault (all owned through `wcme_owned`, cleared by `000-reset`)

| Fault | Fix | Where |
|---|---|---|
| Proc never fires, or fires on everything | `spell_proc` row: flags, phase, chance, cooldown, charges | recipes R9; `015`, `231` |
| "When X, cast or grant Y" | `wcme_enchant_action` row + `spell_proc` + binding `spell_wcme_enchant_action` | recipes R6; `016` |
| Same, with chance per combo point, an amount from the hit, a random pick | core rule engine: `coa_mystic_enchant_proc` rule 200 rows (`trigger_spells`, `amount_pct`, `chance_per_combo`) + binding `spell_ascension_mystic_enchant_proc` | `209`, `234` |
| "While aura X is up you have Y" | `coa_mystic_enchant_aura_link` (owned as `aura_link`) | recipes R7 |
| Wrong number, mask, radius, effect | `spell_dbc` row (whole client row with the change; `wcme_new_spell` for rebuilt ones) | recipes R8; `216`, `228` |
| Coefficient | `spell_bonus_data` | `218`, `235` |
| Threat | `spell_threat` | `215` |
| Bind an existing core script to another id | `spell_script_names`, registered as `core_script` and named in the reset's list | `210`, `219` |

- **Both rule tables stop at the first rule that matches.** Put rules with a condition first, and let a conditional rule
  cast every spell it adds (`action_spells` '14204 2687'), because the later rules will not run (#409).
- Proc flags: "done" flags need `SpellPhaseMask` (1 cast, 2 hit); "taken" flags do not. Triggered spells proc only with
  `AttributesMask` 2. Item casts are blocked with 0x100.
- An empty class mask on a modifier means every spell of its family; family 0 with any mask matches every spell.
- Unsigned `spell_dbc` columns (`Attributes*`, `EffectSpellClassMask*`) take the unsigned 32-bit form of a client value:
  the live MySQL 8.4 is strict and stops the file at that row (211, 3-4 Dec). The sandbox only has MariaDB.
- `spell_learn_spell` and `spell_group` rows are not covered by the reset: avoid them, or add the reset line.

## When it needs C++ (a section at the end of `patches/55-talent-fixes.ps1`; anchors there are unique)

| Need | Hook | Note |
|---|---|---|
| Block or replace a trigger-spell effect | SpellScript `OnEffectLaunch` (+ `OnEffectLaunchTarget` if it has a unit target) | the hit steps run too late (Shockwave, Dragon Roar, Steward) |
| Damage in or out, every hit | UnitScript `ModifyMeleeDamage` (auto attacks only), `ModifySpellDamageTaken` (spells), `ModifyPeriodicDamageAurasTick` | the periodic hook is also called for heal ticks: skip `SPELL_AURA_PERIODIC_HEAL` and `SPELL_AURA_OBS_MOD_HEALTH` first |
| Heals | `ModifyHealReceived` (healer first for direct heals) | periodic heals pass the units the other way round |
| Attack power or stats | PlayerScript `OnPlayerBefore/AfterUpdateAttackPowerAndDamage`; `AuraEffect::HandleModTotalPercentStat` | Wildcard Hero (class 10) matches no class branch: base melee AP from stats is 0 without a path (#399) |
| Spell data at load | GlobalScript `OnLoadSpellCustomAttr` | build lookup sets here, never by walking the spell store at run time |
| Learn or forget | `OnPlayerLearnSpell`, `OnPlayerForgotSpell` | removing saved spells by rule is hard stop 7 |

Every hook runs for about 750 bots: return on the cheapest test first (class, spell id, aura type) and read no setting
in a hot path. Class 10 has no class tables. Name classes and SQL bindings uniquely across patches (Lava Sweep, #395).

## Where the core keeps CoA logic

`src/server/coa/` (Ascension*.cpp, WcmeEnchantScripts.cpp comes from our `patches/mystic-enchants-scripts.patch`),
`src/server/scripts/Spells/spell_<class>.cpp`, rule data in `data/sql/updates/pending_db_world/rev_*`. Core migrations
are applied once, by the Manager, at install; our SQL runs before every world start.
