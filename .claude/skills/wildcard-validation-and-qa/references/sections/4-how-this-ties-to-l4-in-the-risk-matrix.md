## 4. How this ties to L4 in the risk matrix
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`docs/agents/context/change-risk.md` scores likelihood on six checks. L4 is "Proof before going live":

| L4 score | The matrix says (doctrine) |
|---|---|
| 1 | An automatic check proves it (settings check, test, build plus smoke test) |
| 2 | Partly tested |
| 3 | Can only be seen working live |

Proposed reading of those three lines against what exists on 2026-11-22 (not yet adopted by James; purpose: stop
L4 being scored 1 on the strength of checks that are not built):

| Situation | Honest L4 | Why |
|---|---|---|
| A value change to an existing setting, inside its comment's range | 1 | The settings check exists: `settings-report.txt` shows unknown names and bad values at the next start. It is one of the matrix's pre-approved standard changes anyway |
| An enchant SQL fix that re-applies an existing recipe, lint clean, double run done | 1 for "it loads and re-runs" (also a standard change); the behaviour is still unproven until a GM result exists | The double run is a real check; it is manual, not automatic. Say so in the evidence line |
| Addon text | 1 | Nothing to prove beyond the lint |
| Addon logic, tried on a private client | 2 | Tested by hand once |
| A C++ patch, pre-flighted and compile-checked, behaviour never run | 3 | The build proves it compiles; **no smoke test exists**, and the repository shows no test server on the VM, so its behaviour "can only be seen working live" |
| A C++ patch, also exercised on the Docker test server the audit tool refers to (if it still exists: UNVERIFIED) | 2 | Partly tested |
| A C++ patch after the smoke test of references/smoke-test-spec.md is built | 2, or 1 only for failure modes the smoke test actually exercises (start-up, crashes at start) | A smoke test proves the server starts, not that a feature works |
| Anything in patch night, the workflow, the installer | Not scored: hard stop 5 makes it HIGH | |

Consequence, by the matrix's own arithmetic (read it before promising anyone an automatic path for code):

- Server C++ is L1 = 3 (doctrine). With L4 = 3 as well, the likelihood total is at least 10 once the other four
  checks score their minimum of 1 each. Low likelihood needs 6-8, so **a C++ patch is never low likelihood today**;
  three more points anywhere (size, hot path, understanding, precedent) make it high (13+).
- Impact check I3 (undo) is 2 for "revert and rebuild" (the matrix says 2-3 h; a build is about 3½ h now). A patch with no setting to turn it off therefore
  has medium impact at least, and medium x medium is MEDIUM: James merges.
- So a C++ patch can come out LOW only when it has an off switch that works (I3 = 1), every other impact score is
  1, and the likelihood total stays at 12 or under. That is the practical value of the CHANGES.md rule "every new
  code change gets a setting to turn it off where that's practical" (doctrine): it is what makes a cheap undo, and
  the switch itself must be tested both ways to count.
- Building stages 1 and 3 of the smoke-test proposal is what would let L4 drop to 2 for code.

The analyst's "Evidence: one line per score that is not 1" should quote the rung and the evidence; use the
template in section 7.
