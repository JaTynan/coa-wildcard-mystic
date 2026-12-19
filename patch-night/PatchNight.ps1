<#
Patch night: keeps the server on the patched world server and James's settings, unattended.

Run by two scheduled tasks (Register-PatchNight.cmd): the weekly patch night (Tuesday 11 pm), which also installs a
new patched build, and the nightly restart (counts down from 3:30 am, restarts at 4 am), which applies this repository's
fixes and settings but leaves new builds for Tuesday. Or by hand (Run-PatchNight-Now.cmd).

  1. Finds which manager release is installed (from the official world server's revision).
  2. Looks for this repository's patched build of that release (GitHub Releases).
  3. Downloads this repository's current server-settings (edit them on GitHub, they apply here).
  4. Warns players in game and, during the countdown, downloads and unpacks the patched build and writes the
     settings (staged: the server stays up for all of that). Then restarts only the world server (MySQL and the
     auth server keep running), installs the build if it is new, starts it and checks it came up on the expected
     build. Console logs are dated per run (newest 3 kept); the downtime is written to the log.
  5. If the patched server does not come up, puts the official one back and starts that.

Everything is written to patch-night.log next to this script; last-run.txt holds the outcome
of the latest run. The manager's own Update button stays manual: click it any time before
patch night and this picks the new release up. Use at your own risk.
#>
param(
    [string] $Server = 'C:\Games\CoA Server',
    [string] $Repo = 'JaTynan/coa-wildcard-mystic',
    [string] $Client = 'F:\CoAClient',
    [int] $WarnMinutes = 10,
    [switch] $Unattended,
    # The nightly restart: apply fixes and settings, but leave a new patched build for the weekly patch night
    [switch] $NoInstall,
    # Start-Server.cmd: only apply the local settings and start the server (keeps SQUID's bots on Wildcard)
    [switch] $StartOnly,
    # Rebuild-WildcardBots.cmd: remove the non-Hero bots of the Wildcard realm, then start (SQUID creates Heroes)
    [switch] $RebuildWildcardBots,
    # Set when this script restarted itself after downloading a newer copy of itself
    [switch] $Updated
)
$ErrorActionPreference = 'Stop'
# Speed (22 Nov): Windows PowerShell 5.1 redraws a progress bar for every block it downloads, which made
# Invoke-WebRequest crawl (the 38 MB build took 2 minutes 20, the 25 MB DragonUI addon 8 minutes). No bar, same files.
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$here = $PSScriptRoot
$work = Join-Path $here 'work'
$logFile = Join-Path $here 'patch-night.log'
$lastRun = Join-Path $here 'last-run.txt'
New-Item -ItemType Directory -Force -Path $work | Out-Null

$core = Join-Path $Server 'Core'
$configs = Join-Path $core 'configs'
$live = Join-Path $core 'worldserver.exe'
$official = Join-Path $core 'worldserver.official.exe'
$marker = Join-Path $core 'worldserver.patched.txt'
$releaseRecord = Join-Path $core 'worldserver.patched-release.txt'
$python = Join-Path $Server 'Runtime\python\python.exe'
$manage = Join-Path $Server 'Scripts\manage.py'
$bridge = Join-Path $here 'launcher_bridge.py'
$serverLog = Join-Path $core 'Logs\Server.log'
$settingsDir = Join-Path $Server 'server-settings'
$headers = @{ 'User-Agent' = 'coa-patch-night' }

function Log([string] $message, [string] $level = 'INFO') {
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $level, $message
    Add-Content -Path $logFile -Value $line
    $colour = @{ INFO = 'Gray'; OK = 'Green'; WARN = 'Yellow'; FAIL = 'Red' }[$level]
    Write-Host $line -ForegroundColor $colour
}

function Finish([string] $outcome, [int] $code) {
    $level = if ($code) { 'FAIL' } else { 'OK' }
    # Players were warned but preparing failed before the stop: the server stays up, so say so in game.
    if ($code -and $script:announced -and -not $script:stopping -and (WorldRunning)) {
        try { Ra 'announce Nightly restart cancelled: the server stays up.' | Out-Null } catch { }
    }
    Log $outcome $level
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm')  $outcome" | Set-Content -Path $lastRun -Encoding utf8
    Log '---- patch night finished ----'
    if (-not $Unattended) { Write-Host ''; Read-Host 'Press Enter to close' | Out-Null }
    exit $code
}

trap { Finish "Stopped with an unexpected error: $_" 1 }

function Revision([string] $exe) {
    # "AzerothCore rev. a76415e00eba+ 2026-10-28 ..." -> a76415e00eba
    $ErrorActionPreference = 'Continue'
    $text = (& $exe --version 2>&1 | Out-String)
    if ($LASTEXITCODE) { return $null }
    if ($text -match 'rev\.\s+([0-9a-f]{7,40})') { return $Matches[1] }
    return $null
}

function OfficialExe {
    # The live program is ours when it matches the hash Install.cmd recorded; the official one is then the saved copy.
    if ((Test-Path $marker) -and (Test-Path $official) -and
        ((Get-Content $marker -Raw).Trim() -eq (Get-FileHash $live).Hash)) { return $official }
    return $live
}

$script:callNumber = 0
function Invoke-Quiet([string] $file, [string[]] $arguments, [string] $stdin, [int] $minutes) {
    # Waits for this process only: Start-Process -Wait would also wait for the world server it starts,
    # which keeps running. Each call gets its own output files, since a started server can keep them open.
    $script:callNumber++
    $base = Join-Path $work ('call{0}' -f $script:callNumber)
    Set-Content -Path "$base.in" -Value $stdin -Encoding ascii
    $proc = Start-Process -FilePath $file -WorkingDirectory $Server -WindowStyle Hidden -PassThru `
        -ArgumentList $arguments -RedirectStandardInput "$base.in" -RedirectStandardOutput "$base.out" -RedirectStandardError "$base.err"
    $null = $proc.Handle   # keeps the exit code readable after the process ends
    if (-not $proc.WaitForExit($minutes * 60000)) {
        return @{ Code = -1; Text = "Timed out after $minutes minutes." }
    }
    $text = ((Get-Content "$base.out" -Raw -ErrorAction SilentlyContinue) + "`n" +
             (Get-Content "$base.err" -Raw -ErrorAction SilentlyContinue)).Trim()
    return @{ Code = $proc.ExitCode; Text = $text }
}

function Launcher([string] $verb, [string] $stdin = '', [int] $minutes = 5) {
    # The same way the manager runs its launcher: Runtime python, its bridge, Scripts\manage.py <verb>.
    return Invoke-Quiet $python @('-B', "`"$bridge`"", "`"$manage`"", $verb) $stdin $minutes
}

function Ra([string] $command) {
    $result = Launcher 'ra-once' $command
    return $result.Text
}

function WorldRunning { [bool] (Get-Process worldserver -ErrorAction SilentlyContinue) }

# Whether the world accepts players yet (its game port answers). While it is still loading nobody can be on it.
function WorldAcceptsPlayers {
    $port = 8085
    try { $port = [int] (Get-Content (Join-Path $Server 'Settings\repack.json') -Raw | ConvertFrom-Json).worldPort } catch { }
    $client = New-Object Net.Sockets.TcpClient
    try {
        $pending = $client.BeginConnect('127.0.0.1', $port, $null, $null)
        if ($pending.AsyncWaitHandle.WaitOne(2000) -and $client.Connected) { $client.EndConnect($pending); return $true }
        return $false
    }
    catch { return $false }
    finally { $client.Close() }
}

function StopServer {
    if (-not (WorldRunning)) { Log 'Server is already stopped.'; return }
    $result = Launcher 'stop-all'
    if ($result.Code) { throw "stop-all failed: $($result.Text)" }
    $deadline = (Get-Date).AddMinutes(5)
    while ((WorldRunning) -and (Get-Date) -lt $deadline) { Start-Sleep -Seconds 5 }
    if (WorldRunning) { throw 'The world server did not stop within 5 minutes.' }
    Log 'Server stopped.'
}

function MonitorWasOn {
    # What the RUNNING server started with: read before tonight's settings rewrite the configs (finding of the #286
    # review). The bot performance monitor must be on in playerbots.conf, and a `playerbots` logger at info level or
    # more must exist in worldserver.conf, or the table is dropped (the root logger is at error level). The last line
    # of a key wins, as for the server and the settings kit.
    try {
        $conf = Join-Path $configs 'modules\playerbots.conf'
        $world = Join-Path $configs 'worldserver.conf'
        if (-not (Test-Path $conf) -or -not (Test-Path $world)) { return $false }
        $on = @(Select-String -Path $conf -Pattern '^\s*AiPlayerbot\.PerfMonEnabled\s*=\s*"?(\w+)"?' | Select-Object -Last 1)
        if (-not $on -or $on[0].Matches[0].Groups[1].Value -notmatch '^(1|true)$') { return $false }
        $logger = @(Select-String -Path $world -Pattern '^\s*Logger\.playerbots\s*=\s*(\d+)' | Select-Object -Last 1)
        if (-not $logger -or [int] $logger[0].Matches[0].Groups[1].Value -lt 4) {
            Log 'The bot performance monitor is on but no playerbots logger at info level exists; the table would be lost, so it is not asked for.' 'WARN'
            return $false
        }
        return $true
    } catch { return $false }
}

function DumpBotPerformance {
    # Lag work (James, 27 Nov): on a monitor night, ask the world for SQUID's bot performance table (the slowest and
    # total time of every bot action, trigger, value and bot-manager job since the start) just before the stop. Only
    # when MonitorWasOn said so before the settings were rewritten. Read-only; never stops the restart.
    if (-not $script:perfMonWasOn) { return }
    try {
        $perfLog = Join-Path $core 'Logs\Playerbots.log'
        $before = if (Test-Path $perfLog) { (Get-Item $perfLog).Length } else { 0 }
        $lastRow = '-\s+Total\s+:\s+Total\s*$'
        $rowsBefore = if (Test-Path $perfLog) { @(Select-String -Path $perfLog -Pattern $lastRow).Count } else { 0 }
        # The console runs the command on the world thread and queues it ahead of the shutdown. When it works it
        # answers nothing (the table goes to the log), so any reply text is an error. 2 minutes at most.
        $result = Launcher 'ra-once' 'playerbots pmon' 2
        if ($result.Code -or $result.Text.Trim()) { Log "The bot performance table was not confirmed: $($result.Text.Trim())" 'WARN'; return }
        # The world writes the table line by line for several seconds after the command returns: the copy of 10 Dec,
        # taken after a fixed 5 s, stopped partway through it. Wait for the table's last row, the sum of the "Total"
        # group (SQUID PerfMonitor::PrintStats prints its groups in a fixed order and that one last), 2 minutes at most.
        $deadline = (Get-Date).AddMinutes(2)
        $complete = $false
        while (-not $complete -and (Get-Date) -lt $deadline) {
            Start-Sleep -Seconds 2
            $complete = (Test-Path $perfLog) -and @(Select-String -Path $perfLog -Pattern $lastRow).Count -gt $rowsBefore
        }
        $written = (Test-Path $perfLog) -and (Get-Item $perfLog).Length -gt $before -and (Select-String -Path $perfLog -Pattern 'TOTAL BOT' -SimpleMatch -Quiet)
        if ($written -and -not $complete) { Log 'The bot performance table has no last row after 2 minutes; keeping the part that was written.' 'WARN' }
        if ($written) {
            # The world server empties Playerbots.log when it starts again (the table of 29 Nov was lost that way),
            # so keep a copy beside the performance counters before the stop.
            $kept = Join-Path $core ("Logs\perf\bot-performance-{0}.log" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
            New-Item -ItemType Directory -Force -Path (Split-Path $kept) | Out-Null
            Copy-Item $perfLog $kept -Force
            Log "Bot performance table written to $perfLog and kept as $kept."
        }
        else { Log "Asked for the bot performance table, but $perfLog shows no new table." 'WARN' }
    } catch { Log "Could not ask for the bot performance table: $_" 'WARN' }
}

function StopWorld {
    # Staged patch night (22 Nov): only the world server restarts. MySQL and the auth server keep running, so the
    # database keeps its cache warm and does not shut down and start again (server-settings never change their
    # configs). The same console command the manager's Stop All sends; if the world does not go, Stop All does it.
    if (-not (WorldRunning)) { Log 'Server is already stopped.'; return }
    Ra 'server shutdown 1s 0' | Out-Null
    $deadline = (Get-Date).AddMinutes(2)
    while ((WorldRunning) -and (Get-Date) -lt $deadline) { Start-Sleep -Seconds 2 }
    if (WorldRunning) { Log 'The world server did not stop from its console; stopping everything with the manager.' 'WARN'; StopServer; return }
    Log 'World server stopped (MySQL and the auth server keep running).'
}

function StartsSwitchedOn([string] $toc) {
    # An addon marked "off" in third-party-addons.txt whose installed .toc would still load it for a character that
    # has never ticked or unticked it (no DefaultState: disabled line, and not LoadOnDemand).
    try { $text = [IO.File]::ReadAllText($toc) } catch { return $false }
    return ($text -notmatch '(?im)^##\s*LoadOnDemand:\s*1\s*$') -and
        ($text -notmatch '(?im)^##\s*DefaultState:\s*disabled\s*$')
}

function ParsesCleanly([string] $path) {
    $tokens = $null; $errors = $null
    [void] [System.Management.Automation.Language.Parser]::ParseFile($path, [ref] $tokens, [ref] $errors)
    return -not $errors
}

function SaveConsoleHistory([string] $console) {
    # Every server start banner and slow-update line from the world console, once, into console-history.txt (to
    # compare update times before and after the 19 Nov core update). Line numbers are kept so the order is clear.
    $history = Join-Path $core 'Logs\console-history.txt'
    if (-not (Test-Path $console) -or (Test-Path $history)) { return }
    try {
        $reader = [IO.StreamReader]::new([IO.File]::Open($console, 'Open', 'Read', 'ReadWrite'))   # may still be written
        $writer = [IO.StreamWriter]::new($history)
        $n = 0
        while ($null -ne ($line = $reader.ReadLine())) {
            $n++
            if ($line.Contains('AzerothCore rev.') -or $line.Contains('Update time diff') -or $line.Contains('World Initialized')) {
                $writer.WriteLine("${n}: $line")
            }
        }
        $writer.Close(); $reader.Close()
        Log "Console history: start banners and slow updates from $n lines saved to $history."
    } catch { Log "Could not read the console history: $_" 'WARN' }
}

function RotateConsoleLogs {
    # The manager appends each start's console output to world-console.log and auth-console.log forever (3 GB by
    # 22 Nov). Once, they are cleared (the history above saved first); from then on each run's file is renamed with
    # the date and the newest 3 are kept. A file a running server still holds (the auth server's) is left for later.
    $logs = Join-Path $core 'Logs'
    $clearedMark = Join-Path $here 'console-logs-cleared.txt'
    $firstTime = -not (Test-Path $clearedMark)
    foreach ($name in 'world-console', 'auth-console') {
        $file = Join-Path $logs "$name.log"
        if (Test-Path $file) {
            try {
                if ($firstTime) {
                    if ($name -eq 'world-console') { SaveConsoleHistory $file }
                    $size = [int] ((Get-Item $file).Length / 1MB)
                    Remove-Item $file -Force -ErrorAction Stop
                    Log "Cleared $name.log ($size MB), once; from now on each run's console log is dated and the newest 3 kept."
                } else {
                    Move-Item $file (Join-Path $logs ('{0}-{1}.log' -f $name, (Get-Date -Format 'yyyy-MM-dd_HHmmss'))) -Force -ErrorAction Stop
                }
            } catch { Log "Left $name.log as it is for now (in use): $($_.Exception.Message)" }
        }
        Get-ChildItem $logs -Filter "$name-*.log" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
            Select-Object -Skip 3 | Remove-Item -Force -ErrorAction SilentlyContinue
    }
    if ($firstTime -and -not (Test-Path (Join-Path $logs 'world-console.log'))) {
        (Get-Date -Format 'yyyy-MM-dd HH:mm') | Set-Content -Path $clearedMark -Encoding ascii
    }
}

function FetchRepo {
    # Downloads this repository's main branch: the current server-settings (edit them on GitHub, they apply here),
    # the newest installer (returned), and the newest patch-night scripts, used from the next run on.
    try {
        $zip = Join-Path $work 'repo.zip'
        Invoke-WebRequest -Uri "https://github.com/$Repo/archive/refs/heads/main.zip" -OutFile $zip -Headers $headers -UseBasicParsing
        $repoDir = Join-Path $work 'repo'
        if (Test-Path $repoDir) { Remove-Item $repoDir -Recurse -Force }
        Expand-Archive -Path $zip -DestinationPath $repoDir -Force
        $repoRoot = Get-ChildItem $repoDir -Directory | Select-Object -First 1 | ForEach-Object { $_.FullName }
        $fresh = Join-Path $repoRoot 'server-settings'
        if (Test-Path (Join-Path $fresh 'server-settings.txt')) {
            New-Item -ItemType Directory -Force -Path $settingsDir | Out-Null
            # A settings script from GitHub that does not read cleanly is not used; the current copy stays.
            Get-ChildItem $fresh -File | Where-Object { $_.Extension -ne '.ps1' -or (ParsesCleanly $_.FullName) -or
                $(Log "$($_.Name) from GitHub does not read cleanly; keeping the current copy." 'WARN'; $false) } |
                Copy-Item -Destination $settingsDir -Force
            Log 'Downloaded the current server-settings from GitHub.'
        }
        # The newest Wildcard addons (WildcardEnchants, WildcardMastery, ...) into the VM's client folder, so the
        # launcher takes them to every player.
        $addons = Join-Path $Client 'Interface\AddOns'
        if (Test-Path $addons) {
            foreach ($addon in Get-ChildItem (Join-Path $repoRoot 'addon') -Directory -ErrorAction SilentlyContinue) {
                Copy-Item $addon.FullName $addons -Recurse -Force
                Log "Updated the $($addon.Name) addon in $addons."
            }
            # Addon folders renamed in the repo (WildcardQuietLogin became !WildcardQuietLogin on 19 Dec 2026 so it
            # loads first); the old copy would load as a second addon.
            foreach ($retired in @('WildcardQuietLogin')) {
                $old = Join-Path $addons $retired
                if (Test-Path -LiteralPath $old) {
                    try { Remove-Item -LiteralPath $old -Recurse -Force; Log "Removed the retired $retired addon from $addons." }
                    catch { Log "Could not remove the retired $retired addon from ${addons}: $($_.Exception.Message)" 'WARN' }
                }
            }
        }
        # Third-party addons for everyone (addon\third-party-addons.txt), each pinned to a commit of its own GitHub
        # repository, downloaded only when its pin changes, a folder is missing or an "off" addon's .toc would load it;
        # only the listed folders are copied.
        $thirdParty = Join-Path $repoRoot 'addon\third-party-addons.txt'
        if ((Test-Path $addons) -and (Test-Path $thirdParty)) {
            $pinsFile = Join-Path $here 'third-party-addons.json'
            $pins = @{}
            if (Test-Path $pinsFile) {
                (Get-Content $pinsFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $pins[$_.Name] = $_.Value }
            }
            foreach ($line in Get-Content $thirdParty) {
                if ($line -match '^\s*(#|$)') { continue }
                $parts = @($line -split '\|' | ForEach-Object { $_.Trim() })
                if ($parts.Count -lt 3 -or $parts[1] -notmatch '^[0-9a-f]{40}$') { Log "Skipped a third-party addon line: $line" 'WARN'; continue }
                $source = $parts[0]; $commit = $parts[1]
                $folders = @($parts[2] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                $targets = @($folders | ForEach-Object { ($_ -split '=')[0].Trim() })
                $missing = @($targets | Where-Object { -not (Test-Path (Join-Path $addons $_)) })
                $off = $parts.Count -ge 4 -and $parts[3] -eq 'off'
                # An addon installed before its "off" marker was read (or by an older copy of this script) is
                # installed again, so it gets its DefaultState line.
                $switchedOn = @(if ($off) { $targets | Where-Object { StartsSwitchedOn (Join-Path $addons "$_\$_.toc") } })
                if ($pins[$source] -eq $commit -and $missing.Count -eq 0 -and $switchedOn.Count -eq 0) { continue }
                try {
                    $name = ($source -split '/')[-1]
                    $addonZip = Join-Path $work "addon-$name.zip"
                    $addonDir = Join-Path $work "addon-$name"
                    Invoke-WebRequest -Uri "https://github.com/$source/archive/$commit.zip" -OutFile $addonZip -UseBasicParsing
                    if (Test-Path $addonDir) { Remove-Item $addonDir -Recurse -Force }
                    Expand-Archive -Path $addonZip -DestinationPath $addonDir -Force
                    $root = Get-ChildItem $addonDir -Directory | Select-Object -First 1 | ForEach-Object { $_.FullName }
                    foreach ($folder in $folders) {
                        $target = ($folder -split '=')[0].Trim()
                        $from = if ($folder -match '=\s*\.\s*$') { $root } else { Join-Path $root $target }
                        if (-not (Test-Path (Join-Path $from "$target.toc"))) { throw "no $target.toc in $source" }
                        $to = Join-Path $addons $target
                        if ($off) {
                            $toc = Join-Path $from "$target.toc"
                            $tocText = [IO.File]::ReadAllText($toc)
                            if ($tocText -notmatch '(?im)^##\s*LoadOnDemand:\s*1\s*$') {
                                $tocText = $tocText -replace '(?im)^##\s*DefaultState:.*\r?\n?', ''
                                [IO.File]::WriteAllText($toc, "## DefaultState: disabled`r`n" + $tocText)
                            }
                        }
                        if (Test-Path $to) { Remove-Item $to -Recurse -Force }
                        Copy-Item $from $to -Recurse -Force
                    }
                    $pins[$source] = $commit
                    Log "Installed the third-party addon(s) $($targets -join ', ') from $source at $($commit.Substring(0, 7)) in $addons."
                } catch {
                    Log "Could not install the third-party addon(s) from ${source}: $($_.Exception.Message)" 'WARN'
                } finally {
                    Remove-Item $addonZip, $addonDir -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
            $pins | ConvertTo-Json | Set-Content $pinsFile
        }
        # Mystic Enchant fixes (SQL), applied to the world database before every start.
        $fixes = Join-Path $repoRoot 'sql\enchants'
        $local = Join-Path $here 'enchants'
        if (Test-Path $fixes) {
            if (Test-Path $local) { Remove-Item $local -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $local | Out-Null
            Copy-Item (Join-Path $fixes '*.sql') $local -Force
            Log "Downloaded $(@(Get-ChildItem $local -Filter *.sql).Count) Mystic Enchant fix file(s)."
        }
        # Characters-database data (the Archetypes window's example builds), applied before every start.
        $characterData = Join-Path $repoRoot 'sql\characters'
        $localCharacterData = Join-Path $here 'characters'
        if (Test-Path $characterData) {
            if (Test-Path $localCharacterData) { Remove-Item $localCharacterData -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $localCharacterData | Out-Null
            Copy-Item (Join-Path $characterData '*.sql') $localCharacterData -Force
            Log "Downloaded $(@(Get-ChildItem $localCharacterData -Filter *.sql).Count) characters-database file(s)."
        }
        # The friends' launcher and download site (published by PublishFriendsSite once Setup-WildcardSite has run).
        $launcher = Join-Path $repoRoot 'launcher'
        $localLauncher = Join-Path $here 'launcher'
        if (Test-Path $launcher) {
            if (Test-Path $localLauncher) { Remove-Item $localLauncher -Recurse -Force }
            Copy-Item $launcher $localLauncher -Recurse -Force
        }
        # The client patch's builders (RebuildClientPatch rebuilds patch-ZZW.MPQ from them when they change).
        $clientPatch = Join-Path $repoRoot 'client-patch'
        $localClientPatch = Join-Path $here 'client-patch'
        if (Test-Path $clientPatch) {
            if (Test-Path $localClientPatch) { Remove-Item $localClientPatch -Recurse -Force }
            Copy-Item $clientPatch $localClientPatch -Recurse -Force
        }
        # AI chat for bots (mod-ollama-chat): its config template and characters-database tables.
        $chat = Join-Path $repoRoot 'ollama-chat'
        $localChat = Join-Path $here 'ollama-chat'
        if (Test-Path $chat) {
            if (Test-Path $localChat) { Remove-Item $localChat -Recurse -Force }
            Copy-Item $chat $localChat -Recurse -Force
        }
        # Area loot (mod-aoe-loot): its config template.
        $aoeLoot = Join-Path $repoRoot 'aoe-loot'
        $localAoeLoot = Join-Path $here 'aoe-loot'
        if (Test-Path $aoeLoot) {
            if (Test-Path $localAoeLoot) { Remove-Item $localAoeLoot -Recurse -Force }
            Copy-Item $aoeLoot $localAoeLoot -Recurse -Force
        }
        # The friends' sign-up page; restart it so it runs the new copy (once Register-WildcardSignup has set it up).
        $signup = Join-Path $repoRoot 'signup'
        $localSignup = Join-Path $here 'signup'
        if (Test-Path $signup) {
            $task = Get-ScheduledTask -TaskName 'Wildcard Sign-up' -ErrorAction SilentlyContinue
            if ($task) { Stop-ScheduledTask -TaskName 'Wildcard Sign-up' -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2 }
            if (Test-Path $localSignup) { Remove-Item $localSignup -Recurse -Force }
            Copy-Item $signup $localSignup -Recurse -Force
            if ($task) { Start-ScheduledTask -TaskName 'Wildcard Sign-up' -ErrorAction SilentlyContinue }
        }
        $scripts = Join-Path $repoRoot 'patch-night'
        if (Test-Path (Join-Path $scripts 'PatchNight.ps1')) {
            # A mistake merged during the day must not take the server down at night: the new scripts replace the
            # current ones only if every one of them reads cleanly.
            $broken = @(Get-ChildItem $scripts -Filter '*.ps1' -File | Where-Object { -not (ParsesCleanly $_.FullName) })
            if ($broken.Count) {
                Log "The patch-night script(s) $(($broken | ForEach-Object { $_.Name }) -join ', ') from GitHub do not read cleanly; keeping the current copies." 'WARN'
            } else {
                Get-ChildItem $scripts -File | Copy-Item -Destination $here -Force
                Log 'Updated the patch-night scripts from GitHub (used from the next run).'
            }
        }
        return (Join-Path $repoRoot 'vm\Install-WildcardServer.ps1')
    } catch {
        Log "Cannot download from GitHub ($($_.Exception.Message)); using the local copies." 'WARN'
        return $null
    }
}

function Sql([string] $query) {
    $mysql = Join-Path $Server 'mysql\bin\mysql.exe'
    $ini = Join-Path $Server 'mysql\admin-client.ini'
    return Invoke-Quiet $mysql @("--defaults-file=`"$ini`"", '--batch', '--skip-column-names') $query 2
}

function ApplyEnchantFixes {
    # Runs each file in patch-night\enchants, in name order, against the active realm's world database.
    KeepCardsWithClientPatch
    $files = @(Get-ChildItem (Join-Path $here 'enchants') -Filter *.sql -ErrorAction SilentlyContinue | Sort-Object Name)
    if (-not $files.Count) { return }
    $db = 'acore_world'
    $conf = Join-Path $configs 'worldserver.conf'
    if (Test-Path $conf) {
        $line = Select-String -Path $conf -Pattern '^\s*WorldDatabaseInfo\s*=' | Select-Object -Last 1
        if ($line -and $line.Line -match '"([^"]*)"') { $parts = $Matches[1] -split ';'; if ($parts.Count -ge 5) { $db = $parts[4] } }
    }
    $mysql = Join-Path $Server 'mysql\bin\mysql.exe'
    $ini = Join-Path $Server 'mysql\admin-client.ini'
    foreach ($file in $files) {
        $result = Invoke-Quiet $mysql @("--defaults-file=`"$ini`"", "--database=$db", '--batch') (Get-Content $file.FullName -Raw) 5
        if ($result.Code) { Log "Enchant fix $($file.Name) failed: $($result.Text)" 'WARN' } else { Log "Applied enchant fix $($file.Name) to $db." }
    }
}

function ApplyCharacterData {
    # Runs each file in patch-night\characters, in name order, against the active realm's characters database.
    # The files are safe to run on every start (scripts/archetype_builds.py writes the example builds that way).
    $files = @(Get-ChildItem (Join-Path $here 'characters') -Filter *.sql -ErrorAction SilentlyContinue | Sort-Object Name)
    if (-not $files.Count) { return }
    # Wildcard only: the example builds replace the core's CoA builds, which the CoA realm still uses.
    $db = DatabaseName 'CharacterDatabaseInfo' 'acore_characters'
    if ($db -ne 'acore_characters_wildcard') { Log "Skipped the characters-database files: $db is not the Wildcard characters database."; return }
    $mysql = Join-Path $Server 'mysql\bin\mysql.exe'
    $ini = Join-Path $Server 'mysql\admin-client.ini'
    foreach ($file in $files) {
        $result = Invoke-Quiet $mysql @("--defaults-file=`"$ini`"", "--database=$db", '--batch') (Get-Content $file.FullName -Raw) 5
        if ($result.Code) { Log "Characters-database file $($file.Name) failed: $($result.Text)" 'WARN' } else { Log "Applied characters-database file $($file.Name) to $db." }
    }
}

function PrepareAoeLoot {
    # mod-aoe-loot (in builds from 17 Dec on) reads its settings on every loot window and logs an error for each one
    # missing, so its config must exist. Keeps the template current and creates the config from it if there is none,
    # without the module's login line; server-settings.txt then sets this server's values from the next start.
    $dist = Join-Path $here 'aoe-loot\mod_aoe_loot.conf.dist'
    $modules = Join-Path $configs 'modules'
    if (-not ((Test-Path $dist) -and (Test-Path $modules))) { return }
    Copy-Item $dist $modules -Force
    $conf = Join-Path $modules 'mod_aoe_loot.conf'
    if (-not (Test-Path $conf)) {
        $lines = @(Get-Content $dist) -replace '^\s*AOELoot\.Message\s*=.*', 'AOELoot.Message = 0'
        [IO.File]::WriteAllLines($conf, [string[]] $lines)
        Log 'Created mod_aoe_loot.conf from its template, login message off.'
    }
}

function PrepareOllamaChat {
    # mod-ollama-chat (in builds from 5 Nov on). Keeps its config template current and creates a config with the
    # module switched off if there is none (its built-in default is on). Its tables go into the active realm's
    # characters database, each file once: the files are not safe to run twice, so applied ones are recorded.
    $chat = Join-Path $here 'ollama-chat'
    if (-not (Test-Path $chat)) { return }
    $modules = Join-Path $configs 'modules'
    $dist = Join-Path $chat 'mod_ollama_chat.conf.dist'
    if ((Test-Path $dist) -and (Test-Path $modules)) {
        Copy-Item $dist $modules -Force
        $conf = Join-Path $modules 'mod_ollama_chat.conf'
        if (-not (Test-Path $conf)) {
            $lines = @(Get-Content $dist) -replace '^\s*OllamaChat\.Enable\s*=.*', 'OllamaChat.Enable = 0'
            [IO.File]::WriteAllLines($conf, [string[]] $lines)
            Log 'Created mod_ollama_chat.conf with AI chat switched off.'
        }
    }
    $files = @(Get-ChildItem (Join-Path $chat 'sql-characters') -Filter *.sql -ErrorAction SilentlyContinue | Sort-Object Name)
    if (-not $files.Count) { return }
    $db = 'acore_characters'
    $wconf = Join-Path $configs 'worldserver.conf'
    if (Test-Path $wconf) {
        $line = Select-String -Path $wconf -Pattern '^\s*CharacterDatabaseInfo\s*=' | Select-Object -Last 1
        if ($line -and $line.Line -match '"([^"]*)"') { $parts = $Matches[1] -split ';'; if ($parts.Count -ge 5) { $db = $parts[4] } }
    }
    $mysql = Join-Path $Server 'mysql\bin\mysql.exe'
    $ini = Join-Path $Server 'mysql\admin-client.ini'
    $done = Sql ("CREATE TABLE IF NOT EXISTS ``$db``.wcme_applied_sql (file VARCHAR(255) NOT NULL PRIMARY KEY, applied DATETIME NOT NULL); " +
                 "SELECT file FROM ``$db``.wcme_applied_sql;")
    if ($done.Code) { Log "Cannot check the AI chat tables in $db : $($done.Text)" 'WARN'; return }
    $applied = @($done.Text -split "`r?`n" | Where-Object { $_ })
    foreach ($file in $files) {
        if ($applied -contains $file.Name) { continue }
        $result = Invoke-Quiet $mysql @("--defaults-file=`"$ini`"", "--database=$db", '--batch') (Get-Content $file.FullName -Raw) 5
        if ($result.Code) { Log "AI chat table file $($file.Name) failed: $($result.Text)" 'WARN'; continue }
        $null = Sql "INSERT INTO ``$db``.wcme_applied_sql VALUES ('$($file.Name)', NOW());"
        Log "Applied AI chat table file $($file.Name) to $db."
    }
}

function EnsureWildcardBotNames {
    # SQUID names new bots from playerbots_names in the realm's own characters database. The Wildcard one is
    # left empty ("No more unused names left"), so no Hero bots get created. The name lists are fixed data:
    # copy them from the CoA characters database when the Wildcard ones are missing or empty.
    $realmFile = Join-Path $Server 'Settings\realm-profile.json'
    if (-not (Test-Path $realmFile)) { return }
    $state = Get-Content $realmFile -Raw | ConvertFrom-Json
    if ([string] $state.active -ne 'wildcard' -and -not $state.simultaneous) { return }
    $bots = Join-Path $configs 'modules\playerbots.conf'
    if (-not (Test-Path $bots) -or -not ((Get-Content $bots) -match '^\s*AiPlayerbot\.Enabled\s*=\s*1')) { return }
    foreach ($table in 'playerbots_names', 'playerbots_guild_names', 'playerbots_arena_team_names') {
        $check = Sql ("SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='acore_characters' AND TABLE_NAME='$table')," +
                      "(SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='acore_characters_wildcard' AND TABLE_NAME='$table');")
        if ($check.Code -or $check.Text -notmatch '^(\d+)\s+(\d+)') { Log "Cannot check $table : $($check.Text)" 'WARN'; continue }
        $sourceThere = $Matches[1] -eq '1'; $targetThere = $Matches[2] -eq '1'
        if (-not $sourceThere) { Log "No $table in the CoA characters database to copy." 'WARN'; continue }
        if ($targetThere) {
            $rows = Sql "SELECT COUNT(*) FROM acore_characters_wildcard.$table;"
            if (-not $rows.Code -and $rows.Text.Trim() -ne '0') { continue }
        }
        $copy = Sql ("CREATE TABLE IF NOT EXISTS acore_characters_wildcard.$table LIKE acore_characters.$table; " +
                     "INSERT IGNORE INTO acore_characters_wildcard.$table SELECT * FROM acore_characters.$table; " +
                     "SELECT COUNT(*) FROM acore_characters_wildcard.$table;")
        if ($copy.Code) { Log "Copying $table to Wildcard failed: $($copy.Text)" 'WARN' }
        else { Log "Copied $table to the Wildcard characters database ($($copy.Text.Trim()) rows)." }
    }
}

function DatabaseName([string] $key, [string] $fallback) {
    # The database a worldserver.conf connection points at (WorldDatabaseInfo, CharacterDatabaseInfo).
    $conf = Join-Path $configs 'worldserver.conf'
    if (Test-Path $conf) {
        $line = Select-String -Path $conf -Pattern "^\s*$key\s*=" | Select-Object -Last 1
        if ($line -and $line.Line -match '"([^"]*)"') { $parts = $Matches[1] -split ';'; if ($parts.Count -ge 5) { return $parts[4] } }
    }
    return $fallback
}

function OnActiveRealm {
    # A start must open the active realm's characters. From server 0.261119.114 Scripts\manage.py writes the default
    # databases whatever the realm; launcher_bridge.py puts the active realm's back. Never start the wrong ones.
    $world = DatabaseName 'WorldDatabaseInfo' 'acore_world'
    $chars = DatabaseName 'CharacterDatabaseInfo' 'acore_characters'
    Log "Databases: world $world, characters $chars."
    $profile = Join-Path $Server 'Settings\realm-profile.json'
    $active = if (Test-Path $profile) { (Get-Content $profile -Raw | ConvertFrom-Json).active } else { $null }
    if ($active -eq 'wildcard' -and ($world -ne 'acore_world_wildcard' -or $chars -ne 'acore_characters_wildcard')) {
        Log "The Wildcard realm is active, but worldserver.conf points at $world and $chars; not starting the server. Start it from the manager." 'FAIL'
        return $false
    }
    return $true
}

function EnsureCharacterSpellIndexes {
    # The core "deletes a spell from every character" (DELETE FROM character_spell / character_talent WHERE spell = ?)
    # whenever it is asked to teach a spell that does not exist. CoA teaches every character its hidden Reset Talents
    # spell (14009999) at each login, which the Wildcard world database lacks, so every login (bots included) scanned
    # all ~1.7 million learned-spell rows and held locks for seconds: the 40-second "Retrieving character list".
    # An index on the spell column makes that delete an instant lookup. Added once; later starts see it and skip.
    $chars = DatabaseName 'CharacterDatabaseInfo' 'acore_characters'
    foreach ($table in 'character_spell', 'character_talent') {
        $have = Sql ("SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = '$chars' AND TABLE_NAME = '$table'" +
            " AND INDEX_NAME = 'idx_spell';")
        if ($have.Code) { Log "Could not check the $table index: $($have.Text)" 'WARN'; continue }
        if ($have.Text.Trim() -ne '0') { continue }
        Log "Adding an index on $table.spell (one time; a minute or so on a big table)..."
        $mysql = Join-Path $Server 'mysql\bin\mysql.exe'
        $ini = Join-Path $Server 'mysql\admin-client.ini'
        $added = Invoke-Quiet $mysql @("--defaults-file=`"$ini`"", '--batch') "ALTER TABLE ``$chars``.``$table`` ADD INDEX ``idx_spell`` (``spell``);" 15
        if ($added.Code) { Log "Could not add the $table index: $($added.Text)" 'WARN' } else { Log "Indexed $table.spell." }
    }
}

function AllowCrossFactionFriends {
    # Cross-faction friends are not a config switch in this core: adding a friend of the other faction needs the
    # account permission "two side add friend" (29). Give it to the Player role (199), which every account has, so
    # Alliance and Horde can be friends to match the AllowTwoSide settings (groups, guilds, chat). Safe to repeat.
    $auth = DatabaseName 'LoginDatabaseInfo' 'acore_auth'
    $done = Sql "INSERT IGNORE INTO ``$auth``.rbac_linked_permissions (id, linkedId) VALUES (199, 29);"
    if ($done.Code) { Log "Could not allow cross-faction friends: $($done.Text)" 'WARN' }
}

function SkipUnusedAuctionItems {
    # The auction bot lists everything in item_template, including items players should not be able to buy:
    # leftover developer items named "UNUSED...", and Ascension's Bloodforged and Sanguine PvP gear (extra stats and
    # resilience; on CoA a High-Risk open-world drop, switched off here). Put every such item on the bot's never-list
    # (AuctionHouseBot.DisabledCustomItemIDs), worked out from the world database at each start, and take the
    # Auctioneer's current listings of them down if nobody has bid. Resilience did not exist up to level 60 in the
    # original game, so any level 1-60 item with it counts as that gear. (MySQL refuses a multi-table DELETE with
    # aliases unless a database is selected, hence the USE.)
    # Burning Crusade and Wrath items are skipped too (21 Nov): the realm stops at level 60. The required-level limit
    # in server-settings misses everything with no required level (cloth, ore, herbs, gems, many quest rewards), so an
    # item counts as later-expansion when it needs level 61+, is gear above item level 92 (Naxxramas is the classic
    # top), is a recipe needing skill above 300, or sits in the later games' item numbers (from 21800; gear from
    # 24000) at item level 60 or more, where classic goods stop. The few classic Naxxramas-era goods in that range,
    # and Outland's low-level pearls, are listed by hand. Custom CoA items (100000 and up) only by required level.
    # The ids from the DisabledCustomItemIDs line in server-settings.txt (cut gems, high scrolls) are kept as well.
    $world = DatabaseName 'WorldDatabaseInfo' 'acore_world'
    $chars = DatabaseName 'CharacterDatabaseInfo' 'acore_characters'
    $resilience = (1..10 | ForEach-Object { "stat_type$_ = 35" }) -join ' OR '
    $catalogue = Sql "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = '$world' AND TABLE_NAME = 'coa_bloodforged_catalogue';"
    $fromCatalogue = if ($catalogue.Text.Trim() -eq '1') { " OR entry IN (SELECT entry FROM ``$world``.coa_bloodforged_catalogue)" } else { '' }
    $later = "RequiredLevel > 60 OR (entry < 100000 AND (" +
        "(class IN (2, 4) AND (ItemLevel > 92 OR (entry >= 24000 AND ItemLevel >= 63)))" +
        " OR (class = 9 AND RequiredSkillRank > 300)" +
        " OR (class NOT IN (2, 4, 9) AND ItemLevel >= 60 AND (entry >= 24000 OR (entry >= 21800 AND class IN (0, 1, 3, 6, 7)" +
        " AND entry NOT IN (22233, 22679, 22682, 23162, 23194, 23195, 23196))))" +
        " OR entry IN (24478, 24479)))"
    $skip = "(name LIKE BINARY 'UNUSED%' OR name LIKE BINARY 'Bloodforged %' OR name LIKE BINARY 'Sanguine %'" +
        " OR (RequiredLevel <= 60 AND ($resilience))$fromCatalogue OR $later)"
    # Every item with a 1 for skip, so runs of skipped items can be written as ranges (a few thousand items).
    $found = Sql "SELECT entry, IF($skip, 1, 0) FROM ``$world``.item_template ORDER BY entry;"
    if ($found.Code) { Log "Could not look up the items the auction bot should skip: $($found.Text)" 'WARN'; return }
    $ranges = [Collections.Generic.List[string]]::new()
    $count = 0; $first = $null; $last = $null
    foreach ($row in $found.Text -split "`r?`n") {
        if ($row -notmatch '^(\d+)\s+([01])$') { continue }
        if ($Matches[2] -eq '1') {
            $count++
            if ($null -eq $first) { $first = $Matches[1] }
            $last = $Matches[1]
        } elseif ($null -ne $first) {
            $ranges.Add($(if ($first -eq $last) { $first } else { "$first-$last" })); $first = $null
        }
    }
    if ($null -ne $first) { $ranges.Add($(if ($first -eq $last) { $first } else { "$first-$last" })) }
    if (-not $count) { Log 'No items for the auction bot to skip.'; return }
    $list = Join-Path $settingsDir 'server-settings.txt'
    $fromSettings = ''
    if (Test-Path $list) {
        $line = Get-Content $list | Where-Object { $_ -match '^\s*modules\\mod_ahbot\.conf\s*\|\s*AuctionHouseBot\.DisabledCustomItemIDs\s*=\s*(\S.*)$' } | Select-Object -Last 1
        if ($line -and $line -match '=\s*(\S.*)$') { $fromSettings = $Matches[1].Trim().Trim(',') }
    }
    $conf = Join-Path $configs 'modules\mod_ahbot.conf'
    if (-not (Test-Path $conf)) { Log "No $conf; the auction bot never-list was not set." 'WARN'; return }
    $value = (@($fromSettings) + $ranges | Where-Object { $_ }) -join ','
    $setting = "AuctionHouseBot.DisabledCustomItemIDs = $value"
    $lines = [Collections.Generic.List[string]] @(Get-Content $conf)
    $at = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^\s*AuctionHouseBot\.DisabledCustomItemIDs\s*=') { $at = $i } }
    if ($at -ge 0) { $lines[$at] = $setting } else { $lines.Add($setting) }
    Set-Content -Path $conf -Value $lines -Encoding ASCII
    $removed = Sql ("USE ``$chars``; DELETE ah, ii FROM ``$chars``.auctionhouse ah JOIN ``$chars``.item_instance ii ON ii.guid = ah.itemguid " +
        "JOIN ``$chars``.characters c ON c.guid = ah.itemowner " +
        "WHERE c.name = 'Auctioneer' AND ah.buyguid = 0 AND ii.itemEntry IN (SELECT entry FROM ``$world``.item_template WHERE $skip); SELECT ROW_COUNT();")
    if ($removed.Code) { Log "Could not remove the Auctioneer's listings of skipped items: $($removed.Text)" 'WARN' }
    Log "Auction bot skips $count items (UNUSED, Bloodforged, Sanguine, PvP, Burning Crusade and Wrath) plus the server-settings list; removed listings (rows): $($removed.Text.Trim())."
}

function RepriceAuctionsWhenPricesChange {
    # The auction bot prices an item when it lists it; listings already up keep their old price for up to a day.
    # When the price or level-limit lines in server-settings.txt change, take down the Auctioneer's listings nobody has bid on, so
    # the bot relists everything at the new prices over its next few cycles (about 15 minutes). Runs once per change.
    $list = Join-Path $settingsDir 'server-settings.txt'
    if (-not (Test-Path $list)) { return }
    $prices = @(Get-Content $list | Where-Object { $_ -match '^\s*modules\\mod_ahbot\.conf\s*\|\s*AuctionHouseBot\.(Price|EquipItemUseOrEquipLevelRestrict)' } |
        ForEach-Object { $_.Trim() }) -join "`n"
    $record = Join-Path $core 'ahbot-prices.txt'
    $before = if (Test-Path $record) { (Get-Content $record -Raw).Trim() } else { '' }
    if ($prices -eq $before) { return }
    $chars = DatabaseName 'CharacterDatabaseInfo' 'acore_characters'
    $removed = Sql ("USE ``$chars``; DELETE ah, ii FROM ``$chars``.auctionhouse ah JOIN ``$chars``.item_instance ii ON ii.guid = ah.itemguid " +
        "JOIN ``$chars``.characters c ON c.guid = ah.itemowner WHERE c.name = 'Auctioneer' AND ah.buyguid = 0; SELECT ROW_COUNT();")
    if ($removed.Code) { Log "Could not clear the Auctioneer's listings for the new prices: $($removed.Text)" 'WARN'; return }
    Set-Content -Path $record -Value $prices -Encoding ASCII
    Log "Auction prices changed: removed the Auctioneer's unbid listings (rows: $($removed.Text.Trim())); the bot relists them at the new prices."
}

function StartDiagnostics {
    # Performance diagnosis (21 Nov). Measuring only: nothing here changes how the server runs. Runs once the world
    # is up, so the world server's own counters exist when the counter log starts.
    # 1. Windows counters every 5 seconds: each core's CPU, the processor queue, memory and paging, disk latency and
    #    queue, and the world server's and MySQL's own CPU and memory. One CSV per server start in Core\Logs\perf,
    #    kept 14 days. typeperf needs no admin rights and keeps running after patch night ends; the one from the
    #    previous start is stopped first, since its world server instance has gone.
    # 2. Once: every server start banner and slow-update line from world-console.log (gigabytes, the console since
    #    the realm began) into Core\Logs\console-history.txt, to compare update times before and after the
    #    19 Nov core update. Line numbers are kept so the order is clear.
    $perfDir = Join-Path $core 'Logs\perf'
    New-Item -ItemType Directory -Force -Path $perfDir | Out-Null
    Get-CimInstance Win32_Process -Filter "Name = 'typeperf.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like "*$perfDir*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    $counters = Join-Path $perfDir 'counters.txt'
    @('\Processor(*)\% Processor Time', '\System\Processor Queue Length', '\System\Context Switches/sec',
      '\Memory\Available MBytes', '\Memory\Pages/sec', '\Paging File(_Total)\% Usage',
      '\PhysicalDisk(_Total)\Avg. Disk sec/Read', '\PhysicalDisk(_Total)\Avg. Disk sec/Write',
      '\PhysicalDisk(_Total)\Current Disk Queue Length', '\PhysicalDisk(_Total)\% Idle Time',
      '\Process(worldserver)\% Processor Time', '\Process(worldserver)\Working Set',
      '\Process(worldserver)\Thread Count', '\Process(mysqld)\% Processor Time',
      '\Process(mysqld)\Working Set',
      # 6 Dec: the kernel resources behind error 1450 (30 Nov crash), for the whole VM and for our two processes.
      '\Memory\Pool Nonpaged Bytes', '\Memory\Pool Paged Bytes', '\Memory\Committed Bytes', '\Memory\Commit Limit',
      '\Process(_Total)\Handle Count', '\Process(worldserver)\Handle Count', '\Process(worldserver)\Private Bytes',
      '\Process(worldserver)\Pool Nonpaged Bytes', '\Process(mysqld)\Handle Count', '\Process(mysqld)\Private Bytes',
      '\Process(mysqld)\Pool Nonpaged Bytes') | Set-Content -Path $counters -Encoding ascii
    $out = Join-Path $perfDir ('perf-{0}.csv' -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
    try {
        Start-Process -FilePath 'typeperf.exe' -WindowStyle Hidden `
            -ArgumentList @('-cf', "`"$counters`"", '-si', '5', '-f', 'CSV', '-o', "`"$out`"", '-y') | Out-Null
        Log "Performance counters: every 5 seconds to $out."
    } catch { Log "Could not start the performance counter log: $_" 'WARN' }
    # 3. The busiest processes every 15 seconds (CPU, handles, non-paged pool), any process, so a repeat of the
    #    30 Nov crash names what else was using the VM. top-<start>.csv next to the counter CSV, kept 14 days.
    $watcher = Join-Path $here 'Watch-TopProcesses.ps1'
    Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like '*Watch-TopProcesses.ps1*' } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    if (Test-Path $watcher) {
        $top = Join-Path $perfDir ('top-{0}.csv' -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
        try {
            Start-Process -FilePath 'powershell.exe' -WindowStyle Hidden `
                -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$watcher`"", '-Out', "`"$top`"") | Out-Null
            Log "Busiest processes: every 15 seconds to $top."
        } catch { Log "Could not start the busiest-process log: $_" 'WARN' }
    }
    Get-ChildItem $perfDir -Filter '*.csv' -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like 'perf-*' -or $_.Name -like 'top-*' } |
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-14) } | Remove-Item -Force -ErrorAction SilentlyContinue

    SaveConsoleHistory (Join-Path $core 'Logs\world-console.log')
}

function RestoreRealmAddress {
    # The launcher resets the realm list to 127.0.0.1 at every start; the manager then writes the "Play with
    # friends" address back (friends.rs, reapply). Do the same, or other computers see the realm but cannot join it.
    # 1. "realmlist | address = ..." in server-settings.txt, if set; 2. the manager's Play with friends address.
    $address = ''; $source = ''; $lan = $false; $homeAddress = ''; $homePrefix = 0
    $list = Join-Path $settingsDir 'server-settings.txt'
    if (Test-Path $list) {
        foreach ($line in Get-Content $list) {
            if ($line -match '^\s*realmlist\s*\|\s*address\s*=\s*(\S+)\s*$') { $address = $Matches[1]; $source = 'server-settings' }
            if ($line -match '^\s*realmlist\s*\|\s*local\s*=\s*(\d+\.\d+\.\d+\.\d+)/(\d+)\s*$') { $homeAddress = $Matches[1]; $homePrefix = [int] $Matches[2] }
        }
    }
    if (-not $address) {
        $friendsFile = "$Server.manager\friends.json"
        if (-not (Test-Path $friendsFile)) { Log 'No realm address in server-settings or Play with friends; the realm stays on this computer only.'; return }
        $friends = Get-Content $friendsFile -Raw | ConvertFrom-Json
        if ($friends.mode -eq 'local' -or -not $friends.host) { Log 'Play with friends is off; the realm stays on this computer only.'; return }
        $address = [string] $friends.host; $source = 'Play with friends'; $lan = $friends.mode -eq 'lan'
    }
    if ($address -notmatch '^[A-Za-z0-9.\-]+$') { Log "Unexpected realm address '$address' ($source); not applied." 'WARN'; return }
    # An address of this computer is a home-network address: also set it as the realm's local address, with its mask.
    if ($source -eq 'server-settings') { $lan = [bool] (Get-NetIPAddress -IPAddress $address -AddressFamily IPv4 -ErrorAction SilentlyContinue) }
    $local = ''
    if ($lan) {
        $ip = Get-NetIPAddress -IPAddress $address -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($ip) {
            $bits = ('1' * $ip.PrefixLength).PadRight(32, '0')
            $mask = (0..3 | ForEach-Object { [Convert]::ToInt32($bits.Substring($_ * 8, 8), 2) }) -join '.'
            $local = ",localAddress='$address',localSubnetMask='$mask'"
        }
    }
    # The realms that run: the active one, plus any started together with it (realm-profile.json).
    $ids = @(1)
    $realmFile = Join-Path $Server 'Settings\realm-profile.json'
    if (Test-Path $realmFile) {
        $state = Get-Content $realmFile -Raw | ConvertFrom-Json
        $byMode = @{ coa = 1; wildcard = 2; reborn = 3 }
        $active = if ($state.active) { $byMode[[string] $state.active] } else { 1 }
        $ids = @($active)
        if ($state.simultaneous) { $ids += $(if ($active -eq 1) { 2 } else { 1 }) }
        if ($state.with_reborn) { $ids += 3 }
    }
    # A public address for friends outside, plus "realmlist | local = ip/prefix" for the computers at home: clients
    # inside that range are sent to the home address instead, so they never go out and back in through the gateway.
    if ($homeAddress -and $homePrefix -ge 1 -and $homePrefix -le 32) {
        $bits = ('1' * $homePrefix).PadRight(32, '0')
        $mask = (0..3 | ForEach-Object { [Convert]::ToInt32($bits.Substring($_ * 8, 8), 2) }) -join '.'
        $local = ",localAddress='$homeAddress',localSubnetMask='$mask'"
    }
    $sql = "UPDATE acore_auth.realmlist SET address='$address'$local WHERE id IN ($($ids -join ','));"
    $mysql = Join-Path $Server 'mysql\bin\mysql.exe'
    $ini = Join-Path $Server 'mysql\admin-client.ini'
    $result = Invoke-Quiet $mysql @("--defaults-file=`"$ini`"", '--batch', '--skip-column-names') $sql 2
    if ($result.Code) { Log "Could not set the realm address: $($result.Text)" 'WARN' }
    else { Log "Realm list points friends at $address again, from $source (realm $($ids -join ', '))." }
}

function ReportConfigWarnings([string] $text) {
    # The world server warns at start about every setting it reads but finds in no config file ("Missing property",
    # it then uses its default: often an option a core update added) and every value it cannot use ("Bad value",
    # a setting of ours that is not working). Added to the settings check that Apply-ServerSettings writes.
    $missing = @([regex]::Matches($text, '> Config: Missing property (\S+) in config file [^\r\n]*?add "[^"=]*=\s*([^"]*)"') |
        ForEach-Object { "  $($_.Groups[1].Value) (default $($_.Groups[2].Value.Trim()))" } | Sort-Object -Unique)
    $bad = @([regex]::Matches($text, "> Config: Bad value defined for name '([^']+)', going to use '([^']*)'") |
        ForEach-Object { "  $($_.Groups[1].Value) (the server used $($_.Groups[2].Value) instead)" } | Sort-Object -Unique)
    $lines = @('', "The world server's own warnings at this start ($(Get-Date -Format 'yyyy-MM-dd HH:mm')):",
               "Settings it uses but no config file sets, so it runs on its default ($($missing.Count)):") + $missing +
             @("Values it could not use ($($bad.Count)):") + $bad
    try { Add-Content -Path (Join-Path $settingsDir 'settings-report.txt') -Value $lines -Encoding utf8 } catch { }
    $level = if ($bad.Count) { 'WARN' } else { 'INFO' }
    Log "Settings: the server runs $($missing.Count) setting(s) on defaults (none set in a config file) and could not use $($bad.Count)$(if ($bad.Count) { ': ' + (($bad | ForEach-Object { $_.Trim() }) -join '; ') }). Full list in server-settings\settings-report.txt." $level
}

function ClientPatchStamp {
    # What the client patch (the client folder's Data\patch-ZZW.MPQ) is built from: our builders in client-patch\, and
    # the client's other archives, since the patch carries whole copies of tables those hold (a CoA client update has
    # to rebuild it too). One line, kept in client-patch-built.txt after each good build.
    $parts = @(Get-ChildItem (Join-Path $here 'client-patch') -Filter *.py -ErrorAction SilentlyContinue | Sort-Object Name |
        ForEach-Object { $_.Name + '=' + (Get-FileHash $_.FullName -Algorithm SHA256).Hash })
    $parts += @(Get-ChildItem (Join-Path $Client 'Data') -Filter *.MPQ -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notlike 'patch-ZZW*' } | Sort-Object FullName |
        ForEach-Object { '{0}|{1}|{2}' -f $_.FullName, $_.Length, $_.LastWriteTimeUtc.Ticks })
    $sha = [Security.Cryptography.SHA256]::Create()
    return ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($parts -join "`n"))))).Replace('-', '')
}

function ClientPatchCurrent {
    $stampFile = Join-Path $here 'client-patch-built.txt'
    $built = if (Test-Path $stampFile) { (Get-Content $stampFile -Raw).Trim() } else { '' }
    return $built -eq (ClientPatchStamp)
}

function RebuildClientPatch {
    # Rebuilds the client patch when what it is built from has changed (James, 28 Nov: no commands by hand), while the
    # countdown runs with the server up; friends get it from the site after the restart.
    # client-patch\rebuild_client_patch.py reads the client's own files, builds, and checks the result reads back before
    # anything changes. The old patch is kept in backup\ (the newest 5); reverting the change in GitHub rebuilds the old
    # one the next night. Any failure here is logged and the old patch stays: it never stops the night.
    $builder = Join-Path $here 'client-patch\rebuild_client_patch.py'
    $livePatch = Join-Path $Client 'Data\patch-ZZW.MPQ'
    $staged = "$livePatch.new"
    if (-not (Test-Path $builder)) { return }
    try {
        if (ClientPatchCurrent) { return }
        Log 'The client patch is out of date (our builders or the client changed); rebuilding it...'
        $built = Join-Path $work 'patch-ZZW.built.MPQ'
        $out = Join-Path $work 'client-patch.out'
        $err = Join-Path $work 'client-patch.err'
        Remove-Item $built, $out, $err -ErrorAction SilentlyContinue
        $arguments = '-I "{0}" --client "{1}" --out "{2}" --work "{3}"' -f $builder, $Client, $built, (Join-Path $work 'client-patch-build')
        $run = Start-Process -FilePath $python -ArgumentList $arguments -WorkingDirectory $here -WindowStyle Hidden -PassThru `
            -RedirectStandardOutput $out -RedirectStandardError $err
        $null = $run.Handle   # keeps the exit code readable after it ends
        if (-not $run.WaitForExit(10 * 60000)) {
            # The whole tree: the builder starts racials_off_gcd.py, which Kill() alone would leave running.
            & taskkill.exe /PID $run.Id /T /F 2>&1 | Out-Null
            throw 'it ran for 10 minutes and was stopped'
        }
        $said = @((Get-Content $out, $err -ErrorAction SilentlyContinue) | Where-Object { $_.Trim() })
        if ($run.ExitCode -ne 0 -or -not (Test-Path $built)) {
            $why = [string] ($said | Select-Object -Last 1)
            throw $(if ($why) { $why } else { "the builder stopped with exit code $($run.ExitCode) and said nothing" })
        }
        $backups = Join-Path $here 'backup'
        New-Item -ItemType Directory -Force -Path $backups | Out-Null
        if (Test-Path $livePatch) { Copy-Item $livePatch (Join-Path $backups ('patch-ZZW.{0}.MPQ' -f (Get-Date -Format 'yyyyMMdd-HHmm'))) -Force }
        Get-ChildItem $backups -Filter 'patch-ZZW.*.MPQ' | Sort-Object Name -Descending | Select-Object -Skip 5 | Remove-Item -Force
        # Copied beside the live patch first, then renamed over it, so a crash never leaves half a patch in place.
        Copy-Item $built $staged -Force
        Move-Item $staged $livePatch -Force
        Set-Content -Path (Join-Path $here 'client-patch-built.txt') -Value (ClientPatchStamp) -Encoding ascii
        # The cards' SQL this client patch carries, for nights when a later rebuild fails (KeepCardsWithClientPatch).
        $cards = Join-Path $here 'enchants\184-custom-cards.sql'
        if (Test-Path $cards) {
            New-Item -ItemType Directory -Force -Path (Join-Path $here 'cards-live') | Out-Null
            Copy-Item $cards (Join-Path $here 'cards-live') -Force
        }
        Log "$($said | Select-Object -Last 1) The new client patch is in place (old one in backup\); friends get it from the site after the restart. Open the game once to check it."
    }
    catch {
        Remove-Item $staged -ErrorAction SilentlyContinue
        Log "Rebuilding the client patch failed, so the old one stays: $($_.Exception.Message)" 'WARN'
    }
}

function KeepCardsWithClientPatch {
    # 184-custom-cards.sql offers our enchant cards, whose scrolls only a client patch built with them can show. When the
    # client patch is not built from the current files, use the cards' SQL from the last good build (cards-live\), or
    # leave it out if there never was one. Never just drop it once cards were live: 000-reset removes the scroll items
    # and only 184 puts them back, and the server deletes items whose template is gone from bags at login.
    # Runs before every start (every mode), from ApplyEnchantFixes.
    $cards = Join-Path $here 'enchants\184-custom-cards.sql'
    $lastGood = Join-Path $here 'cards-live\184-custom-cards.sql'
    try {
        if (-not (Test-Path $cards) -or -not (Test-Path (Join-Path $here 'client-patch\rebuild_client_patch.py'))) { return }
        if (ClientPatchCurrent) {
            # Kept in step, so a later failed rebuild falls back to tonight's cards (a hand edit of 184 included).
            New-Item -ItemType Directory -Force -Path (Split-Path $lastGood) | Out-Null
            Copy-Item $cards $lastGood -Force
            return
        }
        if (Test-Path $lastGood) {
            Copy-Item $lastGood $cards -Force
            Log 'The client patch is not built from the current files, so the enchant cards are the ones it last had (cards-live).' 'WARN'
        } else {
            Remove-Item $cards -Force
            Log 'New Mystic Enchant cards are left out (184-custom-cards.sql): the client patch does not have them yet.' 'WARN'
        }
    }
    catch { Log "Checking the enchant cards against the client patch failed: $($_.Exception.Message)" 'WARN' }
}

function PublishFriendsSite {
    # Refreshes the friends' download site (launcher, its settings, the client manifest) after the client folder
    # may have changed. Does nothing until Setup-WildcardSite.ps1 has created the site folder.
    $publish = Join-Path $here 'launcher\Publish-WildcardSite.ps1'
    $site = 'F:\wildcard-site'
    if (-not (Test-Path $publish) -or -not (Test-Path $site)) { return }
    try { Log ((& $publish -Client $Client -Site $site | Out-String).Trim()) }
    catch { Log "Publishing the friends' download site failed: $_" 'WARN' }
}

function RunGameplayTests {
    # Scheduled runs only, once per run: this repository's gameplay scenarios (tests\gameplay\scenarios) in a
    # throwaway test world server, against the build and the SQL just applied, before the live world starts. No
    # players are expected then (James, 25 Nov: none from 3:30 to 5:30 am). Run-GameplayTests.ps1 stops its tests at
    # 40 minutes or 04:50 and cleans up; this stops everything at 45. It never blocks the start, and the results are
    # only written down.
    if (-not $Unattended -or $StartOnly -or $RebuildWildcardBots -or $script:gameplayTested) { return }
    $script:gameplayTested = $true
    $runner = Join-Path $here 'Run-GameplayTests.ps1'
    $repoRoot = Get-ChildItem (Join-Path $work 'repo') -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not (Test-Path $runner) -or -not $repoRoot) { return }
    $scenarios = Join-Path $repoRoot.FullName 'tests\gameplay\scenarios'
    if (-not (Test-Path $scenarios)) { return }
    Log 'Running the gameplay tests before the world starts (45 minutes at most)...'
    $testsFrom = Get-Date
    try {
        $result = Invoke-Quiet 'powershell.exe' @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$runner`"",
                                                  '-Server', "`"$Server`"", '-Scenarios', "`"$scenarios`"") '' 45
        foreach ($line in ($result.Text -split "`r?`n")) { if ($line.Trim()) { Log "  $($line.Trim())" } }
        if ($result.Code -eq -1) { Log 'The gameplay tests did not stop by themselves; stopping them now.' 'WARN' }
    } catch { Log "The gameplay tests could not run: $_" 'WARN' }
    # Whatever happened, no test world server may still run when the live one starts (WorldRunning would see it).
    $filter = "Name = 'powershell.exe' OR Name = 'python.exe' OR Name = 'worldserver.exe' OR Name = 'mysql.exe' OR Name = 'mysqldump.exe'"
    $isTest = { $_.CommandLine -and ($_.CommandLine.Contains('Run-GameplayTests.ps1') -or
                $_.CommandLine.Contains('coa-gameplay-test') -or $_.CommandLine.Contains('coa-gameplay-batch-')) }
    Get-CimInstance Win32_Process -Filter $filter | Where-Object $isTest |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue; Log "Stopped leftover test process $($_.Name) $($_.ProcessId)." 'WARN' }
    # Stop-Process does not wait: give a dying test server a minute to be gone before start-all looks for one.
    $gone = (Get-Date).AddSeconds(60)
    while ((WorldRunning) -and (Get-Date) -lt $gone) { Start-Sleep -Seconds 2 }
    if (WorldRunning) { Log 'A world server is still running after the gameplay tests; the start may fail.' 'WARN' }
    $script:testSeconds = [int] ((Get-Date) - $testsFrom).TotalSeconds
}

# The Report Bug window's spool folder. The manager rewrites Core\configs\modules\coa_bugreport.conf at every start,
# pointing the world server at BugReport\reports, where its own relay posts reports to the upstream CoA repository.
# An AC_ environment variable beats every config file, so the world server writes to our BugReports folder instead,
# which the sign-up service sends to our repository. Set for this user too, so a start from the manager window
# (once the manager has been reopened) uses it as well. The world server only uses the folder if it exists.
$bugReportVariable = 'AC_CO_ABUG_REPORT_SPOOL_DIRECTORY'
function PointBugReportsAtWildcard {
    $spool = Join-Path $Server 'BugReports'
    New-Item -ItemType Directory -Force -Path $spool | Out-Null
    [Environment]::SetEnvironmentVariable($bugReportVariable, $spool, 'Process')
    if ([Environment]::GetEnvironmentVariable($bugReportVariable, 'User') -ne $spool) {
        [Environment]::SetEnvironmentVariable($bugReportVariable, $spool, 'User')
        Log "Bug reports: $bugReportVariable set for this user, so the world server writes reports to $spool."
    }
}

function StartAndCheck([string] $expected) {
    $started = Get-Date
    Log 'Starting the server (this waits until the world is up, up to 25 minutes)...'
    # Database first, so the Wildcard bot names can be checked before the world starts and creates bots.
    $db = Launcher 'start-mysql' '' 10
    if (-not (OnActiveRealm)) { return $false }
    if ($db.Code) { Log "start-mysql reported a problem: $($db.Text)" 'WARN' } else { EnsureWildcardBotNames; ApplyEnchantFixes; ApplyCharacterData; PrepareOllamaChat; PrepareAoeLoot; SkipUnusedAuctionItems; RepriceAuctionsWhenPricesChange; EnsureCharacterSpellIndexes; AllowCrossFactionFriends; RunGameplayTests }
    # From here: the gameplay tests above can take minutes, and the checks below time the world's own start.
    $started = Get-Date
    PointBugReportsAtWildcard
    $result = Launcher 'start-all' '' 60
    if ($result.Code) { Log "start-all reported a problem: $($result.Text)" 'WARN'; return $false }
    RestoreRealmAddress
    # The world is up when this start's Server.log says so, from the expected build.
    $deadline = (Get-Date).AddMinutes(30)
    while ((Get-Date) -lt $deadline) {
        if ((Test-Path $serverLog) -and (Get-Item $serverLog).LastWriteTime -gt $started) {
            $text = Get-Content $serverLog -Raw
            if ($text -match 'World Initialized In') {
                if (-not $script:openAt) { $script:openAt = Get-Date }   # the world accepts players from here
                $first = ($text -split "`r?`n")[0]
                if ($first -notmatch 'rev\.\s+([0-9a-f]{7,40})') { Log "Cannot read the revision in Server.log: $first" 'WARN'; return $false }
                $running = $Matches[1]
                if (-not ($expected.StartsWith($running) -or $running.StartsWith($expected))) {
                    Log "The server came up on core $running, expected $expected." 'WARN'; return $false
                }
                Start-Sleep -Seconds 60
                if (-not (WorldRunning)) { Log 'The world server stopped within a minute of starting.' 'WARN'; return $false }
                Log "Server is up on core $running."
                if ($text -notmatch "environment variable '$bugReportVariable'") {
                    Log "Bug reports: Server.log does not show $bugReportVariable in use; in-game reports may go to the manager's relay." 'WARN'
                }
                ReportConfigWarnings $text
                StartDiagnostics
                # After the world is up, so its checksum pass over 43 GB does not compete with the world loading.
                PublishFriendsSite
                return $true
            }
        }
        if (-not (WorldRunning) -and (Get-Date) -gt $started.AddMinutes(2)) { Log 'The world server is not running.' 'WARN'; return $false }
        Start-Sleep -Seconds 15
    }
    Log 'The world did not finish loading within 30 minutes.' 'WARN'
    return $false
}

function RunScript([string] $path, [string[]] $arguments) {
    $result = Invoke-Quiet 'powershell.exe' (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$path`"") + $arguments) '' 10
    foreach ($line in ($result.Text -split "`r?`n")) { if ($line.Trim()) { Log "  $($line.Trim())" } }
    return $result.Code
}

# Every run first downloads this repository; when that brings a newer copy of this script, run that one instead.
if (-not $Updated) {
    $before = (Get-FileHash $PSCommandPath).Hash
    $null = FetchRepo
    if ((Get-FileHash $PSCommandPath).Hash -ne $before) {
        Log 'Running the newer patch-night script just downloaded...'
        $again = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Updated',
                   '-Server', "`"$Server`"", '-Repo', $Repo, '-Client', "`"$Client`"", '-WarnMinutes', $WarnMinutes)
        foreach ($name in 'Unattended', 'NoInstall', 'StartOnly', 'RebuildWildcardBots') { if ((Get-Variable $name -ValueOnly).IsPresent) { $again += "-$name" } }
        & powershell.exe @again
        exit $LASTEXITCODE
    }
}

if ($RebuildWildcardBots) {
    Log '---- rebuild Wildcard bots (Rebuild-WildcardBots.cmd) ----'
    foreach ($needed in $live, $python, $manage, $bridge) {
        if (-not (Test-Path $needed)) { Finish "Missing $needed; nothing was changed." 1 }
    }
    $realmFile = Join-Path $Server 'Settings\realm-profile.json'
    $activeRealm = if (Test-Path $realmFile) { [string] (Get-Content $realmFile -Raw | ConvertFrom-Json).active } else { 'coa' }
    if ($activeRealm -ne 'wildcard') { Finish "The manager has the $activeRealm realm active, not Wildcard; nothing was changed." 1 }
    $botsConf = Join-Path $configs 'modules\playerbots.conf'
    $prefix = 'rndbot'
    foreach ($line in Get-Content $botsConf) { if ($line -match '^\s*AiPlayerbot\.RandomBotAccountPrefix\s*=\s*"?([A-Za-z0-9_]+)"?') { $prefix = $Matches[1] } }

    StopServer
    # Start with SQUID's bots off, so none of them is online while it is removed.
    $text = [IO.File]::ReadAllText($botsConf) -replace '(?m)^(\s*AiPlayerbot\.Enabled\s*=\s*)1', '${1}0'
    [IO.File]::WriteAllText($botsConf, $text)
    Log 'Starting the server with the bots switched off...'
    PointBugReportsAtWildcard
    $result = Launcher 'start-all' '' 60
    if ($result.Code) { Finish "The server did not start: $($result.Text)" 1 }
    $deadline = (Get-Date).AddMinutes(20)
    while ((Get-Date) -lt $deadline -and -not ((Test-Path $serverLog) -and (Get-Content $serverLog -Raw) -match 'World Initialized In')) { Start-Sleep -Seconds 10 }

    # The non-Hero characters of SQUID's bot accounts, in the Wildcard characters database only.
    # By character number: SQUID's bot names have two words ("Haramilo Bot"), and "character erase" takes a number too.
    $query = "SELECT c.guid FROM acore_characters_wildcard.characters c JOIN acore_auth.account a ON a.id = c.account " +
             "WHERE a.username LIKE '$($prefix.ToUpper())%' AND c.class <> 10;"
    $names = Sql $query
    if ($names.Code) { Finish "Cannot list the bots: $($names.Text)" 1 }
    # Trim each line: mysql on Windows can end its lines with an extra carriage return.
    $lines = @($names.Text -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $list = @($lines | Where-Object { $_ -match '^\d+$' })
    if ($lines.Count -ne $list.Count) {
        $odd = @($lines | Where-Object { $_ -notmatch '^\d+$' } | Select-Object -First 3) -join ', '
        Log "Skipping $($lines.Count - $list.Count) line(s) that are not character numbers, for example: $odd" 'WARN'
    }
    Log "Removing $($list.Count) non-Hero bot characters from the Wildcard realm (this takes a while)..."
    $done = 0
    foreach ($guid in $list) {
        $null = Ra "character erase $guid"
        $done++
        if ($done % 50 -eq 0) { Log "  $done of $($list.Count) removed" }
    }
    $left = Sql ($query -replace 'SELECT c.guid', 'SELECT COUNT(*)')
    $leftCount = if ($left.Text.Trim() -match '^\d+$') { [int] $left.Text.Trim() } else { -1 }
    Log "Removed $done; non-Hero bot characters left: $($left.Text.Trim())."

    # Back to normal: the settings switch the bots on again; SQUID creates Heroes on the emptied accounts.
    StopServer
    if (RunScript (Join-Path $settingsDir 'Apply-ServerSettings.ps1') @('-Server', "`"$Server`"", '-Unattended')) { Log 'Applying the settings reported a problem.' 'WARN' }
    $expected = Revision $live
    $up = StartAndCheck $expected
    if ($leftCount -ne 0) {
        Finish "Wildcard bots NOT rebuilt: $($left.Text.Trim()) non-Hero bot characters are still there. The server is $(if ($up) { 'up' } else { 'not up' }); see patch-night.log." 1
    }
    if ($up) { Finish "Wildcard bots rebuilt: all $done non-Hero bots removed; SQUID is creating Hero bots (they log in over the next minutes)." 0 }
    Finish 'The bots were removed, but the server did not come up. See patch-night.log, or start it with Start-Server.cmd.' 1
}

if ($StartOnly) {
    Log '---- start server (Start-Server.cmd) ----'
    foreach ($needed in $live, $python, $manage, $bridge) {
        if (-not (Test-Path $needed)) { Finish "Missing $needed; nothing was changed." 1 }
    }
    if (WorldRunning) { Finish 'The server is already running. Stop it in the manager first to restart it with bots.' 1 }
    $applySettings = Join-Path $settingsDir 'Apply-ServerSettings.ps1'
    if (-not (Test-Path $applySettings)) { Finish "No settings kit at $settingsDir; nothing was changed." 1 }
    Log 'Applying server-settings...'
    if (RunScript $applySettings @('-Server', "`"$Server`"", '-Unattended')) { Log 'Applying the settings reported a problem.' 'WARN' }
    $expected = Revision $live
    if (-not $expected) { Finish "Cannot read the revision of $live." 1 }
    if (StartAndCheck $expected) { Finish "Server started on core $expected with your settings." 0 }
    Finish 'The server did not come up. See patch-night.log, or start it in the manager.' 1
}

Log '---- patch night started ----'
foreach ($needed in $live, $python, $manage, $bridge) {
    if (-not (Test-Path $needed)) { Finish "Missing $needed; nothing was changed." 1 }
}

# 1. Which release does the manager have installed?
$officialExe = OfficialExe
$installed = Revision $officialExe
if (-not $installed) { Finish "Cannot read the revision of $officialExe; nothing was changed." 1 }
Log "The manager's installed core is $installed (from $(Split-Path $officialExe -Leaf))."
# A manager update keeps a world server it sees was changed (ours), so the saved official copy goes stale.
# The auth server is always the manager's own, so its revision shows which release is really installed.
$authRev = Revision (Join-Path $core 'authserver.exe')
$staleOfficial = $false
Log "The auth server reports core $authRev."
if (-not $authRev) {
    Log 'The auth server did not report its core; trusting the world server.' 'WARN'
} elseif (-not ($authRev.StartsWith($installed) -or $installed.StartsWith($authRev))) {
    Log ("The manager installed core $authRev (auth server), but kept our patched world server from core $installed, " +
        'so the saved official copy is out of date. Going by the auth server.') 'WARN'
    $installed = $authRev
    $staleOfficial = $true
}

# 2. Our patched build of that release, if GitHub has one.
$release = $null; $releaseCore = $null
try {
    $releases = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases?per_page=50" -Headers $headers
    foreach ($candidate in $releases) {
        if ($candidate.draft -or $candidate.body -notmatch 'Core:\s+\S+\s+([0-9a-f]{40})') { continue }
        $sha = $Matches[1]
        if ($sha.StartsWith($installed)) { $release = $candidate; $releaseCore = $sha; break }
    }
} catch {
    Log "Cannot reach GitHub releases: $($_.Exception.Message)" 'WARN'
}
$liveIsOurs = (OfficialExe) -eq $official
$installedTag = if ((Test-Path $releaseRecord) -and $liveIsOurs) { (Get-Content $releaseRecord -Raw).Trim() } else { '' }
$installNeeded = $false
if ($release) {
    Log "Patched build available: $($release.tag_name)."
    $installNeeded = $release.tag_name -ne $installedTag
    if (-not $installNeeded) { Log 'It is already installed.' }
    elseif ($NoInstall) { Log 'Nightly restart: the new build is left for the weekly patch night.'; $installNeeded = $false }
} elseif ($liveIsOurs) {
    Log 'No patched build found for this core, but the installed patched server matches it already.' 'WARN'
} else {
    Log "No patched build for core $installed yet; the official server keeps running (no Mystic Enchants on Wildcard)." 'WARN'
}

# 3. This repository's current settings and scripts (falls back to the local copies).
$repoRoot = Get-ChildItem (Join-Path $work 'repo') -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
$repoInstaller = if ($repoRoot) { Join-Path $repoRoot.FullName 'vm\Install-WildcardServer.ps1' } else { $null }
$applySettings = Join-Path $settingsDir 'Apply-ServerSettings.ps1'
if (-not (Test-Path $applySettings)) { Finish "No settings kit at $settingsDir; nothing was changed." 1 }

# 4. Staged (22 Nov): warn players first, then prepare while the countdown runs, so downloading, unpacking and the
#    settings no longer add to the wait or to the downtime. The server only goes down once everything is ready;
#    if preparing fails, players are told the restart is off and the server stays up.
$restartAt = Get-Date
$marks = @()
if (WorldRunning) {
    $info = Ra 'server info'
    $players = if ($info -match 'Connected players:\s*(\d+)') { [int] $Matches[1] } else { -1 }
    # No answer from the console while the world is still loading (or stuck) means nobody can be on it.
    $worldClosed = $players -lt 0 -and -not (WorldAcceptsPlayers)
    if ($worldClosed) { Log 'The world is not accepting players (still starting or stuck), so there is nobody to warn.'; $players = 0 }
    # The scheduled run always counts down the full time (so the restart lands at the same time every night, and
    # anyone who logs in during the countdown still hears the later warnings); a run by hand skips it if nobody is on.
    if ($WarnMinutes -gt 0 -and -not $worldClosed -and ($players -ne 0 -or $Unattended)) {
        Log "Players online: $(if ($players -lt 0) { 'unknown' } else { $players }). Counting down $WarnMinutes minutes while preparing."
        $restartAt = (Get-Date).AddMinutes($WarnMinutes)
        $marks = @(@($WarnMinutes) + @(15, 10, 5, 1) | Where-Object { $_ -le $WarnMinutes } | Sort-Object -Descending -Unique)
    } else {
        Log 'No players online.'
    }
}
function Announce([int] $minutes) {
    $text = if ($minutes -eq 1) { 'the server restarts in 1 minute. Find a safe spot! It is back within an hour.' } else { "the server restarts in $minutes minutes for maintenance and is back within an hour." }
    Ra "announce Nightly restart: $text" | Out-Null
    $script:announced = $true
}
if ($marks.Count) { Announce ([int] $marks[0]) }

$prepared = Get-Date
$package = $null
if ($installNeeded) {
    $asset = $release.assets | Where-Object { $_.name -like '*.zip' } | Select-Object -First 1
    if (-not $asset) { Finish "Release $($release.tag_name) has no zip; nothing was changed." 1 }
    $zip = Join-Path $work $asset.name
    Log "Downloading $($asset.name) ($([int]($asset.size / 1MB)) MB)..."
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -Headers $headers -UseBasicParsing
    $package = Join-Path $work 'package'
    if (Test-Path $package) { Remove-Item $package -Recurse -Force }
    Expand-Archive -Path $zip -DestinationPath $package -Force
    if (-not (Test-Path (Join-Path $package 'Install-WildcardServer.ps1'))) { Finish 'The downloaded package has no installer; nothing was changed.' 1 }
}
# The servers read their configs only when they start, so the settings can be written while the world still runs.
$script:perfMonWasOn = [bool] (MonitorWasOn | Select-Object -Last 1)   # before the rewrite below: what the running server started with
Log 'Applying server-settings (used from the restart)...'
if (RunScript $applySettings @('-Server', "`"$Server`"", '-Unattended')) { Log 'Applying the settings reported a problem.' 'WARN' }
RebuildClientPatch
Log "Prepared in $([int] ((Get-Date) - $prepared).TotalSeconds) s, with the server up."

# The rest of the countdown. A warning preparing ran past is skipped, except the last minute, which always comes.
for ($i = 1; $i -lt $marks.Count; $i++) {
    $minutes = [int] $marks[$i]
    $wait = ($restartAt.AddMinutes(-$minutes) - (Get-Date)).TotalSeconds
    if ($wait -lt 0 -and $minutes -ne 1) { continue }
    if ($wait -gt 0) { Start-Sleep -Seconds ([int] [math]::Ceiling($wait)) }
    if ($minutes -eq 1 -and $restartAt -lt (Get-Date).AddMinutes(1)) { $restartAt = (Get-Date).AddMinutes(1) }
    Announce $minutes
}
$wait = ($restartAt - (Get-Date)).TotalSeconds
if ($wait -gt 0) { Start-Sleep -Seconds ([int] [math]::Ceiling($wait)) }

DumpBotPerformance   # monitor nights only; before the downtime clock starts
$script:stopping = $true
$downFrom = Get-Date
StopWorld
RotateConsoleLogs

$expected = $installed
if ($installNeeded) {
    Log "Installing $($release.tag_name)..."
    # The newest installer from this repository (it knows -Unattended), pointed at the downloaded build.
    $installer = if ($repoInstaller -and (Test-Path $repoInstaller)) { $repoInstaller } else { Join-Path $package 'Install-WildcardServer.ps1' }
    $installArgs = @('-Server', "`"$Server`"", '-Package', "`"$package`"", '-Unattended')
    # The saved official copy is from an older core, so its revision check would refuse a build that does match.
    if ($staleOfficial) { $installArgs += '-Force' }
    $code = RunScript $installer $installArgs
    if ($code) {
        Log 'The installer refused or failed; continuing with the server as it was.' 'WARN'
        $installNeeded = $false
    } else {
        $release.tag_name | Set-Content -Path $releaseRecord -Encoding ascii
        $expected = $releaseCore
        # The installer sets a few config values itself; the settings list has the last word, as before (seconds).
        if (RunScript $applySettings @('-Server', "`"$Server`"", '-Unattended')) { Log 'Applying the settings reported a problem.' 'WARN' }
    }
} elseif ($liveIsOurs -and $release) {
    $expected = $releaseCore
}

if (StartAndCheck $expected) {
    # The gameplay tests run inside the downtime but are not the restart's own time: counted separately.
    if ($script:openAt) { Log "Downtime: $([int] ($script:openAt - $downFrom).TotalSeconds - [int] $script:testSeconds) s from the stop until the world was up (to within 15 s)$(if ($script:testSeconds) { ", not counting $($script:testSeconds) s of gameplay tests" })." }
    $what = if ($installNeeded) { "installed $($release.tag_name)" } elseif ((OfficialExe) -eq $official) { 'patched server unchanged' } else { 'official server (no patched build yet)' }
    Finish "Patch night OK: $what, settings checked, server up on core $expected." 0
}

# 5. The patched server did not come up: back to the official one.
if ((OfficialExe) -eq $official) {
    Log 'Putting the official world server back...' 'WARN'
    StopServer
    Copy-Item $official $live -Force
    Remove-Item $marker -ErrorAction SilentlyContinue
    Remove-Item $releaseRecord -ErrorAction SilentlyContinue
    if (StartAndCheck $installed) { Finish 'Patch night FAILED on the patched server; the official server is running instead (no Mystic Enchants). See patch-night.log.' 1 }
}
Finish 'Patch night FAILED: the server is not up. Start it in the manager and check patch-night.log.' 1
