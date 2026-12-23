<#
Adds settled changes to tooltips\change-archive.jsonl, the committed half of the wiki's change histories. Publish reads
newer changes straight from GitHub each night, so a late run loses nothing: it only keeps that nightly read short. Run
it about once a month (the wildcard-wiki-and-changelog skill), or with -All after correcting old lines in
changelog-notes.txt, and commit the file.

  pwsh -NoProfile -File launcher/Update-ChangeArchive.ps1 [-All]
  pwsh -NoProfile -File launcher/Update-ChangeArchive.ps1 -PullsFile pulls.json -ReleasesFile releases.json

The two files hold GitHub's answers for closed pull requests and releases, for a machine that can only reach GitHub
through gh. A change counts as settled two days after it reached players; a pull request with a later change waits.
#>
param([string] $Repo = 'JaTynan/coa-wildcard-mystic', [switch] $All, [string] $PullsFile, [string] $ReleasesFile,
      $Now)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Changelog.ps1')
if (-not $Now) { $Now = Get-ServerTime }
$Now = [datetime] $Now
$archiveFile = Join-Path (Join-Path $PSScriptRoot 'tooltips') 'change-archive.jsonl'
$since = [datetime] '2026-10-01'
$archiveEnd = Get-ChangeArchiveEnd $archiveFile
if ($archiveEnd -and -not $All) { $since = $archiveEnd.AddDays(-7) }
if ($PullsFile) { $pulls = Get-Content $PullsFile -Raw -Encoding UTF8 | ConvertFrom-Json } else { $pulls = @(Get-WildcardPulls $Repo $since) }
if ($ReleasesFile) { $releases = Get-Content $ReleasesFile -Raw -Encoding UTF8 | ConvertFrom-Json } else { $releases = @(Get-WildcardReleases $Repo) }
$core = [string] (Get-Content (Join-Path (Split-Path $PSScriptRoot -Parent) 'server-release.txt') |
    Where-Object { $_ -match '^server-' } | Select-Object -First 1)
$rows = @(New-WildcardHistory $pulls (Get-ChangelogNotes (Join-Path $PSScriptRoot 'changelog-notes.txt')) $Now $releases $core.Trim())
$settledBy = $Now.Date.AddDays(-2).ToString('yyyy-MM-dd')
$waiting = @{}; $fresh = @{}
foreach ($row in $rows) { if ($row.date -gt $settledBy) { $waiting[$row.number] = $true } }
foreach ($row in $rows) { if (-not $waiting[$row.number]) { $fresh[$row.number] = $true } }

$lines = New-Object Collections.Generic.List[string]
if (Test-Path $archiveFile) {
    foreach ($line in Get-Content $archiveFile -Encoding UTF8) {
        if ($line -match '"number":(\d+),' -and -not $fresh[[int] $Matches[1]]) { $lines.Add($line) }
    }
}
$before = $lines.Count
foreach ($row in $rows) { if ($fresh[$row.number]) { $lines.Add((ConvertTo-Json -InputObject $row -Compress)) } }
$sorted = [string[]] $lines.ToArray()
[Array]::Sort($sorted, [StringComparer]::Ordinal)
[IO.File]::WriteAllText($archiveFile, (($sorted -join "`n") + "`n"), (New-Object Text.UTF8Encoding $false))
"Change archive: $($sorted.Count) changes, $($sorted.Count - $before) written now from $($fresh.Count) pull requests, $($waiting.Count) not settled yet."
