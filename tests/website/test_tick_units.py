"""The website reads the seconds between two ticks as the game does: in ms inside a sum or a division ("$d*1000/$t1",
"$/1000;t1"), in seconds on its own ("every $t1 sec"). Run: python3 tests/website/test_tick_units.py"""
import sys
from pathlib import Path
from types import SimpleNamespace

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "launcher" / "tooltips"))
import wildcard_tooltips as tips  # noqa: E402

for ms, seconds in ((3000, "3"), (500, "0.5")):
    spell = SimpleNamespace(row={tips.C_AMPLITUDE: ms})
    assert tips.token_value(spell, "t", 1).number() == ms
    assert tips.token_text(spell, "t", 1) == seconds, tips.token_text(spell, "t", 1)
print("ok")
