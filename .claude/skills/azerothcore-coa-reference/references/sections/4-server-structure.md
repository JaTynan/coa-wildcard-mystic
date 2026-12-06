## 4. Server structure
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


More, including the per-hook table: [references/hooks-config-and-loop.md](../hooks-config-and-loop.md).

**Databases, and what this project writes:**

| Database | Name here | Written by us |
|---|---|---|
| Auth | `acore_auth` | Realm address in `realmlist` (patch night); accounts (sign-up service). No patch touches it |
| World | `acore_world_wildcard` | `sql/enchants/*.sql` at every start. Patched C++ only reads it |
| Characters | `acore_characters_wildcard` | The four `wcme_*` tables above, written by patched C++; `wcme_applied_sql` |

Rows in the characters and auth databases are player data: deleting or rewriting them is a hard stop
(`docs/agents/context/change-risk.md`, item 7).

**Config.** Read with `sConfigMgr->GetOption<T>("Name", default)`; `T` is `bool`, `uint32`, `int32`, `float` or
`std::string` in our patches. All `.conf` files merge into one namespace, so the file a setting sits in does not
matter to the server. Files this project sets values in (relative to `Core\configs`): `worldserver.conf` (146
settings, including most of our own options), `authserver.conf`, and under `modules\`: `coa.conf`, `wildcard.conf`,
`playerbots.conf`, `mod_coa_playerbots.conf`, `mod_dungeon_clear.conf`, `mod_ollama_chat.conf`, `mod_ahbot.conf`,
`mod-coa-challenges.conf`, `mod-coa-prestige.conf`, `dynamicxp.conf`. A `.conf.dist` is the shipped template;
the server reads only the `.conf`. Never edit a `.conf` on the server: `server-settings/server-settings.txt` is
re-applied at every start.

One `GetOption` call is a string lookup, an environment-variable check and a text-to-value conversion. Fine at
start-up or per event; costly inside a per-tick hook.

**Hooks our patches use** (45 distinct core hooks across 30 patch files on 2026-11-22; list with
`repo_facts.py --core <core clone> hooks`, which also prints two names that are not hooks and says so):

| Frequency | Hooks |
|---|---|
| Every tick, per player and bot | `OnPlayerUpdate` (16 patch files plus the enchant scripts) |
| Every hit, tick or heal, creatures included | `ModifyMeleeDamage`, `ModifySpellDamageTaken`, `ModifyPeriodicDamageAurasTick`, `ModifyHealReceived`, `OnDamage`, `OnBeforeHealAbsorb`, `OnAfterAuraEffectCalculateAmount` |
| Every aura change or spell cast by anything | `OnAuraApply`, `OnAuraRemove`, `OnSpellCast`, `OnSpellPrepare`, `OnSpellCheckCast`, `OnSpellHitResult`, `OnSpellCritChance`, `OnSpellSuccessfulDispel`, `OnSpellModFamilyMask`, `OnUnitSetShapeshiftForm` |
| Every client packet | `CanPacketReceive` |
| Per player action | `OnPlayerSpellCast`, `OnPlayerCreatureKill`, `OnPlayerPVPKill`, `OnPlayerRewardKillRewarder`, `OnPlayerGiveXP`, `OnPlayerGiveReputation`, `OnAfterLootTemplateProcess`, `OnPlayerLootItem`, `OnPlayerStoreNewItem`, `OnPlayerCreateItem`, `OnPlayerGroupRollRewardItem`, `OnPlayerQuestRewardItem`, `OnPlayerBeforeSendLoot`, `OnPlayerUpdateGatheringSkill`, `OnPlayerUpdateCraftingSkill`, `OnPlayerCanAreaExploreAndOutdoor`, `OnPlayerCanUseChat`, `OnPlayerLearnSpell`, `OnPlayerGossipSelect`, `OnPlayerAfterUpdateMaxPower`, `OnUse` |
| Per login or game | `OnPlayerLogin`, `OnPlayerLogout` (bots log in and out too), `OnBattlegroundEndReward`, `OnPlayerCoAPrestigeSaved` |
| Once | `OnStartup` |

A script lists the hooks it wants in its constructor (`PlayerScript("name", {PLAYERHOOK_ON_UPDATE})`). An override
that is not listed is never called; an empty list means all.
