# Growing Corruption (talent 283922) with Wave of Despair (283182, and 901054 from the Epic 901048; hits 283186 and
# 901047): each wave leaves Corruption on every enemy it hits for 6 sec, and never shortens one that has longer to go.
# Seed of Corruption kept the full length until patch J9 (James, 27 Dec: a short one on every enemy instead of a chance). Data:
# sql/enchants/542-modifier-copies.sql, with the condition patch_j7. No setting. Run by the build from the workspace
# root, after patches 55 and G9. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Growing Corruption's short Corruption from Wave of Despair"

Edit-Core 'core/src/server/coa/AscensionMysticEnchantScripts.cpp' @'
        if (Unit* target = eventInfo.GetActionTarget(); target && target != caster)
            caster->CastSpell(target, corruption, true);
    }
'@ @'
        Unit* target = eventInfo.GetActionTarget();
        if (!target || target == caster)
            return;
        // Wildcard (patch J7): Growing Corruption's Corruption from Wave of Despair is a short one
        SpellInfo const* source = eventInfo.GetSpellInfo();
        bool const shortOne = GetId() == 283922 && source &&
            (source->Id == 283182 || source->Id == 283186 || source->Id == 901047 || source->Id == 901054);
        if (shortOne)
            if (Aura const* active = target->GetAura(corruption, caster->GetGUID());
                active && active->GetDuration() >= SHORT_CORRUPTION_MS)
                return;
        caster->CastSpell(target, corruption, true);
        if (shortOne)
            if (Aura* applied = target->GetAura(corruption, caster->GetGUID()))
            {
                applied->SetMaxDuration(SHORT_CORRUPTION_MS);
                applied->SetDuration(SHORT_CORRUPTION_MS);
            }
    }

    static constexpr int32 SHORT_CORRUPTION_MS = 6000;
'@ "the cast of Corruption by an enchant"

# The word that marks the wave's rule: a server without this patch does not know it and skips the rule.
Edit-Core 'core/src/server/coa/AscensionMysticEnchantProcs.cpp' @'
    if (text == "no_pet" || text == "patch_g8" || text == "patch_g9")
'@ @'
    if (text == "no_pet" || text == "patch_g8" || text == "patch_g9" || text == "patch_j7")
'@ "the known condition words"
