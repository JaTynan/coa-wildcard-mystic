"""The effects whose growth the client patch takes off the row (racials.SPELLED_OUT_GROWTH) must keep it in the website's
simulator (sim_data.SPELLED_OUT), and the other way round. Run: python3 tests/client-patch/test_spelled_out_growth.py"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "client-patch"), str(ROOT / "launcher" / "tooltips")]
import racials  # noqa: E402
import sim_data  # noqa: E402

# Their base number already holds the level part, or a script adds it: nothing for the simulator to add.
NO_GROWTH = {(271490, 0), (272034, 0), (830445, 0), (984674, 0), (984698, 0), (955107, 1)}

client = {(spell, effect) for effect, spells in racials.SPELLED_OUT_GROWTH.items() for spell in spells}
simulator = {(spell, effect) for effect, spells in sim_data.SPELLED_OUT.items() for spell in spells}
assert client - NO_GROWTH == simulator, sorted((client - NO_GROWTH) ^ simulator)
print("ok")
