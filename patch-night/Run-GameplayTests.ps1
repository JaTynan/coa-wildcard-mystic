<#
Gameplay tests after patch night (proposed 25 Nov 2026).

Runs this repository's gameplay scenarios (tests\gameplay\scenarios) and one short check for every ability, talent and
Mystic Enchant that a patch touches, once a week for all of them (tests\gameplay\nightly, 28 Dec 2026), in a separate,
throwaway world server, using the CoA core's own test harness (src\server\coa\CoAGameplayTest.cpp, runner
apps\coa-gameplay-test). PatchNight.ps1 calls it on the scheduled run only, after tonight's SQL fixes and before the
live world starts, while no players are on (James: none expected from 3:30 to 5:30 am).

What it touches:
  - Reads the live world, auth and characters databases, and copies them into new coa_test_<id>_* databases,
    which the harness drops at the end. Leftovers from an interrupted run (same name pattern only) are dropped
    at the start and end of each run.
  - Starts Core\worldserver.exe with a config the harness writes (local address only, its own port, test
    databases). SQUID's bots and the AI chat are switched off in that copy. The live configs are never changed.
  - Downloads the six runner files from the CoA core repository at the revision of the installed world server,
    once per revision, into gameplay-tests\runner\<commit>.
  - Writes results to gameplay-tests\results\<date_time> (the newest 14 kept) and a summary to latest.txt.

  - Keeps the readings of earlier nights in gameplay-tests\abilities and compares tonight's with them. Pieces that moved
    are tested three more times in a second, short run. What broke or changed goes into abilities\report.md and onto the
    "Nightly ability checks" issue of our GitHub repository, with the token the in-game bug reports use.

It never decides anything: it prints lines for patch-night.log and always exits 0. A time limit (default 40
minutes, and never past 04:50) stops the test server; clean-up after it takes a few minutes more, and PatchNight.ps1
stops everything at 45 minutes, so the live start is delayed by 45 minutes at most.
#>
param(
    [string] $Server = 'C:\Games\CoA Server',
    [Parameter(Mandatory = $true)] [string] $Scenarios,
    [int] $BudgetMinutes = 40,
    [string] $NotAfter = '04:50',
    [string] $CoreRepo = 'Corfirean/azerothcore-wotlk-coa',
    [switch] $NoAbilityChecks,
    [switch] $NoPost
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$core = Join-Path $Server 'Core'
$exe = Join-Path $core 'worldserver.exe'
$config = Join-Path $core 'configs\worldserver.conf'
$modules = Join-Path $core 'configs\modules'
$python = Join-Path $Server 'Runtime\python\python.exe'
$mysql = Join-Path $Server 'mysql\bin\mysql.exe'
$dump = Join-Path $Server 'mysql\bin\mysqldump.exe'
$ini = Join-Path $Server 'mysql\admin-client.ini'
$root = Join-Path $Server 'gameplay-tests'
$repository = Split-Path (Split-Path (Split-Path $Scenarios))
$nightly = Join-Path $repository 'tests\gameplay\nightly'
$state = Join-Path $root 'abilities'
$headers = @{ 'User-Agent' = 'coa-patch-night' }
# The runner and what it imports (run -> world_cache; batch -> catalog, run, verification; workflow is imported by
# nothing here but kept so the folder matches the core's). Checkers and the core's 4,700 scenarios are not needed:
# our own checks.json (no checkers) and clock_policy.json (no exclusive scenarios) go next to them.
$runnerFiles = 'batch.py', 'run.py', 'world_cache.py', 'catalog.py', 'verification.py', 'workflow.py'
$testSchema = '^coa_test_[0-9a-f]{12}_(auth|characters|world|playerbots)$'

function Say([string] $message) { Write-Output "Gameplay tests: $message" }

function Python([string[]] $arguments) {
    # One of our own scripts: its output, or an error with its last line. A failure here never stops the fight tests.
    $ErrorActionPreference = 'Continue'
    $output = @(& $python -B @arguments 2>&1 | ForEach-Object { "$_" } | Where-Object { $_.Trim() })
    if ($LASTEXITCODE) { throw "$(Split-Path $arguments[0] -Leaf) $($arguments[1]): $($output | Select-Object -Last 1)" }
    return $output
}

function PostReport([string] $why) {
    if ($NoPost -or $NoAbilityChecks) { return }
    $script = Join-Path $nightly 'ability_report.py'
    if (-not (Test-Path $python) -or -not (Test-Path $script)) { return }
    try {
        $post = @($script, 'post', '--state', $state, '--settings', (Join-Path $PSScriptRoot 'signup-settings.json'),
                  '--night', (Get-Date -Format 'yyyy-MM-dd'))
        if ($why) { $post += @('--skipped', $why) }
        foreach ($line in Python $post) { Say "ability report $line." }
    } catch { Say "the ability report could not be posted: $($_.Exception.Message)" }
}

function Skip([string] $why) {
    Say "skipped: $why."
    PostReport "Reason: $why."
    exit 0
}

function RunBatch([string] $name, [string[]] $lists, [datetime] $until) {
    # One test world server (a fresh copy of tonight's databases) with the test files named in the lists. True when it
    # ended by itself before the time limit. Its text goes to <name>-output.txt and <name>-errors.txt.
    $arguments = @('-B', "`"$(Join-Path $nightly 'run_list.py')`"", "`"$batch`"") +
        @($lists | ForEach-Object { "`"$_`"" }) +
        @('--', '--worldserver', "`"$exe`"", '--config', "`"$testConfig`"", '--mysql', "`"$mysql`"", '--mysqldump', "`"$dump`"",
          '--modules-config-dir', "`"$(Join-Path $out 'module-source')`"", '--output', "`"$(Join-Path $out $name)`"",
          '--clock', 'simulated', '--jobs', '1', '--fresh-databases', '--external-db-migrations')
    if (HasClientKeys) { $arguments += @('--database-client-config', "`"$ini`"") }
    $proc = Start-Process -FilePath $python -ArgumentList $arguments -WorkingDirectory $out -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $out "$name-output.txt") -RedirectStandardError (Join-Path $out "$name-errors.txt")
    $null = $proc.Handle
    $finished = $proc.WaitForExit([math]::Max(0, [int] ($until - (Get-Date)).TotalMilliseconds))
    if ($finished) { $script:exitCode = $proc.ExitCode; return $true }
    $ErrorActionPreference = 'Continue'   # taskkill writes to stderr for a child that has just exited
    & taskkill.exe /PID $proc.Id /T /F 2>&1 | Out-Null
    $ErrorActionPreference = 'Stop'
    $script:stopped = @(StopTestServers) + @(StopTestQueries)   # said by the caller: output here would join the answer
    return $false
}

function Sql([string] $query) {
    $ErrorActionPreference = 'Continue'   # mysql writes warnings to stderr; only its exit code counts
    $output = $query | & $mysql "--defaults-file=$ini" --batch --skip-column-names 2>&1
    if ($LASTEXITCODE) { throw "mysql failed: $(($output | Out-String).Trim())" }
    return @($output | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
}

function DropLeftoverSchemas {
    # Only names the harness itself makes (coa_test_ + 12 hex digits + role); nothing else is ever dropped.
    $names = Sql "SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME LIKE 'coa\_test\_%';"
    foreach ($name in $names) {
        if ($name -notmatch $testSchema) { continue }
        $null = Sql "DROP DATABASE ``$name``;"
        Say "dropped the leftover test database $name."
    }
}

function StopTestQueries {
    # Killing the runner kills its mysql.exe clients, but MySQL carries on with their copy statements (and a DROP
    # would wait behind them). Stops every query on a coa_test_ database or naming one, except this connection.
    $ids = Sql ("SELECT ID FROM information_schema.PROCESSLIST WHERE ID <> CONNECTION_ID() AND " +
                "(DB LIKE 'coa\_test\_%' OR INFO LIKE '%coa\_test\_%');")
    foreach ($id in $ids) {
        if ($id -notmatch '^\d+$') { continue }
        try { $null = Sql "KILL $id;"; Say "stopped test database query $id." } catch { }
    }
}

function StopTestServers {
    # A test world server always runs from a config the harness writes in a coa-gameplay-batch-* temporary folder;
    # the live one never does.
    $procs = @(Get-CimInstance Win32_Process -Filter "Name = 'worldserver.exe'" |
               Where-Object { $_.CommandLine -and $_.CommandLine.Contains('coa-gameplay-batch-') })
    foreach ($proc in $procs) {
        Stop-Process -Id $proc.ProcessId -Force -ErrorAction SilentlyContinue
        Say "stopped test world server $($proc.ProcessId)."
    }
}

function RemoveCredentials([string] $folder) {
    # The harness writes connection files (passwords) and deletes them itself; after a forced stop they would stay.
    # The .NET calls, because the ability checks leave tens of thousands of files and Get-ChildItem takes minutes.
    foreach ($pattern in '*.cnf', '*.conf') {
        foreach ($file in [IO.Directory]::GetFiles($folder, $pattern, 'AllDirectories')) { Remove-Item $file -Force }
    }
    Get-ChildItem $env:TEMP -Directory -Filter 'coa-gameplay-batch-*' -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}

function RemoveBulk([string] $folder) {
    # The ability checks' thousands of small folders, whose readings are in the state folder by now, and the test
    # servers' big logs. The fight tests' folders stay. Last of all: it may take a while, and nothing waits for it.
    $folders = @('abilities', 'abilities-again', 'again' | ForEach-Object { Join-Path $folder $_ })
    $cases = Join-Path $folder 'batch\exploratory'
    if (Test-Path $cases) {
        $folders += @([IO.Directory]::GetDirectories($cases) | Where-Object { (Split-Path $_ -Leaf) -match '^[AET]\d+$' })
    }
    foreach ($path in $folders) { try { if ([IO.Directory]::Exists($path)) { [IO.Directory]::Delete($path, $true) } } catch { } }
    Get-ChildItem (Join-Path $folder 'batch\servers') -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Length -gt 5MB } | Remove-Item -Force -ErrorAction SilentlyContinue
}

function Prune([string] $folder, [int] $keep) {
    Get-ChildItem $folder -Directory -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
        Select-Object -Skip $keep | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}

function CleanUp {
    StopTestServers
    StopTestQueries
    RemoveCredentials $out
    Remove-Item (Join-Path $out 'module-source') -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $out 'config-source') -Recurse -Force -ErrorAction SilentlyContinue   # holds database logins
    DropLeftoverSchemas
}

function Runner([string] $short) {
    # The runner must match the harness compiled into the world server, so it comes from the same core commit.
    $commit = (Invoke-RestMethod -Uri "https://api.github.com/repos/$CoreRepo/commits/$short" -Headers $headers -TimeoutSec 60).sha
    if ($commit -notmatch '^[0-9a-f]{40}$') { throw "cannot resolve core revision $short" }
    $folder = Join-Path $root "runner\$commit"
    $app = Join-Path $folder 'apps\coa-gameplay-test'
    if (-not (Test-Path (Join-Path $app 'ready.txt'))) {
        if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
        New-Item -ItemType Directory -Force -Path (Join-Path $app 'scenarios') | Out-Null
        foreach ($name in $runnerFiles) {
            $target = Join-Path $app $name
            Invoke-WebRequest -Uri "https://raw.githubusercontent.com/$CoreRepo/$commit/apps/coa-gameplay-test/$name" `
                -OutFile $target -Headers $headers -UseBasicParsing -TimeoutSec 60
            if ((Get-Item $target).Length -lt 100) { throw "downloaded $name is empty" }
        }
        Set-Content -Path (Join-Path $app 'checks.json') -Value '{"schema": 1, "checks": []}' -Encoding ascii
        Set-Content -Path (Join-Path $app 'clock_policy.json') -Value '{"schema": 1, "exclusive": {}}' -Encoding ascii
        Set-Content -Path (Join-Path $app 'ready.txt') -Value $commit -Encoding ascii
        $script:downloaded = $commit.Substring(0, 12)   # said by the caller: output here would join the return value
    }
    return $folder
}

function SetOrAdd([string] $text, [string] $key, [string] $value) {
    # Sets "key = value", adding the line when the conf lacks it, so a renamed or missing line cannot leave it on.
    $pattern = '(?m)^\s*' + [regex]::Escape($key) + '\s*=.*$'
    if ($text -match $pattern) { return [regex]::Replace($text, $pattern, "$key = $value") }
    return $text.TrimEnd() + "`r`n$key = $value`r`n"
}

function TestModules([string] $target) {
    # The live module configs, with SQUID's bots and the AI chat off: the tests need neither, and 750 bots would
    # only slow the test server. Fable review (3 Dec): AiPlayerbot.Enabled = 0 does not stop SQUID's economy
    # scripts, which write to the bot database; so the test server gets an empty copy of the bot database's tables
    # (coa_test_<id>_playerbots, dropped with the others) and every economy and world switch is set to 0 as well.
    # Fails closed: a conf that still does not say the bots are off stops the run.
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    $botSchema = 'coa_test_' + (-join ((1..12) | ForEach-Object { '{0:x}' -f (Get-Random -Maximum 16) })) + '_playerbots'
    $off = 'AiPlayerbot.Enabled', 'OllamaChat.Enable', 'AiPlayerbot.CoaEconomy.AuctionClock.Enable',
        'AiPlayerbot.CoaEconomy.Artisans.Enable', 'AiPlayerbot.CoaEconomy.Market.Enable',
        'AiPlayerbot.CoaEconomy.CraftOrders.Enable', 'AiPlayerbot.CoaEconomy.Buyer.Enable',
        'AiPlayerbot.CoaEconomy.BotAuctions.Enable', 'AiPlayerbot.CoaEconomy.RpgSell.Enable',
        'AiPlayerbot.CoaWorld.Guilds.Enable', 'AiPlayerbot.CoaWorld.ServerFirst.Enable'
    foreach ($file in Get-ChildItem $modules -Filter *.conf -File) {
        $text = [IO.File]::ReadAllText($file.FullName)
        if ($file.Name -eq 'playerbots.conf') {
            foreach ($key in $off) { if ($key -ne 'OllamaChat.Enable') { $text = SetOrAdd $text $key '0' } }
            $info = [regex]::Match($text, '(?m)^\s*PlayerbotsDatabaseInfo\s*=\s*"([^"]*)"')
            if (-not $info.Success) { throw 'playerbots.conf has no PlayerbotsDatabaseInfo; not running against the live bot database.' }
            $fields = $info.Groups[1].Value.Split(';')
            if ($fields.Count -lt 5) { throw 'PlayerbotsDatabaseInfo is not host;port;user;password;database.' }
            $live = $fields[4]
            $null = Sql "CREATE DATABASE ``$botSchema``;"
            $ErrorActionPreference = 'Continue'
            $schema = & $dump "--defaults-file=$ini" --no-data --skip-triggers $live 2>$null
            if ($LASTEXITCODE) { throw "could not read the structure of $live." }
            $null = ($schema | Out-String) | & $mysql "--defaults-file=$ini" $botSchema 2>&1
            if ($LASTEXITCODE) { throw "could not create the empty bot database $botSchema." }
            $ErrorActionPreference = 'Stop'
            $fields[4] = $botSchema
            $text = $text.Remove($info.Groups[1].Index, $info.Groups[1].Length).Insert($info.Groups[1].Index, ($fields -join ';'))
            Say "the test server uses an empty copy of the bot database ($botSchema)."
            if ($text -notmatch '(?m)^AiPlayerbot\.Enabled = 0\r?$') { throw 'the bots could not be switched off in the test copy of playerbots.conf.' }
        }
        if ($text -match '(?m)^\s*OllamaChat\.Enable\s*=') { $text = SetOrAdd $text 'OllamaChat.Enable' '0' }
        [IO.File]::WriteAllText((Join-Path $target $file.Name), $text)
    }
}

function HasClientKeys {
    # The harness can use the admin client file only if it has a [client] section naming host, port, user and
    # password. Only those names are looked at; nothing from the file is printed or copied. Otherwise it uses the
    # world server's own login.
    $text = Get-Content $ini -Raw
    if ($text -notmatch '(?m)^\s*\[client\]') { return $false }
    foreach ($key in 'host', 'port', 'user', 'password') { if ($text -notmatch "(?m)^\s*$key\s*=") { return $false } }
    return $true
}

try {
    # A run killed outright (a reboot, the 45-minute stop) skips both clean-ups: remove any test copy of
    # worldserver.conf (it holds database logins) that an earlier run left in its results folder. First, so a night
    # that skips the run still sweeps.
    Get-ChildItem (Join-Path $root 'results') -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-Item (Join-Path $_.FullName 'config-source') -Recurse -Force -ErrorAction SilentlyContinue }
    $start = Get-Date
    $limit = [datetime]::ParseExact($NotAfter, 'HH:mm', $null)
    if ($limit -lt $start) { Skip "it is past $NotAfter" }
    $deadline = @($start.AddMinutes($BudgetMinutes), $limit) | Sort-Object | Select-Object -First 1
    if (($deadline - $start).TotalMinutes -lt 15) { Skip "less than 15 minutes left before $NotAfter" }
    $files = @(Get-ChildItem $Scenarios -Filter *.json -File -ErrorAction SilentlyContinue | Sort-Object Name)
    if (-not $files.Count) { Skip 'there are no fight tests' }
    foreach ($needed in $exe, $config, $python, $mysql, $dump, $ini) {
        if (-not (Test-Path $needed)) { Skip "missing $(Split-Path $needed -Leaf)" }
    }
    if (Get-Process worldserver -ErrorAction SilentlyContinue) { Skip 'a world server is running' }
    $freeGb = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 1)
    if ($freeGb -lt 6) { Skip "only $freeGb GB of memory free (6 needed)" }
    $drive = Get-PSDrive ((Resolve-Path $Server).Drive.Name)
    $diskGb = [math]::Round($drive.Free / 1GB, 1)
    if ($diskGb -lt 10) { Skip "only $diskGb GB free on drive $($drive.Name) (10 needed)" }

    $ErrorActionPreference = 'Continue'
    $version = (& $exe --version 2>&1 | Out-String)
    $ErrorActionPreference = 'Stop'
    if ($version -notmatch 'rev\.\s+([0-9a-f]{7,40})') { Skip 'cannot read the world server revision' }
    $revision = $Matches[1]
    New-Item -ItemType Directory -Force -Path (Join-Path $root 'results') | Out-Null
    $runner = Runner $revision
    if ($script:downloaded) { Say "downloaded the test runner for core $script:downloaded." }
    Prune (Join-Path $root 'runner') 3
    Prune (Join-Path $root 'results') 13

    $out = Join-Path $root ('results\' + $start.ToString('yyyy-MM-dd_HHmm'))
    if (Test-Path $out) { Remove-Item $out -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    DropLeftoverSchemas   # first: TestModules makes this run's empty bot database
    TestModules (Join-Path $out 'module-source')
    # The scenarios are written for level 80 characters, Death Knights included, as the core's own tests are. The
    # live realm caps at 60 (server-settings.txt) and asks for a level 55 character before a Death Knight, so the
    # first run (4 Dec) refused every character ("Invalid player level", creation result 59). The test server gets
    # its own copy of worldserver.conf with the cap at 80 and no level requirement; the live file is not touched.
    $testConfig = Join-Path $out 'config-source\worldserver.conf'
    New-Item -ItemType Directory -Force -Path (Split-Path $testConfig) | Out-Null
    $worldText = [IO.File]::ReadAllText($config)
    $worldText = SetOrAdd $worldText 'MaxPlayerLevel' '80'
    $worldText = SetOrAdd $worldText 'CharacterCreating.MinLevelForHeroicCharacter' '0'
    [IO.File]::WriteAllText($testConfig, $worldText)

    # Simulated clock: one test server runs the scenarios side by side, with one copy of the world. Fresh
    # databases: tonight's SQL changed the world, so a world kept from an earlier night would be stale.
    # External migrations: the live config has Updates.EnableDatabases = 0, so the harness keeps it at 0.
    $batch = Join-Path $runner 'apps\coa-gameplay-test\batch.py'
    $fightList = Join-Path $out 'fight-tests.txt'
    [IO.File]::WriteAllLines($fightList, [string[]] @($files | ForEach-Object { $_.FullName }))
    $lists = @($fightList)
    $plan = Join-Path $out 'abilities'
    $checks = $false
    $cleaned = $false
    if (-not $NoAbilityChecks) {
        try {
            # Starting a test server takes about 4 minutes: once for everything, once more for the second look, which
            # with its report gets 8 minutes in all. The pieces that a patch touches come first; once a week all of them
            # are due, as many as fit.
            $room = [math]::Floor(($deadline - (Get-Date)).TotalMinutes - 12)
            if ($room -lt 3) { throw "only $room minutes left for them" }
            $world = [regex]::Match($worldText, '(?m)^\s*WorldDatabaseInfo\s*=\s*"([^"]*)"').Groups[1].Value.Split(';')
            if ($world.Count -lt 5) { throw 'worldserver.conf has no WorldDatabaseInfo' }
            $login = @('--mysql', $mysql, '--login', $ini, '--world', $world[4])
            New-Item -ItemType Directory -Force -Path $state | Out-Null
            $planner = @((Join-Path $nightly 'ability_plan.py'), '--server', $Server, '--state', $state) + $login
            $tag = Join-Path $core 'worldserver.patched-release.txt'
            $build = if (Test-Path $tag) { [IO.File]::ReadAllText($tag).Trim() } else { $revision }
            $tonight = @('--out', $plan, '--minutes', "$room", '--repo', $repository, '--build', $build,
                         '--night', $start.ToString('yyyy-MM-dd HH:mm'))
            foreach ($line in Python ($planner + $tonight)) { Say "$line." }
            $lists += Join-Path $plan 'list.txt'
            $checks = $true
        } catch {
            Say "no ability checks tonight: $($_.Exception.Message)"
            PostReport 'Reason: they could not be prepared; patch-night.log on the server says why.'
        }
    }

    Say "running $($files.Count) fight test(s) on core $revision until $($deadline.ToString('HH:mm')) at the latest..."
    $firstUntil = if ($checks) { $deadline.AddMinutes(-7) } else { $deadline }
    $finished = RunBatch 'batch' $lists $firstUntil
    if (-not $finished) { $script:stopped; Say "stopped at the time limit ($([int] ((Get-Date) - $start).TotalMinutes) minutes); results are incomplete." }
    if ($checks) {
        try {
            $report = Join-Path $nightly 'ability_report.py'
            $common = @('--plan', $plan, '--results', (Join-Path $out 'batch'), '--state', $state)
            foreach ($line in Python (@($report, 'judge') + $common)) { Say "abilities: $line." }
            $again = Join-Path $out 'again'
            $doubts = [IO.File]::ReadAllText((Join-Path $state 'doubts.json')).Trim() -ne '{}'
            if ($doubts -and ($deadline - (Get-Date)).TotalMinutes -ge 6) {
                $second = Join-Path $out 'abilities-again'
                foreach ($line in Python ($planner + @('--out', $second, '--again'))) { Say "second look: $line." }
                if (-not (RunBatch 'again' @(Join-Path $second 'list.txt') $deadline.AddMinutes(-1))) { $script:stopped; Say 'the second look ran out of time.' }
            }
            CleanUp   # before the comparison: nothing with a login may stay behind if patch night stops this script
            $cleaned = $true
            $finish = @($report, 'finish') + $common + @('--night', $start.ToString('yyyy-MM-dd'), '--build', $build,
                        '--tests', (Join-Path $out 'batch-output.txt'), '--fights', $fightList)
            if (Test-Path $again) { $finish += @('--again', $again) }
            foreach ($line in Python $finish) { Say "abilities: $line." }
            PostReport ''
        } catch {
            Say "the ability checks could not be compared: $($_.Exception.Message)"
            PostReport 'Reason: the results could not be compared; patch-night.log on the server says why.'
        }
    }
    if (-not $cleaned) { CleanUp }
    $lines = @(Get-Content (Join-Path $out 'batch-output.txt') -ErrorAction SilentlyContinue)
    $cases = @($lines | Where-Object { $_ -match '^(PASS|FAIL)\s' -and $_ -notmatch '^(PASS|FAIL)\s+exploratory:[AET]\d+\s' })
    $verdict = @($lines | Where-Object { $_ -match '^GAMEPLAY\s' } | Select-Object -Last 1)
    $minutes = [math]::Round(((Get-Date) - $start).TotalMinutes, 1)
    if ($checks -and $verdict.Count) {
        # The runner's own verdict counts the ability checks too, and those are judged by their report instead.
        $passed = @($cases | Where-Object { $_ -match '^PASS\s' }).Count
        $verdict = @("FIGHT TESTS: $passed of $($files.Count) passed")
    }
    $summary = if ($verdict.Count) { $verdict[0] } elseif ($finished) { $why = @(Get-Content (Join-Path $out 'batch-errors.txt') -ErrorAction SilentlyContinue | Where-Object { "$_".Trim() } | Select-Object -Last 1); "the runner ended with code $script:exitCode and no verdict ($(if ($why.Count) { $why[0] } else { 'no error text' })); see batch-errors.txt" } else { 'no verdict (time limit)' }
    foreach ($case in $cases) { Say "  $case" }
    Say "$summary ($minutes min; $out)."
    @("$(Get-Date -Format 'yyyy-MM-dd HH:mm')  $summary ($minutes min)") + $cases + @("Folder: $out") |
        Set-Content -Path (Join-Path $root 'latest.txt') -Encoding utf8
    RemoveBulk $out
} catch {
    Say "could not run: $($_.Exception.Message)"
    PostReport 'Reason: the run failed; patch-night.log on the server says why.'
    try { StopTestServers; StopTestQueries; if ($out) { RemoveCredentials $out } } catch { }
    try { if ($out) { Remove-Item (Join-Path $out 'config-source') -Recurse -Force -ErrorAction SilentlyContinue } } catch { }
    try { DropLeftoverSchemas } catch { }
}
exit 0
