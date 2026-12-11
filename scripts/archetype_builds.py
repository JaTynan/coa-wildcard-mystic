"""Writes sql/characters/010-archetype-builds.sql, which puts the website's example builds into the in-game
Archetypes window (Character Advancement > Archetypes), from launcher/site/builds.json and build-guides.json.

The window is the core's Hero Architect board (AscensionBuildCreator.cpp). Its builds live in the characters
database (coa_build_creator and its _spell and _enchant tables) and the world server reads them once at startup.
Patch night runs the file against the Wildcard characters database before every start (ApplyCharacterData; never
the CoA realm's, whose players use the core's builds), so a merged change shows in game after the next restart.
The file is ASCII, runs in one transaction and is safe to run any number of times:

- every build keeps one fixed id (a UUID made from its name), so players' upvotes and active builds survive;
- an existing build keeps its entry number, a new one takes the next free number;
- builds no account owns and we do not publish are removed: the core's 357 seeded CoA builds, which are not Wildcard
  builds (James, 11 Dec 2026: only our builds), and any we stop publishing. Players' own builds are never touched.

Each build shows in Featured PvE and PvE Builds. Picks are listed by their first rank and the level it is learned:
starting abilities as core, key talents as empowering, the bots' core picks as optimal, the rest as synergistic.
"Activate" keeps the build as the player's reference; on Wildcard the server learns nothing from it.

Run from the repository root after changing a guide, builds.json or the ability ledger:

  python3 -I scripts/archetype_builds.py            (writes the SQL file)
  python3 -I scripts/archetype_builds.py --check    (fails if the SQL file is out of date; no writing)
"""
import argparse
import csv
import json
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / 'docs' / 'audits' / 'ability-ledger.csv'
BUILDS = ROOT / 'launcher' / 'site' / 'builds.json'
GUIDES = ROOT / 'launcher' / 'site' / 'build-guides.json'
OUT = ROOT / 'sql' / 'characters' / '010-archetype-builds.sql'

NAMESPACE = uuid.UUID('5f0c6a8e-6c4e-4a52-9d1e-3b7c2a9e0d11')
AUTHOR = 'Wildcard'
HERO_CLASS = 10
CATEGORY_LEVEL_60_PVE = 2
FEATURED = 1
FIRST_ENTRY = 900000
PUBLISHED = 1796947200
ROLES = {'Tank': 2, 'Healer': 4}
ROLE_DAMAGE = 8
ICONS = {'Tank': 'ability_warrior_defensivestance', 'Healer': 'spell_holy_flashheal',
         'Caster': 'spell_fire_flamebolt', 'Melee': 'ability_dualwield', 'Ranged': 'ability_marksmanship'}
STATS = [('strength', 0), ('agility', 1), ('intellect', 3), ('spell power', 3), ('spirit', 4)]
MAX_TEXT = 128
MAX_DESCRIPTION = 0x4000

SCHEMA = """CREATE TABLE IF NOT EXISTS `coa_build_creator` (
  `entry` INT UNSIGNED NOT NULL,
  `id` VARCHAR(36) NOT NULL,
  `leveling_id` VARCHAR(36) NOT NULL DEFAULT '',
  `pve_id` VARCHAR(36) NOT NULL DEFAULT '',
  `pvp_id` VARCHAR(36) NOT NULL DEFAULT '',
  `class` TINYINT UNSIGNED NOT NULL,
  `owner_account` INT UNSIGNED NOT NULL DEFAULT 0,
  `author` VARCHAR(64) NOT NULL DEFAULT '',
  `name` VARCHAR(128) NOT NULL,
  `subtext` VARCHAR(128) NOT NULL DEFAULT '',
  `description` TEXT NOT NULL,
  `icon` VARCHAR(128) NOT NULL,
  `upvotes` INT UNSIGNED NOT NULL DEFAULT 0,
  `created` BIGINT UNSIGNED NOT NULL,
  `updated` BIGINT UNSIGNED NOT NULL,
  `category` TINYINT UNSIGNED NOT NULL,
  `roles` TINYINT UNSIGNED NOT NULL,
  `primary_stat` TINYINT UNSIGNED NOT NULL,
  `needs_repairs` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `flags` INT UNSIGNED NOT NULL DEFAULT 0,
  `difficulty` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`entry`),
  UNIQUE KEY `build_id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `coa_build_creator_spell` (
  `entry` INT UNSIGNED NOT NULL,
  `slot` SMALLINT UNSIGNED NOT NULL,
  `spell` INT UNSIGNED NOT NULL,
  `level` TINYINT UNSIGNED NOT NULL,
  `core` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `optimal` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `empowering` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `synergistic` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `flags` INT UNSIGNED NOT NULL DEFAULT 0,
  `comment` VARCHAR(128) NOT NULL DEFAULT '',
  PRIMARY KEY (`entry`, `slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `coa_build_creator_enchant` (
  `entry` INT UNSIGNED NOT NULL,
  `slot` SMALLINT UNSIGNED NOT NULL,
  `enchant` INT UNSIGNED NOT NULL,
  `stacks` INT UNSIGNED NOT NULL DEFAULT 1,
  `level` TINYINT UNSIGNED NOT NULL,
  `flags` INT UNSIGNED NOT NULL DEFAULT 0,
  `comment` VARCHAR(128) NOT NULL DEFAULT '',
  PRIMARY KEY (`entry`, `slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `coa_build_creator_item_type` (
  `entry` INT UNSIGNED NOT NULL,
  `armor` TINYINT UNSIGNED NOT NULL,
  `slot` TINYINT UNSIGNED NOT NULL,
  `type` TINYINT UNSIGNED NOT NULL,
  `comment` VARCHAR(128) NOT NULL DEFAULT '',
  PRIMARY KEY (`entry`, `armor`, `slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `coa_build_creator_vote` (
  `entry` INT UNSIGNED NOT NULL,
  `account` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`entry`, `account`),
  KEY `account_votes` (`account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `coa_build_creator_active` (
  `guid` INT UNSIGNED NOT NULL,
  `spec` TINYINT UNSIGNED NOT NULL,
  `build_id` VARCHAR(36) NOT NULL,
  `flag_1` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `flag_2` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`guid`, `spec`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
"""


def quote(text):
    return "'" + text.replace('\\', '\\\\').replace("'", "\\'").replace('\n', '\\n') + "'"


def load_ledger():
    return {int(row['entry']): row for row in csv.DictReader(LEDGER.open(encoding='utf-8'))}


def primary_stat(stats):
    for stat in stats:
        for word, value in STATS:
            if word in stat.lower():
                return value
    return 0


def description(guide):
    parts = ['### OVERVIEW', guide['plays'], '',
             'A Wildcard example build: a guide, not a full build. Your abilities come from rolls and cards, '
             'so take what fits and explore the rest.', '',
             '### ITEMIZATION', ' > '.join(guide['stats'])]
    if guide['tips']:
        parts += ['', '### ROTATION'] + guide['tips']
    notes = ([f'Try: {guide["try"]}'] if guide.get('try') else []) + [f'Heads up: {line}' for line in guide['watch']]
    if notes:
        parts += ['', '### NOTES'] + notes
    return '\n'.join(parts)


def picks(build, guide, ledger, problems):
    groups = [(guide['start'], 'core', 'Starting ability'), (guide['talents'], 'empowering', 'Key talent'),
              (build['core'], 'optimal', 'Core pick'), (build['support'], 'synergistic', 'Support pick'),
              (guide['explore'], 'synergistic', 'Worth exploring')]
    seen = set()
    out = []
    for entries, kind, comment in groups:
        for entry in entries:
            row = ledger.get(entry)
            if row is None:
                problems.append(f'{build["name"]}: entry {entry} is not in the ability ledger')
                continue
            spell = int(row['first_spell'])
            if spell in seen:
                continue
            seen.add(spell)
            out.append((spell, max(1, int(row['level'] or 1)), kind, comment))
    return out


def build_rows(builds, guides, ledger, problems):
    rows = []
    for build in builds:
        guide = guides.get(build['name'])
        if guide is None:
            problems.append(f'{build["name"]}: no guide in build-guides.json')
            continue
        text = description(guide)
        if len(build['name']) > MAX_TEXT or len(text) > MAX_DESCRIPTION:
            problems.append(f'{build["name"]}: name or description too long for the client')
        rows.append({'id': str(uuid.uuid5(NAMESPACE, build['name'])), 'name': build['name'],
                     'subtext': build['role'], 'description': text, 'icon': ICONS.get(build['role'], ICONS['Melee']),
                     'roles': ROLES.get(build['role'], ROLE_DAMAGE), 'stat': primary_stat(guide['stats']),
                     'spells': picks(build, guide, ledger, problems), 'enchants': guide['enchants']})
    return rows


def render(rows):
    out = ['-- Generated by scripts/archetype_builds.py from launcher/site/builds.json and build-guides.json.',
           '-- Do not edit by hand. Runs against the active realm\'s characters database before every start.', '',
           SCHEMA]
    ids = ', '.join(quote(row['id']) for row in rows)
    out.append('START TRANSACTION;\n')
    out.append(f'DELETE b, s, e, i FROM `coa_build_creator` b\n'
               f'LEFT JOIN `coa_build_creator_spell` s ON s.`entry` = b.`entry`\n'
               f'LEFT JOIN `coa_build_creator_enchant` e ON e.`entry` = b.`entry`\n'
               f'LEFT JOIN `coa_build_creator_item_type` i ON i.`entry` = b.`entry`\n'
               f'WHERE b.`owner_account` = 0 AND (b.`author` <> {quote(AUTHOR)} OR b.`id` NOT IN ({ids}));\n')
    out.append('DELETE v FROM `coa_build_creator_vote` v LEFT JOIN `coa_build_creator` b ON b.`entry` = v.`entry` '
               'WHERE b.`entry` IS NULL;')
    out.append('DELETE a FROM `coa_build_creator_active` a LEFT JOIN `coa_build_creator` b ON b.`id` = a.`build_id` '
               'WHERE b.`id` IS NULL;\n')
    for row in rows:
        out.append(f'-- {row["name"]}')
        out.append(f'SET @entry = (SELECT COALESCE((SELECT `entry` FROM `coa_build_creator` WHERE `id` = {quote(row["id"])}), '
                   f'(SELECT GREATEST({FIRST_ENTRY}, COALESCE(MAX(`entry`), 0)) + 1 FROM `coa_build_creator`)));')
        values = ', '.join([
            '@entry', quote(row['id']), "''", "''", "''", str(HERO_CLASS), '0', quote(AUTHOR), quote(row['name']),
            quote(row['subtext']), quote(row['description']), quote(row['icon']), '0', str(PUBLISHED),
            str(PUBLISHED), str(CATEGORY_LEVEL_60_PVE), str(row['roles']), str(row['stat']), '0', str(FEATURED), '0'])
        out.append('INSERT INTO `coa_build_creator` (`entry`, `id`, `leveling_id`, `pve_id`, `pvp_id`, `class`, '
                   '`owner_account`, `author`, `name`, `subtext`, `description`, `icon`, `upvotes`, `created`, '
                   '`updated`, `category`, `roles`, `primary_stat`, `needs_repairs`, `flags`, `difficulty`) VALUES\n'
                   f'({values})\nON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `subtext` = VALUES(`subtext`), '
                   '`description` = VALUES(`description`), `icon` = VALUES(`icon`), `category` = VALUES(`category`), '
                   '`roles` = VALUES(`roles`), `primary_stat` = VALUES(`primary_stat`), `flags` = VALUES(`flags`);')
        out.append('DELETE FROM `coa_build_creator_spell` WHERE `entry` = @entry;')
        out.append('DELETE FROM `coa_build_creator_enchant` WHERE `entry` = @entry;')
        spells = ',\n'.join(
            f'(@entry, {slot}, {spell}, {level}, {int(kind == "core")}, {int(kind == "optimal")}, '
            f'{int(kind == "empowering")}, {int(kind == "synergistic")}, 0, {quote(comment)})'
            for slot, (spell, level, kind, comment) in enumerate(row['spells']))
        out.append('INSERT INTO `coa_build_creator_spell` (`entry`, `slot`, `spell`, `level`, `core`, `optimal`, '
                   f'`empowering`, `synergistic`, `flags`, `comment`) VALUES\n{spells};')
        if row['enchants']:
            enchants = ',\n'.join(f"(@entry, {slot}, {enchant}, 1, 1, 0, '')"
                                  for slot, enchant in enumerate(row['enchants']))
            out.append('INSERT INTO `coa_build_creator_enchant` (`entry`, `slot`, `enchant`, `stacks`, `level`, '
                       f'`flags`, `comment`) VALUES\n{enchants};')
        out.append('')
    out.append('COMMIT;')
    return '\n'.join(out) + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--check', action='store_true', help='fail if the SQL file is out of date')
    args = parser.parse_args()
    builds = json.loads(BUILDS.read_text(encoding='utf-8'))['builds']
    guides = json.loads(GUIDES.read_text(encoding='utf-8'))['guides']
    problems = []
    rows = build_rows(builds, guides, load_ledger(), problems)
    if problems:
        print('\n'.join(problems), file=sys.stderr)
        return 1
    text = render(rows)
    if not text.isascii():
        print('The SQL must be ASCII: patch night sends it to mysql as ASCII. Remove the non-ASCII characters from '
              'the guides.', file=sys.stderr)
        return 1
    if args.check:
        if not OUT.exists() or OUT.read_text(encoding='utf-8') != text:
            print(f'{OUT.relative_to(ROOT)} is out of date: run python3 -I scripts/archetype_builds.py', file=sys.stderr)
            return 1
        print(f'{OUT.relative_to(ROOT)} is up to date ({len(rows)} builds).')
        return 0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text, encoding='utf-8', newline='\n')
    print(f'Wrote {OUT.relative_to(ROOT)} ({len(rows)} builds).')
    return 0


if __name__ == '__main__':
    sys.exit(main())
