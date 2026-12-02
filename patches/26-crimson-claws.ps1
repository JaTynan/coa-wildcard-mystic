# Crimson Claws makes your pet's auto attacks cleave (James, 2 Dec 2026: pet talents and abilities work; pet audit of
# 2 Dec, fix group 6). The talent (275093) sends your pet into a frenzy from Crimson Tempest: the pet gets Crimson Claws
# (275102), whose auto attacks should strike 5 nearby enemies for 20% of the damage dealt. The buff arrived on the pet
# but did nothing: it is a proc aura with no spell to cast and no script. This adds the script: while the buff is on the
# pet (any kind), each auto attack that deals damage also hits up to 5 other enemies within 8 yards of its target for
# 20% of that damage (physical, the buff's own school). It also enforces the tooltip's once-every-15-sec limit, which
# the server ignored (the cooldown aura 275098 was simply recast on every success). Companion SQL:
# sql/enchants/196-crimson-claws.sql binds both scripts.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Crimson Claws makes the pet's auto attacks hit up to 5 nearby enemies"

$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Crimson Claws (pet buff 275102 from talent 275093; patch 26): each auto attack of the pet that deals damage also hits
// up to 5 other enemies within 8 yards of its target for 20% of that damage.
class spell_wcme_crimson_claws : public AuraScript
{
    PrepareAuraScript(spell_wcme_crimson_claws);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Unit* target = eventInfo.GetActionTarget();
        return !eventInfo.GetSpellInfo() && target && target != GetTarget() && WcmeDealtDamage(eventInfo);
    }

    void HandleProc(ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        Unit* pet = GetTarget();
        Unit* target = eventInfo.GetActionTarget();
        DamageInfo const* damage = eventInfo.GetDamageInfo();
        int64 const amount = int64(damage->GetDamage() + damage->GetAbsorb()) * 20 / 100;
        uint8 hits = 0;
        for (Unit* enemy : WcmeEnemiesNear(pet, target, 8.0f, 6))
            if (enemy != target && hits < 5)
            {
                WcmeExtraDamage(pet, enemy, GetSpellInfo(), amount);
                ++hits;
            }
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_crimson_claws::CheckProc);
        OnProc += AuraProcFn(spell_wcme_crimson_claws::HandleProc);
    }
};

// Crimson Claws' 15 sec limit (275098, the cooldown aura the talent casts on you, which also sends the pet into its
// frenzy; patch 26): the core did not enforce it, so every successful roll (one per enemy Crimson Tempest hit) recast
// it and refreshed the frenzy. The cast now fails quietly while you still have 275098.
class spell_wcme_crimson_claws_limit : public SpellScript
{
    PrepareSpellScript(spell_wcme_crimson_claws_limit);

    SpellCastResult CheckCast()
    {
        Unit* caster = GetCaster();
        return caster && caster->HasAura(GetSpellInfo()->Id) ? SPELL_FAILED_DONT_REPORT : SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_wcme_crimson_claws_limit::CheckCast);
    }
};

void AddSC_WcmeEnchantScripts()
{
    RegisterSpellScript(spell_wcme_crimson_claws); // patch 26
    RegisterSpellScript(spell_wcme_crimson_claws_limit); // patch 26

'@ 'the start of AddSC_WcmeEnchantScripts'
