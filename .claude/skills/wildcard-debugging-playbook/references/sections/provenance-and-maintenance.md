## Provenance and maintenance
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Sources: `git log --all --no-merges` (commit subjects and bodies, 30 Oct to 22 Nov 2026), comments in
`patch-night/PatchNight.ps1`, `server-settings/Apply-ServerSettings.ps1`, `vm/Install-WildcardServer.ps1`,
`.github/workflows/build-worldserver.yml`, the `patches/*.ps1` headers, `docs/agents/context/*.md`,
`docs/enchant-restoration.md`, `README.md`, `CHANGES.md`, `signup/README.md`. Nothing here was observed on the VM:
log lines quoted are the ones the scripts print.

Not verified, and how to verify: what `Core\Crashes\` files contain for row S2 (open the newest file); whether
`SkipCinematics = 2` cured the first-login crash (row S10: ask James or test); the exact PowerShell lines in this file
(run them on the VM; all are read-only).

Re-verify what may drift:

```bash
# New failures since this table was written (add rows for them)
git log --all --no-merges --since=2026-11-22 -i --grep='fix\|fail\|crash\|revert\|undo\|stop' --format='%h %ad %s' --date=short
# Anchor failure messages still read "Core changed / CoA changed / SQUID changed / SQUID's bots changed / ..."
grep -ho "throw ['\"][A-Za-z' -]* changed" patches/*.ps1 | sort | uniq -c
# Messages quoted from patch night still exist
grep -n "does not read cleanly\|came up on core\|stopped within a minute\|kept our patched world server\|Enchant fix" patch-night/PatchNight.ps1
# The build's only run-time check, the response-file flag and the automatic rebuild rule
grep -n "worldserver.exe\" --version\|CMAKE_NINJA_FORCE_RESPONSE_FILE\|INPUTS=" .github/workflows/build-worldserver.yml
# Patch night time as registered by default
grep -n "Time = \|WarnMinutes = \|Nightly Restart" patch-night/Register-PatchNight.ps1
# Bot wake settings (trap 9) and the level cap (row C2)
grep -n "BotActiveAloneForceWhen\|MaxPlayerLevel" server-settings/server-settings.txt
# Row C3: is the repair commit pushed after PR #218 on main yet? (rc 1 = still missing)
git merge-base --is-ancestor d9aa1b0 origin/main; echo $?
# Which files use Windows line endings (row G3)
for f in $(git ls-files '*.ps1' '*.cmd' '*.py' '*.sql'); do grep -q $'\r$' "$f" && echo "CRLF $f"; done
# Row count of the table
grep -c '^| [A-Z][0-9]' .claude/skills/wildcard-debugging-playbook/references/symptom-table.md
```

To add a row: reproduce or read the fix commit, write symptom, cause, the one check that tells, the fix route and
the hash; put it in the layer's section with the next free ID; never reuse an ID.
