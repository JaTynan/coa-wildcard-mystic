# Enchants that turn an ability into another version of it name the first rank of that version only, so a level 60 Hero
# fired rank 1 (about 35 enchants: Hoarfrost, Holy Supernova, Megafrost, Perilous Pain...). Every such version now has
# the rank that fits the player's level, as Rotting Breath, Scorched Earth and Emanating Light already had (26 Dec 2026).
# The Reborn version of the original stays replaced for those three only, as before.
# No setting. Run by the build from the workspace root, after G6. Throws if an anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    $anchor = $anchor.Replace("`r`n", "`n")
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: enchant swaps in the rank that fits the level, free abilities after a Physical one"

$file = 'core/src/server/coa/AscensionMysticEnchant.cpp'
Edit-Core $file @'
bool WcmeRankedReplacement(uint32 replacement)
{
'@.TrimEnd("`r", "`n") @'
// Wildcard (patch G7): every replacement named by the first of several ranks.
bool WcmeRankedReplacement(uint32 replacement)
{
    return sSpellMgr->GetNextSpellInChain(replacement) && sSpellMgr->GetFirstSpellInChain(replacement) == replacement;
}

bool WcmeReplacesReborn(uint32 replacement)
{
'@.TrimEnd("`r", "`n") 'the list of ranked replacements'

Edit-Core $file @'
    for (uint32 first : { original, original + WCME_REBORN_OFFSET })
'@.TrimEnd("`r", "`n") @'
    for (uint32 first : { sSpellMgr->GetFirstSpellInChain(original),
        WcmeReplacesReborn(replacement) ? original + WCME_REBORN_OFFSET : 0 })
'@.TrimEnd("`r", "`n") 'the replaced ranks'

Edit-Core $file @'
                        (WcmeRankedReplacement(replacement) && original + WCME_REBORN_OFFSET == chain)) &&
'@.TrimEnd("`r", "`n") @'
                        (WcmeReplacesReborn(replacement) && original + WCME_REBORN_OFFSET == chain)) &&
'@.TrimEnd("`r", "`n") 'the replaced Reborn version'

# Six enchants make an ability of another school free after a damaging Physical ability (Bible Belter 84663 to
# Spellhammer 84673, file 501). As their text says, abilities that replace the auto attack do not count.
$file = 'core/src/server/coa/WcmeEnchantScripts.cpp'
Edit-Core $file @'
class wcme_kit_target_mods : public UnitScript
{
'@.TrimEnd("`r", "`n") @'
class spell_wcme_free_next_ability : public AuraScript
{
    PrepareAuraScript(spell_wcme_free_next_ability);

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spell = eventInfo.GetSpellInfo();
        return spell && !spell->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING) &&
            !spell->HasAttribute(SPELL_ATTR0_ON_NEXT_SWING_NO_DAMAGE);
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_wcme_free_next_ability::CheckProc);
    }
};

class wcme_kit_target_mods : public UnitScript
{
'@.TrimEnd("`r", "`n") 'the kit damage rules'

Edit-Core $file @'
    new wcme_kit_target_mods();
'@.TrimEnd("`r", "`n") @'
    new wcme_kit_target_mods();
    RegisterSpellScript(spell_wcme_free_next_ability);
'@.TrimEnd("`r", "`n") 'the kit damage rules'' registration'
