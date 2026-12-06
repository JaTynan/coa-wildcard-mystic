## Trigger and watch a build
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


From the website: Actions tab, **Build patched worldserver**, **Run workflow**, pick the
branch (`main`), type the release or leave `latest`, tick **Build even if this release was
built before** when the release already has a build.

With the `gh` command line tool. These are GitHub's standard commands, written but not
executed on 2026-11-22.

**Gate, before the first command.** A finished build is a release the next 3:30 am patch night will
install, whatever branch it ran on. Start one only from `main`, after James has merged, and on
his say-so (Proposed practice, not yet adopted by James; purpose and source in rule 2 above).
Changing the workflow itself is hard stop 5.

```bash
R=JaTynan/coa-wildcard-mystic
# 1. Shift-left checks first (next section). Then:
gh workflow run build-worldserver.yml --repo $R --ref main -f release=latest -f rebuild=true
gh run list --repo $R --workflow build-worldserver.yml --limit 10
gh run watch <run id> --repo $R            # optional, blocks until it ends
gh run view <run id> --repo $R             # jobs and steps with pass or fail
gh run view <run id> --repo $R --log-failed  # only the failed step's log
gh release list --repo $R --limit 5        # the new wcme-... tag appears here
```

Some agent sessions cannot use GitHub's GraphQL interface (`.claude/agents/patch-reviewer.md`
says "GraphQL is blocked here; use REST through `gh api`"). If a `gh` subcommand fails for
that reason, use the REST calls directly:

```bash
gh api repos/$R/actions/workflows/build-worldserver.yml/dispatches -f ref=main -f 'inputs[release]=latest' -f 'inputs[rebuild]=true'
gh api "repos/$R/actions/workflows/build-worldserver.yml/runs?per_page=10" --jq '.workflow_runs[] | [.run_number,.event,.status,.conclusion,.head_sha[0:7],.run_started_at,.updated_at,.id] | @tsv'
gh api repos/$R/actions/runs/<run id>/jobs --jq '.jobs[] | .name, (.steps[] | "  \(.number) \(.conclusion) \(.name)")'
gh api repos/$R/actions/jobs/<job id>/logs        # plain text log of one job
```

Reading a result:

| What you see | Meaning |
|---|---|
| Green run, about a minute, `build` skipped | Nothing in `patches/`, the workflow or the resolver changed since the newest build, and `rebuild` not ticked. Nothing happened. |
| Run "pending" or "queued" for a long time | Another build holds the concurrency group. It will start afterwards. |
| Red at a step in bold above | Go to the failure catalogue. |
| Green, a new `wcme-...-buildN` release | Built. Installed at the next 3:30 am patch night. |

After a build, confirm what it contains:

```bash
git fetch --tags
python3 -I .claude/skills/wildcard-build-and-env/scripts/which_build.py <commit of your fix>
```
