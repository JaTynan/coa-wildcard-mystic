"""An enchant shows its twin's tooltip (addon/WildcardEnchants/TooltipData.lua) only while sql/enchants links it."""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
PAIR = re.compile(r'\[(\d+)\] = (\d+)')
STATEMENT = re.compile(r"(DELETE FROM|INSERT INTO) `spell_linked_spell`.*?;\n", re.S)


def links():
    """Every pair that was ever linked, with the last file that touched it, and the pairs still linked."""
    ever, live = {}, set()
    for path in sorted((ROOT / 'sql' / 'enchants').glob('*.sql')):
        for statement in STATEMENT.finditer(re.sub(r'--.*', '', path.read_text(encoding='utf-8'))):
            text = statement.group(0)
            if statement.group(1) == 'INSERT INTO':
                for trigger, effect in re.findall(r'\((\d+),\s*(\d+),\s*2,', text):
                    pair = int(trigger), int(effect)
                    ever[pair] = path.name
                    live.add(pair)
                continue
            numbers = {int(number) for number in re.findall(r'\d+', text)}
            for pair in [pair for pair in live if pair[0] in numbers]:
                ever[pair] = path.name
                live.discard(pair)
    return ever, live


class TooltipTwins(unittest.TestCase):
    def test_no_twin_text_without_its_link(self):
        ever, live = links()
        addon = (ROOT / 'addon' / 'WildcardEnchants' / 'TooltipData.lua').read_text(encoding='utf-8')
        pairs = {(int(enchant), int(twin)) for enchant, twin in PAIR.findall(addon)}
        self.assertTrue(pairs)
        self.assertEqual({pair: ever[pair] for pair in pairs if pair in ever and pair not in live}, {})


if __name__ == '__main__':
    unittest.main()
