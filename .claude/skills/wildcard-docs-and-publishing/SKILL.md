---
name: wildcard-docs-and-publishing
description: Writing and publishing rules for the public Wildcard server repository (JaTynan/coa-wildcard-mystic). Covers the docs of record (README, CHANGES.md, docs/, enchants/ trackers and notes, docs/agents/), which change must update which doc, house style for commit messages, PR titles and plain-English docs, how a PR title becomes the website's "What's new" line and the "Changelog:" override, templates (CHANGES row, commit, PR description with risk block, enchant note, incident review, upstream bug report), public-repo rules (no secrets, no client data, no verbatim tooltip text, third-party addons as pinned downloads, licences and credits), and the pre-push check public_repo_check.py. Load it at the moment of writing a commit message, PR title or description, a doc, CHANGES.md row, release note, website text or a bug report to CoA or SQUID; when asked "which doc do I update" or "can this go in a public repo"; and before editing a skill or agent instruction. Not needed to make the change itself.
---


# Wildcard: docs and publishing

Use this skill whenever you are about to **write something a person will read** (a doc, a commit message, a pull
request, a website line, a bug report to another project) or **publish something** (push to this repository).

Three facts shape everything below:

1. **The repository is public.** Anything pushed can be read by anyone, for good. So can pull request text and
   GitHub issues.
2. **Pull request titles are shown to players.** The website's "What's new" box is built from them (section 4).
3. **James is not a professional developer and reads on his phone** (`docs/agents/context/patch-night.md`, "Rules").
   Plain English, short, the result first.

Words used here, defined once:

- **Doc of record**: the one file that is the agreed home for a kind of fact. If two files disagree, the doc of
  record wins and the other gets fixed.
- **Generated file**: a file a script writes. Never edit it by hand; edit its inputs and run the script.
- **Patch night**: the scheduled job on the server PC that updates and restarts the server
  (`patch-night/PatchNight.ps1`). Details: sibling skill `wildcard-run-and-operate`.
- **Build**: compiling the patched world server on GitHub Actions. It takes **about 3½ hours**
  (builds 61 to 74: 3h30 to 3h45; `docs/agents/context/patches.md` says 2 to 3 hours and README "about 1.5-3
  hours", both out of date).
- **Upstream**: the projects this one is built on top of (section 8).
- **Hard stop**: one of eight kinds of change that always wait for James, whatever their risk score
  (`docs/agents/context/change-risk.md`, Step 1). Sibling skill `wildcard-change-control` is the home for them.
- Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.

> Status note (updated 24 Nov 2026): `docs/agents/` and `.claude/agents/` came with PR #232, merged on 22 Nov 2026
> (`0802d4f`), so everything cited from them below (hard stops, the risk block, the case-file form, `patches.md`) is
> **DOCTRINE**. Status words used here: DOCTRINE (README, CHANGES.md, docs on `main`) / PRACTICE (what history shows) / NOT BUILT YET / Proposed practice (not yet adopted by
> James) / UNVERIFIED / OPEN.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Decide the risk class or path of a change, or whether you may merge | `wildcard-change-control` |
| Write or port a patch script, or pick its number | `wildcard-patch-authoring` |
| Add a setting or learn the settings file format | `wildcard-settings-and-flags` |
| Fix an enchant, choose a recipe, or learn the tracker columns in depth | `ascension-restoration` |
| Take a measurement or read a log | `wildcard-diagnostics-and-tooling` |
| Decide what counts as tested | `wildcard-validation-and-qa` |
| Change the launcher, website, sign-up service or the bug-report relay | `wildcard-client-and-web` |
| Understand the build or `BUILD-INFO.txt` in depth | `wildcard-build-and-env` |
| Run or repair patch night | `wildcard-run-and-operate` |
| Find out what was tried before and why it failed | `wildcard-failure-archaeology` |

This skill tells you how to **write it down and publish it safely**. It never authorises a change: for anything that
changes how the server behaves, classify with `wildcard-change-control` first. James merges.

## Start here
1. Writing a commit or PR: section 3 (style), section 4 (the title is shown to players), template B or C.
2. "Which doc do I update?": section 1.
3. "Can this go in a public repo?": section 6, then run `scripts/public_repo_check.py` before the push.
4. Editing a skill or an agent file: section 9 first (hard stop 6).

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [1. Which doc do I update? (trigger -> doc)](references/sections/1-which-doc-do-i-update-trigger-doc.md) | Do the doc update in the same pull request as the change (PRACTICE: most history does this; |
| [2. Generated files: do not edit by hand](references/sections/2-generated-files-do-not-edit-by-hand.md) | Regenerate the enchant notes (from the repository root, needs the gh command signed in, and a local branch named |
| [3. House style (from the repository's own history)](references/sections/3-house-style-from-the-repository-s-own-history.md) | Evidence base: the 487 non-merge commits and 205 merged PRs on main, 30 Oct to 22 Nov 2026. Covers: Prose (docs, comments, PR text, messages to James); Commit messages; Pull request titles. |
| [4. How a PR title reaches the website](references/sections/4-how-a-pr-title-reaches-the-website.md) | Verified by reading launcher/Publish-WildcardSite.ps1 (lines 76-109) and launcher/site/index.html, |
| [5. Templates](references/sections/5-templates.md) | Read references/templates.md when you are about to write any of these. It holds the copy-paste text. |
| [6. Public-repository rules](references/sections/6-public-repository-rules.md) | Each rule, where it is written, and why. Covers: Before every push. |
| [7. What may be said in public](references/sections/7-what-may-be-said-in-public.md) | Not supported, use at your own risk, and |
| [8. Upstream projects, and reporting bugs to them](references/sections/8-upstream-projects-and-reporting-bugs-to-them.md) | We take their code at pinned commits and lay our changes on top at build time. |
| [9. Keeping the skills themselves right](references/sections/9-keeping-the-skills-themselves-right.md) | Before relying on a number or a line reference in a skill, run its command. |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Facts checked against the repository at fcfee51 (PR #232's head: 62a26e4, the #230 merge, plus two commits adding |
