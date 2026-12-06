## Recipe 2. Double application
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** an effect is stronger than intended by a clean factor (x2, +16% instead of +8%), or you are adding
something the core, a twin or the client may already do.

**Steps**
1. List every source that can apply the effect: the core's own rule for that spell, the twin linked in
   `spell_linked_spell`, our SQL row, our script, the client's copy of the rule.
2. For each source, find where the number enters the sum and in what unit (a fraction such as 0.8, percentage
   points such as 20, a percent multiplier).
3. Work one case by hand with both the intended and the suspected arithmetic. The buggy version usually gives a
   distinctive figure you can look for in game.
4. Remove the duplicate at the layer you own; leave the core's own row as it ships where it is correct.
5. Record the check ("no doubling" is a result worth writing down: several of the 18 Nov reviews end that way).

**Worked example (patch 71).** Ascension data writes "loses 20% less per jump" as a flat +20 on the jump
multiplier. The core added the 20 straight onto the 0.8 multiplier (figures from the header of
`patches/71-jump-multiplier-points.ps1`):

```
hit            1      2       3        4
unmodified     1    0.8    0.64    0.512     (x0.8 per jump)
bug            1   20.8   432.6  8,998.9     (0.8 + 20 = 20.8 per jump)
fix            1      1       1        1     ((0.8 x 100 + 20) / 100 = 1.0 per jump)
```

So each jump was about 21 times the last instead of losing less. The fix converts to points, applies the
modifier, converts back (`wcalc.py jump`). **Two-source example.** Soul Erosion: our SQL replaced the core's
proc row with one at 100%, so the core's rule fired on every tick and our own 8% rule ran on top (f9806da).
Moon's Wrath: the core already gave +8% crit and our hook added it again, +16% (5bf04bd). The 18 Nov reviews
left standing lists: `enchants/core-proc-row-replacements.csv`, `enchants/swap-own-effects.csv`.
