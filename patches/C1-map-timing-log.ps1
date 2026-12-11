# Map timing log (James, 11 Dec 2026, thread "Split continents across CPU cores": timing patch first, then a bot
# shadow-layer prototype). Each map (a continent, a dungeon copy, a battleground) is updated as one job on one of the
# MapUpdate.Threads workers, so all of Eastern Kingdoms runs on one core and all of Kalimdor on another. Splitting a
# continent only helps if those jobs, not the world thread, set the length of a game-loop pass. Nothing measured that.
#
# Once a minute this writes to the `time.update` logger (Timing.log, next to the core's "Update time diff" lines):
#
# - two "Map timing, ...:" summary lines, one for all passes and one for the passes that gave a continent its full
#   update (the heavy ones, about one in four): game-loop passes in the minute, the world update's mean and max, the map phase
#   (MapMgr::Update), the part of it spent waiting for the map workers, the world thread's own work inside it
#   (scheduling, DelayedUpdate) and outside it (bot logins, bot manager, sessions), the slowest map job per pass, and
#   all map jobs added up (if waiting is well above the slowest job, the workers queue and a split would not help);
# - one "Map timing: map ..." line for each of the busiest maps (up to 8): mean and max time per pass, the mean of
#   its full updates alone (a continent gets one every 4th pass or so; the others are light), how often it was the
#   slowest job, and its players and bots at the last pass. Dungeon and battleground copies of one map add up under
#   one line with the number of copies. With MapUpdate.Threads = 0 no map job is timed (live runs 6).
#
# Logging only: no behaviour changes. Setting worldserver.conf MapTiming.IntervalMs (read once at start; 0 = off).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: map and world-thread timing once a minute in Timing.log (MapTiming.IntervalMs)"

$header = @'
#ifndef WCME_MAP_TIMING_H
#define WCME_MAP_TIMING_H

// Wildcard (patch C1): per-map and world-thread timing, written once a minute to the time.update logger.

#include "Config.h"
#include "Log.h"
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <map>
#include <mutex>
#include <string>
#include <utility>
#include <vector>

class WcmeMapTiming
{
public:
    using Clock = std::chrono::steady_clock;

    static WcmeMapTiming& Instance()
    {
        static WcmeMapTiming instance;
        return instance;
    }

    bool Enabled() const { return _intervalUs > 0; }

    static uint64_t MicrosecondsSince(Clock::time_point start)
    {
        return uint64_t(std::chrono::duration_cast<std::chrono::microseconds>(Clock::now() - start).count());
    }

    void RecordMapJob(uint32_t mapId, bool instanceCopy, bool worldMap, char const* name, uint32_t players, bool full,
                      uint64_t us)
    {
        std::lock_guard<std::mutex> guard(_lock);
        _passJobs.push_back({ Key(mapId, instanceCopy), name ? name : "", players, full, worldMap, us });
    }

    void RecordMapPhase(uint64_t us) { _passMapPhaseUs = us; }

    void RecordWorkerWait(uint64_t us) { _passWaitUs += us; }

    void RecordWorldUpdate(uint64_t us)
    {
        if (!Enabled())
            return;

        std::vector<Job> jobs;
        {
            std::lock_guard<std::mutex> guard(_lock);
            jobs.swap(_passJobs);
        }

        bool continentPass = false;
        uint64_t jobsUs = 0;
        for (Job const& job : jobs)
        {
            continentPass = continentPass || (job.full && job.worldMap);
            jobsUs += job.us;
        }

        ++_passes;
        _all.Add(us, _passMapPhaseUs, _passWaitUs, jobsUs);
        if (continentPass)
            _continent.Add(us, _passMapPhaseUs, _passWaitUs, jobsUs);

        std::map<uint64_t, uint64_t> passTotals;
        std::map<uint64_t, uint64_t> passFullTotals;
        uint64_t slowestUs = 0;
        uint64_t slowestKey = 0;
        for (Job const& job : jobs)
        {
            MapStats& stats = _maps[job.key];
            if (stats.name.empty())
                stats.name = job.name;
            stats.players = job.players;
            stats.jobs += 1;
            passTotals[job.key] += job.us;
            if (job.full)
                passFullTotals[job.key] += job.us;
            if (job.us >= slowestUs)
            {
                slowestUs = job.us;
                slowestKey = job.key;
            }
        }

        for (auto const& [key, total] : passTotals)
            _maps[key].perPassUs.Add(total);
        for (auto const& [key, total] : passFullTotals)
            _maps[key].fullPassUs.Add(total);

        _all.slowestJobUs.Add(slowestUs);
        if (continentPass)
            _continent.slowestJobUs.Add(slowestUs);
        if (!jobs.empty())
            ++_maps[slowestKey].slowestCount;

        _passMapPhaseUs = 0;
        _passWaitUs = 0;
        if (MicrosecondsSince(_windowStart) >= _intervalUs)
            Flush();
    }

private:
    struct Sum
    {
        uint64_t total = 0;
        uint64_t count = 0;
        uint64_t peak = 0;

        void Add(uint64_t us)
        {
            total += us;
            ++count;
            if (us > peak)
                peak = us;
        }
    };

    struct PassSums
    {
        Sum worldUs;
        Sum mapPhaseUs;
        Sum waitUs;
        Sum insideUs;
        Sum outsideUs;
        Sum jobsUs;
        Sum slowestJobUs;

        void Add(uint64_t world, uint64_t mapPhase, uint64_t wait, uint64_t jobs)
        {
            worldUs.Add(world);
            mapPhaseUs.Add(mapPhase);
            waitUs.Add(wait);
            insideUs.Add(mapPhase > wait ? mapPhase - wait : 0);
            outsideUs.Add(world > mapPhase ? world - mapPhase : 0);
            jobsUs.Add(jobs);
        }
    };

    struct MapStats
    {
        std::string name;
        uint32_t players = 0;
        uint64_t jobs = 0;
        uint64_t slowestCount = 0;
        Sum perPassUs;
        Sum fullPassUs;
    };

    struct Job
    {
        uint64_t key;
        char const* name;
        uint32_t players;
        bool full;
        bool worldMap;
        uint64_t us;
    };

    static constexpr size_t MapLinesShown = 8;

    WcmeMapTiming()
        : _intervalUs(uint64_t(sConfigMgr->GetOption<uint32_t>("MapTiming.IntervalMs", 60000)) * 1000),
          _windowStart(Clock::now())
    {
    }

    static uint64_t Key(uint32_t mapId, bool instanceCopy) { return (uint64_t(mapId) << 1) | (instanceCopy ? 1 : 0); }

    static double Ms(uint64_t us) { return double(us) / 1000.0; }

    static double MeanMs(Sum const& sum, uint64_t passes) { return passes ? Ms(sum.total) / double(passes) : 0.0; }

    void LogPasses(char const* kind, PassSums const& sums, double seconds)
    {
        uint64_t const passes = sums.worldUs.count;
        LOG_INFO("time.update", "Map timing, {}: {} in {:.0f} s; world update mean {:.1f} ms (max {:.1f}); map phase "
                 "mean {:.1f} ms (max {:.1f}), of which waiting for map workers {:.1f} ms (max {:.1f}) and world "
                 "thread work {:.1f} ms (max {:.1f}); world thread outside maps mean {:.1f} ms (max {:.1f}); slowest "
                 "map job mean {:.1f} ms (max {:.1f}); all map jobs added up mean {:.1f} ms (max {:.1f})",
                 kind, passes, seconds, MeanMs(sums.worldUs, passes), Ms(sums.worldUs.peak),
                 MeanMs(sums.mapPhaseUs, passes), Ms(sums.mapPhaseUs.peak), MeanMs(sums.waitUs, passes),
                 Ms(sums.waitUs.peak), MeanMs(sums.insideUs, passes), Ms(sums.insideUs.peak),
                 MeanMs(sums.outsideUs, passes), Ms(sums.outsideUs.peak), MeanMs(sums.slowestJobUs, passes),
                 Ms(sums.slowestJobUs.peak), MeanMs(sums.jobsUs, passes), Ms(sums.jobsUs.peak));
    }

    void Flush()
    {
        uint64_t const passes = _passes;
        double const seconds = Ms(MicrosecondsSince(_windowStart)) / 1000.0;
        LogPasses("all passes", _all, seconds);
        LogPasses("continent full-update passes", _continent, seconds);

        std::vector<std::pair<uint64_t, MapStats const*>> busiest;
        for (auto const& [key, stats] : _maps)
            busiest.emplace_back(key, &stats);
        std::sort(busiest.begin(), busiest.end(), [](auto const& a, auto const& b)
        {
            return a.second->perPassUs.total > b.second->perPassUs.total;
        });
        if (busiest.size() > MapLinesShown)
            busiest.resize(MapLinesShown);

        for (auto const& [key, stats] : busiest)
        {
            bool const instanceCopy = (key & 1) != 0;
            uint64_t const copies = instanceCopy && passes ? (stats->jobs + passes - 1) / passes : 1;
            LOG_INFO("time.update", "Map timing: map {} {}{}: mean {:.2f} ms per pass (max {:.1f}); full updates {} with "
                     "mean {:.2f} ms; slowest job in {} of {} passes; {} players and bots{}", key >> 1, stats->name,
                     instanceCopy ? " (copies)" : "", MeanMs(stats->perPassUs, passes), Ms(stats->perPassUs.peak),
                     stats->fullPassUs.count, MeanMs(stats->fullPassUs, stats->fullPassUs.count), stats->slowestCount,
                     passes,
                     stats->players, instanceCopy ? " in the last copy, about " + std::to_string(copies) + " copies" : "");
        }

        _passes = 0;
        _all = {};
        _continent = {};
        _maps.clear();
        _windowStart = Clock::now();
    }

    uint64_t const _intervalUs;
    Clock::time_point _windowStart;
    std::mutex _lock;
    std::vector<Job> _passJobs;
    uint64_t _passMapPhaseUs = 0;
    uint64_t _passWaitUs = 0;
    uint64_t _passes = 0;
    PassSums _all;
    PassSums _continent;
    std::map<uint64_t, MapStats> _maps;
};

#endif

'@
Set-Content 'core/src/server/game/Maps/WcmeMapTiming.h' $header.Replace("`r`n", "`n") -NoNewline

# 1. Each map job on a map worker (MapUpdate.Threads above 0; with 0 the maps are not timed).
$updater = 'core/src/server/game/Maps/MapUpdater.cpp'
Edit-Core $updater "#include `"Metric.h`"`n" "#include `"Metric.h`"`n#include `"WcmeMapTiming.h`"`n" 'the Metric.h include'
Edit-Core $updater @'
        METRIC_TIMER("map_update_time_diff", METRIC_TAG("map_id", std::to_string(m_map.GetId())));
        m_map.Update(m_diff, s_diff);
'@ @'
        METRIC_TIMER("map_update_time_diff", METRIC_TAG("map_id", std::to_string(m_map.GetId())));
        // Wildcard (patch C1): time each map job for the map timing log.
        WcmeMapTiming& wcmeTiming = WcmeMapTiming::Instance();
        WcmeMapTiming::Clock::time_point const wcmeStart = WcmeMapTiming::Clock::now();
        m_map.Update(m_diff, s_diff);
        if (wcmeTiming.Enabled())
        {
            uint64_t const wcmeUs = WcmeMapTiming::MicrosecondsSince(wcmeStart);
            wcmeTiming.RecordMapJob(m_map.GetId(), m_map.GetInstanceId() != 0, !m_map.Instanceable(),
                                    m_map.GetMapName(), m_map.GetPlayersCountExceptGMs(), m_diff != 0, wcmeUs);
        }
'@ 'the map update in MapUpdateRequest::call'

# 2. The world thread waiting for the map workers (both waits in MapMgr::Update: simulated time and normal).
$mgr = 'core/src/server/game/Maps/MapMgr.cpp'
Edit-Core $mgr "#include `"MapMgr.h`"`n" "#include `"MapMgr.h`"`n#include `"WcmeMapTiming.h`"`n" 'the MapMgr.h include'
$text = (Get-Content $mgr -Raw) -replace "`r`n", "`n"
$wait = "m_updater.wait();`n"
if (([regex]::Matches($text, [regex]::Escape($wait))).Count -ne 2) { throw "Core changed: the two map worker waits were not found exactly twice in $mgr" }
$timedWait = "{ WcmeMapTiming::Clock::time_point const wcmeWaitStart = WcmeMapTiming::Clock::now(); m_updater.wait(); WcmeMapTiming::Instance().RecordWorkerWait(WcmeMapTiming::MicrosecondsSince(wcmeWaitStart)); }`n"
Set-Content $mgr $text.Replace($wait, $timedWait) -NoNewline

# 3. The whole world update and its map phase, on the world thread.
$world = 'core/src/server/game/World/World.cpp'
Edit-Core $world "#include `"World.h`"`n" "#include `"World.h`"`n#include `"WcmeMapTiming.h`"`n" 'the World.h include'
Edit-Core $world @'
void World::Update(uint32 diff)
{
    METRIC_TIMER("world_update_time_total");
'@ @'
// Wildcard (patch C1): the world update's length for the map timing log, whichever way World::Update returns.
struct WcmeWorldUpdateTimer
{
    WcmeMapTiming::Clock::time_point start = WcmeMapTiming::Clock::now();

    ~WcmeWorldUpdateTimer() { WcmeMapTiming::Instance().RecordWorldUpdate(WcmeMapTiming::MicrosecondsSince(start)); }
};

void World::Update(uint32 diff)
{
    METRIC_TIMER("world_update_time_total");
    WcmeWorldUpdateTimer const wcmeWorldUpdateTimer;
'@ 'the start of World::Update'
Edit-Core $world @'
        METRIC_TIMER("world_update_time", METRIC_TAG("type", "Update maps"));
        sMapMgr->Update(diff);
'@ @'
        METRIC_TIMER("world_update_time", METRIC_TAG("type", "Update maps"));
        WcmeMapTiming::Clock::time_point const wcmeMapPhaseStart = WcmeMapTiming::Clock::now();
        sMapMgr->Update(diff);
        WcmeMapTiming::Instance().RecordMapPhase(WcmeMapTiming::MicrosecondsSince(wcmeMapPhaseStart));
'@ 'the map phase in World::Update'
