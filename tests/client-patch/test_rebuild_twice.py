"""The nightly client patch rebuild starts from its own last result, so a second rebuild must change nothing.

racials_off_gcd.py is run on a made-up client of a few spells, with a small spell_texts.py in place of the real one (the
real edits need the client's own words, which are never in this repository).

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

BUILDERS = Path(__file__).resolve().parents[2] / "client-patch"
sys.path.insert(0, str(BUILDERS))
from dbc import OriginalTexts, write_dbc  # noqa: E402
from mpqwrite import write_mpq  # noqa: E402
from rebuild_client_patch import area52_spells  # noqa: E402

FIELDS, DESCRIPTION = 234, 170
REPLACED, EXTENDED, PLAIN, ADDED, REVERTED = 9001, 9002, 9003, 9004, 9005
TEXTS = f"""
def once(text):
    assert text.count('four hits') == 1, 'the client text no longer has it once'
    return text.replace('four hits', 'eight hits')


TEXTS = {{{REPLACED}: {{170: once}}, {EXTENDED}: {{170: lambda text: text + ' Our line.'}}}}
"""


def spell_dbc(path, texts):
    rows = [(spell,) + (0,) * (FIELDS - 1) for spell in sorted(texts)]
    write_dbc(path, rows, FIELDS, lambda rec, col: texts[rec[0]] if col == DESCRIPTION else "")


class RebuildTwice(unittest.TestCase):
    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.folder)
        self.builders = self.folder / "client-patch"
        shutil.copytree(BUILDERS, self.builders, ignore=shutil.ignore_patterns("__pycache__"))
        (self.builders / "spell_texts.py").write_text(TEXTS, "utf-8")
        client = {REPLACED: "Deals four hits.", EXTENDED: "Spreads.", PLAIN: "Plain.", REVERTED: "The client's words."}
        spell_dbc(self.folder / "client.dbc", client)
        spell_dbc(self.folder / "area52.dbc", {ADDED: "An added enchant.", PLAIN: "Another realm's words."})
        # The patch in use: the client's spells, the added one, and a text we have since stopped editing.
        spell_dbc(self.folder / "patch.dbc", {**client, ADDED: "An added enchant.", REVERTED: "Our old edit."})
        write_dbc(self.folder / "SpellIcon.dbc", [(1, 0)], 2, lambda rec, col: "icon", string_cols={1})

    def rebuild(self, *originals):
        """Rebuilds from patch.dbc and puts the result in its place, as patch night does."""
        command = [sys.executable, str(self.builders / "racials_off_gcd.py"), "patch.dbc", "SpellIcon.dbc", "out.MPQ"]
        if originals:
            command += ["--original-texts", *originals]
        run = subprocess.run(command, cwd=self.folder, capture_output=True, text=True)
        if run.returncode == 0:
            shutil.move(self.folder / "Spell.dbc", self.folder / "patch.dbc")
        return run

    def test_three_rebuilds_give_the_same_spells(self):
        results = []
        for _ in range(3):
            run = self.rebuild("client.dbc", "area52.dbc")
            self.assertEqual(run.returncode, 0, run.stderr)
            results.append((self.folder / "patch.dbc").read_bytes())
        self.assertEqual(results[0], results[1])
        self.assertEqual(results[1], results[2])
        built = OriginalTexts([self.folder / "patch.dbc"])
        self.assertEqual({spell: built.string(spell, DESCRIPTION) for spell in (REPLACED, EXTENDED, PLAIN, ADDED, REVERTED)},
                         {REPLACED: "Deals eight hits.", EXTENDED: "Spreads. Our line.", PLAIN: "Plain.",
                          ADDED: "An added enchant.", REVERTED: "The client's words."})

    def test_it_refuses_to_run_without_the_clients_words(self):
        self.assertIn("--original-texts", self.rebuild().stderr)

    def test_a_reworded_spell_loses_only_its_own_edit(self):
        spell_dbc(self.folder / "client.dbc", {REPLACED: "Deals six hits.", EXTENDED: "Spreads.", PLAIN: "Plain."})
        for _ in range(2):
            run = self.rebuild("client.dbc", "area52.dbc")
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertIn(f"1 text edit(s) skipped, the client words no longer fit: {REPLACED}", run.stdout)
        built = OriginalTexts([self.folder / "patch.dbc"])
        self.assertEqual(built.string(REPLACED, DESCRIPTION), "Deals six hits.")
        self.assertEqual(built.string(EXTENDED, DESCRIPTION), "Spreads. Our line.")

    def test_too_many_misfits_keep_the_patch_in_use(self):
        many = range(9100, 9111)
        (self.builders / "spell_texts.py").write_text(TEXTS + f"\nTEXTS.update({{spell: {{170: once}} for spell in {many!r}}})\n", "utf-8")
        words = {REPLACED: "Deals four hits.", EXTENDED: "Spreads.", **{spell: "Reworded." for spell in many}}
        spell_dbc(self.folder / "client.dbc", words)
        spell_dbc(self.folder / "patch.dbc", words)
        run = self.rebuild("client.dbc")
        self.assertNotEqual(run.returncode, 0)
        self.assertIn("11 text edits no longer fit", run.stderr)
        self.assertFalse((self.folder / "out.MPQ").exists())

    def test_the_area_52_spells_are_found_in_their_own_folder(self):
        self.assertIsNone(area52_spells(self.folder))
        folder = self.folder / "Data" / "area-52"
        folder.mkdir(parents=True)
        write_mpq(str(folder / "patch-D.MPQ"), [("DBFilesClient\\Spell.dbc", (self.folder / "area52.dbc").read_bytes())])
        self.assertEqual(area52_spells(self.folder), (self.folder / "area52.dbc").read_bytes())


if __name__ == "__main__":
    unittest.main()
