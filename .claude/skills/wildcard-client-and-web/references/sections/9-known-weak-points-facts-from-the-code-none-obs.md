## 9. Known weak points (facts from the code, none observed live unless a commit is cited)
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. Patch night parse-checks its own scripts and the settings scripts before using them, but not `launcher/*.ps1`.
   A launcher that does not parse, with a raised version, would reach every friend (6.3).
2. One process (`Wildcard Sign-up`) carries sign-up, status, pets, the bug-report relay and the status board.
3. The `### Server context` split (the account number in the marker is intended, PR #237); one refused report blocks
   the queue (all in `references/bug-report-relay.md`).
4. The site has no login. `launcher/README.md` says so: anyone who knows the address can download the client. The
   first-install share link is served in `launcher.json` by design. Since PR #242 (23 Nov) it is no longer in the
   repository: it lives in `launcher-local.json` on the VM. The old link is still in git history; leave the history
   alone (James) and treat it as live until he confirms it is revoked.
5. The sign-up service trusts the `CF-Connecting-IP` header for its per-address limits. The firewall rule limits
   who can reach port 8089 to the Servers network, so the header is only as trustworthy as that network.
6. The changelog reads one page (100) of pull requests sorted by last update; in a week with more merged PRs than
   that, older days can be missing.
7. Line endings are mixed (`WildcardLauncher.ps1` CRLF, `Publish-WildcardSite.ps1` LF) and there is no
   `.gitattributes`; a flip shows a file as fully rewritten (`e11ba2a`, `101f66a`).
8. Three `__pycache__/*.pyc` files are committed although `.gitignore` lists `__pycache__/`; they are stale
   bytecode and are copied to the VM with the folders.
