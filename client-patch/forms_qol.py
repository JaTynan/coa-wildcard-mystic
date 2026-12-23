"""Shapeshift quality of life (James, 10 Dec 2026, WoW Forever style): items, mining, lockpicking and opening work in
druid forms and the other forms that act as shapeshifts (Travel, Bear, Cat, Ghost Wolf, Metamorphosis and the like).
The server makes the same change (patches/A1-shapeshift-quality-of-life.ps1); the client needs it too, because the
client itself refuses a spell marked "not while shapeshifted" before asking the server.

ITEM_SPELLS: the use spells of stock items that carried that mark (from the core's base item_template, spell trigger
on use; left out: mounts, vehicles, shapeshifts, transformations, and the eight class spells players also learn as
abilities, such as Fireball and Anesthetic Poison): scrolls, enchanting scrolls and weapon oils, poisons, quest
items, keys and engineering gadgets. Potions, food, drink, bandages and herb gathering never had the mark. Opening,
mining, skinning and lockpicking spells are found in the data by their effect (open lock 33, skinning 95).

Metamorphosis (form 22) lets a Hero cast any Fire or Shadow damage spell (its tooltip; the server side is
patches/55-talent-fixes.ps1, batch 72 group B, SpellInfo::CheckShapeshift). Ascension marks its own such spells with the
form's stance bit plus "also outside shapeshift"; usable_in_metamorphosis gives the same mark to every other spell the
server rule lets through.

Gathering from the saddle (James, 23 Dec 2026): herb gathering, mining, woodcutting and skinning get the "usable while
mounted" mark, so the client no longer gets off the mount first (server side: patches/E1-mounted-gathering.ps1).
"""

NOT_SHAPESHIFTED = 0x00010000  # Attributes (column 4)
ATTRIBUTES = 4
EFFECTS = (71, 72, 73)
AURAS = (95, 96, 97)
MISC_VALUES = (110, 111, 112)
OPEN_LOCK, SKINNING = 33, 95
USABLE_WHILE_MOUNTED = 0x01000000  # Attributes
GATHERING_LOCKS = {2, 3, 24}  # herbalism, mining, woodcutting
EQUIPPED_ITEM_CLASS, WEAPON = 68, 2
FAMILY, DEATH_KNIGHT = 208, 15
WEAPON_DAMAGE = {17, 31, 58, 121}  # weapon damage effects
OTHER_DEATH_KNIGHT_SPELLS = {889, 891, 893, 895, 3714}  # ghoul commands and Path of Frost, outside family 15
FORM_CHANGING_AURAS = {32, 36, 56, 78, 207, 236}  # mounted speed, shapeshift, transform, mounted, flight speed, vehicle

ATTRIBUTES_EX2, STANCES, STANCES_NOT, SCHOOL_MASK = 6, (12, 13), (14, 15), 225
TRIGGER_SPELLS = (116, 117, 118)
METAMORPHOSIS_STANCE = 1 << 21  # form 22
ALSO_OUTSIDE_SHAPESHIFT = 0x00080000  # AttributesEx2
FIRE_OR_SHADOW = 0x04 | 0x20
DAMAGE_EFFECTS = {2, 9, 17, 31, 58, 121}  # school damage, leech, weapon damage
DAMAGE_AURAS = {3, 53, 89}  # periodic damage, leech, damage percent
TRIGGER_EFFECTS = {32, 64}  # trigger missile, trigger spell
PERIODIC_TRIGGER_AURA = 23

ITEM_SPELLS = frozenset((
    700, 1090, 1538, 2823, 2824, 3407, 3408, 3670, 3678, 4239, 4982, 5099, 5107, 5140, 5166, 5206, 5316, 5761, 6234,
    6249, 6250, 6527, 6529, 6650, 6658, 6802, 6805, 7108, 7178, 7285, 7364, 7418, 7420, 7426, 7428, 7443, 7454,
    7457, 7745, 7748, 7766, 7771, 7776, 7779, 7782, 7786, 7788, 7793, 7857, 7859, 7861, 7863, 7867, 7914, 7932,
    7933, 8001, 8070, 8087, 8088, 8089, 8090, 8091, 8094, 8095, 8096, 8097, 8098, 8099, 8100, 8101, 8112, 8113,
    8114, 8115, 8116, 8117, 8118, 8119, 8120, 8121, 8277, 8517, 8532, 8679, 8686, 8688, 8690, 8917, 9092, 9577,
    9712, 9976, 10738, 11202, 11338, 11339, 11340, 11355, 11356, 11371, 11403, 11437, 11535, 11792, 11923, 12174,
    12175, 12176, 12177, 12178, 12179, 12253, 12304, 12534, 12883, 13143, 13219, 13225, 13226, 13227, 13378, 13380,
    13419, 13421, 13424, 13464, 13478, 13484, 13485, 13501, 13503, 13522, 13529, 13536, 13538, 13564, 13607, 13612,
    13617, 13620, 13622, 13626, 13631, 13635, 13637, 13640, 13642, 13644, 13646, 13648, 13653, 13655, 13657, 13659,
    13661, 13663, 13687, 13689, 13693, 13695, 13698, 13700, 13746, 13794, 13815, 13817, 13822, 13836, 13841, 13846,
    13858, 13868, 13882, 13887, 13890, 13898, 13905, 13915, 13917, 13931, 13933, 13935, 13937, 13939, 13941, 13943,
    13945, 13947, 13948, 14253, 15229, 15231, 15239, 15276, 15279, 15748, 15822, 16028, 16053, 16321, 16322, 16323,
    16327, 16329, 16375, 16537, 16627, 16628, 16996, 17015, 17155, 17176, 17179, 17199, 17368, 17432, 17474, 18386,
    18559, 18762, 19470, 19548, 19674, 19687, 19688, 19689, 19692, 19693, 19694, 19696, 19697, 19699, 19700, 19719,
    20008, 20009, 20010, 20011, 20012, 20013, 20014, 20015, 20016, 20017, 20020, 20023, 20024, 20025, 20026, 20028,
    20029, 20030, 20031, 20032, 20033, 20034, 20035, 20036, 20269, 20270, 20274, 20312, 20313, 20314, 20315, 20316,
    20317, 20322, 20323, 20324, 20326, 20327, 20329, 20364, 20377, 20378, 20379, 20380, 20381, 20382, 20383, 20384,
    20385, 20386, 20387, 20388, 20389, 20390, 20391, 20392, 20393, 20394, 20395, 20396, 20398, 20399, 20400, 20401,
    20402, 20403, 20404, 20405, 20406, 20407, 20408, 20426, 20427, 20428, 20429, 20430, 20431, 20432, 20433, 20434,
    20435, 20513, 21160, 21171, 21248, 21288, 21358, 21425, 21931, 22089, 22094, 22593, 22594, 22596, 22597, 22598,
    22599, 22749, 22750, 22807, 23015, 23034, 23035, 23538, 23539, 23677, 23678, 23679, 23680, 23720, 23721, 23786,
    23801, 23802, 24006, 24264, 24360, 24420, 24421, 24422, 24498, 24499, 24531, 24532, 24543, 24544, 24546, 24571,
    24717, 24718, 24719, 24720, 24724, 24733, 24737, 24741, 24854, 25072, 25073, 25074, 25078, 25079, 25080, 25081,
    25082, 25083, 25084, 25086, 25112, 25207, 25211, 25351, 25606, 25607, 25608, 25855, 26373, 26562, 26587, 26588,
    26743, 26792, 26891, 26967, 27102, 27121, 27186, 27188, 27487, 27489, 27490, 27491, 27492, 27493, 27494, 27495,
    27496, 27497, 27500, 27899, 27905, 27906, 27911, 27913, 27914, 27917, 27944, 27945, 27946, 27947, 27948, 27950,
    27951, 27954, 27957, 27958, 27960, 27961, 27962, 27964, 27967, 27971, 27972, 27975, 27977, 27981, 27982, 27984,
    28003, 28004, 28148, 28200, 28226, 28451, 28504, 28516, 28700, 28800, 29049, 29314, 29384, 29451, 29467, 29475,
    29480, 29483, 29517, 29601, 29764, 29773, 30098, 30099, 30102, 30105, 30154, 30199, 30200, 30212, 30214, 30222,
    30224, 30406, 30408, 30524, 30526, 30646, 30653, 30654, 30767, 31003, 31024, 31025, 31026, 31033, 31035, 31268,
    31333, 31613, 31614, 31920, 32234, 32249, 32255, 32347, 32384, 32578, 32633, 32744, 32852, 33077, 33078, 33079,
    33080, 33081, 33082, 33089, 33381, 33400, 33703, 33704, 33705, 33706, 33715, 33770, 33990, 33991, 33992, 33993,
    33994, 33995, 33996, 33997, 33999, 34001, 34002, 34003, 34004, 34005, 34006, 34007, 34008, 34009, 34010, 34518,
    34630, 35129, 35349, 35413, 35441, 35460, 35707, 35725, 35738, 35739, 35793, 35794, 35795, 35796, 35816, 35820,
    35823, 35824, 35826, 35936, 36282, 36310, 36314, 36412, 36546, 36548, 36565, 36867, 37020, 37360, 37452, 37822,
    38214, 38273, 38510, 38543, 38606, 38614, 38615, 38746, 38779, 38780, 38790, 38915, 39040, 39105, 39219, 39220,
    39264, 39404, 39406, 39411, 39480, 39481, 39483, 39484, 39629, 39640, 39677, 39937, 39948, 40744, 40747, 40748,
    40749, 40752, 40753, 40754, 40755, 40756, 40757, 40764, 40765, 40766, 40767, 41233, 41234, 41267, 41920, 42323,
    42620, 42822, 42836, 42974, 42981, 43005, 43042, 43051, 43102, 43194, 43195, 43196, 43197, 43198, 43199, 43521,
    43699, 43718, 43723, 43724, 44212, 44235, 44383, 44454, 44467, 44483, 44484, 44488, 44489, 44492, 44494, 44500,
    44506, 44508, 44509, 44510, 44513, 44524, 44528, 44529, 44555, 44556, 44575, 44576, 44582, 44584, 44588, 44589,
    44590, 44591, 44592, 44593, 44595, 44596, 44598, 44612, 44616, 44621, 44623, 44625, 44629, 44630, 44631, 44633,
    44635, 45149, 45441, 45731, 45759, 45807, 45932, 45933, 46149, 46567, 46578, 46594, 46700, 47005, 47051, 47058,
    47103, 47256, 47291, 47412, 47672, 47766, 47898, 47899, 47900, 47901, 47965, 47978, 47998, 48001, 48002, 48003,
    48004, 48005, 48006, 48099, 48100, 48101, 48102, 48103, 48104, 48129, 48221, 48234, 48235, 48236, 48238, 48239,
    48240, 48242, 48244, 48359, 48401, 48625, 48719, 49512, 49890, 50426, 51355, 51404, 51640, 53075, 53078,
    53079, 53279, 53286, 53287, 53355, 53371, 53753, 54406, 54530, 54536, 54669, 54903, 55197, 55525, 55705,
    57310, 57311, 57312, 57313, 57314, 57315, 57316, 57317, 57489, 57683, 57686, 57729, 57760, 57768, 57939, 57957,
    57967, 57968, 57972, 57973, 57977, 57978, 58069, 58073, 58074, 58075, 58076, 58077, 58115, 58448, 58449, 58450,
    58451, 58452, 58453, 58493, 59286, 59619, 59621, 59625, 59953, 59956, 59957, 59958, 59959, 59962, 59964, 59966,
    59967, 59968, 60245, 60246, 60247, 60248, 60249, 60250, 60251, 60252, 60255, 60257, 60259, 60260, 60261, 60262,
    60263, 60264, 60265, 60268, 60269, 60270, 60271, 60272, 60273, 60274, 60276, 60277, 60278, 60279, 60280, 60281,
    60282, 60283, 60320, 60321, 60358, 60359, 60360, 60361, 60362, 60363, 60364, 60368, 60369, 60370, 60371, 60372,
    60373, 60374, 60375, 60376, 60377, 60378, 60379, 60380, 60381, 60382, 60383, 60384, 60385, 60386, 60387, 60388,
    60389, 60390, 60391, 60392, 60393, 60394, 60395, 60397, 60398, 60399, 60400, 60401, 60402, 60404, 60408, 60409,
    60410, 60411, 60412, 60413, 60414, 60415, 60416, 60417, 60418, 60419, 60420, 60421, 60528, 60606, 60609, 60616,
    60621, 60623, 60653, 60663, 60668, 60691, 60692, 60707, 60714, 60763, 60767, 60808, 60969, 60975, 61815, 62256,
    62257, 62948, 62959, 63070, 63746, 64323, 64401, 64441, 64579, 64749, 64762, 64999, 65460, 66238, 66486, 66512,
    66531, 67533, 67833, 69378, 69381, 71087, 71436, 71466, 71692, 73324, 74890, 75136
))


def death_knight_spell_without_weapon(row):
    """A Death Knight spell that needs no weapon: a Hero may cast it in a druid form (James, 12 Dec 2026; the server
    side, which allows Cat, Bear, Dire Bear and Moonkin, is patches/C5-dk-spells-in-druid-forms.ps1)."""
    return ((row[FAMILY] == DEATH_KNIGHT or row[0] in OTHER_DEATH_KNIGHT_SPELLS) and row[EQUIPPED_ITEM_CLASS] != WEAPON
            and not any(row[col] in WEAPON_DAMAGE for col in EFFECTS))


def usable_in_forms(row):
    """The row without the "not while shapeshifted" mark, for item use spells, opening or gathering spells and Death
    Knight spells that need no weapon."""
    if not row[ATTRIBUTES] & NOT_SHAPESHIFTED or any(row[col] in FORM_CHANGING_AURAS for col in AURAS):
        return row
    if (row[0] not in ITEM_SPELLS and not any(row[col] in (OPEN_LOCK, SKINNING) for col in EFFECTS)
            and not death_knight_spell_without_weapon(row)):
        return row
    row = list(row)
    row[ATTRIBUTES] &= ~NOT_SHAPESHIFTED
    return tuple(row)


def usable_while_mounted(row):
    """The row with the "usable while mounted" mark, for herb gathering, mining, woodcutting and skinning."""
    if not any(row[effect] == SKINNING or (row[effect] == OPEN_LOCK and row[misc] in GATHERING_LOCKS)
               for effect, misc in zip(EFFECTS, MISC_VALUES)):
        return row
    row = list(row)
    row[ATTRIBUTES] |= USABLE_WHILE_MOUNTED
    return tuple(row)


def deals_fire_or_shadow_damage(row, spells, depth=0):
    """True for a spell that deals Fire or Shadow damage, directly, over time, or through the spell it triggers (one
    step); the server's WcmeDealsFireOrShadowDamage."""
    if row is None or depth > 1:
        return False
    fire_or_shadow = bool(row[SCHOOL_MASK] & FIRE_OR_SHADOW)
    for effect, aura, trigger in zip(EFFECTS, AURAS, TRIGGER_SPELLS):
        if fire_or_shadow and (row[effect] in DAMAGE_EFFECTS or row[aura] in DAMAGE_AURAS):
            return True
        if ((row[effect] in TRIGGER_EFFECTS or row[aura] == PERIODIC_TRIGGER_AURA)
                and deals_fire_or_shadow_damage(spells.get(row[trigger]), spells, depth + 1)):
            return True
    return False


def usable_in_metamorphosis(row, spells):
    """The row with Metamorphosis's stance mark, for a spell refused in shapeshifts that needs no form, does not
    forbid Metamorphosis and deals Fire or Shadow damage (spells: the client's own rows, for the spell it triggers)."""
    if (not row[ATTRIBUTES] & NOT_SHAPESHIFTED or any(row[col] for col in STANCES)
            or row[STANCES_NOT[0]] & METAMORPHOSIS_STANCE or not deals_fire_or_shadow_damage(row, spells)):
        return row
    row = list(row)
    row[STANCES[0]] |= METAMORPHOSIS_STANCE
    row[ATTRIBUTES_EX2] |= ALSO_OUTSIDE_SHAPESHIFT
    return tuple(row)


COA_PICK_POCKET, CLASS_FLAGS, PICK_POCKET_FLAG = 1100921, 209, 0x80000000


def usable_in_shadow_dance(row):
    """The row with the stock Pick Pocket's class flag, for the CoA Pick Pocket: Shadow Dance finds the abilities it
    allows by that flag (review batch 153; the server side is sql/enchants/473-review-batch153.sql)."""
    if row[0] != COA_PICK_POCKET:
        return row
    row = list(row)
    row[CLASS_FLAGS] |= PICK_POCKET_FLAG
    return tuple(row)
