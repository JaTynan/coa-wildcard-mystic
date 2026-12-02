# Some spells could be cast while moving (player report #348, 2 Dec 2026). The server stops a cast when the caster moves
# only if the spell carries the "interrupted by movement" flag. In CoA's Spell.dbc that flag is missing from every rank
# of 19 class abilities in the Wildcard pool that have a cast time: Fireball, Scorch, Flamestrike, Lightning Bolt, Chain
# Lightning, Lava Burst, Elemental Blast, Healing Wave, Lesser Healing Wave, Chain Heal, Healing Rain, Immolate,
# Incinerate, Searing Pain, Soul Fire, Hand of Gul'dan, Inferno, Binding Heal and Slam (248 spell ids), while
# Frostbolt, Shadow Bolt, Smite, Wrath and the other heals keep it. Talents and enchants that let a spell be cast while
# moving (Fire Walk With Me for Scorch, for example) are checked before the flag, so they keep working. James chose to
# restore the stock rule; the balance of moving and casting stays open on #348. Wildcard.MovingInterruptsCasts (default 1;
# 0 = CoA's data) is read at server start. CoA's own Wildcard abilities without the flag (25) are left as they are.
# Corrections after this anchor run in reverse script order, so this block runs after patches 52, 54 and 57: a later
# correction that clears the movement flag on one of these ids would be undone here (none does today; 54 clears it only
# for War Stomp). Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Core($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: moving interrupts the casts of 19 class abilities again"
$file = 'core/src/server/game/Spells/SpellInfoCorrections.cpp'

if (-not ((Get-Content $file -Raw) -replace "`r`n", "`n").Contains("#include `"Config.h`"`n")) {
    Edit-Core $file "#include `"SpellMgr.h`"`n" "#include `"SpellMgr.h`"`n#include `"Config.h`"`n" 'the SpellMgr.h include'
}

$anchor = "void SpellMgr::LoadSpellInfoCorrections()`n{`n    uint32 oldMSTime = getMSTime();`n"
$fix = @'

    // Wildcard (patch 16): moving interrupts these casts again (CoA's Spell.dbc lost the flag). Read at start.
    if (sConfigMgr->GetOption<bool>("Wildcard.MovingInterruptsCasts", true))
    {
        ApplySpellFix({
            133, 143, 145, 331, 332, 348, 403, 421, 487, 529, 547, 548,
            707, 913, 915, 930, 939, 943, 959, 1064, 1094, 1122, 1464, 1465,
            1466, 2120, 2121, 2860, 2941, 2948, 3140, 5676, 6041, 6353, 8004, 8005,
            8006, 8008, 8010, 8400, 8401, 8402, 8422, 8423, 8444, 8445, 8446, 8820,
            10148, 10149, 10150, 10151, 10205, 10206, 10207, 10215, 10216, 10391, 10392, 10395,
            10396, 10466, 10467, 10468, 10605, 10622, 10623, 11604, 11605, 11665, 11667, 11668,
            13438, 15207, 15208, 15662, 16412, 16413, 16415, 17919, 17920, 17921, 17922, 17923,
            17924, 18082, 18105, 18108, 18199, 18796, 21159, 25241, 25242, 25306, 25309, 25357,
            25391, 25396, 25420, 25422, 25423, 25439, 25442, 25448, 25449, 27070, 27073, 27074,
            27086, 27210, 27211, 27215, 29722, 29735, 29736, 30459, 30545, 32231, 32546, 32596,
            32597, 32598, 38692, 42832, 42833, 42834, 42858, 42859, 42925, 42926, 47474, 47475,
            47810, 47811, 47814, 47815, 47824, 47825, 47837, 47838, 48119, 48120, 49237, 49238,
            49270, 49271, 49272, 49273, 49275, 49276, 50783, 51505, 51559, 55458, 55459, 60043,
            142490, 145010, 150470, 254504, 300946, 300947, 300948, 300949, 369841, 372361, 377821, 434344,
            434345, 511007, 511008, 511009, 762350, 800070, 801080, 900939, 902120, 902121, 908422, 908423,
            910215, 910216, 954611, 954807, 954861, 954862, 954863, 954864, 954865, 954866, 954891, 954892,
            954893, 954894, 954895, 954954, 954955, 954956, 954957, 972120, 983450, 983451, 983452, 983453,
            983454, 983455, 983456, 983457, 983458, 983459, 983460, 983461, 983462, 983463, 991473, 992354,
            992690, 992842, 992934, 992967, 999133, 1101122, 1113438, 1115662, 1116412, 1116413, 1116415, 1118082,
            1118105, 1118108, 1118199, 1118796, 1121159, 1121162, 1400848, 1400921, 1401207, 1401430, 1401594, 1403441,
            1403640, 1412167, 1415708, 1954611, 2572043, 10002941, 10008401, 13977912
        }, [](SpellInfo* spellInfo)
        {
            spellInfo->InterruptFlags |= SPELL_INTERRUPT_FLAG_MOVEMENT;
        });
    }
'@
Edit-Core $file $anchor ($anchor + $fix) 'LoadSpellInfoCorrections'
