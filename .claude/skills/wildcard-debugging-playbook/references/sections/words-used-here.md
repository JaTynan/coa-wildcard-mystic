## Words used here
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- **Manager**: CF-Server-Manager, the program that installs and updates the official CoA server on the VM.
- **Official server**: the world server program the manager installs. **Patched server**: ours, built by GitHub
  Actions from the same source plus `patches/`.
- **Core**: the server's C++ source (CoA's fork of AzerothCore). A **core revision** is its commit, printed on line 1
  of `Server.log`.
- **Anchor**: the exact piece of upstream source text a patch script searches for before editing. If it is not found
  exactly once the build stops on purpose.
- **Patch night**: `patch-night/PatchNight.ps1` on the VM. One scheduled run, daily at 3:30 am (restart
  4:00 am), which also installs a new build. Schedule: `wildcard-run-and-operate`.
- **SQUID's bots**: the mod-playerbots module that runs the roughly 750 random bots.
- **Wildcard Hero**: the realm's classless character, class id 10.
- **Proc**: an effect that fires when something else happens (a hit, a cast).
- Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.
