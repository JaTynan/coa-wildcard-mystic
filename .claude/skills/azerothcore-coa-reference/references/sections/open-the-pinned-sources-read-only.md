## Open the pinned sources (read-only)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


The upstream code is not in this repository. To check a claim, open the exact commits the build uses. Clone
outside the repository, never build or run anything from the clone.

```bash
cd /path/to/coa-wildcard-mystic
# A full patched tree instead: preflight.py latest --keep --workspace DIR (wildcard-patch-authoring)
python3 -I scripts/resolve_release.py latest          # prints tag=, core_sha=, squid_sha=, bots_sha=, ...

mkdir -p ~/upstream && cd ~/upstream
git clone --filter=blob:none --no-checkout https://github.com/Corfirean/azerothcore-wotlk-coa core-ref
git -C core-ref checkout <core_sha>                    # c3f2fd4b2395cd3cc2cc8287117059e054877d7c on 2026-11-22
git clone --filter=blob:none --no-checkout https://github.com/Zyth45/mod-playerbots squid-ref
git -C squid-ref checkout <squid_sha>                  # 4ef5ed9ebe75a330de7df19639a042391e037e15 on 2026-11-22
```

The server PC runs the release the manager installed, which can be older than `latest`. For "what is live" use
the release tag in the world server's first log line (README.md, "Building").

Upstream ships its own engineering notes worth reading before guessing: `core:AGENTS.md`,
`core:.agents/docs/systems/*.md` (spell parity, spell twins, talents, character creation), `core:docs/coa/*.md`
(Manastorm, level scaling, per-class notes).
