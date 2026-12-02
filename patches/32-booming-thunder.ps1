# Booming Thunder's lightning strike (Legendary Mystic Enchant 1570759; player report via James, 2 Dec 2026). Using Earth
# Shock with 8 or more stacks of the enchant's buff (1570760) should call a lightning strike that puts the Flame Shock
# periodic effect on the target; nothing did. This script does it when you cast Earth Shock or Stone Shard (any spell of
# the shaman family with Earth Shock's class flag, so CoA's copies count; the player's report was about Stone Shard) at
# a target with 8 or more stacks up. The periodic effect is Flame Shock's rank for your level, put on the target as your
# aura, so its damage and ticks are the normal Flame Shock's (no direct hit). Companion SQL
# sql/enchants/203-booming-thunder.sql gives the buff its one charge, so the shock also uses it up.
# Builds on mystic-enchants-scripts.patch (WcmeEnchantScripts.cpp).
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: Booming Thunder's lightning strike at 8 stacks (Earth Shock and Stone Shard)"

Edit-Core 'core/src/server/coa/WcmeEnchantScripts.cpp' "void AddSC_WcmeEnchantScripts()`n{`n" @'
// Booming Thunder (Legendary 1570759; patch 32): Earth Shock or Stone Shard cast with 8 or more stacks of the buff
// (1570760) puts the Flame Shock periodic effect on the target.
// The player cast hook runs before the spell's effects and before the shock uses the buff up (the all-spell cast hook
// runs after, when the buff is already gone).
class wcme_booming_thunder_strike : public PlayerScript
{
public:
    wcme_booming_thunder_strike() : PlayerScript("wcme_booming_thunder_strike", {PLAYERHOOK_ON_SPELL_CAST}) { }

    static constexpr uint32 BUFF = 1570760;
    static constexpr uint8 STACKS_NEEDED = 8;

    // Flame Shock's ranks with the level each is learned at (stock 3.3.5).
    static uint32 FlameShockFor(uint8 level)
    {
        static constexpr std::array<std::pair<uint8, uint32>, 9> RANKS = {{ {80, 49233}, {75, 49232}, {70, 25457},
            {60, 29228}, {52, 10448}, {40, 10447}, {28, 8053}, {18, 8052}, {1, 8050} }};
        for (auto const& [from, spell] : RANKS)
            if (level >= from)
                return spell;
        return 8050;
    }

    void OnPlayerSpellCast(Player* caster, Spell* spell, bool /*skipCheck*/) override
    {
        SpellInfo const* spellInfo = spell ? spell->GetSpellInfo() : nullptr;
        if (!spell || !caster || !spellInfo || spellInfo->SpellFamilyName != SPELLFAMILY_SHAMAN ||
            !(spellInfo->SpellFamilyFlags[0] & 0x100000) || !spellInfo->HasEffect(SPELL_EFFECT_SCHOOL_DAMAGE))
            return;
        Aura const* buff = caster->GetAura(BUFF);
        if (!buff || buff->GetStackAmount() < STACKS_NEEDED)
            return;
        Unit* target = spell->m_targets.GetUnitTarget();
        if (!target || !target->IsAlive() || !caster->IsValidAttackTarget(target))
            return;
        caster->AddAura(FlameShockFor(caster->GetLevel()), target);
    }
};

void AddSC_WcmeEnchantScripts()
{
    new wcme_booming_thunder_strike(); // patch 32

'@ 'the start of AddSC_WcmeEnchantScripts'
