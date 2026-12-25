# Two world server crashes found by the combat sim (25 Dec 2026), each a segmentation fault within one fight:
# 1. Killer Instinct with Mongoose Bite. Unit::GetProcAurasTriggeredOnEvent walks the unit's live aura list and asks
#    each aura whether it procs. Several of our scripts cast a spell or remove an aura inside that check, which can
#    delete the list entry the walk stands on. It now walks a copy and skips auras removed meanwhile, as the core
#    already does for the list a caller hands in (removed aura applications are deleted later, so the copied
#    pointers stay valid). An aura added during the walk is not asked for this event.
# 2. Demonic Burst with Demonic Leap. CoA's handler reads the length of the player's leap; when no leap or other
#    server-driven move has started on that player, the path is empty and the read is out of bounds. It now counts
#    an empty path as 0 (the burst then goes off after 1 ms).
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
        // Wildcard: a proc check may cast a spell that removes one of these auras, so walk a copy.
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
    'std::max<int32>(1, player->movespline->Initialized() ? player->movespline->Duration() : 0)' `
    'the leap time in the Demonic Burst proc'
