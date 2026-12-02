# Mystic Enchants that stack to 3 on Ascension but only once here (2 Dec 2026, James; balance review of PR #354).
# 247 since the balance review of PR #355 (2 Dec): 18 left out. 7 ids are a different spell on this server (100009,
# 100024, 100076, 100167, 100169, 100236, 100250), Revitalize (948539) does not stack on Ascension either, and 10 already
# give more per copy than Ascension, so 3 copies would land far above Ascension's 3-copy total (914079, 953315, 965229,
# 965412, 970071, 970114, 970161, 977915, 979714, 982085).
# An enchant's stack limit is its spell's stack amount (AscensionMysticEnchant.cpp, StackLimit: at least 1). For
# 247 enchants in the server's Spell.dbc (Uncommon on this server) the stack amount is 1 (or 0), where
# Ascension's own enchant list (area-52 builder archive, 14 Jun 2026) gives 3. This sets 3 at server start, when spell
# data loads, under CoA.MysticEnchants.AscensionStacks (default 1; 0 = the Spell.dbc values). The rebuilt enchants
# were fixed with data in sql/enchants/189-rebuilt-enchant-stacks.sql; these are spells the core reads from Spell.dbc,
# so the change is in C++. Copies already slotted stay if this is turned off (the limit is checked only on apply).
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: 247 Mystic Enchants stack to 3, as on Ascension"
$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'

if (-not ((Get-Content $file -Raw) -replace "`r`n", "`n").Contains("#include `"Config.h`"`n")) {
    Edit-Core $file "#include `"SpellMgr.h`"`n" "#include `"SpellMgr.h`"`n#include `"Config.h`"`n" 'the SpellMgr.h include'
}

$anchor = "void SpellMgr::LoadSpellInfoCorrections()`n{`n    uint32 oldMSTime = getMSTime();`n"
$fix = @'

    // Wildcard (patch 15): Mystic Enchants that stack to 3 on Ascension but once in Spell.dbc. Read at start.
    if (sConfigMgr->GetOption<bool>("CoA.MysticEnchants.AscensionStacks", true))
    {
        ApplySpellFix({
            84024, 84031, 84037, 86029, 86107, 86133, 86159, 86237, 86263, 86393, 86471, 86497,
            86549, 86575, 86679, 87095, 87121, 87173, 87383, 87487, 87617, 87877, 87929, 88007,
            88085, 88215, 88475, 88501, 88553, 88787, 88891, 88970, 89126, 89204, 89282, 89334,
            89412, 89542, 89646, 89880, 89906, 90115, 90219, 90323, 90349, 90375, 90401, 90427,
            90479, 90531, 90973, 91129, 91415, 91467, 91597, 91753, 91806, 91910, 91962, 92014,
            92040, 92092, 92248, 92430, 92456, 92534, 92898, 92924, 93211, 93263, 93771, 93780,
            93890, 93968, 93994, 94020, 94176, 94307, 94333, 94879, 94983, 95061, 95347, 95373,
            95529, 95581, 95607, 95841, 95867, 95919, 96106, 96184, 96236, 96262, 96288, 96470,
            96574, 96600, 96756, 96964, 97042, 97250, 97354, 97380, 97510, 97589, 97719, 97771,
            97980, 98006, 98292, 98526, 98786, 99124, 99436, 99568, 99804, 99934, 99986, 100255,
            100460, 100463, 100464, 100465, 100468, 100469, 100474, 100477, 100478, 100480, 100481, 100485,
            100504, 100505, 100507, 100528, 100532, 100537, 100547, 100549, 100552, 100555, 100560, 100570,
            100571, 100573, 100582, 100589, 100595, 100598, 100647, 100649, 100652, 100657, 100661, 100677,
            100678, 100686, 100690, 100694, 100695, 100696, 100697, 100698, 100707, 100709, 100726, 100732,
            100743, 100745, 100750, 100756, 100758, 100762, 100764, 100766, 100767, 100769, 100775, 100781,
            100782, 100783, 100786, 100800, 100801, 100812, 100814, 100823, 100838, 100841, 100842, 100843,
            100849, 100854, 100855, 100876, 100880, 100883, 100894, 100895, 100901, 100903, 100904, 100913,
            100914, 100916, 100923, 100926, 100928, 100929, 100930, 100937, 100941, 100942, 100948, 100956,
            100959, 100967, 100971, 100972, 100977, 100980, 100985, 100987, 100995, 100996, 101008, 101017,
            101027, 101040, 101047, 101052, 101057, 101068, 101071, 101073, 101078, 101082, 965234, 965261,
            966105, 970010, 970087, 970155, 979711, 987024, 1093497
        }, [](SpellInfo* spellInfo)
        {
            spellInfo->StackAmount = 3;
        });
    }
'@
Edit-Core $file $anchor ($anchor + $fix) 'LoadSpellInfoCorrections'
