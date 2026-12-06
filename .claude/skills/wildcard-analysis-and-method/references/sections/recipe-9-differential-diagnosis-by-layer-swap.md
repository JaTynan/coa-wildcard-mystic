## Recipe 9. Differential diagnosis by layer swap
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** you cannot tell which layer owns a fault. Change exactly one layer, keep everything else, and see
whether the symptom follows.

| Swap | What it separates | How here |
|---|---|---|
| Official world server against patched | Our patches from CoA's own code | Patch night already falls back to the official server if the patched one fails its start check (bc0110d); a deliberate swap changes what players get, so classify it first |
| One core release against the previous | A CoA update from our changes | `Logs/console-history.txt` was built "to compare update times before and after the 19 Nov core update" (9ba9f45) |
| Our build recipe against the official build | Our workflow from the code | Compare with `Corfirean/coa-server-build` |
| Core's rule against our SQL or script | Which of two sources acts | Recipe 2 |
| Client's copy of a rule against the server's | Display or client-side refusal from server logic | Read the client data; test with the server value changed |
| Setting on against off | One feature from the rest | Any change with a setting in `CHANGES.md` |

**Steps.** List the layers between the player and the fault (client, addon, client patch, settings, SQL, our
patches, module, core, database, VM). Pick the swap that halves the list and costs least: settings and SQL cost
a restart, a patch costs a build. Predict both outcomes before swapping. Swap one thing, and record what did
not change as well as what did.

**Worked examples.** Build 57 stopped at start-up with "Duplicate blank sub-command". Comparing our build
recipe with the official one found it: the official build patches SQUID so its own auction house bot never
registers; ours took SQUID unchanged (01159e2, PR #187). Rune currency: the Wildcard window refused purchases
with plenty of runes owned; the client's own code counts only the 32 currency slots, so the fault was a client
rule and the server fix was to move the runes (b4f61e9, PR #200). A caution: `main` and `for-083` target
different cores; merging one into the other had to be undone (ebc3c3d), and
`docs/agents/context/patches.md` now forbids it.
