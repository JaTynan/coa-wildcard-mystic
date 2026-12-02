# Audit: the 25 core abilities used by the most example builds

29 Nov 2026, `ability-auditor`, against the release the server runs (server-0.261119.114, core c3f2fd4b2395).
Read from data and code. Nothing here has been tested in game, so nothing is "verified".

| Verdict | Count | Abilities |
|---|---|---|
| complete (untested) | 21 | Thunder Clap, Lightning Bolt, Chain Lightning, Divine Storm, Mana-forged Barrier, Shadow Bolt, Greater Heal, Frostbolt, Holy Fire, Arcane Shot, Wrath, Corruption, Incinerate, Eviscerate, Mangle, Shield Slam, Circle of Healing, Wild Growth, Prayer of Healing, Holy Light, Holy Shock |
| partial | 3 | Ghostly Strike, Invocation, Flash Heal |
| cannot tell | 1 | Flamestrike |

## Partial

- **Invocation (986067):** the damage pulses, pushback protection and stun immunity are there. The damage
  reduction and the mana restore its description promises have no code or data behind them. It also needs the
  Mana-forged Barrier form, but can be rolled without it. Fix needs new code.
- **Flash Heal (2061):** the server's healing coefficient differs from what the description states, and the
  attack-power part is missing. A fix replaces a row the core ships, which no current recipe does safely.
- **Ghostly Strike (14278):** the dagger bonus in the core is a little higher than the description (about +50%
  against about +44%), and a two-handed mode mentioned by its helper spell is not implemented.

## Cannot tell

- **Flamestrike (2120):** the base spell carries a hook that grants a speed area, a heal over time and an absorb.
  Those belong to the Fire Walk With Me enchants, and nothing in the data limits the hook to characters who have
  them. In-game test: a character with none of those enchants casts Flamestrike beside an ally; if the ally
  gains any of auras 283021, 271203 or 271193, every Flamestrike gives them for free.

## Points for James

- **Mana-forged Barrier** does more than its description says (our patch 60 added an absorb, penalties and a
  second spell). Under the conflict rule the tooltip wins, so this is recorded as a deliberate difference to
  confirm.
- **Shield Slam** can be rolled without Defensive Stance, which it needs.
- **Extra CoA-only ranks** of Chain Lightning, Holy Shock, Wild Growth, Prayer of Healing, Circle of Healing and
  Incinerate have no scaling row of their own and use the first rank's. Probably off at high rank; a balance
  question.

## Not checked

The live database (the repository's SQL and the core's were read instead), the client's own copy of the spells,
and how the numbers come out in a fight. Abilities and talents have no status records to compare against: the
trackers cover enchants only.

## Not reached

159 other core entries in the example builds (11 used by two builds, 148 by one).
