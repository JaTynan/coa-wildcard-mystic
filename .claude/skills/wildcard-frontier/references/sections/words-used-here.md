## Words used here
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Word | Meaning |
|---|---|
| Frontier | An open problem: the project wants something it cannot do yet. |
| Tick | One pass of the world server's game loop. Its length in milliseconds is the lag measure ("update time diff"). |
| Patch | A C++ change, applied to CoA's source at build time by a file in `patches/`. Needs a build (about 3½ hours, automatic the evening it is merged). |
| Anchor | The exact piece of upstream source a patch script looks for. Found zero or two times = the build stops. |
| Patch night | `patch-night/PatchNight.ps1`: one daily run (countdown from 3:30 am) that also installs new builds, since 23 Nov 2026. Schedule and go-live table: `wildcard-run-and-operate`. |
| Smoke test | A quick automatic check that the thing starts and its main parts respond. Not a full test. |
| LOW / MEDIUM / HIGH | The risk class from `docs/agents/context/change-risk.md` (likelihood x impact). |
| Hard stop | One of eight kinds of change that is always HIGH and always waits for James (same file, Step 1). |
| Goals A to E | James's "beyond where we are" list: A automatic fixes for LOW player issues; B complete enchant restoration; C re-balancing; D retention features; E custom launcher. |
| Stage 1 / 2 / 3 | The agent roll-out stages in `docs/agents/README.md`. |
| NOT BUILT YET | Described in a document, no code or schedule exists for it. |
| Any other term | `.claude/skills/azerothcore-coa-reference/references/glossary.md` |
