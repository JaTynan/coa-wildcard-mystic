## 3. Where the files are, and getting them
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


The files live on the VM. Sessions with VM access read them in place.

**Python on the VM.** The repo already depends on the manager's bundled Python at
`C:\Games\CoA Server\Runtime\python\python.exe`: `PatchNight.ps1` runs `launcher_bridge.py` with it (`$python`,
near the top of the script) and the sign-up service is registered with it
(`signup/Register-WildcardSignup.ps1`, which stops with "No manager Python" if it is missing). Use that
interpreter. Its version was not read on 2026-11-22 (UNVERIFIED); the scripts avoid anything newer than 3.8, and
`selftest.py` settles it in ten seconds.

**Copying off the VM** (when you would rather analyse elsewhere): copy, never move, and leave these behind
because of size: `world-console.log` (2.99 GB on 22 Nov), `auth-console.log` (32 MB), `Server.log` (21 MB).
The useful set is small: `Timing.log`, `perf\*.csv`, `mysql-slow.log`, `console-history.txt`, `Errors.log`,
`squidbot\runs.jsonl`, plus `patch-night\patch-night.log`, `patch-night\last-run.txt` and
`server-settings\settings-report.txt`. Files being written can be copied; the last record may be cut off (the
scripts count it and carry on).

**Do not commit real logs to the repository.** It is public; logs carry character names, account-level detail
and the machine name. Short excerpts to show a format are fine.
