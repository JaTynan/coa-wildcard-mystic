## 6. When SQL is not enough
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Hand the C++ to **wildcard-patch-authoring**; classify with wildcard-change-control first (server C++ scores
higher on likelihood, and a mistake costs a 3½ hour build). What already exists to build on:

| Route | File | What it gives you |
|---|---|---|
| Action handler | `patches/mystic-enchants-actions.patch` (`WcmeEnchantActions.cpp`, script `spell_wcme_enchant_action`) | The data-driven rules of R6. A new **trigger or action kind** (kill, dodge or parry taken, aura removed, stance changed) is added here once and then used by rows. |
| Enchant scripts | `patches/mystic-enchants-scripts.patch` (`WcmeEnchantScripts.cpp`, about 14,500 lines) registered by `patches/64-enchant-scripts-loader.ps1` | One script or hook per enchant that needs memory or checks. Each is bound in `spell_script_names` by an SQL file (`017` onwards) and usually needs a `spell_proc` row. Many are "hooks only" with no rows. |
| Realm plumbing | `patches/mystic-enchants-wildcard.patch` | Enchants on Wildcard at all (`CoA.MysticEnchants.AllowWildcard`), the missing and dud filters for scroll rolls (`SkipMissingSpells`, `SkipDudSpells`), `wcme_enchant_teach`, `wcme_enchant_override`. |
| Named modifier targets | `patches/mystic-enchants-spellaffect-sql.patch` | Loads `wcme_spellaffect_dbc` into the server's SpellAffect data (R8). |
| Per-target proc cooldowns | `patches/63-enchant-target-cooldowns.ps1` | `wcme_proc_target_cooldown`. |
| Core hooks for single enchants | `65` (PvE / PvP damage auras), `66` (Hot Hands, Temporal Shift), `67` (Hoplite), `68` (Aspect of the Fox), `69` (Iron Guard), `70` (Mastery of the Tide), `71` (jump multiplier in percentage points) | The pattern for "the core's own formula has to change": the smallest possible edit at one anchor, keyed on the enchant's aura id. |
| Whole families | `patches/78-worldforged-enchants.ps1` (the 990 rare worldforged enchants and their drops, `Wildcard.WorldforgedDropChance`), `patches/79-mystic-enchant-gold-cost.ps1` (`Wildcard.MysticEnchantGoldCostPct`) | Examples of a family solved in one place instead of 990 rows. |

Before proposing new C++, check the doc's "Next candidates": most remaining groups are unlocked by **one generic
handler each**, not by one script per enchant.
