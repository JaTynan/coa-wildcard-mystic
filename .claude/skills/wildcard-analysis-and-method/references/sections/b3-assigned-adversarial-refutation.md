## B3. Assigned adversarial refutation
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**DOCTRINE (PR #232, merged 22 Nov 2026) for patches:** a PR that changes `patches/` gets the Fable `patch-reviewer`, which sees only the diff
and the description. **Proposed practice (not yet adopted by James)** for everything else that claims a cause (a
lag diagnosis, a balance finding, a "the core already does this" claim): give the claim to a separate session
that has not seen your reasoning, with the instruction to break it. *Purpose:* the author cannot see their own
blind spot. *Incident:* our SQL had replaced the core's proc rows for Soul Erosion and Shadow Orbs at 100%;
it was found only when someone went back on 18 Nov to check each enchant against the core.

The brief for the refuter is in `references/templates.md`. Use a cheaper model first. Spend Fable only as
`docs/agents/README.md` says: a case file from `docs/agents/case-file-template.md`, one call, the ruling written
back as a precedent, one ledger line. As of 2026-11-22 `docs/agents/cases/` does not exist and the ledger has
no rows: the first case sets the pattern. The Fable "crash and lag investigator" is Stage 2: **NOT BUILT YET**.
