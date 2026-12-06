## 1. The one-page model
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


```
GitHub main: server-settings/server-settings.txt        (the only place a value is changed)
        |  patch night downloads main.zip at every run (FetchRepo) and overwrites the VM copy
        v
VM: C:\Games\CoA Server\server-settings\server-settings.txt
        |  Apply-ServerSettings.ps1 -Unattended   (during the countdown, server still up)
        v
VM: Core\configs\*.conf  and  Settings\worldserver.conf.template / authserver.conf.template
        |  world server restarts and reads its config files
        v
running server.   Checks written to server-settings\settings-report.txt
```

- **Nothing is edited on the running server by hand** (CHANGES.md, first paragraph). A value changed in a config
  file on the VM is put back at the next start, and a `server-settings.txt` edited on the VM is overwritten by the
  next download from GitHub (`FetchRepo`, patch-night/PatchNight.ps1:220-238).
- **Merging a settings change to `main` deploys it.** It goes live at the next patch night (4:00 am restart), with no build
  (times and the go-live table: `wildcard-run-and-operate`, "When does my merged change go live?").
- **A setting only does something if the installed program reads it.** A line for an option our patch adds is
  ignored without complaint by a build that does not have the patch yet. The catalogue gives each option's first
  build.
