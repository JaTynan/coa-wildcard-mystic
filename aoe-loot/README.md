# Area loot (mod-aoe-loot)

Builds from 17 Dec 2026 include [mod-aoe-loot](https://github.com/azerothcore/mod-aoe-loot) at commit `957f9a1`.
Opening one corpse's loot window also shows the loot of every other corpse you or your party tagged within range (55
yards by default), gold included; the window holds 16 item rows, so items past that stay on their corpses. Skinning
loot and corpses with an open need/greed roll are left alone. `patches/D4-mod-aoe-loot-fit.ps1` fits it to CoA's loot
rules (no area loot from corpses someone else tagged, the core's dead/cast checks, none for Minimalist challengers
or bots).
Players can turn it off for themselves with `.aoeloot off` (until the next restart).

This folder holds that commit's config template. Patch night copies it to `configs\modules` and creates
`mod_aoe_loot.conf` from it if there is none; the server reads the module's settings on every loot window, so without
the file it logs a missing-setting error each time. This server's values are in `server-settings/server-settings.txt`.
The module's chat lines (`module_string` rows) are in `sql/enchants/`, applied at every start.

The module is AGPL-3.0 (see LICENSE), by the AzerothCore community; the template is an unchanged copy.
