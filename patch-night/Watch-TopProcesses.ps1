# Which process is using the VM (6 Dec 2026). Measuring only: nothing here changes how the server runs.
# On 30 Nov at 1:09 pm the VM reached 100% CPU while the world server and MySQL used about a third of it, and Windows
# refused MySQL's writes with error 1450 (insufficient system resources); MySQL and the world crashed. The counter log
# names only the world server and MySQL, so the other process was never found. This names it next time.
#
# Started by PatchNight.ps1 (StartDiagnostics) once the world is up, and stopped at the next start. Every $Seconds
# seconds it writes one row per process that is among the $Top highest by CPU, or among the 3 highest by handles or
# by non-paged pool (the two kernel resources error 1450 usually means). Processes that start later are included,
# which a typeperf wildcard list does not guarantee.
#
# CpuPercent is the share of the whole VM (all cores together, like Processor(_Total)), not of one core.
# A process shows 0% in the sample where it first appears; one that lives under 15 s shows only by handles or pool.
param(
    [Parameter(Mandatory = $true)] [string] $Out,
    [int] $Seconds = 15,
    [int] $Top = 5
)
$ErrorActionPreference = 'Continue'
$cores = [Environment]::ProcessorCount
Set-Content -Path $Out -Value 'Time,Reason,Name,Id,CpuPercent,Handles,NonpagedKB,PrivateMB' -Encoding ascii

$last = @{}
$lastTime = Get-Date
while ($true) {
    Start-Sleep -Seconds $Seconds
    $now = Get-Date
    $elapsed = ($now - $lastTime).TotalSeconds
    $lastTime = $now
    $next = @{}
    $rows = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        if ($p.Id -eq 0) { continue } # Idle: the free CPU, not a process
        # Protected processes may refuse their CPU time or start time: CPU counted as 0 rather than left out.
        # Id and start time, so a process id Windows reuses within one sample does not compare two processes.
        $key = "$($p.Id)|"
        try { $key += $p.StartTime.Ticks } catch { }
        $cpu = 0.0
        try { $cpu = [double] $p.TotalProcessorTime.TotalSeconds } catch { }
        $next[$key] = $cpu
        $percent = 0.0
        if ($last.ContainsKey($key) -and $elapsed -gt 0) {
            $percent = [math]::Max(0.0, [math]::Round(100.0 * ($cpu - $last[$key]) / ($elapsed * $cores), 1))
        }
        $rows += [pscustomobject]@{
            Name = $p.ProcessName; Id = $p.Id; Cpu = $percent; Handles = $p.HandleCount
            Nonpaged = [math]::Round($p.NonpagedSystemMemorySize64 / 1KB)
            Private = [math]::Round($p.PrivateMemorySize64 / 1MB)
        }
    }
    $last = $next

    $picked = [ordered]@{}
    foreach ($r in @($rows | Sort-Object Cpu -Descending | Select-Object -First $Top)) { $picked["$($r.Id)"] = @('cpu', $r) }
    foreach ($r in @($rows | Sort-Object Handles -Descending | Select-Object -First 3)) {
        if ($picked.Contains("$($r.Id)")) { $picked["$($r.Id)"][0] += '+handles' } else { $picked["$($r.Id)"] = @('handles', $r) }
    }
    foreach ($r in @($rows | Sort-Object Nonpaged -Descending | Select-Object -First 3)) {
        if ($picked.Contains("$($r.Id)")) { $picked["$($r.Id)"][0] += '+nonpaged' } else { $picked["$($r.Id)"] = @('nonpaged', $r) }
    }
    $stamp = $now.ToString('yyyy-MM-dd HH:mm:ss')
    $lines = foreach ($entry in $picked.Values) {
        $r = $entry[1]
        '{0},{1},"{2}",{3},{4},{5},{6},{7}' -f $stamp, $entry[0], $r.Name, $r.Id, $r.Cpu, $r.Handles, $r.Nonpaged, $r.Private
    }
    Add-Content -Path $Out -Value $lines -Encoding ascii
}
