## 3. Decision tree: given a broken enchant, which recipe?
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Work top to bottom; stop at the first "yes".

0. **Does the core already do it?** Search the spell id in `enchants/core-overlap-review.csv`, then in the core's
   enchant tables and C++. Yes: do not add anything. If it still misbehaves, look in the `core-*-gaps.csv` files
   (a version of the ability the core's rule does not list is the usual cause).
1. **Is the spell missing on the server** (tracker `audit` = `missing`)? Recipe **R8** (rebuilt spell).
2. **Is there a twin that works?** (same name in the exported index, audit `standard` or `scripted`, and it can fire)
   - Twin carries an effect ours also has: **R2** (blank ours, then link).
   - Twin is a proc aura with no proc settings: **R3** (give it a `spell_proc` row, then link).
   - Twin teaches a working spell: **R5** (teach table).
   - Otherwise: **R1** (link). If the twin's text differs, add the id pair to the addon's `TooltipData.lua`.
3. **Does it teach or transform into a broken ability, and a working spell of the same name exists?** **R5**.
4. **Is the tooltip a plain modifier** (cost, cooldown, cast time, damage, crit of a named spell or school)? **R8**
   placeholder-to-modifier variant.
5. **Is it "school A raises school B and back"?** **R4** (all 21 known ones are done).
6. **Is it "while X is on you, you also have Y"?** **R7** (aura link).
7. **Does it already trigger the right spell, but on every hit, or a "next X" buff never gets used up?** **R9**.
8. **Is it "when you do X: cast Y, or cut or reset a cooldown", with at most a chance, a cooldown, a school and an
   aura condition?** **R6** (action table).
9. **Does it need memory** (stacks, sequences, "the last spell"), a new trigger the action table lacks (aura
   ending, stance change, kill, dodge), or a change inside the core's own formulas? SQL is not enough: section 6.
10. **Nothing fits, or the tooltip is only variables:** research first (section 1), record what you found in the
    tracker `notes`, and take it to James.

| Recipe | Tables you write | Needs a build? | Real example |
|---|---|---|---|
| R1 Working twin | `spell_linked_spell` (type 2, comment `WCME:...`) | No | `001-twin-links.sql`, `003-twin-links-close.sql` |
| R2 Twin, our duplicate removed | `wcme_owned`, `spell_dbc`, `spell_linked_spell` | No | `004-twin-links-dedup.sql` |
| R3 Twin given proc settings | `wcme_owned`, `spell_proc`, `spell_linked_spell` | No | `005-twin-procs.sql` |
| R4 School pair | `wcme_owned`, `spell_dbc`, `spell_proc`, `spell_linked_spell` | No | `002-school-pairs.sql` |
| R5 Teach a working spell | `wcme_enchant_teach` | Yes (in every build since build6) | `006-teach-twins.sql`, `008-teach-namesakes.sql` |
| R6 Action table | `wcme_enchant_action`, `spell_proc`, `spell_script_names` | Yes (since build6) | `007-enchant-actions.sql` part 1, `016-dead-triggers.sql` |
| R7 Aura link | `wcme_owned` (`aura_link`), `coa_mystic_enchant_aura_link` | No | `007-enchant-actions.sql` part 2 |
| R8 Rebuilt spell / placeholder to modifier | `wcme_owned`, `spell_dbc`, sometimes `wcme_spellaffect_dbc` | Flag-picked target: no. Named targets: yes. Client patch for the client to show it. | `009`, `011`, `012` |
| R9 Proc rules only | `wcme_owned`, `spell_proc`, sometimes `wcme_proc_target_cooldown` | No (per-target cooldown: yes, patch 63) | `014-consume-buffs.sql`, `015-runaway-procs.sql` |
| R10 Force in or out of the rolls | `wcme_enchant_override` | Yes (since build6) | none yet |

Step-by-step for each, with exact columns and pitfalls: [references/recipes.md](../recipes.md) (read it
before writing the SQL).

### The pitfalls that have actually bitten

| Pitfall | What happens | Guard |
|---|---|---|
| Double bonus | Our spell and the twin (or the core) both give the effect. | R2; and check the core first. About 20 fixes were removed for this on 17-18 Nov. |
| Twin that never fires | A proc aura with no proc flags and no `spell_proc` row does nothing. | Check before linking; R3. |
| Blanked proc rules | Ascension kept chance, cooldown and trigger ability in its own database. An aura with proc flags and no row fires on every hit (file 015: 29 Legendaries by the commit's first line, 33 by its own breakdown of 7 + 2 + 24; `7a1f7a8`); one with no flags never fires (file 016). | Always write the `spell_proc` row from the tooltip. |
| Taught spells come from the client | The spell an enchant teaches is read from the client's `Spell.dbc` text. `spell_dbc` cannot change it. | `wcme_enchant_teach` (R5). |
| Triggered spells | Explosions, nova damage and channel ticks only set off a proc with `AttributesMask` 2. | Set it (R3). |
| Reused enchant ids | Two enchant ids are used by unrelated spells in our data. | Check the id is free; use the guarded insert (R8). |
| Replacing a core proc row | The core's rule reads its chance from that row; ours at 100% made it fire every time. | Never own a row the core ships for its own rule; `enchants/core-proc-row-replacements.csv`. |
| One version of the ability | Characters here can learn the stock or the CoA version of most abilities. | List every version in `spells`. |
| Watching the talent, not the buff | An aura link on a talent is permanent. | Watch the proc buff only (R7). |
| Heal hook order | The core passes healer and target in a different order for direct heals and for ticks. | Call `WcmeHealParties` first in any new heal rule (`enchants/epic-notes-header.md`). |
