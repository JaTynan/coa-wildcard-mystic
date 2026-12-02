#!/usr/bin/env python3
"""Pet talent trees for every tamed pet family (James, 3 Dec 2026: "implement the pet talents for all pets, like undead,
dragons and all. For each family under each type make an assumption based on what a player may expect the pet to be,
this is fantasy so as long as it sort of makes sense that is good enough").

In CreatureFamily.dbc only the beast families have a pet talent tree; every family a player tames with Dominate Undead,
Enslave Demon, Tether Elemental, Dominate Dragonkin or the mechanical tame has none (talent type -1), so those pets can
never spend talent points. This file gives each such family one of the three hunter pet trees:

  FEROCITY (0)  hits hard: predators, berserkers, fire, fliers that dive
  TENACITY (1)  takes hits: big, armoured, earth, golems, giants, bloated undead
  CUNNING  (2)  tricks and control: casters, spirits, air and water, small or clever creatures

The choice is by the family's name, so a new family of a known kind lands in a sensible tree; FAMILIES lists the result
for review. Used in two places, kept in step:
  - the server: python3 pet_families.py <CreatureFamily.dbc> prints sql/enchants/206-pet-talent-families.sql
    (creaturefamily_dbc rows, which replace the server's copy of those rows);
  - the client: racials_off_gcd.py --families <the client's CreatureFamily.dbc> puts the same change in patch-ZZW.MPQ,
    so the pet talent tab opens for these pets (rebuild_client_patch.py passes it).
"""
import struct
import sys

FEROCITY, TENACITY, CUNNING = 0, 1, 2
NAMES = {FEROCITY: 'Ferocity', TENACITY: 'Tenacity', CUNNING: 'Cunning'}
TALENT_TYPE = 8            # CreatureFamily.dbc field: the pet talent tree, -1 for none
SKILL_LINE_2 = 6           # the family's pet skill line: what tames it
CATEGORY = 9               # CreatureFamily.dbc field the client's Talent.dbc masks gate some talents by (Dash, Charge)
# The client hides those talents unless the family's category is in the talent's mask; a beast category of the same
# tree shows them: Cat (Ferocity), Bear (Tenacity), Spider (Cunning). Client only: the server does not read the mask.
CLIENT_CATEGORY = {0: 5, 1: 1, 2: 17}
TAMED_KINDS = {37: 'undead', 36: 'demon', 862: 'elemental', 1006: 'dragonkin', 1041: 'mechanical'}

# Words in a family's name, checked in this order: the first match decides.
RULES = [
    # Exact names first, where a word below would place them wrongly.
    ('crypt fiend', CUNNING), ('crypt lord', TENACITY), ('bone golem', TENACITY), ('plague eruptor', TENACITY),
    ('undead quilboar', TENACITY), ('fungal monster', TENACITY), ('skeletal mage', CUNNING), ('pit lord', TENACITY),
    ('void terror', TENACITY), ("mo'arg", TENACITY), ("gan'arg", CUNNING), ("man'ari", CUNNING),
    ('shale spider', TENACITY), ('cinderweb', CUNNING), ('gemstone', TENACITY), ('war golem', FEROCITY),
    ('siege golem', TENACITY), ('arcane titan', TENACITY), ('broken arcane golem', TENACITY),
    ('arcane golem', CUNNING), ('fel reaver', TENACITY), ('harvest golem', TENACITY), ('crowd pummeler', TENACITY),
    ('clockwork giant', TENACITY), ('clockwork gnome', CUNNING), ('mechano-tank', TENACITY),
    ('mechano-strider', CUNNING), ('alarm-o-bot', CUNNING), ('pounder', FEROCITY), ('bombling', FEROCITY),
    ('unholy champion', FEROCITY), ('undead whelp', CUNNING), ('fel dragon', FEROCITY), ('stone dragon', TENACITY), ('faerie', CUNNING),
    ('cloud serpent', CUNNING), ('pseudo-dragon', CUNNING), ('veilwing', CUNNING), ('magmawyrm', TENACITY),
    ('unbound lightning', FEROCITY), ('primal ascendant', FEROCITY), ('quicksilver', CUNNING),
    ('death revenant', FEROCITY),
    # Dragonkin by form.
    ('proto-dragon', FEROCITY), ('whelp', CUNNING), ('drakonid', TENACITY), ('drakeadon', FEROCITY),
    ('drake', FEROCITY), ('aspect', TENACITY), ('scalebane', TENACITY), ('wyrmkin', CUNNING),
    ('flametongue', FEROCITY), ('dragonman', FEROCITY), ('dracthyr', CUNNING), ('dragonhawk', FEROCITY),
    ('emberwyrm', FEROCITY), ('frostbrood', FEROCITY), ('dragon', TENACITY),
    # Elementals and nature by element or body.
    ('earth', TENACITY), ('sand', TENACITY), ('magma', TENACITY), ('azerite', TENACITY), ('geode', TENACITY),
    ('golem', TENACITY), ('bog beast', TENACITY), ('treant', TENACITY), ('fire', FEROCITY), ('flame', FEROCITY),
    ('phoenix', FEROCITY), ('hell hound', FEROCITY), ('gyreworm', FEROCITY), ('entropic', FEROCITY),
    ('shadow', FEROCITY), ('alemental', FEROCITY), ('air', CUNNING), ('water', CUNNING), ('sea', CUNNING),
    ('ice', CUNNING), ('steam', CUNNING), ('mana', CUNNING), ('mojo', CUNNING), ('light', CUNNING),
    ('arcane', CUNNING), ('flux', CUNNING), ('djinn', CUNNING), ('lasher', CUNNING), ('orchid', CUNNING),
    # Undead.
    ('ghoul', FEROCITY), ('skeleton', FEROCITY), ('wight', FEROCITY), ('abomination', TENACITY),
    ('zombie', TENACITY), ('banshee', CUNNING), ('gargoyle', CUNNING), ('lich', CUNNING), ('shade', CUNNING),
    ('wraith', CUNNING),
    # Demons.
    ('infernal', TENACITY), ('abyssal', TENACITY), ('darkhound', FEROCITY), ('doomguard', FEROCITY),
    ('fel beast', FEROCITY), ('terrorfiend', FEROCITY), ('wrathguard', FEROCITY), ('felsteed', FEROCITY),
    ('dreadsteed', FEROCITY), ('shivarra', FEROCITY), ('nathrezim', CUNNING), ('observer', CUNNING),
    ('satyr', CUNNING),
]


def tree_for(name):
    lowered = name.lower()
    for word, tree in RULES:
        if word in lowered:
            return tree
    return None


class Families:
    """CreatureFamily.dbc as bytes, read without the shared Dbc helper so this file stands alone."""

    def __init__(self, data):
        self.data = bytearray(data)
        _, self.count, self.fields, self.size, strsize = struct.unpack_from('<4s4I', data, 0)
        self.base = 20 + self.count * self.size

    def record(self, i):
        return list(struct.unpack_from(f'<{self.fields}i', self.data, 20 + i * self.size))

    def string(self, offset):
        start = self.base + offset
        return self.data[start:self.data.index(b'\0', start)].decode('utf-8', 'replace')

    def changes(self):
        """(record index, record, name, tree) for each tamed family with no tree that a rule places."""
        result = []
        for i in range(self.count):
            rec = self.record(i)
            if rec[SKILL_LINE_2] not in TAMED_KINDS or rec[TALENT_TYPE] >= 0:
                continue
            name = self.string(rec[10])
            tree = tree_for(name)
            if tree is None:
                # Never stop the nightly client rebuild over a new family: it gets Ferocity until a rule names it.
                print(f'pet_families: no rule for family {rec[0]} ({name}), given Ferocity', file=sys.stderr)
                tree = FEROCITY
            result.append((i, rec, name, tree))
        return result


def client_dbc(data):
    """The client's CreatureFamily.dbc with the trees set; everything else unchanged."""
    families = Families(data)
    for i, _, _, tree in families.changes():
        struct.pack_into('<i', families.data, 20 + i * families.size + 4 * TALENT_TYPE, tree)
        struct.pack_into('<i', families.data, 20 + i * families.size + 4 * CATEGORY, CLIENT_CATEGORY[tree])
    return bytes(families.data)


def sql(data):
    families = Families(data)
    changes = families.changes()
    ids = [rec[0] for _, rec, _, _ in changes]
    out = [
        '-- Pet talent trees for every tamed pet family (James, 3 Dec 2026: "implement the pet talents for all pets, like',
        '-- undead, dragons and all"). Generated by client-patch/pet_families.py from the server\'s CreatureFamily.dbc: do',
        '-- not edit by hand. Each row is the DBC row of a family players tame (undead, demons, elementals, dragonkin,',
        '-- mechanicals) with its pet talent tree set (0 Ferocity, 1 Tenacity, 2 Cunning; the rule is the family\'s name, see',
        '-- pet_families.py) instead of none, so those pets earn and spend pet talent points like beasts. The client gets the',
        '-- same change in patch-ZZW.MPQ (patch night rebuilds it), so the pet talent tab opens. Data only; read at server',
        '-- start. Safe to run again; 000-reset removes creaturefamily_dbc rows listed in wcme_owned first. Each row holds',
        '-- the whole DBC row of today, so after a CoA update regenerate this file from the new CreatureFamily.dbc.',
        'INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ' + ', '.join(f"('creaturefamily_dbc', {i})" for i in ids) + ';',
        'DELETE FROM `creaturefamily_dbc` WHERE `ID` IN (' + ', '.join(map(str, ids)) + ');',
        'INSERT INTO `creaturefamily_dbc` VALUES',
    ]
    rows = []
    for _, rec, name, tree in changes:
        floats = [struct.unpack('<f', struct.pack('<i', rec[k]))[0] for k in (1, 3)]
        quoted = "'" + name.replace("'", "''") + "'"
        icon = "'" + families.string(rec[27]).replace('\\', '\\\\').replace("'", "''") + "'"
        values = [rec[0], round(floats[0], 6), rec[2], round(floats[1], 6), rec[4], rec[5], rec[6], rec[7], tree,
                  rec[9], quoted] + ["''"] * 15 + [rec[26] & 0xFFFFFFFF, icon]
        rows.append((f'({", ".join(map(str, values))})', NAMES[tree]))
    out += [f'{row}{"," if n < len(rows) - 1 else ";"}  -- {tree}' for n, (row, tree) in enumerate(rows)]
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    raw = open(sys.argv[1], 'rb').read()
    if len(sys.argv) > 2 and sys.argv[2] == '--list':
        for _, rec, name, tree in Families(raw).changes():
            print(rec[0], name, NAMES[tree])
    else:
        sys.stdout.write(sql(raw))
