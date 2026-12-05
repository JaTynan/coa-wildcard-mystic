<#
Publishes the friends' download site from the VM: the launcher, its settings and the client manifest.

The site folder (default F:\wildcard-site) is what the web server serves at the root; the client folder
(default F:\CoAClient) is served under /client/. Run by patch night after it updates the client folder,
or by hand after changing the client (for example after a client update in the manager).

  - launcher.json    realm address, first-install archive link and size, current launcher version
  - manifest.json    every client file with its size, MD5 and modified time (personal folders left out)
  - WildcardLauncher.zip, WildcardLauncher.ps1, WildcardLauncher.py (Linux), and the site folder (index.html, how-to-play.html, server.html, leaderboards.html, pets.html, changes.html, site.js, style.css, images)
  - changelog.json   the last week of merged pull requests, by day and by type, for the home page's "What's new" and the
                     Changes page. A PR body line "Changelog: <type>: <subject> | <what changed>" sets an entry (one line
                     per change; types new, balance, fix, server, site, known, internal; templates above the changelog code);
                     "Changelog: skip" leaves the PR out.
                     Without a typed line the type and subject come from the title. "internal" entries are only counted.
  - enchant-tooltips*.json, pet-tooltips.json, racial-tooltips.json, wildcard-tooltips.json and icons\   what each
                     Mystic Enchant, pet ability, racial, Wildcard ability and talent does, and its icon, for the Mystic
                     Enchants, Tameable pets, Racials, Abilities and talents, and My build pages: made by tooltips\build_spell_data.py with the server's
                     Python, from the server's spell data and the client's archives. If that fails the site keeps the
                     last ones, and the pages still work without them.
#>
param(
    [string] $Client = 'F:\CoAClient',
    [string] $Site = 'F:\wildcard-site',
    [string] $Settings = (Join-Path $PSScriptRoot 'launcher-settings.json'),
    [string] $Repo = 'JaTynan/coa-wildcard-mystic',
    [int] $ChangelogDays = 7,
    # The server folder: this script runs from <server>\patch-night\launcher.
    [string] $Server = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent)
)
$ErrorActionPreference = 'Stop'

$skipFolders = @('WTF', 'Cache', 'Logs', 'Errors', 'Screenshots')
New-Item -ItemType Directory -Force -Path $Site | Out-Null
$config = Get-Content $Settings -Raw | ConvertFrom-Json
# The first-install archive link is kept out of GitHub (23 Nov 2026): it lives in launcher-local.json next to the
# patch-night scripts on the VM, one folder up from here, beside signup-settings.json. launcher-settings.json may
# still carry one (an old checkout); the local file wins. With neither, stop: publishing an empty link would break
# every new install, and the site keeps its last good launcher.json meanwhile.
$localFile = Join-Path (Split-Path $PSScriptRoot -Parent) 'launcher-local.json'
$archiveUrl = [string] $config.clientArchiveUrl
if (Test-Path $localFile) {
    $local = Get-Content $localFile -Raw | ConvertFrom-Json
    if ($local.clientArchiveUrl) { $archiveUrl = [string] $local.clientArchiveUrl }
}
if (-not $archiveUrl) { throw "No client archive link: put {`"clientArchiveUrl`": `"...`"} in $localFile (see launcher\README.md)." }

# ---------------------------------------------------------------- manifest (hashes reused while size and time match)
$cacheFile = Join-Path $Site '.hash-cache.json'
$cache = @{}
if (Test-Path $cacheFile) {
    try { (Get-Content $cacheFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $cache[$_.Name] = $_.Value } } catch { }
}
$md5 = [Security.Cryptography.MD5]::Create()
$root = (Resolve-Path $Client).Path.TrimEnd('\')
$files = New-Object Collections.Generic.List[object]
$newCache = @{}
foreach ($item in Get-ChildItem -LiteralPath $root -Recurse -File -Force) {
    $relative = $item.FullName.Substring($root.Length + 1)
    if ($skipFolders -contains ($relative -split '\\')[0]) { continue }
    if ($item.Name -ieq 'realmlist.wtf') { continue }   # the launcher writes its own (the server address)
    if ($item.Name -ieq 'web.config') { continue }      # IIS's own settings for /client; IIS never serves it
    $stamp = "$($item.Length)|$($item.LastWriteTimeUtc.Ticks)"
    $known = $cache[$relative]
    if ($known -and $known.stamp -eq $stamp) { $hash = $known.md5 }
    else {
        $stream = [IO.File]::OpenRead($item.FullName)
        try { $hash = ([BitConverter]::ToString($md5.ComputeHash($stream))).Replace('-', '').ToLowerInvariant() }
        finally { $stream.Close() }
    }
    $newCache[$relative] = [pscustomobject] @{ stamp = $stamp; md5 = $hash }
    $mtime = ([DateTimeOffset] [datetime]::SpecifyKind($item.LastWriteTimeUtc, 'Utc')).ToUnixTimeSeconds()
    $files.Add([pscustomobject] @{ path = $relative; size = $item.Length; md5 = $hash; mtime = $mtime })
}
$md5.Dispose()
$manifest = [pscustomobject] @{ generated = (Get-Date).ToUniversalTime().ToString('o'); files = $files; remove = @($config.remove) }
$manifest | ConvertTo-Json -Depth 4 -Compress | Set-Content (Join-Path $Site 'manifest.json.new') -Encoding UTF8
Move-Item (Join-Path $Site 'manifest.json.new') (Join-Path $Site 'manifest.json') -Force
$newCache | ConvertTo-Json -Depth 3 -Compress | Set-Content $cacheFile -Encoding UTF8

# ---------------------------------------------------------------- launcher and page
$launcherVersion = [int] ((Select-String -Path (Join-Path $PSScriptRoot 'WildcardLauncher.ps1') -Pattern '^\$LauncherVersion = (\d+)').Matches[0].Groups[1].Value)
$linuxVersion = [int] ((Select-String -Path (Join-Path $PSScriptRoot 'WildcardLauncher.py') -Pattern '^LAUNCHER_VERSION = (\d+)').Matches[0].Groups[1].Value)
[pscustomobject] @{
    realm = $config.realm
    clientArchiveUrl = $archiveUrl
    clientArchiveBytes = [long] $config.clientArchiveBytes
    launcherVersion = $launcherVersion
    linuxLauncherVersion = $linuxVersion
    optionalAddons = @($config.optionalAddons)
} | ConvertTo-Json | Set-Content (Join-Path $Site 'launcher.json') -Encoding UTF8

Copy-Item (Join-Path $PSScriptRoot 'WildcardLauncher.ps1') $Site -Force
Copy-Item (Join-Path $PSScriptRoot 'WildcardLauncher.py') $Site -Force
# The whole site folder: the pages, their shared site.js and style.css, and images.
Copy-Item (Join-Path $PSScriptRoot 'site\*') $Site -Recurse -Force
# Cloudflare keeps .js and .css files for four hours but never the pages, so after an update a new page ran with the
# old site.js and style.css (29 Nov: the Mystic Enchants page stuck on "Loading..."). Each page now asks for them by
# a name that changes with their content (site.js?v=<hash>), so a new page always gets the files it was written for.
$versions = @{}
foreach ($asset in 'site.js', 'style.css') {
    $versions[$asset] = (Get-FileHash (Join-Path $Site $asset) -Algorithm MD5).Hash.Substring(0, 10).ToLower()
}
$stampAsset = [System.Text.RegularExpressions.MatchEvaluator] {
    param($m) '{0}="{1}?v={2}"' -f $m.Groups[1].Value, $m.Groups[2].Value, $versions[$m.Groups[2].Value]
}
foreach ($page in Get-ChildItem $Site -Filter *.html) {
    $html = [IO.File]::ReadAllText($page.FullName)
    $stamped = [regex]::Replace($html, '(href|src)="(site\.js|style\.css)(?:\?v=[0-9a-f]+)?"', $stampAsset)
    if ($stamped -ne $html) { [IO.File]::WriteAllText($page.FullName, $stamped, (New-Object System.Text.UTF8Encoding($false))) }
}
# The pages themselves went out with no Cache-Control at all, so a browser kept an old page for hours on a guess of
# its own (4 Dec: after the Dusk redesign, the Changes page still showed the old page, old colours and old list
# layout, while Home looked new). Every response now tells the browser to check for a newer copy first (no-cache: an
# unchanged page still comes back as a quick "not modified"). The client folder, site.js and style.css keep their
# current caching: the client files are large, and the pages ask for site.js and style.css by a versioned name.
$webConfig = Join-Path $Site 'web.config'
[xml] $iisConfig = if (Test-Path $webConfig) { Get-Content $webConfig -Raw } else { '<?xml version="1.0" encoding="UTF-8"?><configuration />' }
$iisBefore = $iisConfig.OuterXml
function Set-ClientCache([System.Xml.XmlElement] $Parent, [string] $Mode) {
    $node = $Parent
    foreach ($name in 'system.webServer', 'staticContent', 'clientCache') {
        $child = $node.SelectSingleNode($name)
        if (-not $child) { $child = $node.AppendChild($iisConfig.CreateElement($name)) }
        $node = $child
    }
    $node.SetAttribute('cacheControlMode', $Mode)
}
Set-ClientCache $iisConfig.DocumentElement 'DisableCache'
foreach ($path in 'client', 'site.js', 'style.css') {
    $location = $iisConfig.DocumentElement.SelectSingleNode("location[@path='$path']")
    if (-not $location) {
        $location = $iisConfig.DocumentElement.AppendChild($iisConfig.CreateElement('location'))
        $location.SetAttribute('path', $path)
    }
    Set-ClientCache $location 'NoControl'
}
if ($iisConfig.OuterXml -ne $iisBefore) { $iisConfig.Save($webConfig) }

# ---------------------------------------------------------------- tooltips and icons (a failure keeps the last ones)
$python = Join-Path $Server 'Runtime\python\python.exe'
$tipOut = Join-Path $env:TEMP 'wildcard-tooltips.out.txt'
$tipErr = Join-Path $env:TEMP 'wildcard-tooltips.err.txt'
try {
    if (-not (Test-Path $python)) { throw "no Python at $python" }
    $arguments = '-I "{0}" --server "{1}" --client "{2}" --site "{3}"' -f (Join-Path $PSScriptRoot 'tooltips\build_spell_data.py'), $Server, $Client, $Site
    $run = Start-Process -FilePath $python -ArgumentList $arguments -NoNewWindow -PassThru `
        -RedirectStandardOutput $tipOut -RedirectStandardError $tipErr
    $null = $run.Handle   # keeps the exit code readable after it ends
    # Normally seconds (a few minutes the first time it reads the icons); never let it hold up patch night.
    if (-not $run.WaitForExit(15 * 60 * 1000)) { $run.Kill(); throw 'it ran for 15 minutes and was stopped' }
    if ($run.ExitCode -ne 0) { throw ((Get-Content $tipErr -Tail 1) -join ' ') }
    $tooltips = [string] (Get-Content $tipOut -Tail 1)
}
catch { $tooltips = "Spell tooltips not refreshed: $($_.Exception.Message)" }

# ---------------------------------------------------------------- changelog (a GitHub hiccup keeps the last one)
# Patch-note layout as large live games write it: sections in a fixed order, one short line per change, balance
# changes as before and after. Template of a typed PR body line, by type:
#   new      Changelog: new: <feature> | <what it does, and how to get it>
#   balance  Changelog: balance: <ability> | <what changed> | <before> -> <after> | <why (optional developer note)>
#   fix      Changelog: fix: <ability or system> | <what it does now, or "Fixed an issue where ...">
#   server   Changelog: server: <what changed> | <what players notice>
#   site     Changelog: site: <page or launcher> | <what changed>
#   known    Changelog: known: <issue> | <workaround, if any>
#   internal Changelog: internal: <anything>   (tools, docs, agent work: counted, not listed)
# One line per change; a PR may have several. "Changelog: skip" leaves the PR out.
$changelogTypes = [ordered] @{ new = 'New'; balance = 'Balance changes'; fix = 'Bug fixes'; server = 'Server'
                               site = 'Website and launcher'; known = 'Known issues'; internal = 'Behind the scenes' }

function Get-ChangelogEntries([string] $Title, [string] $Body) {
    $lines = @([regex]::Matches($Body, '(?m)^Changelog:[ \t]*(.+?)[ \t]*\r?$') | ForEach-Object { $_.Groups[1].Value })
    if ($lines | Where-Object { $_ -ieq 'skip' }) { return }
    $result = New-Object Collections.Generic.List[object]
    foreach ($line in $lines) {
        $type = $null
        if ($line -match '^(?<type>[A-Za-z]+):[ \t]*(?<rest>.+)$' -and $changelogTypes.Contains($Matches.type.ToLower())) {
            $type = $Matches.type.ToLower(); $line = $Matches.rest
        }
        $result.Add((New-ChangelogEntry $type $line $Title))
    }
    if (-not $result.Count) { $result.Add((New-ChangelogEntry $null $Title $Title)) }
    $result
}

# "up" or "down" when both sides are numbers that differ, else "".
function Get-ChangeDirection([string] $Before, [string] $After) {
    $b = 0.0; $a = 0.0
    $culture = [Globalization.CultureInfo]::InvariantCulture
    $bOk = [double]::TryParse(($Before -replace '[^0-9.\-]', ''), [Globalization.NumberStyles]::Float, $culture, [ref] $b)
    $aOk = [double]::TryParse(($After -replace '[^0-9.\-]', ''), [Globalization.NumberStyles]::Float, $culture, [ref] $a)
    if ($bOk -and $aOk -and $a -ne $b) { return $(if ($a -gt $b) { 'up' } else { 'down' }) }
    ''
}

# "increased to 30% (was 20%)" when both sides are numbers, else "now X (was Y)".
function Format-BeforeAfter([string] $Before, [string] $After) {
    switch (Get-ChangeDirection $Before $After) {
        'up' { return "increased to $After (was $Before)" }
        'down' { return "reduced to $After (was $Before)" }
    }
    "now $After (was $Before)"
}

function New-ChangelogEntry([string] $Type, [string] $Text, [string] $Title) {
    if (-not $Type) { $Type = Get-ChangelogType $Title }
    $parts = @($Text -split '[ \t]*\|[ \t]*' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $subject = if ($parts.Count) { $parts[0] } else { $Text.Trim() }
    $detail = ''; $note = ''; $change = $null
    if ($Type -eq 'balance' -and $parts.Count -ge 3 -and $parts[2] -match '^(?<before>.+?)[ \t]*(->|\u2192)[ \t]*(?<after>.+)$') {
        $before = $Matches.before; $after = $Matches.after
        $detail = "$($parts[1]) $(Format-BeforeAfter $before $after)"
        $change = [pscustomobject] @{ stat = $parts[1]; before = $before; after = $after; direction = (Get-ChangeDirection $before $after) }
        if ($parts.Count -ge 4) { $note = $parts[3] }
    }
    elseif ($parts.Count -ge 2) { $detail = ($parts[1..($parts.Count - 1)] -join '; ') }
    elseif ($subject -match '^(?<lead>[^:]{2,60}?):[ \t]+(?<rest>.+)$') {
        $lead = $Matches.lead; $rest = $Matches.rest
        # A title such as "Fix wave 2 batch 02: Taste of Success, ..." keeps only what follows the internal label.
        if ($lead -match '^(?i)(fix|fixes)\b|\bbatch\b|\bwave\b') { $subject = $rest }
        else { $subject = $lead; $detail = $rest }
    }
    [pscustomobject] @{ type = $Type; subject = $subject.TrimEnd('.'); detail = $detail.TrimEnd('.'); note = $note; change = $change }
}

function Get-ChangelogType([string] $Title) {
    switch -Regex ($Title) {
        '^(?i)(docs?|ledger|agents?|skills?|slim|tools?|handoff|lag incident|gameplay tests?|cheaper agent|ci|tests?)\b' { return 'internal' }
        '(?i)\b(review|reviews|opus|fable|audit|ledger|agent|pre-?flight)\b' { return 'internal' }
        '(?i)\b(website|site|launcher|sign-?up)\b|^(?i)pet tooltips\b' { return 'site' }
        '(?i)\b(balance|nerf|buff)\b' { return 'balance' }
        '^(?i)(fix|repair)' { return 'fix' }
        '(?i)\b(bots?|lag|restart|patch night|server|xp rate|weekend)\b' { return 'server' }
        '^(?i)(new|add|adds|added)\b' { return 'new' }
    }
    'fix'
}

$changeCount = 0
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
try {
    $since = (Get-Date).Date.AddDays(1 - $ChangelogDays)
    # Windows PowerShell hands back a top-level JSON array as ONE object; assigning it directly (no @(), which would
    # nest it) keeps the array itself, so foreach sees each pull request.
    $pulls = Invoke-RestMethod -UseBasicParsing -Headers @{ 'User-Agent' = 'wildcard-site' } `
        -Uri "https://api.github.com/repos/$Repo/pulls?state=closed&base=main&sort=updated&direction=desc&per_page=100"
    $entries = New-Object Collections.Generic.List[object]
    foreach ($pull in $pulls) {
        if (-not $pull.merged_at) { continue }
        # Windows PowerShell may already have turned the date into a DateTime; otherwise parse GitHub's ISO text.
        $merged = if ($pull.merged_at -is [datetime]) { $pull.merged_at.ToLocalTime() }
                  else { [DateTimeOffset]::Parse([string] $pull.merged_at, [Globalization.CultureInfo]::InvariantCulture).ToLocalTime().DateTime }
        if ($merged -lt $since) { continue }
        $parsed = @(Get-ChangelogEntries ([string] $pull.title) ([string] $pull.body))
        foreach ($entry in $parsed) {
            $entries.Add([pscustomobject] @{ merged = $merged; type = $entry.type; subject = $entry.subject
                                             detail = $entry.detail; note = $entry.note; change = $entry.change
                                             number = [int] $pull.number })
        }
    }
    $days = New-Object Collections.Generic.List[object]
    foreach ($group in ($entries | Sort-Object merged -Descending | Group-Object { $_.merged.ToString('yyyy-MM-dd') } | Sort-Object Name -Descending)) {
        $first = $group.Group[0].merged
        $shown = @($group.Group | Where-Object { $_.type -ne 'internal' })
        $sections = New-Object Collections.Generic.List[object]
        foreach ($type in $changelogTypes.Keys) {
            if ($type -eq 'internal') { continue }
            $ofType = @($shown | Where-Object { $_.type -eq $type })
            if (-not $ofType.Count) { continue }
            $items = @($ofType | ForEach-Object {
                [pscustomobject] @{ subject = $_.subject; detail = $_.detail; note = $_.note; change = $_.change; number = $_.number
                                    text = $(if ($_.detail) { "$($_.subject): $($_.detail)" } else { $_.subject }) } })
            $sections.Add([pscustomobject] @{ type = $type; heading = $changelogTypes[$type]; items = $items })
        }
        $flat = @($sections | ForEach-Object { $_.items })
        $days.Add([pscustomobject] @{ date = $group.Name; label = $first.ToString('dddd d MMMM'); sections = $sections.ToArray()
                                      items = $flat; behindTheScenes = ($group.Group.Count - $shown.Count) })
    }
    $changeCount = @($entries | Where-Object { $_.type -ne 'internal' }).Count
    $changelog = [pscustomobject] @{ generated = (Get-Date).ToUniversalTime().ToString('o'); days = $days.ToArray() }
    ConvertTo-Json -InputObject $changelog -Depth 8 | Set-Content (Join-Path $Site 'changelog.json') -Encoding UTF8
}
catch { $changeCount = -1; $changeError = $_.Exception.Message }
$stage = Join-Path $env:TEMP 'wildcard-launcher'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'WildcardLauncher.ps1'), (Join-Path $PSScriptRoot 'Start Wildcard.cmd') $stage
Set-Content (Join-Path $stage 'launcher-site.txt') $config.site -Encoding ASCII
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath (Join-Path $Site 'WildcardLauncher.zip') -Force
Remove-Item $stage -Recurse -Force

$changes = if ($changeCount -lt 0) { "changelog not refreshed ($changeError)" } else { "$changeCount change(s) in the last $ChangelogDays days" }
"Published {0} client files ({1:N1} GB), launcher version {2}, {3}, to {4}." -f $files.Count, (($files | Measure-Object -Property size -Sum).Sum / 1GB), $launcherVersion, $changes, $Site
$tooltips
