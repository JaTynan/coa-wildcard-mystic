<#
Publishes the friends' download site from the VM: the launcher, its settings and the client manifest.

The site folder (default F:\wildcard-site) is what the web server serves at the root; the client folder
(default F:\CoAClient) is served under /client/. Run by patch night after it updates the client folder,
or by hand after changing the client (for example after a client update in the manager).

  - launcher.json    realm address, first-install archive link and size, current launcher version
  - manifest.json    every client file with its size, MD5 and modified time (personal folders left out)
  - WildcardLauncher.zip, WildcardLauncher.ps1, WildcardLauncher.py (Linux), and the site folder (index.html, how-to-play.html, server.html, leaderboards.html, wiki.html, planner.html, changes.html, site.js, style.css, images)
  - changelog.json   the last week of merged pull requests, by day, then by area (abilities by class, enchants, items,
                     bots, interface, site, server, known issues), for the home page's "What's new" and the Changes
                     page. A PR body line "Changelog: <type>: [<class or area>] <subject> | <what changed>" sets an
                     entry, one per change; Changelog.ps1 has the templates and the corrections file
                     (changelog-notes.txt). "Changelog: skip" leaves the PR out.
  - enchant-tooltips*.json, pet-tooltips.json, racial-tooltips.json, wildcard-tooltips.json and icons\   what each
                     Mystic Enchant, pet ability, racial, Wildcard ability and talent does, and its icon, for the wiki
                     and the Build Planner (wiki-details.json: ranks, costs and cooldowns): made by tooltips\build_spell_data.py with the server's
                     Python, from the server's spell data and the client's archives. If that fails the site keeps the
                     last ones, and the pages still work without them.
  - wiki-history.json   every dated change on each ability, talent, enchant, race and guide page of the wiki, made by
                     tooltips\wiki_history.py from the same Changelog lines and the committed older ones
                     (tooltips\change-archive.jsonl, kept up by Update-ChangeArchive.ps1).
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
# Layout, line templates and the corrections file: Changelog.ps1.
. (Join-Path $PSScriptRoot 'Changelog.ps1')
$changeCount = 0
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
try {
    # Everything merged since the weekly page's first day, or since the wiki's committed archive ends, if earlier.
    $archiveFile = Join-Path $PSScriptRoot 'tooltips\change-archive.jsonl'
    $since = (Get-ServerTime).Date.AddDays(-$ChangelogDays - 3)
    $archiveEnd = Get-ChangeArchiveEnd $archiveFile
    if ($archiveEnd -and $archiveEnd.AddDays(-7) -lt $since) { $since = $archiveEnd.AddDays(-7) }
    $pulls = @(Get-WildcardPulls $Repo $since)
    $releases = @(Get-WildcardReleases $Repo)
    $notes = Get-ChangelogNotes (Join-Path $PSScriptRoot 'changelog-notes.txt')
    $releaseFile = Join-Path (Split-Path $PSScriptRoot -Parent) 'server-release.txt'
    $core = ''
    if (Test-Path $releaseFile) {
        $core = [string] (Get-Content $releaseFile | Where-Object { $_ -match '^server-' } | Select-Object -First 1)
    }
    $changelog = New-WildcardChangelog $pulls $ChangelogDays $notes (Get-ServerTime) $releases $core.Trim()
    $changeCount = $changelog.count
    ConvertTo-Json -InputObject $changelog -Depth 10 | Set-Content (Join-Path $Site 'changelog.json') -Encoding UTF8
}
catch { $changeCount = -1; $changeError = $_.Exception.Message }

# ---------------------------------------------------------------- the wiki's change histories (a failure keeps the last)
$recent = Join-Path $env:TEMP 'wildcard-recent-changes.json'
try {
    if ($changeCount -lt 0) { throw 'the changelog was not read' }
    if (-not (Test-Path $python)) { throw "no Python at $python" }
    $rows = @(New-WildcardHistory $pulls $notes (Get-ServerTime) $releases $core.Trim())
    ConvertTo-Json -InputObject $rows -Depth 3 -Compress | Set-Content $recent -Encoding UTF8
    $arguments = '-I "{0}" --site "{1}" --recent "{2}"' -f (Join-Path $PSScriptRoot 'tooltips\wiki_history.py'), $Site, $recent
    $run = Start-Process -FilePath $python -ArgumentList $arguments -NoNewWindow -PassThru `
        -RedirectStandardOutput $tipOut -RedirectStandardError $tipErr
    $null = $run.Handle
    if (-not $run.WaitForExit(5 * 60 * 1000)) { $run.Kill(); throw 'it ran for 5 minutes and was stopped' }
    if ($run.ExitCode -ne 0) { throw ((Get-Content $tipErr -Tail 1) -join ' ') }
    $history = [string] (Get-Content $tipOut -Tail 1)
}
catch { $history = "Wiki history not refreshed: $($_.Exception.Message)" }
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
$history
