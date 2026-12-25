# Two world server crashes found by the combat sim (25 Dec 2026), each a segmentation fault within one fight:
# 1. Killer Instinct with Mongoose Bite (Explosive Shot and Glaive Toss take the same path).
#    Unit::GetProcAurasTriggeredOnEvent walks the unit's live aura list and asks each aura whether it procs. Several of our scripts add or remove an aura inside that check, which moves or
#    deletes the list entries under the walk. It now walks a copy and skips auras removed meanwhile, as the core
#    already does for the list a caller hands in (removed aura applications are deleted later, so the copied
#    pointers stay valid). An aura added during the walk is not asked for this event.
# 2. Demonic Burst with Demonic Leap. CoA's handler waits for the length of the player's server-driven path, but the
#    leap is a knockback the client plays, so it never sets one. With no earlier path the read is out of bounds;
#    after a flight or a charge it waited that old path's length. A path that is finished or never started now counts
#    as 0 (the burst then goes off after 1 ms).
# No setting. Run by the build from the workspace root, after 55-talent-fixes.ps1. Throws if an anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: two crashes from talent procs (Killer Instinct, Demonic Burst)"

$walk = @'
        for (AuraApplicationMap::iterator itr = GetAppliedAuras().begin(); itr != GetAppliedAuras().end(); ++itr)
            processAuraApplication(itr->second);
'@
$copy = @'
        // Wildcard: a proc check may add or remove auras, which moves this list, so walk a copy.
        std::vector<AuraApplication*> applications;
        applications.reserve(GetAppliedAuras().size());
        for (auto const& [id, application] : GetAppliedAuras())
            applications.push_back(application);
        for (AuraApplication* application : applications)
            if (!application->GetRemoveMode())
                processAuraApplication(application);
'@
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $walk $copy 'the aura walk in Unit::GetProcAurasTriggeredOnEvent'

Edit-Core 'core/src/server/coa/AscensionWildcardSkillcards.cpp' `
    'std::max<int32>(1, player->movespline->Duration())' `
    'std::max<int32>(1, !player->movespline->Finalized() ? player->movespline->Duration() : 0)' `
    'the leap time in the Demonic Burst proc'
