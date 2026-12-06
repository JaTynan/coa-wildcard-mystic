## 2. The spell system in brief
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Full detail, with column tables and code references: [references/spell-system.md](../spell-system.md).

**Layers (later wins), all read at start-up:**

| Layer | Where | Changed by |
|---|---|---|
| `Spell.dbc` | File in the server's `DataDir/dbc/` | The manager's release |
| `spell_dbc` | World table; a row replaces the whole spell by ID | `sql/enchants/` |
| Code corrections | `SpellMgr::LoadSpellInfoCorrections` | A patch (`52-racials.ps1`, `89-racial-stoneform.ps1`) |
| Side tables | `spell_proc`, `spell_linked_spell`, `spell_script_names`, `coa_mystic_enchant_*`, `wcme_*` | `sql/enchants/` |

Traps: `spell_dbc` inserts are positional and must have exactly the core's field count (234 at the pin) or the
world server asserts at start-up. Some CoA code reads the DBC **file** raw and ignores `spell_dbc`: the enchant
catalogue (`MysticEnchant.dbc`) and the "which spell does this enchant teach" lookup. That is why
`wcme_enchant_teach` exists.

**Effects and aura types we rely on:**

| Number | Name | Role here |
|---|---|---|
| Effect 3 / aura 4 | Dummy | Does nothing without code. The mark of a placeholder |
| Effect 6 | Apply aura | Every enchant |
| Aura 42 | Proc trigger spell | "When X happens, cast Y" |
| Aura 107 / 108 | Add flat / percent modifier | "Ability X costs less / hits harder". Most rebuilt enchants |
| Aura 322 / 341 | Ascension PvP / PvE damage percent | Honoured only for an allowlist (`65-enchant-tuning-auras.ps1`) |

**Which spells does a modifier change?** Normally: spells of its family whose 96-bit class flags share a bit with
its mask. Bits are shared between abilities, so a mask can hit unrelated spells. Ascension's alternative, which
CoA implements: a modifier with an **empty mask** names its targets by spell ID in `SpellAffect.dbc`
(`core:src/server/game/Spells/SpellInfo.cpp`, `if (!mod->mask)`). 858 rebuilt enchants could use a mask shared
with at most three other spells; **337 could not**, so they have no mask and their targets are rows in
`wcme_spellaffect_dbc`, which `patches/mystic-enchants-spellaffect-sql.patch` makes the core load over
`SpellAffect.dbc` (one changed argument). Start-up only; without the patched build those 337 change nothing.

**Procs.** What the core does at start-up (`SpellMgr::LoadSpellProcs`):

| The spell has | Then |
|---|---|
| A `spell_proc` row | The row rules. `ProcFlags`, `Chance`, `Charges` fall back to the spell's own when 0 |
| Proc flags but **no row** | A default entry is generated: no ability filter unless the effect itself carries a class mask (on Ascension's enchant data it usually does not), **no cooldown**, chance from the spell. On Ascension data this means "fires on every qualifying hit" (`sql/enchants/015-runaway-procs.sql`) |
| **No proc flags** and no row | It never fires (`sql/enchants/016-dead-triggers.sql`) |

`spell_proc` columns we set: `SchoolMask`, `SpellFamilyName` + `SpellFamilyMask0..2` (which abilities),
`ProcFlags` (which event kinds), `SpellTypeMask` (1 damage, 2 heal, 4 neither), `SpellPhaseMask` (1 cast, 2 hit,
4 finish), `HitMask` (2 = crit, 4 = miss...), `AttributesMask`, `Chance` (percent), `Cooldown` (**milliseconds**),
`Charges`.

`AttributesMask` **2** = `PROC_ATTR_TRIGGERED_CAN_PROC`: triggered spells may set the proc off. Without it the
core drops the event when the damaging spell was cast by another spell (Living Bomb's explosion, Fire Nova's
damage, Hellfire's ticks), so an enchant keyed to such an ability stays silent. With it, give the row a cooldown
if the proc itself casts something that could feed it.

**`spell_linked_spell`.** Only type **2** is used here: while aura A is on a unit, aura B is added with it and
removed with it (`Aura::HandleAuraSpecificMods`). It is the "working twin" recipe. Rows must carry a comment
starting `WCME:` or the reset never removes them.

**Spell scripts.** C++ class + registration (`RegisterSpellScript(name)`) + a `spell_script_names` row binding a
spell ID to that name. The table loads at start-up and has no reload command. A row naming a script the installed
build lacks does nothing, which lets SQL merge ahead of its build. A script's proc hook still needs the aura to
proc: flags or a `spell_proc` row.

**CoA's own enchant tables** (world DB, read by `core:src/server/coa/AscensionMysticEnchantProcs.cpp`):
`coa_mystic_enchant_proc` (event-driven rules per enchant and effect; we do not write it) and
`coa_mystic_enchant_aura_link` ("while aura X is on you, you also have Y"; we add 17 enchants' rows in
`sql/enchants/007-enchant-actions.sql`).
