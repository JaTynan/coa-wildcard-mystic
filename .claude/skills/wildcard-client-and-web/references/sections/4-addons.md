## 4. Addons
<!-- checked: 2026-12-06 2863fde -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Read `references/addons.md` before editing any addon: what each function patches, the server whisper protocol,
3.3.5 constraints, the freeze fix, the third-party pin rules, and the manual test list.

| Addon | Version | Job |
|---|---|---|
| `WildcardEnchants` | 1.11 | Lets Wildcard characters use Mystic Enchants in the client |
| `WildcardMastery` | 1.0 | Shows Profession Mastery; `/mastery` |
| `WildcardCombatLogFix` | 1.1 | Un-sticks the combat log so damage meters work; `/clf`. Stubs `RegisterAddonMessagePrefix` for ActionBarSaver |
| `WildcardCards` | 1.0 | "Open all packs" button on the Skill Cards window's Card Packs and Cards tab (sends `.openpacks`, patch 30); "Don't ask again" for the reroll confirmation, `/wcreroll` to undo |
| `!WildcardQuietLogin` | 1.1 | Loads first (the `!`); holds addon prints and server notices for 20 s after login (keeps weekly event, bot/player counts, party news, errors; always hides the CoA Bots, AzerothCore, SquidBots Lite and CoA Bots UI banners); `/loginmsgs` shows them, `/loginmsgs off` |
| 11 third-party addons | pinned commits | Downloaded by patch night from their own repositories; their code is never in this repo |

- Versions are declared only in each `.toc` (`## Version:`); no Lua file carries a version, so they cannot disagree.
- **Every player needs WildcardEnchants**: the Ascension client hides the Mystic Enchant tab, fails its own rule
  checks, returns an empty enchant list and keeps no slot record for Wildcard characters. The addon undoes those
  four things; the server (`CoA.MysticEnchants.AllowWildcard = 1`) still checks every request.
- `EnchantData.lua` (6,440 enchants) and `TooltipData.lua` (203 twin pairs) say "Generated" in their headers, but
  **no generator is in this repository**. `TooltipData.lua` must change together with twin links in
  `sql/enchants/`.
- Route to players: merge -> next patch-night run copies `addon/*` to the master client -> site republished after
  the start -> friend's next launcher start -> game restart or `/reload`.
