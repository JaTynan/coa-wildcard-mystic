"""Starts the core's batch.py with the test files named in a list: thousands of them do not fit on a command line.

  python run_list.py <batch.py> <list.txt> [<list.txt> ...] -- <batch.py's other options>
"""
import runpy
import sys
from pathlib import Path

split = sys.argv.index("--")
script = Path(sys.argv[1]).resolve()
files = [line for name in sys.argv[2:split] for line in Path(name).read_text("utf-8-sig").splitlines() if line.strip()]
sys.path.insert(0, str(script.parent))  # the server's embedded Python leaves the script's own folder out
sys.argv = [str(script), *sys.argv[split + 1:], "--scenario", *files]
runpy.run_path(str(script), run_name="__main__")
