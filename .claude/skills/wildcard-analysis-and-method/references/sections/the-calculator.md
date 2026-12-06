## The calculator
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`scripts/wcalc.py` (Python 3, standard library only; tested on 2026-11-22 against every worked example below).
It reads nothing from the server. Run it from this skill's folder:

```
python3 -I scripts/wcalc.py --help
python3 -I scripts/wcalc.py proc --chance 0.33 --triggers-per-min 60 --icd 4
```

Commands: `proc`, `jump`, `ticks`, `amdahl`, `spike`, `mojibake`, `overflow`, `drops`, `rate`. Each recipe
below names the one it uses; `references/worked-examples.md` has the exact command for every example.

---

# Part A: analysis recipes

Each recipe: when to use it, the steps, the sum, and a worked example from history. The full working for every
example, with the commit trail, is in `references/worked-examples.md`; read it when you apply a recipe for the
first time or need the evidence to cite.
