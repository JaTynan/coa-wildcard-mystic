#!/usr/bin/env python3
"""Look up the exact source commits of one CF-Server-Manager server release.

Usage: resolve_release.py <release tag | running | latest>

  running   the release named in server-release.txt: the one the game server runs (the default for builds and the
            pre-flight)
  latest    the newest release CoA has published, whether or not the server runs it

The build repository (changelog/history.json) and the manager (src/data/server-history.json) list every
server release, with the exact commit of each part. Building from those commits gives
the same program the manager installed, plus our patch.

Writes the commits to $GITHUB_OUTPUT (when set) and prints them.
"""
import json
import os
import sys
from pathlib import Path
import urllib.request

# The build repository's list is updated first; the manager's copy can lag a release behind.
HISTORIES = ("https://raw.githubusercontent.com/Corfirean/coa-server-build/main/changelog/history.json",
             "https://raw.githubusercontent.com/Corfirean/coa-server-manager/master/src/data/server-history.json")
NEEDED = {
    "core": "Corfirean/azerothcore-wotlk-coa",
    "bots": "Corfirean/mod-coa-playerbots",
    "scaling": "Corfirean/mod-coa-content-scaling",
    "squid": "Zyth45/mod-playerbots",
}


def running_release():
    """The release in server-release.txt: its first line that is not blank or a # comment."""
    path = Path(__file__).resolve().parent.parent / "server-release.txt"
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except OSError as error:
        sys.exit(f"Could not read {path}: {error}")
    for line in lines:
        line = line.strip()
        if line and not line.startswith("#"):
            return line
    sys.exit(f"{path} names no release.")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    wanted = sys.argv[1].strip()
    if wanted in ("", "running"):
        wanted = running_release()
        print(f"The server runs {wanted} (server-release.txt).")
    by_tag = {}
    for url in HISTORIES:
        try:
            with urllib.request.urlopen(url, timeout=60) as response:
                history = json.load(response)
        except (OSError, ValueError) as error:
            print(f"Could not read {url}: {error}")
            continue
        for r in history.get("releases", []):
            if r.get("tag", "").startswith("server-") and "components" in r:
                by_tag.setdefault(r["tag"], r)
    releases = sorted(by_tag.values(), key=lambda r: (r.get("date", ""), r["tag"]))
    if not releases:
        sys.exit("No release list could be read.")
    if wanted in ("", "latest"):
        release = releases[-1]
    else:
        matches = [r for r in releases if r["tag"] == wanted]
        if not matches:
            known = ", ".join(r["tag"] for r in releases[-5:])
            sys.exit(f"Release {wanted} is not in the manager's list. Recent ones: {known}")
        release = matches[0]

    outputs = {"tag": release["tag"]}
    for name, repository in NEEDED.items():
        part = release["components"].get(name)
        if not part or not part.get("sha"):
            sys.exit(f"Release {release['tag']} lists no {name} commit.")
        if part.get("repository") != repository:
            sys.exit(f"Release {release['tag']}: {name} comes from {part.get('repository')}, "
                     f"expected {repository}. The build recipe needs checking.")
        outputs[f"{name}_sha"] = part["sha"]
    outputs["squid_tag"] = release["components"]["squid"].get("ref", "")

    # Since server-0.261119.114 the official build also patches SQUID (its own auction house bot off, because the
    # core's mod-ah-bot-plus owns .ahbot: two sets of .ahbot commands stop the world at start-up) and adds
    # mod-dungeon-clear with a patch of its own. The patches live in the build repository at the listed commit.
    # Older releases list neither, and the outputs stay empty.
    components = release["components"]
    for name, key, repository in (("squid", "squid", None), ("dungeon-clear", "dungeon", "Zyth45/mod-dungeon-clear")):
        part = components.get(name) or {}
        if name != "squid" and part:
            if part.get("repository") != repository or not part.get("sha"):
                sys.exit(f"Release {release['tag']}: {name} comes from {part.get('repository')}, "
                         f"expected {repository}. The build recipe needs checking.")
            outputs[f"{key}_sha"] = part["sha"]
        if part.get("patch"):
            if not part.get("patchSha256"):
                sys.exit(f"Release {release['tag']}: the {name} patch has no checksum.")
            outputs[f"{key}_patch"] = part["patch"]
            outputs[f"{key}_patch_sha256"] = part["patchSha256"]
    if any(key.endswith("_patch") for key in outputs):
        build = components.get("build") or {}
        if build.get("repository") != "Corfirean/coa-server-build" or not build.get("sha"):
            sys.exit(f"Release {release['tag']} lists module patches but no build repository commit.")
        outputs["build_sha"] = build["sha"]

    for key, value in outputs.items():
        print(f"{key}={value}")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as handle:
            for key, value in outputs.items():
                handle.write(f"{key}={value}\n")


if __name__ == "__main__":
    main()
