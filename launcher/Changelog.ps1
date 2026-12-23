<#
The changelog the site's What's new box and Changes page show: the last week of merged pull requests, laid out the
way large live games write hotfix notes. Each day lists areas in a fixed order (abilities and talents split by class,
Mystic Enchants, items, dungeons, bots, the interface, the website, the server, known issues), one short sentence per
change, and balance changes as before and after. Dot-sourced by Publish-WildcardSite.ps1; works in Windows PowerShell
5.1 and PowerShell 7.

A PR body line sets an entry, one line per change (a PR may have several):
  Changelog: <type>: [<area or class>] <subject> | <what changed>
Types and their templates:
  new      Changelog: new: [<area>] <feature> | <what it does, and how to get it>
  balance  Changelog: balance: [<class>] <ability> | <what changed> | <before> -> <after> | <why (optional developer note)>
  fix      Changelog: fix: [<class>] <ability or system> | <what it does now, starting lower case: "now ...", "no longer ...">
  server   Changelog: server: <what changed> | <what players notice>
  site     Changelog: site: <page or launcher> | <what changed>
  known    Changelog: known: <issue> | <workaround, if any>
  internal Changelog: internal: <anything>   (tools, docs, agent work: counted, not listed)
"Changelog: skip" leaves the PR out. The [area or class] tag is optional: a class (Death Knight, Druid, Hunter, Mage,
Paladin, Priest, Rogue, Shaman, Warlock, Warrior, or General for Wildcard's own abilities) files the entry under
Abilities and talents for that class, as the ability ledger's class column says; an area name or one of its short
names below files it there, and "<area> / <group>" adds a group heading (for example "Dungeons / Molten Core").
Without a tag the area comes from the type and a few words in the subject. A second [tag] right after it, or a
[tag] at the end of the line, is a condition shown in italics before the change, such as [With the next server build]
for code that waits for a build. A change whose condition starts "With the next server build" is dated the day that
build reaches players instead of its merge day, and the condition is not shown (James, 18 Dec 2026): the patch night
after the first build of the installed core that contains it, or the expected night when none has been built yet.
"...and client patch" stays as the condition "Needs the client patch update". Every entry reads
"<subject>: <what changed>", whatever case the line used.

Lines written off-template still land in one place: other type words (feature, change, tweak, settings, ...) map to
the seven types above, a type word the script does not know is dropped when a [tag] follows it, and a tag that names
no class or area is dropped after its words pick the area, so no "change:" or "[Mystic Enchant]" text reaches the
page.

changelog-notes.txt beside this script replaces the lines of a merged PR whose body predates this layout or needs a
correction: a line "#<number>" starts that PR's block, and each line after it is written as after "Changelog: ".
#>

$changelogTypes = [ordered] @{ new = 'New'; balance = 'Balance changes'; fix = 'Bug fixes'; server = 'Server'
                               site = 'Website and launcher'; known = 'Known issues'; internal = 'Behind the scenes' }

$changelogTypeAliases = @{
    feature = 'new'; features = 'new'; added = 'new'; add = 'new'; professions = 'new'
    change = 'balance'; changed = 'balance'; changes = 'balance'; tweak = 'balance'; tweaks = 'balance'
    rework = 'balance'
    fixed = 'fix'; fixes = 'fix'; bugfix = 'fix'; ability = 'fix'; talent = 'fix'; data = 'fix'
    settings = 'server'; setting = 'server'; perf = 'server'; performance = 'server'; bots = 'server'; bot = 'server'
    website = 'site'; launcher = 'site'; tools = 'internal'; docs = 'internal'
}

$changelogAreas = [ordered] @{
    new = 'New'; abilities = 'Abilities and talents'; enchants = 'Mystic Enchants'; items = 'Items and cards'
    dungeons = 'Dungeons and raids'; world = 'World and quests'; bots = 'Bots'; interface = 'Interface and addons'
    site = 'Website and launcher'; server = 'Server'; known = 'Known issues'
}

$changelogAreaNames = @{
    'new' = 'new'; 'abilities' = 'abilities'; 'abilities and talents' = 'abilities'; 'talents' = 'abilities'
    'mystic enchants' = 'enchants'; 'mystic enchant' = 'enchants'; 'enchants' = 'enchants'; 'enchant' = 'enchants'
    'items' = 'items'; 'items and cards' = 'items'; 'cards' = 'items'; 'card packs' = 'items'
    'dungeons' = 'dungeons'; 'dungeons and raids' = 'dungeons'; 'raids' = 'dungeons'; 'dungeon' = 'dungeons'; 'raid' = 'dungeons'
    'battlegrounds' = 'dungeons'; 'battleground' = 'dungeons'
    'pvp' = 'dungeons'
    'world' = 'world'; 'world and quests' = 'world'; 'quests' = 'world'; 'quest' = 'world'
    'bots' = 'bots'; 'bot' = 'bots'
    'interface' = 'interface'; 'interface and addons' = 'interface'; 'addons' = 'interface'; 'ui' = 'interface'
    'website' = 'site'; 'site' = 'site'; 'launcher' = 'site'; 'website and launcher' = 'site'
    'server' = 'server'; 'known' = 'known'; 'known issues' = 'known'
}

# Tags that name a group inside an area rather than a class.
$changelogAreaGroups = @{
    'pets' = @('abilities', 'Pets'); 'pet' = @('abilities', 'Pets')
    'crafting' = @('items', 'Professions'); 'professions' = @('items', 'Professions')
    'profession' = @('items', 'Professions')
}

$changelogClasses = [ordered] @{
    'death knight' = 'Death Knight'; 'deathknight' = 'Death Knight'; 'druid' = 'Druid'; 'hunter' = 'Hunter'
    'mage' = 'Mage'; 'paladin' = 'Paladin'; 'priest' = 'Priest'; 'rogue' = 'Rogue'; 'shaman' = 'Shaman'
    'warlock' = 'Warlock'; 'warrior' = 'Warrior'; 'any class' = 'General'; 'general' = 'General'
    'wildcard' = 'General'; 'racials' = 'Racials'; 'racial' = 'Racials'
}
$changelogNextBuild = '^(?i)with the next (server )?build\b[ \t]*(?<rest>.*?)\.?$'

$changelogConditionWords = '(?i)\b(build|restart|patch night|client patch|needs?)\b'

$changelogClassOrder = @('', 'Death Knight', 'Druid', 'Hunter', 'Mage', 'Paladin', 'Priest', 'Rogue', 'Shaman',
                         'Warlock', 'Warrior', 'General', 'Pets', 'Racials')

function Get-ChangelogNotes([string] $Path) {
    $notes = @{}
    if (-not $Path -or -not (Test-Path $Path)) { return $notes }
    $current = $null
    foreach ($raw in Get-Content $Path -Encoding UTF8) {
        $line = $raw.Trim()
        if (-not $line) { continue }
        if ($line -match '^#(?<number>\d+)\b') {
            $current = [int] $Matches.number
            $notes[$current] = New-Object Collections.Generic.List[string]
            continue
        }
        if ($line.StartsWith('#') -or $null -eq $current) { continue }
        $notes[$current].Add($line)
    }
    $notes
}

function Get-ChangelogEntries([string] $Title, [string] $Body, [string[]] $Lines = $null) {
    if ($null -eq $Lines) {
        $Lines = @([regex]::Matches($Body, '(?m)^Changelog:[ \t]*(.+?)[ \t]*\r?$') | ForEach-Object { $_.Groups[1].Value })
    }
    if ($Lines | Where-Object { $_ -ieq 'skip' }) { return }
    $result = New-Object Collections.Generic.List[object]
    foreach ($line in $Lines) {
        $type = $null
        if ($line -match '^(?<type>[A-Za-z]+):[ \t]*(?<rest>.+)$') {
            $word = $Matches.type.ToLower(); $rest = $Matches.rest
            if ($changelogTypes.Contains($word)) { $type = $word; $line = $rest }
            elseif ($changelogTypeAliases.ContainsKey($word)) { $type = $changelogTypeAliases[$word]; $line = $rest }
            elseif ($rest.StartsWith('[')) { $line = $rest }
        }
        $result.Add((New-ChangelogEntry $type $line $Title))
    }
    if (-not $result.Count) { $result.Add((New-ChangelogEntry $null $Title $Title)) }
    $result
}

# "up" or "down" when the first number on each side differs, else "".
function Get-ChangeDirection([string] $Before, [string] $After) {
    $culture = [Globalization.CultureInfo]::InvariantCulture
    $b = [regex]::Match($Before, '-?\d+(\.\d+)?'); $a = [regex]::Match($After, '-?\d+(\.\d+)?')
    if (-not $b.Success -or -not $a.Success) { return '' }
    $bValue = [double]::Parse($b.Value, $culture); $aValue = [double]::Parse($a.Value, $culture)
    if ($aValue -eq $bValue) { return '' }
    if ($aValue -gt $bValue) { 'up' } else { 'down' }
}

# "increased to 30% (was 20%)" when both sides are numbers, else "now X (was Y)".
function Format-BeforeAfter([string] $Before, [string] $After) {
    switch (Get-ChangeDirection $Before $After) {
        'up' { return "increased to $After (was $Before)" }
        'down' { return "reduced to $After (was $Before)" }
    }
    "now $After (was $Before)"
}

# The area and group a [tag] names, or $null when the tag is neither a class nor an area.
function Resolve-ChangelogTag([string] $Tag) {
    $parts = @($Tag -split '[ \t]*/[ \t]*' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if (-not $parts.Count) { return $null }
    $key = $parts[0].ToLower()
    if ($key -in @('tools', 'tool', 'docs', 'agents', 'internal')) { return @{ area = 'internal'; group = '' } }
    if ($changelogAreaGroups.ContainsKey($key)) {
        return @{ area = $changelogAreaGroups[$key][0]; group = $changelogAreaGroups[$key][1] }
    }
    if ($changelogClasses.Contains($key)) { return @{ area = 'abilities'; group = $changelogClasses[$key] } }
    if ($changelogAreaNames.ContainsKey($key)) {
        $group = ''
        if ($parts.Count -ge 2) { $group = ($parts[1..($parts.Count - 1)] -join ' / ') }
        return @{ area = $changelogAreaNames[$key]; group = $group }
    }
    $null
}

function Get-ChangelogArea([string] $Type, [string] $Text) {
    switch ($Type) {
        'new' { return 'new' }
        'site' { return 'site' }
        'known' { return 'known' }
    }
    switch -Regex ($Text) {
        '(?i)\bmystic enchant|\benchants?\b' { return 'enchants' }
        '(?i)\b(card packs?|cards?|scrolls?|items?|darkmoon|tickets?)\b' { return 'items' }
        '(?i)\b(dungeons?|raids?|molten core|instances?)\b' { return 'dungeons' }
        '(?i)\b(quests?|capitals?|cities|auction)\b' { return 'world' }
        '(?i)\bbots?\b' { return 'bots' }
        '(?i)\b(addons?|report bug|window|interface|reroll)\b' { return 'interface' }
    }
    if ($Type -eq 'server') { return 'server' }
    'abilities'
}

function New-ChangelogEntry([string] $Type, [string] $Text, [string] $Title) {
    if (-not $Type) { $Type = Get-ChangelogType $Title }
    $Text = $Text.Trim()
    $where = $null; $condition = ''; $hint = ''
    if ($Text -match '^\[(?<tag>[^\]]+)\][ \t]*(?<rest>.+)$') {
        $tag = $Matches.tag; $rest = $Matches.rest
        $where = Resolve-ChangelogTag $tag
        if ($where) { $Text = $rest }
        elseif ($tag -notmatch $changelogConditionWords) { $hint = $tag; $Text = $rest }
    }
    if ($Text -match '^\[(?<condition>[^\]]+)\][ \t]*(?<rest>.+)$') { $condition = $Matches.condition; $Text = $Matches.rest }
    if (-not $condition -and $Text -match '^(?<rest>.+?)[ \t]*\[(?<condition>[^\]]+)\][ \t]*\.?$') {
        $trailing = $Matches.condition; $rest = $Matches.rest
        if ($trailing -match $changelogConditionWords) { $condition = $trailing; $Text = $rest }
    }
    if ($where -and $where.area -eq 'internal') { $Type = 'internal'; $where = $null }
    $parts = @($Text -split '[ \t]*\|[ \t]*' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $subject = if ($parts.Count) { $parts[0] } else { $Text }
    $detail = ''; $note = ''; $change = $null
    $inlineChange = '^(?<stat>.*?)[ \t]*(?<before>[^ \t]+)[ \t]*(->|\u2192)[ \t]*(?<after>.+)$'
    if ($Type -eq 'balance' -and $parts.Count -eq 2 -and $parts[1] -match $inlineChange) {
        $parts = @($parts[0], $Matches.stat, "$($Matches.before) -> $($Matches.after)")
    }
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
        else { $subject = $lead; $detail = $rest.Substring(0, 1).ToUpper() + $rest.Substring(1) }
    }
    if (-not $where) { $where = @{ area = (Get-ChangelogArea $Type "$hint $subject $detail"); group = '' } }
    if ($where.area -eq 'abilities' -and -not $where.group) { $where = @{ area = 'abilities'; group = 'General' } }
    if ($detail -cmatch '^(is|are) (?<rest>an? .+)$') { $detail = $Matches.rest }
    if ($detail -cmatch '^[a-z]') { $detail = $detail.Substring(0, 1).ToUpper() + $detail.Substring(1) }
    if (-not $detail) { $subject = $subject.TrimEnd('.') }
    [pscustomobject] @{ type = $Type; area = $where.area; group = $where.group; subject = $subject
                        detail = $detail.TrimEnd('.'); note = $note; change = $change; condition = $condition }
}

function Get-ChangelogType([string] $Title) {
    switch -Regex ($Title) {
        '^(?i)(docs?|ledger|agents?|skills?|slim|tools?|handoff|lag incident|gameplay tests?|cheaper agent|ci|tests?)\b' {
            return 'internal'
        }
        '^(?i)(settings?|patch night)\b' { return 'internal' }
        '(?i)\b(review|reviews|opus|fable|audit|ledger|agent|pre-?flight)\b' { return 'internal' }
        '(?i)\b(website|site|launcher|sign-?up)\b|^(?i)pet tooltips\b' { return 'site' }
        '(?i)\b(balance|nerf|buff)\b' { return 'balance' }
        '^(?i)(fix|repair)' { return 'fix' }
        '(?i)\b(bots?|lag|restart|patch night|server|xp rate|weekend)\b' { return 'server' }
        '^(?i)(new|add|adds|added)\b' { return 'new' }
    }
    'fix'
}

function Get-ChangelogText($Entry) {
    $text = if (-not $Entry.detail) { $Entry.subject } else { "$($Entry.subject): $($Entry.detail)" }
    if ($Entry.condition) { $text = "[$($Entry.condition)] $text" }
    $text
}

# Pulls: GitHub's closed pull requests (number, title, body, merged_at). Returns the changelog object.
# Every day on the site is a day in Sydney, where the server runs, whatever this computer's own time zone is.
$changelogZone = try { [TimeZoneInfo]::FindSystemTimeZoneById('AUS Eastern Standard Time') }
                 catch { [TimeZoneInfo]::FindSystemTimeZoneById('Australia/Sydney') }
function Get-ServerTime { [TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $changelogZone) }

# PowerShell may already have turned a GitHub date into a DateTime; otherwise parse GitHub's ISO text.
function ConvertFrom-GitHubDate($Value) {
    if ($Value -is [datetime]) { $utc = $Value.ToUniversalTime() }
    else { $utc = [DateTimeOffset]::Parse([string] $Value, [Globalization.CultureInfo]::InvariantCulture).UtcDateTime }
    [TimeZoneInfo]::ConvertTimeFromUtc($utc, $changelogZone)
}

# The patch night that installs a build published at $Published: the same morning before 3:30 am, else the next one.
function Get-PatchNightDate([datetime] $Published) {
    if ($Published.TimeOfDay -lt [TimeSpan]::FromMinutes(210)) { return $Published.Date }
    $Published.Date.AddDays(1)
}

# Releases: GitHub's releases of this repository. A world server build's created_at is the date of the commit it was
# built from, which is a second or so before that merge's merged_at, so a build contains a pull request merged up to a
# few seconds after it, or the one whose merge commit it was built from. Core names the installed core
# (server-release.txt) because patch night installs only builds for it; without one every build counts.
function Get-WildcardBuilds($Releases, [string] $Core = '') {
    $prefix = if ($Core) { "wcme-$Core-*" } else { 'wcme-*' }
    @($Releases | Where-Object { $_.tag_name -like $prefix -and -not $_.draft -and $_.published_at } | ForEach-Object {
        [pscustomobject] @{ built = (ConvertFrom-GitHubDate $_.created_at); commit = [string] $_.target_commitish
                            live = (Get-PatchNightDate (ConvertFrom-GitHubDate $_.published_at)) }
    } | Sort-Object built)
}

# The day a change that waits for a build reaches players: the patch night after the first build containing it, or,
# with no such build yet, the night after the evening build (about 8:30 pm), and never before tomorrow.
function Get-BuildLiveDate([datetime] $Merged, [string] $MergeCommit, $Builds, [datetime] $Now) {
    $contains = { $_.built -ge $Merged.AddSeconds(-5) -or ($MergeCommit -and $_.commit -eq $MergeCommit) }
    $build = @($Builds | Where-Object $contains) | Select-Object -First 1
    if ($build) { return $build.live }
    $expected = $Merged.Date.AddDays(1)
    if ($Merged.TimeOfDay -ge [TimeSpan]::FromMinutes(1230)) { $expected = $Merged.Date.AddDays(2) }
    if ($expected -le $Now.Date) { $expected = $Now.Date.AddDays(1) }
    $expected
}

# Every changelog entry of the given pull requests, dated by the day it reaches players (.merged). Pulls: GitHub's
# closed pull requests (number, title, body, merged_at, merge_commit_sha); Builds: from Get-WildcardBuilds, to date
# changes that wait for a server build by the day that build goes live.
function Get-DatedEntries($Pulls, [hashtable] $Notes, [datetime] $Now, $Builds, [datetime] $Since) {
    foreach ($pull in $Pulls) {
        if (-not $pull.merged_at) { continue }
        $merged = ConvertFrom-GitHubDate $pull.merged_at
        if ($merged -lt $Since.AddDays(-3)) { continue }
        $number = [int] $pull.number
        $lines = $null
        if ($Notes.ContainsKey($number)) { $lines = [string[]] $Notes[$number].ToArray() }
        foreach ($entry in @(Get-ChangelogEntries ([string] $pull.title) ([string] $pull.body) $lines)) {
            $live = $merged
            if ($entry.condition -match $changelogNextBuild) {
                $rest = $Matches.rest
                $live = Get-BuildLiveDate $merged ([string] $pull.merge_commit_sha) $Builds $Now
                $entry.condition = ''
                if ($rest -match '(?i)\bclient patch\b') { $entry.condition = 'Needs the client patch update' }
            }
            if ($live -lt $Since) { continue }
            $entry | Add-Member -NotePropertyName merged -NotePropertyValue $live
            $entry | Add-Member -NotePropertyName number -NotePropertyValue $number
            $entry
        }
    }
}

# The flat rows behind the wiki's change histories (tooltips\wiki_history.py matches them to abilities, talents and
# enchants): one row per entry, internal ones left out. Unlike the weekly page this can reach back months, over
# several cores, so builds made before the installed core's first one count whatever core they were for.
function New-WildcardHistory($Pulls, [hashtable] $Notes = @{}, [datetime] $Now = (Get-ServerTime), $Releases = @(), [string] $Core = '') {
    $builds = @(Get-WildcardBuilds $Releases $Core)
    if ($Core -and $builds.Count) {
        $first = $builds[0].built
        $builds = @(Get-WildcardBuilds $Releases '' | Where-Object { $_.built -lt $first }) + $builds
    }
    $rows = foreach ($entry in @(Get-DatedEntries $Pulls $Notes $Now $builds ([datetime] '2000-01-01'))) {
        if ($entry.type -eq 'internal') { continue }
        $row = [ordered] @{ date = $entry.merged.ToString('yyyy-MM-dd'); number = $entry.number; type = $entry.type
                            area = $entry.area; group = $entry.group; subject = $entry.subject; detail = $entry.detail }
        if ($entry.note) { $row.note = $entry.note }
        if ($entry.change) { $row.stat = $entry.change.stat; $row.before = $entry.change.before; $row.after = $entry.change.after }
        [pscustomobject] $row
    }
    @($rows | Sort-Object date, number)
}

# The merged pull requests and releases the changelog needs, straight from GitHub: everything updated since $Since, a
# page of 100 at a time (one page was not enough for a week: 126 merges in the week to 23 Dec), and every release.
# $UpdatedSince: stop once a page's last item is older. Not a script block: patch night calls Publish with &, and a
# block closed over a variable cannot see the functions of a script run that way.
function Get-GitHubPages([string] $Url, $UpdatedSince = $null, [int] $MaxPages = 30) {
    for ($page = 1; $page -le $MaxPages; $page++) {
        # Windows PowerShell hands back a top-level JSON array as ONE object; assigning it directly (no @(), which
        # would nest it) keeps the array itself, so foreach sees each item.
        $items = Invoke-RestMethod -UseBasicParsing -TimeoutSec 30 -Headers @{ 'User-Agent' = 'wildcard-site' } -Uri "$Url&per_page=100&page=$page"
        $count = 0
        foreach ($item in $items) { $count++; $last = $item; $item }
        if ($count -lt 100) { return }
        if ($null -ne $UpdatedSince -and (ConvertFrom-GitHubDate $last.updated_at) -lt $UpdatedSince) { return }
    }
    if ($null -ne $UpdatedSince) { throw "more than $MaxPages pages on GitHub since $($UpdatedSince.ToString('yyyy-MM-dd')): run Update-ChangeArchive.ps1" }
}

function Get-WildcardPulls([string] $Repo, [datetime] $Since) {
    Get-GitHubPages "https://api.github.com/repos/$Repo/pulls?state=closed&base=main&sort=updated&direction=desc" $Since
}

# The newest day in the committed change archive (tooltips\change-archive.jsonl, sorted by day), or $null. The rows
# with number 0 are the 23 December backfill of undated batch repairs and say nothing about where the archive ends.
function Get-ChangeArchiveEnd([string] $Path) {
    if (-not (Test-Path $Path)) { return $null }
    $last = Get-Content $Path -Encoding UTF8 | Where-Object { $_ -notmatch '"number":0,' -and $_ -match '^\{"date":"(\d{4}-\d\d-\d\d)"' } |
        Select-Object -Last 1
    if (-not $last) { return $null }
    [datetime]::ParseExact($last.Substring(9, 10), 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
}

# Where to read GitHub from for the wiki's histories: well before the archive ends, because a change that waits for a
# server build keeps moving to "tomorrow" until a build has it, while the archive's end moves past it.
function Get-HistoryStart([string] $ArchiveFile) {
    $end = Get-ChangeArchiveEnd $ArchiveFile
    if ($end) { $end.AddDays(-45) } else { [datetime] '2026-10-01' }
}

function Get-WildcardReleases([string] $Repo) {
    Get-GitHubPages "https://api.github.com/repos/$Repo/releases?" $null 5
}

# Returns the changelog object of the weekly page.
function New-WildcardChangelog($Pulls, [int] $Days = 7, [hashtable] $Notes = @{}, [datetime] $Now = (Get-ServerTime),
                               $Releases = @(), [string] $Core = '') {
    $since = $Now.Date.AddDays(1 - $Days)
    $builds = Get-WildcardBuilds $Releases $Core
    $entries = @(Get-DatedEntries $Pulls $Notes $Now $builds $since)
    $dayList = New-Object Collections.Generic.List[object]
    foreach ($group in ($entries | Sort-Object merged | Group-Object { $_.merged.ToString('yyyy-MM-dd') } | Sort-Object Name -Descending)) {
        $first = $group.Group[0].merged
        $shown = @($group.Group | Where-Object { $_.type -ne 'internal' })
        $sections = New-Object Collections.Generic.List[object]
        foreach ($area in $changelogAreas.Keys) {
            $inArea = @($shown | Where-Object { $_.area -eq $area })
            if (-not $inArea.Count) { continue }
            $names = @($inArea | ForEach-Object { $_.group } | Select-Object -Unique)
            if ($area -eq 'abilities') {
                $names = @($changelogClassOrder | Where-Object { $names -contains $_ }) + @($names | Where-Object { $changelogClassOrder -notcontains $_ })
            }
            elseif ($names -contains '') { $names = @('') + @($names | Where-Object { $_ -ne '' }) }
            $groups = New-Object Collections.Generic.List[object]
            foreach ($name in $names) {
                $ofGroup = @($inArea | Where-Object { $_.group -eq $name })
                if ($area -eq 'abilities') { $ofGroup = @($ofGroup | Sort-Object subject) }
                $items = @($ofGroup | ForEach-Object {
                    [pscustomobject] @{ type = $_.type; subject = $_.subject; detail = $_.detail; note = $_.note
                                        change = $_.change; condition = $_.condition; number = $_.number; text = (Get-ChangelogText $_) } })
                $groups.Add([pscustomobject] @{ heading = $name; items = $items })
            }
            $sections.Add([pscustomobject] @{ type = $area; heading = $changelogAreas[$area]; groups = $groups.ToArray()
                                              items = @($groups | ForEach-Object { $_.items }) })
        }
        $flat = @($sections | ForEach-Object { $_.items })
        $dayList.Add([pscustomobject] @{ date = $group.Name; label = $first.ToString('dddd d MMMM'); sections = $sections.ToArray()
                                         items = $flat; behindTheScenes = ($group.Group.Count - $shown.Count) })
    }
    [pscustomobject] @{ generated = $Now.ToUniversalTime().ToString('o'); days = $dayList.ToArray()
                        count = @($entries | Where-Object { $_.type -ne 'internal' }).Count }
}
