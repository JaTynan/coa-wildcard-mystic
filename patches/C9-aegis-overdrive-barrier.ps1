# Aegis Overdrive needs Mana-forged Barrier (James chose "fix it as written", 12 Dec 2026). The Epic enchant's tooltip
# opens with "Requires Mana-Forged Barrier", but spell_wcme_aegis_overdrive and its two hooks in
# wcme_epic_batch67_hooks (mystic-enchants-scripts.patch) never checked it, so Aegis Explosion (299163) went off for
# anyone with Mana Shield. All three triggers now also need the Barrier stance aura (701463) on you:
# - casting Mana Shield (still behind its activation lockout 299161),
# - Mana Shield expiring or being broken by damage,
# - a dodge, parry or block while Mana Shield is up (20%, once every 5 sec).
# Run by the build from the workspace root, after every earlier script. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Aegis Overdrive only in Mana-forged Barrier"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'

$anchor = @'
        if (!WcmeHasAuraNamed(owner, "Mana Shield", SPELLFAMILY_MAGE))
            return false;
        auto ready = WcmeAegisReady.find(owner->GetGUID());
'@
$replacement = @'
        // Wildcard (patch C9): only in Mana-forged Barrier (701463)
        if (!owner->HasAura(701463) || !WcmeHasAuraNamed(owner, "Mana Shield", SPELLFAMILY_MAGE))
            return false;
        auto ready = WcmeAegisReady.find(owner->GetGUID());
'@
Edit-Core $file $anchor $replacement 'the Mana Shield check in spell_wcme_aegis_overdrive'

$anchor = @'
        if (unit->HasAura(299160) && aura->GetCasterGUID() == unit->GetGUID() &&
            WcmeNamed(aura->GetSpellInfo(), "Mana Shield") && !unit->HasAura(299161))
'@
$replacement = @'
        if (unit->HasAura(299160) && unit->HasAura(701463) && aura->GetCasterGUID() == unit->GetGUID() &&
            WcmeNamed(aura->GetSpellInfo(), "Mana Shield") && !unit->HasAura(299161))
'@
Edit-Core $file $anchor $replacement 'the Aegis Overdrive Mana Shield activation hook'

$anchor = @'
        if (unit->HasAura(299160) && aura->GetCasterGUID() == unit->GetGUID() && WcmeNamed(info, "Mana Shield") &&
'@
$replacement = @'
        if (unit->HasAura(299160) && unit->HasAura(701463) && aura->GetCasterGUID() == unit->GetGUID() &&
            WcmeNamed(info, "Mana Shield") &&
'@
Edit-Core $file $anchor $replacement 'the Aegis Overdrive Mana Shield ending hook'
