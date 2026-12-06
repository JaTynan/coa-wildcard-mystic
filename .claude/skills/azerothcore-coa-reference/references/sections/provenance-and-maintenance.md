## Provenance and maintenance
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Checked on 2026-11-22 against this repository at `fcfee51` and the pinned sources of release
`server-0.261119.114`: core `c3f2fd4b2395cd3cc2cc8287117059e054877d7c`, SQUID
`4ef5ed9ebe75a330de7df19639a042391e037e15`, CoA bots `178a7fde`, Content Scaling `3c2febf6`, Dungeon Clear
`6efb59ea`. Upstream was read, never built or run. Nothing here was re-verified on the live server on 2026-11-22;
statements about the server PC come from the scripts and comments in this repository.

Marked UNVERIFIED above: `.reload spell_proc` / `.reload spell_linked_spell` and the `.manastorm` commands in use
on this server (they exist in the pinned sources); the full client MPQ list; whether `CoA.RealmType` should be
`league` (references/coa-modules-bots-client.md).

Re-run after every core update, and before trusting a number in this skill:

```bash
# This repository's facts: tables, hooks, config files, bot guards, option counts
python3 -I .claude/skills/azerothcore-coa-reference/scripts/repo_facts.py --core ~/upstream/core-ref
# Are the pins still the ones this skill was checked against?
python3 -I scripts/resolve_release.py latest | grep -E "^(tag|core_sha|squid_sha)="
```

In the pinned core checkout (`~/upstream/core-ref`):

```bash
grep -n "CLASS_HERO\|define MAX_CLASSES" src/server/shared/SharedDefines.h                       # class 10, 33
grep -n '"spell_dbc"\|SpellAffect.dbc' src/server/game/DataStores/DBCStores.cpp                  # DBC layers
grep -n "Generate default proc entry\|Skip if no proc flags" src/server/game/Spells/SpellMgr.cpp # proc defaults
grep -n "PROC_ATTR_TRIGGERED_CAN_PROC" src/server/game/Spells/SpellMgr.h                         # AttributesMask 2
grep -n "SPELL_LINK_AURA" src/server/game/Spells/SpellMgr.h                                      # link type 2
grep -n "if (!mod->mask)" src/server/game/Spells/SpellInfo.cpp                                   # SpellAffect lookup
grep -n "FROM coa_mystic_enchant" src/server/coa/AscensionMysticEnchantProcs.cpp                 # CoA tables
grep -n "HERO_CLASS\|WILDCARD_MODE" src/server/coa/AscensionMysticEnchantRules.h                 # 10, 0x40
grep -n "bool IsBot()" -A3 src/server/game/Server/WorldSession.h                                 # bot guard
grep -n "sMapMgr->Update\|ProcessCliCommands" src/server/game/World/World.cpp                    # tick order
grep -n '"spell_proc"\|"spell_linked_spell"\|"config"' src/server/scripts/Commands/cs_reload.cpp # reloads
grep -n '{ "aura"\|{ "unaura"\|{ "additem"' src/server/scripts/Commands/cs_misc.cpp              # GM commands
```

In the pinned SQUID checkout (`~/upstream/squid-ref`):

```bash
grep -n "^bool IsRealPlayer" -A5 src/Bot/PlayerbotAI.cpp
grep -n "define GET_PLAYERBOT_AI" src/Script/Playerbots.h
grep -n "^AiPlayerbot.BotActiveAlone \|^AiPlayerbot.botActiveAloneSmartScale" conf/playerbots.conf.dist
```

If a grep returns nothing, the upstream code moved: re-read that area and correct this skill before relying on
it. Counts that will drift (273 settings lines: 270 settings plus the `realm` and two `realmlist` lines, 45 hooks, 16 tables, 214 enchant scripts, 234 `spell_dbc` fields, 750
bots) are dated in the text; `repo_facts.py` regenerates the repository ones.
