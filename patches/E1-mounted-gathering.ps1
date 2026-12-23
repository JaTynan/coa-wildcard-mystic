# Gathering from the saddle (James, 23 Dec 2026, WoW Forever style): herbs, ore, trees and skinning (corpses picked for
# herbs, ore or parts too) no longer need or cause a dismount. Shapeshift forms could already gather (patch A1). For
# the gather itself and Wildcard.GatheringDazeImmunity seconds after it, enemies that hit a gatherer from behind cannot
# daze them while they are mounted or in a shapeshift form (Travel, Cat, Bear, Aquatic, flight forms, Ghost Wolf and
# the like; not stances). Not changed: chests, lockpicking, fishing with a pole, flight paths, being hit or
# interrupted. The client needs the same change, because it gets off the mount by itself before it asks the server:
# client-patch/forms_qol.py, usable_while_mounted. Settings: Wildcard.MountedGathering (1 on, 0 = as before),
# Wildcard.GatheringDazeImmunity (seconds, 10; 0 = no immunity). Read once, at the first gather after start. Run by
# the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md. Needs
# A1-shapeshift-quality-of-life.ps1 (the function it anchors on) and 54-racial-plainsrunning.ps1 (the Player.h member).
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: gather while mounted, with a short daze immunity (Wildcard.MountedGathering)"

$anchor = "    float WcmeHerdBonus = 0.0f;`n"
Edit-Core 'core/src/server/game/Entities/Player/Player.h' $anchor (@'
    TimePoint WcmeNoDazeUntil{};  // no daze while mounted or in a form until then: just gathered (patch E1)

'@ + $anchor) 'the WcmeHerdBonus member (or 54-racial-plainsrunning.ps1 did not run)'

$file = 'core/src/server/game/Spells/Spell.cpp'
$anchor = "SpellCastResult Spell::prepare(SpellCastTargets const* targets, AuraEffect const* triggeredByAura)`n"
Edit-Core $file $anchor (@'
// Wildcard (patch E1): picking herbs, mining, cutting trees and skinning.
static bool WcmeGathers(SpellInfo const* spellInfo)
{
    if (spellInfo->HasEffect(SPELL_EFFECT_SKINNING))
        return true;
    for (SpellEffectInfo const& effect : spellInfo->GetEffects())
        if (effect.Effect == SPELL_EFFECT_OPEN_LOCK && (effect.MiscValue == LOCKTYPE_HERBALISM ||
            effect.MiscValue == LOCKTYPE_MINING || effect.MiscValue == LOCKTYPE_WOODCUTTING))
            return true;
    return false;
}

static bool WcmeGathersMounted(Unit const* caster, SpellInfo const* spellInfo)
{
    static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.MountedGathering", true);
    return enabled && caster->IsPlayer() && !caster->IsInFlight() && WcmeGathers(spellInfo);
}


'@ + $anchor) 'Spell::prepare'

$anchor = "            m_caster->RemoveAurasWithInterruptFlags(AURA_INTERRUPT_FLAG_CAST, exceptSpellId, m_spellInfo->Id == 75, m_spellInfo);`n"
Edit-Core $file $anchor (@'
            // Wildcard (patch E1): some mounts leave at any cast; gathering keeps them, and nothing dazes the gatherer
            // for a moment.
            if (WcmeGathersMounted(m_caster, m_spellInfo))
            {
                static uint32 const seconds = sConfigMgr->GetOption<uint32>("Wildcard.GatheringDazeImmunity", 10);
                if (seconds)
                    m_caster->ToPlayer()->WcmeNoDazeUntil =
                        GameTime::Now() + Milliseconds(std::max(m_casttime, 0)) + Seconds(seconds);
                Unit::AuraEffectList const& mounts = m_caster->GetAuraEffectsByType(SPELL_AURA_MOUNTED);
                if (!mounts.empty())
                    exceptSpellId = mounts.front()->GetId();
            }

'@ + $anchor) 'the auras a cast ends in Spell::prepare'

$anchor = "            !m_spellInfo->IsPassive() && !m_spellInfo->HasAttribute(SPELL_ATTR0_ALLOW_WHILE_MOUNTED) && !divineSteed &&`n"
Edit-Core $file $anchor ($anchor + "            !WcmeGathersMounted(m_caster, m_spellInfo) &&   // Wildcard (patch E1)`n") 'the mounted check in Spell::CheckCast'

$anchor = @'
        if (sWorld->getBoolConfig(CONFIG_ENABLE_DAZE))
            if (roll_chance_f(GetMeleeDazeChance(victim)))
'@
Edit-Core 'core/src/server/game/Entities/Unit/Unit.cpp' $anchor (@'
        // Wildcard (patch E1): not a mounted or shapeshifted character who just gathered.
        bool const wcmeNoDaze = victim->IsPlayer() && victim->ToPlayer()->WcmeNoDazeUntil > GameTime::Now() &&
            (victim->IsMounted() || victim->IsInDisallowedMountForm());
        if (sWorld->getBoolConfig(CONFIG_ENABLE_DAZE) && !wcmeNoDaze)
            if (roll_chance_f(GetMeleeDazeChance(victim)))
'@) 'the daze chance of a creature hitting from behind'

$node = 'core/src/server/game/Entities/GameObject/GameObject.cpp'
Edit-Core $node "#include `"CellImpl.h`"`n" "#include `"CellImpl.h`"`n#include `"Config.h`"`n#include `"DBCStores.h`"`n" 'the CellImpl include'
$anchor = "        if (!m_goInfo->IsUsableMounted())`n            user->RemoveAurasByType(SPELL_AURA_MOUNTED);`n"
Edit-Core $node $anchor (@'
        // Wildcard (patch E1): clicking a herb, an ore vein or a tree does not dismount either.
        if (!m_goInfo->IsUsableMounted() && !WcmeGatheringNode(m_goInfo))
            user->RemoveAurasByType(SPELL_AURA_MOUNTED);

'@) 'the dismount in GameObject::Use'
$anchor = "void GameObject::Use(Unit* user)`n{`n"
Edit-Core $node $anchor (@'
// Wildcard (patch E1): an object that opens with herbalism, mining or woodcutting.
static bool WcmeGatheringNode(GameObjectTemplate const* info)
{
    static bool const enabled = sConfigMgr->GetOption<bool>("Wildcard.MountedGathering", true);
    LockEntry const* lock = enabled ? sLockStore.LookupEntry(info->GetLockId()) : nullptr;
    if (!lock)
        return false;
    for (uint8 i = 0; i < MAX_LOCK_CASE; ++i)
        if (lock->Type[i] == LOCK_KEY_SKILL && (lock->Index[i] == LOCKTYPE_HERBALISM ||
            lock->Index[i] == LOCKTYPE_MINING || lock->Index[i] == LOCKTYPE_WOODCUTTING))
            return true;
    return false;
}


'@ + $anchor) 'GameObject::Use'
