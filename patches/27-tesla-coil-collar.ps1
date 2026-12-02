# Tesla Coil Collar makes your Nature spells charge up your pet's collar (James, 2 Dec 2026: pet talents and abilities
# work; pet audit of 2 Dec, fix group 6). The talent (286285) should give you a stack of Charged (286286, up to 5) for
# each damaging Nature ability you cast; Earth Shock at 5 stacks spends them and gives your pet Tesla Coil Collar
# (286287), which pulses each second: the pet hits nearby enemies for its weapon damage plus Nature damage (286290) and
# gets back some mana, energy and focus (286292). It did nothing: the talent's own proc rule only took melee-class
# spells with Lightning Bolt's class mask, so no Nature spell counted; nothing counted stacks and nothing cast the
# collar. This adds two scripts. The talent's: each damaging Nature spell you cast (not periodic ticks or triggered
# spells, one stack per cast however many targets it hits) adds a stack of Charged; Earth Shock with 5 stacks instead
# casts the collar on your pet (any kind, an enslaved creature included) and removes the stacks. With no living pet, the stacks are kept. The pulse's:
# adds the pet's weapon damage, which the pulse's data leaves out, to each enemy it hits.
# Companion SQL: sql/enchants/197-tesla-coil-collar.sql (proc rule and bindings).
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Tesla Coil Collar charges on Nature spells and Earth Shock gives the pet the collar"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Tesla Coil Collar (talent 286285; patch 27): each damaging Nature spell the player casts adds a stack of Charged
// (286286, up to 5 by its data). Earth Shock with 5 stacks instead casts Tesla Coil Collar (286287) on the player's pet,
// any kind (the spell picks the pet itself), and removes the stacks; with no living pet the stacks are kept. The proc
// rule (sql 197) sends casts only (no periodic ticks, no triggered spells), once per cast.
class spell_wcme_tesla_coil_collar : public AuraScript
{
    PrepareAuraScript(spell_wcme_tesla_coil_collar);

    static constexpr uint32 CHARGED = 286286;
    static constexpr uint32 COLLAR = 286287;

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && GetTarget()->ToPlayer() && eventInfo.GetActor() == GetTarget() &&
            (eventInfo.GetSpellPhaseMask() & PROC_SPELL_PHASE_CAST) &&
            (spell->GetSchoolMask() & SPELL_SCHOOL_MASK_NATURE) && WcmeDealsAnyDamage(spell);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        if (WcmeNamed(eventInfo.GetSpellInfo(), "Earth Shock"))
            if (Aura* charged = player->GetAura(CHARGED); charged && charged->GetStackAmount() >= 5)
            {
                // The tooltip's pet list includes enslaved demons and dominated undead (charms), which the collar's
                // pet targeting also reaches; never a player or a vehicle.
                Unit* pet = player->GetPet();
                if (!pet)
                    if (Unit* charm = player->GetCharm(); charm && charm->IsCreature() && !charm->IsVehicle())
                        pet = charm;
                if (pet && pet->IsAlive() && pet->IsInWorld())
                {
                    player->CastSpell(player, COLLAR, true);
                    player->RemoveAurasDueToSpell(CHARGED);
                }
                return;
            }
        player->CastSpell(player, CHARGED, true);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_tesla_coil_collar::CheckProc);
        OnProc += AuraProcFn(spell_wcme_tesla_coil_collar::HandleProc);
    }
};

// Tesla Coil Collar pulse (286290, cast by the pet each second while it has 286287; patch 27): adds the pet's weapon
// damage to the Nature damage of each enemy hit, as the collar promises (the pulse's data has only the Nature part).
class spell_wcme_tesla_coil_pulse : public SpellScript
{
    PrepareSpellScript(spell_wcme_tesla_coil_pulse);

    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        if (Unit* pet = GetCaster())
            SetEffectValue(GetEffectValue() + int32(pet->CalculateDamage(BASE_ATTACK, false, true)));
    }

    void Register() override
    {
        OnEffectLaunchTarget += SpellEffectFn(spell_wcme_tesla_coil_pulse::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_tesla_coil_collar); // patch 27
    RegisterSpellScript(spell_wcme_tesla_coil_pulse); // patch 27

'@ 'the start of AddSC_WcmeEnchantScripts'
