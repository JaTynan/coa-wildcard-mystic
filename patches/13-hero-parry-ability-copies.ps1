# The school copies of Riposte and Counterattack never lit up for Wildcard characters (ability audit, 30 November:
# batches 065, 071 and 073). These abilities need the parry state (aura state 7). For a Wildcard hero the core sets it on
# a parry only if the hero knows a stock Counterattack rank or Riposte (AscensionHeroClass.h, COUNTERATTACK_RANKS and
# RIPOSTE_RANKS), so a hero who rolled Flaming Riposte or Storm Counter without the stock ability could never use it.
# Now the copies count too: the six Riposte copies (910420-910520), the six Counter copies with their seven ranks each
# (911740-911846) and CoA's own Counterattack copies (1119306-1148999, 1219306). Nothing else changes: the abilities
# still need a parry, as the stock ones do. Run by the build from the workspace root. Throws if the anchor is gone.
# Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Riposte and Counterattack copies unlock on a parry for Wildcard heroes"
$file = 'core/src/server/coa/AscensionHeroClass.h'

$ranks = "constexpr std::array<std::uint32_t, 1> RIPOSTE_RANKS = { 14251 };`n"
$copies = @'
// Wildcard (patch 13): the school copies of Riposte and Counter, and CoA's own Counterattack copies.
constexpr std::array<std::uint32_t, 55> WCME_PARRY_COPIES = {
    910420, 910440, 910460, 910480, 910500, 910520,
    911740, 911741, 911742, 911743, 911744, 911745, 911746,
    911760, 911761, 911762, 911763, 911764, 911765, 911766,
    911780, 911781, 911782, 911783, 911784, 911785, 911786,
    911800, 911801, 911802, 911803, 911804, 911805, 911806,
    911820, 911821, 911822, 911823, 911824, 911825, 911826,
    911840, 911841, 911842, 911843, 911844, 911845, 911846,
    1119306, 1120909, 1120910, 1127067, 1148998, 1148999, 1219306 };

'@
Edit-Core $file $ranks ($ranks + $copies) 'RIPOSTE_RANKS'

$check = "                return OwnsAny(COUNTERATTACK_RANKS, hasSpell) || OwnsAny(RIPOSTE_RANKS, hasSpell);`n"
Edit-Core $file $check "                return OwnsAny(COUNTERATTACK_RANKS, hasSpell) || OwnsAny(RIPOSTE_RANKS, hasSpell) ||`n                    OwnsAny(WCME_PARRY_COPIES, hasSpell);`n" 'the Counterattack and Riposte check'

# A parry sets the hunter parry state (Counterattack, Riposte and these copies) or the defense state (Revenge,
# Payback, the Revenge copies and the Riposte copies that use it), never both. A Wildcard hero (not a real Hunter)
# on the hunter rule now gets both, so owning a Counter copy doesn't switch off Revenge on parries (patch-reviewer).
Write-Host "Patch: a Wildcard hero's parry lights both the hunter parry and the defense abilities"
$unit = 'core/src/server/game/Entities/Unit/Unit.cpp'
$parry = @'
                    if (IsClass(CLASS_HUNTER, CLASS_CONTEXT_ABILITY_REACTIVE))
                    {
                        ModifyAuraState(AURA_STATE_HUNTER_PARRY, true);
                        StartReactiveTimer(REACTIVE_HUNTER_PARRY);
                    }

'@
$both = @'
                    if (IsClass(CLASS_HUNTER, CLASS_CONTEXT_ABILITY_REACTIVE))
                    {
                        ModifyAuraState(AURA_STATE_HUNTER_PARRY, true);
                        StartReactiveTimer(REACTIVE_HUNTER_PARRY);
                        // Wildcard (patch 13): a hero who isn't a real Hunter keeps the defense state too.
                        if (IsPlayer() && getClass() != CLASS_HUNTER)
                        {
                            ModifyAuraState(AURA_STATE_DEFENSE, true);
                            StartReactiveTimer(REACTIVE_DEFENSE);
                        }
                    }

'@
Edit-Core $unit $parry $both 'the parry branch in Unit::ProcSkillsAndReactives'
