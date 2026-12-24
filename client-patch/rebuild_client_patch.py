#!/usr/bin/env python3
"""Rebuilds patch-ZZW.MPQ on the VM, from the client's own files, so nobody has to run racials_off_gcd.py by hand.

Patch night runs this (RebuildClientPatch in patch-night/PatchNight.ps1) with the server's Python whenever a file in
client-patch/ has changed since the last build, then swaps the result in (keeping the old copy). It runs
racials_off_gcd.py with every option the current client patch uses:

  Spell.dbc                      from the current patch-ZZW.MPQ (it carries the enchant spells build_client_patch.py
                                 added; racials_off_gcd.py rebuilds the rest of it from that, the same every time)
  --original-texts               every spell's words, from the client's own Spell.dbc (and the Area 52 one the added
                                 enchant spells came from), never from our last patch: our edits would be made twice
  --icons                        the icons already in the current patch-ZZW.MPQ (ours: rend_icons.py, regen_icons.py)
  SpellIcon.dbc, --charges,      the client's own copies: the newest copy in any archive other than patch-ZZW.MPQ
  --visuals, --cards, --families, (MysticEnchant.dbc, Item.dbc, SpellCharges.dbc, SpellChargesCategory.dbc,
  --item-addon, --enchants,       SpellVisual.dbc, SpellVisualKit.dbc, CreatureFamily.dbc, ItemAddon.dbc,
  --factions, --titles,           SpellItemEnchantment.dbc, Faction.dbc, FactionTemplate.dbc, CharTitles.dbc,
  --skill-abilities               SkillLineAbility.dbc)

Then it checks the result reads back: every file the old patch had is still there, Spell.dbc has at least as many
spells, every card in custom_cards.py is in MysticEnchant.dbc, and every scroll of theirs has a tagged ItemAddon.dbc
row. Exit code 0 and one line on success; anything else leaves the output unwritten (patch night keeps the old patch).

  python rebuild_client_patch.py --client F:\\CoAClient --out <new patch-ZZW.MPQ> [--work <scratch folder>]

The client's data never goes into the repository: the scratch folder is emptied afterwards.
"""
import argparse
import os
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import mpqread as wildcard_mpq  # noqa: E402
import custom_cards  # noqa: E402
import quality_tiers  # noqa: E402
import trophy_fish  # noqa: E402
import anglers  # noqa: E402
import angler_journal  # noqa: E402
import angler_tackle  # noqa: E402
import leviathan_tide  # noqa: E402
import sashimi  # noqa: E402
import angler_bounty  # noqa: E402
import bug_report_ui  # noqa: E402
from mpqwrite import write_mpq  # noqa: E402

PATCH = 'patch-ZZW.MPQ'
CLIENT_TABLES = ['SpellIcon', 'SpellCharges', 'SpellChargesCategory', 'SpellVisual', 'SpellVisualKit', 'MysticEnchant',
                 'Item', 'CreatureFamily', 'ItemAddon', 'SpellItemEnchantment',
                 'Faction', 'FactionTemplate', 'CharTitles', 'SkillLineAbility']


def client_file(archives, name):
    """The client's own copy of a file, from the first archive (other than our patch) that has it, or None."""
    for path in archives:
        if path.name.lower().startswith('patch-zzw'):  # ours, or a copy of it someone kept beside it
            continue
        try:
            archive = wildcard_mpq.Archive(path)
        except (OSError, ValueError):
            continue
        try:
            data = archive.read(name)
        except wildcard_mpq.UnreadableFile:
            data = None
        finally:
            archive.close()
        if data is not None:
            return data
    return None


def client_copy(archives, name):
    """The client's own copy of DBFilesClient\\<name>, from the first archive (other than our patch) that has it."""
    data = client_file(archives, f'DBFilesClient\\{name}')
    if data is not None:
        return data
    raise SystemExit(f'No archive other than {PATCH} has DBFilesClient\\{name}.dbc')


def area52_spells(client):
    """The Spell.dbc of the client's Area 52 folder, where build_client_patch.py took the enchant spells from, or None."""
    for path in sorted((Path(client) / 'Data').glob('*/*')):
        if path.parent.name.lower() == 'area-52' and path.name.lower() == 'patch-d.mpq':
            return client_file([path], 'DBFilesClient\\Spell.dbc')
    return None


def listing(archive):
    data = archive.read('(listfile)')
    return [line.strip() for line in data.decode('latin-1').splitlines() if line.strip()] if data else []


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--client', default=r'F:\CoAClient')
    parser.add_argument('--out', required=True)
    parser.add_argument('--work')
    args = parser.parse_args()
    data_dir = Path(args.client) / 'Data'
    current_path = data_dir / PATCH
    if not current_path.is_file():
        raise SystemExit(f'{current_path} is missing: build the first client patch by hand (client-patch/*.py)')
    work = Path(args.work or tempfile.mkdtemp(prefix='wildcard-client-patch-'))
    if work.exists():
        shutil.rmtree(work)
    (work / 'icons').mkdir(parents=True)
    try:
        current = wildcard_mpq.Archive(current_path)
        old_files = listing(current)
        spell = current.read('DBFilesClient\\Spell.dbc')
        if spell is None:
            raise SystemExit(f'{PATCH} has no Spell.dbc')
        (work / 'base-Spell.dbc').write_bytes(spell)
        old_spells = struct.unpack_from('<I', spell, 4)[0]
        del spell  # 200 MB the builder below needs more than this script does
        for name in old_files:
            if name.lower().startswith('interface\\icons\\') and name.lower().endswith('.blp'):
                (work / 'icons' / name.rsplit('\\', 1)[-1]).write_bytes(current.read(name))
        current.close()

        archives = wildcard_mpq.client_archives(args.client)
        for table in CLIENT_TABLES:
            (work / f'base-{table}.dbc').write_bytes(client_copy(archives, table + '.dbc'))

        originals = [work / 'original-Spell.dbc']
        originals[0].write_bytes(client_copy(archives, 'Spell.dbc'))
        added = area52_spells(args.client)
        if added is not None:
            originals.append(work / 'original-area52-Spell.dbc')
            originals[1].write_bytes(added)
        del added

        new_path = work / PATCH
        command = [sys.executable, str(HERE / 'racials_off_gcd.py'), str(work / 'base-Spell.dbc'),
                   str(work / 'base-SpellIcon.dbc'), str(new_path),
                   '--icons', str(work / 'icons'),
                   '--charges', str(work / 'base-SpellCharges.dbc'), str(work / 'base-SpellChargesCategory.dbc'),
                   '--visuals', str(work / 'base-SpellVisual.dbc'), str(work / 'base-SpellVisualKit.dbc'),
                   '--cards', str(work / 'base-MysticEnchant.dbc'), str(work / 'base-Item.dbc'),
                   '--families', str(work / 'base-CreatureFamily.dbc'),
                   '--item-addon', str(work / 'base-ItemAddon.dbc'),
                   '--enchants', str(work / 'base-SpellItemEnchantment.dbc'),
                   '--factions', str(work / 'base-Faction.dbc'), str(work / 'base-FactionTemplate.dbc'),
                   '--titles', str(work / 'base-CharTitles.dbc'),
                   '--skill-abilities', str(work / 'base-SkillLineAbility.dbc'),
                   '--original-texts', *map(str, originals)]
        # The builder imports its neighbours (dbc, mpqwrite, custom_spells ...) from its own folder; the scratch folder
        # it runs in holds only the DBC files this script wrote.
        run = subprocess.run(command, cwd=work, capture_output=True, text=True, timeout=30 * 60)
        if run.returncode != 0:
            raise SystemExit('racials_off_gcd.py failed: ' + (run.stderr or run.stdout).strip().splitlines()[-1])

        skipped = ''.join(f' WARNING: {line}.' for line in run.stdout.splitlines() if 'text edit(s) skipped' in line)

        ui_files, ui_notes = bug_report_ui.files(lambda name: client_file(archives, name))
        for note in ui_notes:
            print('Bug report window: ' + note)
        if ui_files:
            built = wildcard_mpq.Archive(new_path)
            names = [name for name in listing(built) if name.lower() != '(listfile)']
            kept = [(name, built.read(name)) for name in names
                    if name.lower() not in {ui.lower() for ui, _ in ui_files}]
            built.close()
            write_mpq(str(new_path), kept + ui_files)

        # Check the result before it goes anywhere.
        built = wildcard_mpq.Archive(new_path)
        new_files = {name.lower() for name in listing(built)}
        lost = [name for name in old_files if name.lower() not in new_files and name.lower() != '(listfile)']
        if lost:
            raise SystemExit('The new client patch lost: ' + ', '.join(lost))
        new_spells = struct.unpack_from('<I', built.read('DBFilesClient\\Spell.dbc'), 4)[0]
        if new_spells < old_spells:
            raise SystemExit(f'The new Spell.dbc has {new_spells} spells, the old one {old_spells}')
        cards = built.read('DBFilesClient\\MysticEnchant.dbc')
        count, fields, size = struct.unpack_from('<3I', cards, 4)
        spells = {struct.unpack_from('<I', cards, 20 + i * size + 4)[0] for i in range(count)}
        missing = [card[5] for card in custom_cards.CARDS if card[1] not in spells]
        if missing:
            raise SystemExit('The new MysticEnchant.dbc lacks: ' + ', '.join(missing))
        ids = [struct.unpack_from('<I', cards, 20 + i * size)[0] for i in range(count)]
        if len(set(ids)) != len(ids):
            raise SystemExit('The new MysticEnchant.dbc repeats a card id')
        addon = built.read('DBFilesClient\\ItemAddon.dbc')
        count, fields, size, strsize = struct.unpack_from('<4I', addon, 4)
        texts = addon[20 + count * size:]
        tagged = set()
        for i in range(count):
            item, = struct.unpack_from('<I', addon, 20 + i * size + 4)
            tag = struct.unpack_from('<I', addon, 20 + i * size + 4 * custom_cards.ITEM_ADDON_DESCRIPTION)[0]
            if texts[tag:tag + 4] == b'@re:':
                tagged.add(item)
        untagged = [name for item, _, _, name in custom_cards.addon_scrolls() if item not in tagged]
        if untagged:
            raise SystemExit('The new ItemAddon.dbc has no scroll row for: ' + ', '.join(untagged))
        addon_items = {struct.unpack_from('<I', addon, 20 + i * size + 4)[0] for i in range(count)}
        if not addon_items & {copy for copy, _, _ in quality_tiers.item_copies()}:
            raise SystemExit('The new ItemAddon.dbc has no quality tier copies')
        if not addon_items & {trophy for trophy, *_ in trophy_fish.trophies()}:
            raise SystemExit('The new ItemAddon.dbc has no trophy fish')
        if not addon_items >= {item for item, *_ in anglers.NEW_ITEMS}:
            raise SystemExit("The new ItemAddon.dbc lacks the Anglers' reward items")
        if not addon_items >= {item for item, *_ in angler_tackle.tackle()}:
            raise SystemExit('The new ItemAddon.dbc lacks the zone lures and baits')
        if leviathan_tide.STORMCALLER_LURE not in addon_items:
            raise SystemExit("The new ItemAddon.dbc lacks Stormcaller's Lure")
        sashimi_items = {entry for row in sashimi.recipes() for entry in row[:2]}
        sashimi_items |= {copy for copy, base, _ in quality_tiers.item_copies()
                          if base in {row[0] for row in sashimi.recipes()}}
        if not addon_items >= sashimi_items:
            raise SystemExit('The new ItemAddon.dbc lacks the sashimi, their recipes or tier copies')
        items = built.read('DBFilesClient\\Item.dbc')
        count, fields, size = struct.unpack_from('<3I', items, 4)
        if not {struct.unpack_from('<I', items, 20 + i * size)[0] for i in range(count)} >= sashimi_items:
            raise SystemExit('The new Item.dbc lacks the sashimi, their recipes or tier copies')
        abilities = built.read('DBFilesClient\\SkillLineAbility.dbc')
        count, fields, size = struct.unpack_from('<3I', abilities, 4)
        have = {struct.unpack_from('<I', abilities, 20 + i * size)[0] for i in range(count)}
        if not have >= {row[0] for row in sashimi.skill_line_ability_rows()}:
            raise SystemExit("The new SkillLineAbility.dbc lacks the sashimi recipes' Cooking rows")
        if angler_bounty.TACKLE_BOX not in addon_items:
            raise SystemExit('The new ItemAddon.dbc lacks the Tackle Box')
        factions = built.read('DBFilesClient\\Faction.dbc')
        count, fields, size = struct.unpack_from('<3I', factions, 4)
        if anglers.FACTION not in {struct.unpack_from('<I', factions, 20 + i * size)[0] for i in range(count)}:
            raise SystemExit("The new Faction.dbc lacks Nat Pagle's Anglers")
        titles = built.read('DBFilesClient\\CharTitles.dbc')
        count, fields, size = struct.unpack_from('<3I', titles, 4)
        if angler_journal.NEW_TITLE not in {struct.unpack_from('<I', titles, 20 + i * size)[0] for i in range(count)}:
            raise SystemExit("The new CharTitles.dbc lacks the fish journal's titles")
        enchants = built.read('DBFilesClient\\SpellItemEnchantment.dbc')
        count, fields, size = struct.unpack_from('<3I', enchants, 4)
        have = {struct.unpack_from('<I', enchants, 20 + i * size)[0] for i in range(count)}
        if not have & {copy for copy, _, _ in quality_tiers.enchant_copies()}:
            raise SystemExit('The new SpellItemEnchantment.dbc has no quality tier copies')
        built.close()
        shutil.copyfile(new_path, args.out)
        print(f'Client patch rebuilt: {new_spells} spells, {len(custom_cards.CARDS)} custom cards, '
              f'{len(new_files)} files, {os.path.getsize(args.out) / 1048576:.1f} MB.{skipped}')
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == '__main__':
    main()
