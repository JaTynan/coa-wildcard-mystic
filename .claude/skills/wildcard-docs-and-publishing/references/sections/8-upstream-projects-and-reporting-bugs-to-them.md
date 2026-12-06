## 8. Upstream projects, and reporting bugs to them
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Project | Repository (as the build uses it) | What it is to us |
|---|---|---|
| AzerothCore | `azerothcore/azerothcore-wotlk` | The open-source server everything descends from |
| Conquest of Azeroth (CoA) core | `Corfirean/azerothcore-wotlk-coa` (README credits `jealous-sound/azerothcore-wotlk-coa`) | The server we patch. Pinned per release |
| CF-Server-Manager and its builds | `Corfirean/coa-server-manager`, `Corfirean/coa-server-build` | Installs and updates the official server; its release list tells our build which commits to use (`scripts/resolve_release.py`) |
| CoA bots, Content Scaling | `Corfirean/mod-coa-playerbots`, `Corfirean/mod-coa-content-scaling` | Modules in the official build |
| SQUID's Playerbots, Dungeon Clear | `Zyth45/mod-playerbots`, `Zyth45/mod-dungeon-clear` | The random bots; we patch them too |
| mod-ollama-chat | `DustinHendrickson/mod-ollama-chat` at `906eb2a` | AI chat for bots; our addition to the build |

We take their code at pinned commits and lay our changes on top at build time. We do not fork them, and nothing of
ours has been sent to them: no upstream report or pull request is recorded anywhere in the repository (searched
2026-11-22).

**The rule that exists** (CHANGES.md, "How changes are made"): "Fixes that are really CoA bugs are worth reporting to
the CoA team; when they fix one, its patch stops fitting, the build says so, and we delete it."

So a report upstream is how a patch of ours gets retired. When to report (**Proposed practice (not yet adopted by
James)**; purpose: reports the upstream team can act on; the written rule above gives no criteria):

- The bug is in **their** code and shows on **their unpatched** server (the official world server, or their code read
  at the pinned commit), not only with our patches on top.
- It is not about Mystic Enchants on Wildcard, or anything else that only exists because of our changes. Those are
  ours.
- You can give exact steps, the release tag and the core commit.

How:

1. Draft it from template H (`references/templates.md`). No client data, no tooltip text, no player names.
2. **James sends it, or says who does, and where.** Which channel each project wants (GitHub issues, a chat server) is
   UNVERIFIED: check the project's README and whether its Issues tab is open before drafting for it. Speaking for the
   project in public is his call. *(Proposed practice (not yet adopted by James); purpose: one voice in public. The
   repository has no rule on who sends.)*
3. Record it: add "(reported upstream: <link>, <date>)" to the patch's `CHANGES.md` row. *(Proposed practice (not yet adopted by James); purpose: the
   row shows which patches are waiting on upstream.)*
4. When a later build stops at "Apply our patches" on that patch because upstream fixed it, delete the patch and its
   `CHANGES.md` row in one PR, and say so in the title. Use sibling `wildcard-patch-authoring` to tell "fixed
   upstream" from "the code only moved".
