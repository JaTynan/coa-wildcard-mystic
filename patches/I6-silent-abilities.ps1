# Glyph of Steady Shot also raises the weapon's part of the shot, Controlled Explosion takes 15% off the splash instead
# of the main hit, and each Mind Flay tick heals your Beacon of Shadow and gives a Vampire Lord two stacks (27 Dec).
# The rows are in sql/enchants/527-silent-abilities.sql. No setting. Run by the build from the workspace root, after I5.
# Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Glyph of Steady Shot, Controlled Explosion and Mind Flay's extras follow their texts"

$file = 'core/src/server/game/Entities/Unit/Unit.cpp'
Edit-Core $file @'
                        if (WcmeB85A::Diseased(victim)) // Wildcard (patch 55)
                            AddPct(DoneTotalMod, aurEff->GetAmount());
                break;
        }
'@ @'
                        if (WcmeB85A::Diseased(victim)) // Wildcard (patch 55)
                            AddPct(DoneTotalMod, aurEff->GetAmount());
                break;
            case SPELLFAMILY_HUNTER:
                // Wildcard (patch I6): Glyph of Steady Shot, the weapon's part of the damage
                if (spellProto->SpellFamilyFlags[1] & 0x1)
                    if (AuraEffect* aurEff = GetAuraEffectOfRankedSpellOrTwin(56826, 0))
                        if (victim->GetAuraEffect(SPELL_AURA_PERIODIC_DAMAGE, SPELLFAMILY_HUNTER, 0x00004000, 0, 0,
                            GetGUID()))
                            AddPct(DoneTotalMod, aurEff->GetAmount());
                break;
        }
'@ 'Glyph of Steady Shot''s weapon part'

$file = 'core/src/server/coa/AscensionAdventurerCache.cpp'
Edit-Core $file @'
        int32 const amount = WcmePercentOfDamage(eventInfo.GetDamageInfo()->GetDamage(), aurEff->GetAmount());
        if (amount)
            GetTarget()->CastCustomSpell(eventInfo.GetActionTarget(), 906143,
'@ @'
        int32 amount = WcmePercentOfDamage(eventInfo.GetDamageInfo()->GetDamage(), aurEff->GetAmount());
        // Wildcard (patch I6): Controlled Explosion (977763) raises the shot's own hit by 10% and the splash loses 15%.
        if (GetTarget()->HasAura(977763))
            amount = amount * 85 / 110;
        if (amount)
            GetTarget()->CastCustomSpell(eventInfo.GetActionTarget(), 906143,
'@ 'Controlled Explosion''s splash'

Edit-Core $file @'
        else if (spell->SpellFamilyName == SPELLFAMILY_PRIEST && WcmeW1a::Named(spell, "Mind Sear") && attacker->HasAura(WcmeW1a::VAMPIRE_LORD))
'@ @'
        else if (spell->SpellFamilyName == SPELLFAMILY_PRIEST && spell->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE) &&
            WcmeW1a::Named(spell, "Mind Flay"))
        {
            // Wildcard (patch I6): most Mind Flays deal each tick as a hit of its own, which is no periodic damage.
            if (attacker->HasAura(WcmeW1a::VAMPIRE_LORD))
                WcmeW1a::AddStacks(attacker, WcmeW1a::VAMPIRIC_ESSENCE, 2);
            WcmeW1a::HealBeacon(attacker);
        }
        else if (spell->SpellFamilyName == SPELLFAMILY_PRIEST && WcmeW1a::Named(spell, "Mind Sear") && attacker->HasAura(WcmeW1a::VAMPIRE_LORD))
'@ 'Mind Flay''s ticks'
