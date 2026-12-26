# Heavyweight's Crush, as its text says (26 Dec 2026). The Legendary Heavyweight (977700) crushed on every Warrior
# attack while at 5 stacks, and an attack gave a stack for each enemy it hit, so in a pack the Crush (977703, 630% weapon
# damage to everyone in front, always critical) set itself up again at once. Now an attack gives one stack however many
# enemies it hits, reaching 5 stacks readies one Crush, and only a melee swing (an auto attack, Heroic Strike or Cleave)
# releases it. A plain auto attack still clears the stacks. The Crush can't crit against
# players. No setting. Run by the build from the workspace root, after mystic-enchants-scripts.patch and H4. Throws if
# an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Heavyweight crushes once per 5 stacks"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
        if (owner->HasAura(READY))
        {
            owner->RemoveAurasDueToSpell(READY);
            owner->CastSpell(target, CRUSH, true);
        }
        if (!eventInfo.GetSpellInfo())
        {
            owner->RemoveAurasDueToSpell(HEAVYWEIGHT);
            return;
        }
        WcmeAddStacks(owner, HEAVYWEIGHT, 1, 0);
        if (Aura* stacks = owner->GetAura(HEAVYWEIGHT); stacks && stacks->GetStackAmount() >= 5)
        {
            stacks->SetStackAmount(5);
            owner->CastSpell(owner, READY, true);
        }
    }
'@ @'
        // Wildcard (patch H5): only a swing releases the Crush, and only reaching 5 stacks readies it. Never the Cleave
        // that readied it.
        Milliseconds const now = GameTime::GetGameTimeMS();
        SpellInfo const* attack = eventInfo.GetSpellInfo();
        bool const swing = !attack || attack->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING) ||
            attack->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING_NO_DAMAGE);
        if (swing && now != _readyAt && owner->HasAura(READY))
        {
            owner->RemoveAurasDueToSpell(READY);
            owner->CastSpell(target, CRUSH, true);
        }
        if (!attack)
        {
            owner->RemoveAurasDueToSpell(HEAVYWEIGHT);
            return;
        }
        // one stack an attack, however many enemies it hits (Whirlwind's off-hand strike is a spell of its own)
        if (now == _lastHit)
            return;
        _lastHit = now;
        if (Aura* full = owner->GetAura(HEAVYWEIGHT); full && full->GetStackAmount() >= 5)
        {
            full->SetStackAmount(5);
            full->RefreshDuration();
            if (Aura* ready = owner->GetAura(READY))
                ready->RefreshDuration();
            return;
        }
        WcmeAddStacks(owner, HEAVYWEIGHT, 1, 0);
        if (Aura const* stacks = owner->GetAura(HEAVYWEIGHT); stacks && stacks->GetStackAmount() >= 5)
        {
            _readyAt = now;
            owner->CastSpell(owner, READY, true);
        }
    }

    Milliseconds _lastHit = 0ms;
    Milliseconds _readyAt = 0ms;
'@ 'the Crush of Heavyweight'
Edit-Core $file @'
    wcme_epic_batch3_spells() : AllSpellScript("wcme_epic_batch3_spells", { ALLSPELLHOOK_ON_CRIT_CHANCE, ALLSPELLHOOK_ON_CAST })
    { }
'@ @'
    wcme_epic_batch3_spells() : AllSpellScript("wcme_epic_batch3_spells",
        { ALLSPELLHOOK_ON_CRIT_CHANCE, ALLSPELLHOOK_ON_CAST, ALLSPELLHOOK_ON_CALCULATED_TARGET }) { }

    // Wildcard (patch H5): Heavyweight's Crush always crits, but never against a player. Decided after the roll, because
    // a sitting target and debuffs on the target add their own critical chance.
    void OnSpellCalculatedTarget(Spell* spell, Unit* target, TargetInfo& hit) override
    {
        if (spell && target && target->IsPlayer() && spell->GetSpellInfo()->Id == 977703)
            hit.crit = false;
    }
'@ 'no critical Crush against players'
