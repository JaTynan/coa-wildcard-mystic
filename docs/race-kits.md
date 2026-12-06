# Race kits: signature passives

James's design, settled 13 November 2026. Every race keeps its stock Wrath racials as they are, and gains one
**signature passive**: one noticeable effect that defines how the race plays. Optional and per realm
([roadmap.md](roadmap.md), item 6).

This replaces the first design (1 November), which reworked every race's actives and added trade-skill passives.
That one is dropped: on this server, Mystic Enchants already give effects like +100% critical damage or triple
ability damage for little investment, so signature passives of this size sit fine alongside them, and a full
rework isn't needed. On a plain Wrath server these numbers would be too high.

Each race owns a niche, so no two signatures overlap: Tauren movement, Trolls enduring on health and Gnomes on resources, Blood Elves trading
resources for damage, Orcs greedy rushes (solo), Undead death, Humans hybrid builds, Dwarves exploring and gathering, Night Elves
stealth, Draenei patient group fights.

Build notes: *hook* = a small piece of C++. Tooltips come from the client patch: each buff and each "Racial Passive"
spellbook entry is our own spell (`client-patch/custom_spells.py`).

## Signature passives

| Race | Signature passive | What it does | Notes |
| --- | --- | --- | --- |
| Human | Spellsword | The experimenter's race: it lifts the weak half of a physical and spell hybrid, so builds that weren't viable become viable. Your weaker side is raised 30% of the way towards your stronger side for **power** (attack power and spell power), **critical strike chance** (melee and spell) and **hit chance** (melee and spell). Each is skipped where you already have a conversion for it (Sheath of Light, Mental Quickness and the like), so designed hybrids gain little and pure builds nothing. It changes which builds you choose, not how you play them. | hook |
| Dwarf | Prospector's Spirit | Each kind of gathering gives its own buff, stacking up to 3 times and lasting 8 hours (refreshed by gathering more, kept through death). **Mining** a vein: +2% Stamina per stack. **Herbalism**: +2% Intellect and Spirit. **Skinning**: +2% Strength and Agility. **Treasure** (opening a chest; Find Treasure shows them): +2% damage and healing. **Fishing** a catch: +3% movement and swim speed, and at 3 stacks water breathing. Discovering a new area also counts as a Treasure find, and gives 50% more exploration XP. Natural explorers: mixing gathering, chests, fishing and discovering between dungeons gives everything; repeating one only gives its 3 stacks. | hooks (gathering, loot and fishing) |
| Night Elf | Elune's Veil (was Ambush) | Stealth (Shadowmeld or a class stealth) builds **Elune's Veil**, a stack every 1.2 sec up to 20 (24 sec). Each ability that deals damage or heals spends up to 5: 5% more per stack spent (+25% for 5), so a full Elune's Veil powers the next 4 abilities. Their threat is halved: passed to your pet or a group member the enemy is attacking (a short Misdirection), cut otherwise, full against an enemy attacking you; heals get the cut. Casting Shadowmeld gives 10 stacks at once and its cooldown is 1 min. Standing still out of combat for 15 sec slips you into Shadowmeld by itself, without its cooldown, building from none (players only; not while carrying a flag, nor in arenas). Unused stacks fade 15 sec after stealth ends. "Prepped to ambush, then run out or disengage" (James, 30 November). | hook |
| Gnome | Overclock | The endurance king for resources: gnomes learn their enemy and plan their next move. +5% maximum mana, energy, rage and runic power (always on, no buff shown). In combat it boosts and cools down like a CPU: every 5 sec another step, up to 10, then 10 sec at 10 steps before it cools down to nothing and climbs again, one cycle a minute. Each step makes abilities cost 1% less (whatever resource they use) and runes recharge 1% faster, and tops up 1% of every resource (10% a minute). Out of combat the steps hold where they are, so the next pull starts where the last fight left off: plan pulls around the cycle. Escape Artist also gives +60% movement speed for 3 sec. | hook (reworks the stock Expansive Mind, which gives intellect); Escape Artist gains a speed effect |
| Draenei | Radiant Presence | Patient, steady, best in a group. In combat, gain a stack of Light every 6 sec, up to 5 (30 sec to fill). Each stack gives you and every ally within 30 yards (pets and guardians included) +1% damage and healing and 1% less damage taken (up to 5%). Stacks fade 10 sec after combat. Your auras and totems reach 50% further. Doesn't stack with a second Draenei. **Gift of the Naaru** fills your Light to 5 at once. | hook |
| Orc | Bloodrush | Relentless but reckless, best alone. For each enemy in combat with you, +2% damage, up to 5 enemies (+10%), gone out of combat. Each killing blow adds a stack of **Rush**, up to 5, each lasting its own 15 sec in or out of combat (at 5, a kill renews the oldest; since 2 Dec, before that each kill restarted all 15 sec): per stack +10% movement speed on foot (on top of Sprint) and +2% haste, but 1% more damage taken. Clear a pack and run to the next at +50% speed; keeping 5 needs a kill every 3 sec, and the stacks drop one by one when the killing slows. **Blood Fury** adds a stack of Rush too. | hook |
| Undead | Grave Defiance | Below 35% health you deal and heal more, rising evenly to +30% at 1% health (about +13% at 20%, +22% at 10%). It lasts up to 15 sec at a time; when it ends (time up, or healed above 35%) it can't start again for 1 min (a debuff that can't be clicked off), so bouncing across the line (Drain Life, Life Tap) gains nothing: at most 15 sec in every 75. When you die, you rise as a ghoul for 10 sec and keep fighting, dealing and healing 30% less (the low-health bonus doesn't apply to the ghoul); a killing blow by the ghoul brings you back with health equal to your **Grave Feast** stacks, in percent. Each tick of **Cannibalize** adds two stacks (10 for a full channel, one corpse eaten; fewer if interrupted), up to 100. Rising needs at least 10 and uses them all: eat one corpse and come back at 10% health, ten and come back at full. **Cannibalize** is quicker: a 2.5 sec channel restoring 4% of health and 2% of mana, rage, energy and runic power every half second, and finishing it leaves you **Gorged** (20% of maximum health over 10 sec that moving and fighting don't break): something to do between pulls. Living dangerously: the opposite of Trolls, who want to heal back up. | hooks; the ghoul wears Raise Ally's ghoul model (you keep your own spells) |
| Tauren | Plainsrunning | While you keep moving on foot, speed builds to a cap over 60 sec of running. The cap is your level + 40% (41% at level 1, 100% at level 60). When you stop it holds for 3 sec, then drains, full to nothing over 10 sec. Adds on top of other speed effects (at full, Sprint's +70% and Plainsrunning's +100% make +170%). Not while mounted; paused while carrying a battleground flag. Group members within 10 yards run with you at the same bonus (**Running with the Herd**, on foot): bring the party along. Tauren build faster together: each other Tauren running in your group within 10 yards adds the normal rate again, up to 4 (two reach full speed in 30 sec, five in 12). **War Stomp** adds 30% more for 5 sec, past your cap, and can be cast on the move (80% slower while it casts, so it doesn't stop the run): a running start or a boost mid run. **Juggernaut**, the unstoppable race once moving (Tauren only, shown as buffs): a third of the way to full, **Momentum** (stuns, fears and roots 15% shorter); two thirds, **Unstoppable** (25% shorter, 5% less damage taken, immune to slows); full speed, **Juggernaut** (40% shorter, 10% less damage taken, immune to slows and roots) and **Impact**: the next attack or spell that deals damage deals 30% more and knocks the target back (never a boss), and spends 10 sec of the run: you drop back to Unstoppable and run back up to full for the next. Each new tier plays the full-speed shout disc and drum. | hook |
| Troll | Voodoo Regeneration | The endurance king for health. Out of combat, health regenerates 50% faster. In combat, regenerate 0.3% of maximum health per second (a full bar about every 5.5 min), halved while the burst below is on cooldown. Below 35% health, regenerate 28% of maximum health over 5 sec, once every 2 min. Both take percentage healing reductions and increases (Mortal Strike halves them), but no bonus healing or spell power. Replaces the stock Regeneration passive. **Berserking** scales with missing health: 10% haste at full health, 1% more for every 3% missing, up to 30% at 40% health or lower (set when cast; 20% at 70%, as before). | hook |
| Blood Elf | Arcane Hunger | Each ability or spell you use adds a stack, up to 10. Per stack, abilities deal or heal 1.5% more, you take 0.5% less damage, and abilities cost 2% more (at 10: +15% damage and healing, 5% less damage taken, +20% cost). Stop using abilities for 5 sec (when mana would start regenerating) and the stacks fall off. **Arcane Torrent** eats every stack: besides its silence, it restores 2% of every resource you have (mana, energy, rage, runic power) per stack eaten (20% at 10), and its cooldown drops to 1 min. It then leaves you **Satiated** for 15 sec: no new stacks until it wears off. Keep hitting harder at a growing cost, or cash the stacks in for resources and fight without them for a while. | hook; Arcane Torrent reworked (cooldown and the refund) |

## Checking your racial: .racial

Any player can type `.racial` to see what their signature racial is doing right now, in numbers the buff icons can't
show (`patches/80-racial-status-command.ps1`, added 20 November at James's request for better information):
Spellsword's spell power, attack power, critical strike and hit added; Bloodrush's enemies and Rush stacks; Ambush ready
or recharging; Voodoo's burst cooldown; Radiant Presence's Light and the next stack; Grave Defiance and the ghoul's wait;
Overclock's step and the time to the next; Arcane Hunger's stacks and what Arcane Torrent would restore; Prospector's
Spirit's five buffs and their time left; Plainsrunning's speed and charge, and Running with the Herd for anyone.

## Already done

- Every active racial is off the global cooldown (Will of the Forsaken, Cannibalize and Gift of the Naaru were not):
  `patches/52-racials.ps1` and the client patch.
- Tauren Plainsrunning: `patches/54-racial-plainsrunning.ps1` (`Racials.Plainsrunning`). Buff icon (Arathi Highlands
  achievement icon) whose stack count is the bonus in percent: our spell 9990001 (`client-patch/custom_spells.py`).
  - Herd added 20 November (James): group members within 10 yards of a running Tauren, on foot and on the same map,
    get the Tauren's current bonus (buff 9990058, Running with the Herd, stacks = percent), the highest Tauren's if
    several, ending 0.6 sec after they leave the range or the Tauren's bonus drains. Not to a flag carrier. It takes
    the higher of a Tauren's own Plainsrunning and the herd's, never both.
  - Tauren together (James, 20 November): each other Tauren running in the group within 10 yards (same map, on foot, not
    carrying a flag) adds the normal build rate again, up to 4 others: 60 sec alone, 30 with two, 20 with three, 15
    with four, 12 with five. Draining is unchanged.
  - War Stomp (James, 20 November): every player copy (20549, 46026, 1120549, 1146026) can be cast while moving (the
    movement interrupt is taken off on the server at start-up and in the client patch), with hidden 9990060 slowing the
    Tauren 80% while it casts. When it goes off, +30% for 5 sec on top of Plainsrunning, past the cap (130% at level
    60 and full), shared with the herd like the rest of the bonus. The buffs' stack limit is 200 for it.
  - Juggernaut (James, 21 November: Tauren felt left behind; the X-Men Juggernaut, unstoppable once moving). The drain
    now holds 3 sec after stopping, then takes 10 sec (was 6 sec), so a charge into a fight keeps its tier for a while
    without outlasting the Orc's speed. Tiers by how full the charge is (so the same at every level), the buffs kept
    in place every update: 9990063 Momentum (a third), 9990064 Unstoppable (two thirds) with hidden 9990066, 9990065
    Juggernaut (full) with hidden 9990067. The shorter stuns, fears and roots are SPELL_AURA_MECHANIC_DURATION_MOD (one
    effect per mechanic); damage taken and the slow and root immunities are in the hidden guards. Impact 9990068 (+30%
    damage done) at full: a UnitScript OnDamage hook takes it off on the first damaging hit and knocks the target back
    (players 6 yd/s, creatures 10; not world or dungeon bosses, not a killing blow) and takes a sixth off the charge
    (10 sec of building alone), so the Tauren drops to Unstoppable and loses that slice of speed: momentum spent on
    the big hit, and running back to full is its cooldown (James, 21 November, instead of a 10 sec timer). Dropping
    below full also loses an unused Impact. Each tier reached on the way up plays the full-speed shout disc and drum
    (kit 4641), replacing the old full-speed-only play. Herd members get the speed only. `.racial` shows the tier,
    Impact and the drain delay.
- Orc Bloodrush: `patches/56-racial-bloodrush.ps1` (`Racials.Bloodrush`). Buffs 9990002 (stacks = enemies) and 9990003
  (Rush: stacks = recent kills), with hidden 9990056 carrying Rush's damage taken.
  - Reworked 20 November (James): first built as +2% damage and haste per enemy and a flat +30% speed for 6 sec per
    kill. Now the haste moved to Rush, which stacks from kills (+10% speed on foot, +2% haste, 2% more damage taken per
    stack, up to 5, 15 sec refreshed by each kill), so chaining packs keeps an Orc moving faster at the cost of taking
    more damage. Rush's speed multiplies with Sprint-type buffs (the core's always-stacking speed), not mounted speed.
  - The damage taken is a separate hidden aura kept at Rush's stacks, because a harmful effect inside Rush would show
    Rush as a debuff; it's put back if something removes it (Divine Shield, say) while Rush lasts.
- Night Elf Elune's Veil (named Ambush until 30 November; the code, patch file and setting keep the old name): `patches/57-racial-ambush.ps1` (`Racials.Ambush`). Buff 9990004 holds up to 20 stacks; its
  damage, healing and threat effects are 0 except for a 2.5 sec window after the player casts an ability that deals
  damage or heals (not a triggered spell). At that cast the server spends up to 5 stacks and sets the effects: 5% per
  stack spent; threat 0 against an enemy attacking you, a 50% threat redirect for the window to a pet or group member
  the enemy is attacking (the core's Misdirection mechanism), or -50% otherwise (and for heals and untargeted area
  abilities, unless enemies are attacking you). A channel's window lasts the whole channel. Abilities that do
  their damage only through dummy or script effects aren't recognised and don't spend stacks; those that trigger a
  damaging or healing spell are (one level). The buff isn't saved at logout and can be cancelled with a right-click
  (a tank who doesn't want it). A new boosted ability keeps an open window open (a bolt may still be flying).
  Auto-attacks and procs inside the window share the boost. Casting Shadowmeld gives 10 stacks even when already
  stealthed; the automatic Shadowmeld is applied as an aura, so it neither starts the cooldown nor gives stacks.
  Shadowmeld's cooldown is 1 min (server spell fix and client patch). No spell_proc row since this rework. Ambush
  Recharging (9990059) is no longer applied.
- Troll Voodoo Regeneration: `patches/58-racial-voodoo-regeneration.ps1` (`Racials.VoodooRegeneration`). Hidden passive
  9990005 (out-of-combat regeneration), burst 9990006 and its cooldown 9990007.
  - Berserking (James, 20 November): stock 20% flat became 10% at full health plus 1% per 3% missing, capped at
    30% at 40% health or lower, the original Berserking's range, set when it's cast (later healing doesn't lower it).
    James first suggested 10% plus 0.5% per 1% missing (35% at half health, up to 60%); capped at 30% instead, as
    trolls sit low on purpose with Voodoo's burst and 60% haste for 10 sec outdid every other racial. It matches the
    old 20% at 70% health, and stacks with nothing new (it still doesn't stack with similar haste effects). The
    client patch rewrites its tooltip (client-patch/racials.py); `.racial` shows what it would give right now.
- Draenei Radiant Presence: `patches/59-racial-radiant-presence.ps1` (`Racials.RadiantPresence`). Buff 9990008 on
  the Draenei and allies in range (stacks = Light); the client patch adds its banner icon (SpellIcon 9990001).
- Undead Grave Defiance: `patches/72-racial-grave-defiance.ps1` (`Racials.GraveDefiance`). Buff 9990027 (stacks =
  bonus in percent), its cooldown 9990028, the ghoul 9990029 (Raise Ally's ghoul model, creature 30230, so one of its
  four looks) and its charges 9990061 (Grave Feast; the old cooldown 9990030, Grave Hunger, is retired). James chose (18 November) that the ghoul is still you, in the ghoul's
  shape with your own spells, not a separate ghoul to control as Raise Ally does. Details settled in the build:
  - Cooldown changed 20 November (James): 5 min to 10 min, shown as a debuff (Grave Hunger, not stripped by Divine
    Shield or Ice Block), and each Cannibalize takes 2 min off, for PvP and hard dungeons and to lean on the stock
    racial. Cannibalizing every time it's ready (2 min cooldown) brings the wait down to about 5 min.
  - Charges replaced the cooldown 21 November (James): rising needs 20 charges of Grave Feast (a buff whose stack
    count is the charges, capped at 20, kept through death and logout) and uses them all. Each tick of Cannibalize's
    healing aura (20578, every 2 sec) adds one, so a full 10 sec channel gives 5 and an interrupted one what it
    reached; with Cannibalize's 2 min cooldown that is four full channels, about 8 min at best. Grave Hunger worn from
    before is taken off.
  - Cannibalize reworked the same day (James: too slow to channel): the channel (20578) lasts 2.5 sec (was 10) and heals
    2% of maximum health every half second (was 7%+ every 2 sec), each tick also restoring 2% of mana, rage, energy and
    runic power (James, 21 November); running it to the end gives Gorged (9990062, 3% a
    second for 10 sec, not broken by moving or fighting). The charges and Gorged come from an aura script on the
    channel (spell_wcme_cannibalize), which also tops a finished channel up to its 5 charges in case the last tick lands
    as it ends. About 40% healed in all (was about 35% over 10 sec, all of it standing still).
  - More of it up front (James, 30 November: "the intention was to front load some recovery and then provide some over
    time"): ticks heal 4% (20% before you move) and Gorged 2% a second (20%). Still 40% in all; resources stay 2% a
    tick so they don't match the Gnome's signature. balance-reviewer: inside the band in every setting.
  - Invest more, get more (James, 6 December: rising was "hard to use at all and feels like a punishment"): each
    Cannibalize tick adds two Grave Feast stacks (10 for a full channel, one corpse), up to 100. Rising needs at least
    10 and keeps the stacks while the ghoul lasts; a killing blow brings you back with that many percent of maximum
    health (one corpse 10%, two 20% as before, ten full), and the ghoul's end uses them all either way. Stacks read
    as percent, not flat health: 10 to 100 health would be nothing at level 60, and two corpses for 20% matches the
    old revive. The same day the low-health bonus's cooldown (9990028) became a 1 min debuff that can't be cancelled
    (was a 45 sec buff; the server already refused a right-click, but joining an arena stripped it, so the bonus could
    start again; as a debuff it survives that, and it now counts down while you are logged off).
  - The rise happens when a hit would kill you, after absorbs (Cheat Death, Ardent Defender and the like save
    first). Nobody gets kill credit until the ghoul really dies; then whoever landed the last killing hit does.
  - The ghoul stays at 1 health: it can't die from damage and can't be healed (so a ghoul at full health can't die by
    surprise). Instant-kill effects (some boss mechanics, falling out of the world) still kill, as they do anything.
  - A killing blow counts on an enemy worth experience or honor (not critters, totems, pets or gray enemies), landed by
    you, not your pet. It brings you back with health equal to your Grave Feast stacks, in percent (20% until 6 December).
  - No rise from falling, lava, drowning or fatigue, from your duel opponent (the duel ends at 1 health as usual), in a
    vehicle, or in Spirit of Redemption. The 5 min cooldown is kept through death and logout.
  - Rising ends the low-health bonus, which starts its cooldown.
  - A battleground flag carrier drops the flag on rising, as at death (an unkillable carrier would be a sure capture).
  - The ghoul's cooldown has no icon of its own in the picks: it reuses the ghoul's icon.
- Human Spellsword: `patches/73-racial-spellsword.ps1` (`Racials.Spellsword`). The raises ride on hidden auras the
  server sets every 2 sec: spell power 9990034, attack power 9990035, spell critical strike and hit rating 9990036, melee
  and ranged critical strike rating 9990037, melee and ranged hit rating 9990038. The buff 9990032 shows it at work, and
  9990033 (the "no effect" icon) when the build converts all three already. Details settled in the build:
  - The sides: spell power is the best school's (damage or healing); attack power, critical strike and hit take the
    better of melee and ranged. Raising the physical side raises melee and ranged each towards the spell side.
  - Our own raises are taken out before reading the two sides, so the bonus never feeds itself.
  - Critical strike and hit are added as rating, worked out from the percent at the player's level, so the bonus is
    exact rather than rounded to whole percents.
  - "Already converts" means an aura that turns one side into the other: for power, spell power from attack power,
    Strength or Agility, attack power from Intellect or Spirit, or one of those stats from the other side's (Sheath of
    Light, Mental Quickness, Mental Dexterity, Careful Aim, Touched by the Light and many Mystic Enchants); for critical
    strike or hit, a melee or ranged rating from Intellect or Spirit, or a spell rating from Strength or Agility
    (Mental Dexterity, Zealotry, Molten Armor). Stamina doesn't count. Effects that raise both sides at once (all
    critical strike, all hit) aren't conversions.
  - Spell power multipliers (such as the ones that double spell power) and attack power percentages apply to the raise
    as to any other bonus.
- Gnome Overclock: `patches/74-racial-overclock.ps1` (`Racials.Overclock`), replacing the stock Expansive Mind (20591
  and CoA's copy 1120591; it comes back when the setting is off). Buff 9990040 (bigger pools; hidden 9990041 for runic
  power), the steps 9990042 (stack count = steps; hidden 9990043 carries the frost runes) and the Escape Artist speed
  9990044. Details settled in the build:
  - The discount is a percent off every ability's cost, whatever resource it uses (rune costs aren't a percent, so
    runes get the faster recharge instead). The recharge is per rune type, so death runes follow their base rune.
  - The top-up goes to every resource the character has a pool for (mana, rage, energy, runic power), with combat
    text, and causes threat as any self-energize does.
  - Reworked 20 November (James): first built as a step every 15 sec up to 10, topping up 1% to 10% per step (55%),
    held at 10 for the rest of the fight and reset when combat ended, with the +5% pools shown as a buff. Now the pools
    buff is hidden, and the steps run a one-minute cycle (a step every 5 sec, 10 sec at 10, then back to nothing) that
    only moves in combat and otherwise holds, through death too; each step tops up 1%, since the cycle repeats in long
    fights. Logging out starts the cycle from nothing (the steps live on the player, not in the database).
  - Escape Artist's speed counts the stock spell (20589) and CoA's copies (1120589, 830589), not its triggered parts,
    and like other speed buffs it doesn't add to a bigger one (Sprint). The rocket boot icon goes on all three.
  - Expansive Mind still shows in the spellbook (as the stock Regeneration does for Trolls); the Overclock entry says
    it replaces it.
- Blood Elf Arcane Hunger: `patches/75-racial-arcane-hunger.ps1` (`Racials.ArcaneHunger`). Buff 9990046 (stack count =
  stacks; hidden 9990048 carries the damage taken). Details settled in the build:
  - Satiated added 20 November (James): Arcane Torrent puts debuff 9990057 on you for 15 sec, and abilities add no
    stacks while it lasts, so cashing in costs a stretch without the bonus instead of restacking at once.
  - Numbers raised 18 November (James): first built at +1% damage and healing per stack, which for a player who runs
    out of resources was a loss (1.10 / 1.20 per point spent) and left Draenei ahead with no drawback. Now +1.5% damage
    and healing and 0.5% less damage taken per stack (tanks too), cost still +2%: resource-bound players lose about 4%
    damage per point spent, others gain 15%, ahead of Draenei for one player while Draenei stays the group racial.
    Aura amounts are whole percents, so the halves round up as stacks build (damage and healing 2, 3, 5, 6, 8, 9, 11,
    12, 14, 15%; damage taken 1, 1, 2, 2, 3, 3, 4, 4, 5, 5%).
  - A stack is added just after the ability that earns it, so it counts from the next ability (the first one isn't
    dearer). Not counted: triggered spells, passives, items (potions, trinkets), auto attack and auto-repeat shots.
  - Casting or channelling keeps the stacks from falling off, so a long cast or channel doesn't lose them.
  - Arcane Torrent keeps its own effects (the silence and CoA's own restore) and adds the 2% per stack on top. Every
    player copy CoA keeps is covered (28730, 50613, 814286-814292, 1125046, 1125047, 1128730, 1150613).
  - The 1 min cooldown is spell data, read once at server start, so turning the setting off takes a restart to bring
    back 2 min; the client patch shows 1 min either way.
- Dwarf Prospector's Spirit: `patches/76-racial-prospectors-spirit.ps1` (`Racials.ProspectorsSpirit`). Buffs 9990049
  (mining), 9990050 (herbalism), 9990051 (skinning), 9990052 (treasure), 9990053 (fishing) and hidden 9990054 (water
  breathing at 3 fishing stacks). Details settled in the build:
  - A gathering counts when the core rewards its skill (once per vein, herb or creature per player, as the skill-up);
    mining or herbalism on a creature counts too. It needs the skill, as gathering does.
  - Treasure counts a chest whose lock has the Treasure type, which is exactly what Find Treasure shows (checked on the
    server's Lock.dbc: Battered and Tattered Chests, Large Iron Bound Chests, strongboxes; not boss chests or quest
    objects). Opening the same chest or catch again counts once.
  - A discovery counts whenever the core marks a new area explored, at any level (at the level cap there's no
    experience to raise, but the Treasure find still counts).
  - Fishing's speed is on foot (not mounted). It works on top of Sprint-type buffs, but next to a boot speed enchant
    only the higher of the two counts (the core keeps the bigger of the two kinds). Swim speed takes the best swim
    bonus, like Aquatic Form.
  - The buffs are kept through death and logout; their 8 hours count while you're online.
  - Lengthened 20 November (James): 2 hours to 8, so filling all five buffs is a play session's work and topping
    them up is maintenance, not a constant chore.
- Spellbook entries: `patches/62-racial-spellbook.ps1` teaches each race its "Racial Passive" entry (spells
  9990013-9990017, 9990031, 9990039, 9990045, 9990047 and 9990055, `BOOK_*` in `client-patch/custom_spells.py`). Each new racial adds its entry there too.

## Buff icons (James's picks, 14 November)

Each signature shows as a buff (our own spells, `client-patch/custom_spells.py`). Numbers are SpellIcon.dbc IDs;
"add" means the picture is in the game (items use it) but not in the spell-icon list, so the client patch must add
a SpellIcon row for it (`ICONS` in `client-patch/custom_spells.py`; our rows are 9990001 and up). The client's own
SpellIcon.dbc (sent 14 November) matches every number above.

| Race | Buff | Icon | SpellIcon |
| --- | --- | --- | --- |
| Tauren | Plainsrunning | Achievement_Zone_ArathiHighlands_01 | 3542 (done) |
| Orc | Bloodrush stacks | achievement_bg_interruptx_flagcapture_attempts_1game | 6200 (done) |
| Orc | Bloodrush speed | Ability_Rogue_Sprint | 516 (done) |
| Human | Spellsword | inv_sword_144 | add (done: SpellIcon 9990005) |
| Human | Spellsword: no effect (build already converts) | inv_axe_39 | add (done: SpellIcon 9990006) |
| Night Elf | Ambush | achievement_profession_fishing_findfish | 3701 |
| Draenei | Radiant Presence | inv_misc_tournaments_banner_draenei | 9990001 (added, done) |
| Gnome | Overclock: bigger pools | inv_misc_enggizmos_23 | add (done: SpellIcon 9990007) |
| Gnome | Overclock: learning the enemy (steps) | achievement_bg_tophealer_wsg | add (done: SpellIcon 9990008) |
| Gnome | Escape Artist speed (+60%, 3 sec), and Escape Artist's own spell icon (client patch) | inv_gizmo_rocketboot_destroyed_02 | add (done: SpellIcon 9990009) |
| Undead | Grave Defiance (below 35%) | achievement_boss_devourerofsouls | 4153 (done) |
| Undead | Ghoul on death | achievement_dungeon_coablackdragonflight | 3254 (done) |
| Undead | Grave Feast (charges to rise) | Cannibalize's own icon | 146 |
| Undead | Grave Defiance on cooldown | inv_helmet_168 | 13716 (done) |
| Troll | Voodoo Regeneration (spellbook entry and burst; the stock Regeneration is hidden, 21 November) | spell_nature_regenerate | 149 |
| Troll | Voodoo Regeneration on cooldown: the same icon in red (`client-patch/regen_icons.py`) | wcme_regen_cooldown | add (done: SpellIcon 9990010) |
| Blood Elf | Arcane Hunger stacks | achievement_bg_wineos | 3384 (done) |
| Dwarf | Prospector's Spirit: Mining | inv_elemental_eternal_earth | 12199 (done) |
| Dwarf | Prospector's Spirit: Herbalism | inv_elemental_eternal_life | 12201 (done) |
| Dwarf | Prospector's Spirit: Skinning | inv_elemental_eternal_fire | 12200 (done) |
| Dwarf | Prospector's Spirit: Treasure (and discovering areas) | inv_elemental_eternal_shadow | 12202 (done) |
| Dwarf | Prospector's Spirit: Fishing | inv_elemental_eternal_water | 12203 (done) |

## Effects and sounds

Chosen by James in game on 20 November, themed on what each moment does. The server plays one-off effects and sounds
(`WcmeFx::Play` in patch 54); a buff's looping look is its spell visual (`client-patch/custom_spells.py`). Three effects
had their built-in sound swapped, so the client patch adds silent copies of them, and a looping visual for the Ambush
hands (`client-patch/visuals.py`, kits and visual 9990101 onwards).

Since 30 November the sounds in the Sound column are heard by the player and their group only; the effects still show to
everyone nearby (the core's sound packet is not positional, so everyone in sight heard every racial sound at full volume).

| Moment | Effect (kit) | Sound |
|---|---|---|
| Tauren: Plainsrunning reaches full speed; War Stomp's boost | yellow shout disc (4641) | its drum |
| Orc: first Rush stack | red flash (4010); the buff loops red hands (visual 4599) | its own |
| Orc: 5 Rush stacks | head burst, silent copy (9990102 of 6799) | war shout (306097) |
| Night Elf: Ambush ready | buff loops starlight hands (visual 9990101, silent copy of kit 833217 without its cast pose) | wisp's "yes" (6346) |
| Troll: Voodoo Regeneration burst | lifebloom, silent copy (9990101 of 10583) | Nature Resistance (3331) |
| Draenei: 5 Light | Beacon of Light burst (2459) | its own |
| Undead: the ghoul rises | necromancy summon (258020); the ghoul loops Dark Banish (visual 9652, no more transform) | its own |
| Undead: the ghoul's killing blow revives | Unholy Presence (10297) | its own |
| Undead: Grave Defiance starts | necromantic empowerment (165101) | its own |
| Gnome: Overclock step 10 | spark nova (2432), shown to the Gnome and their group only since 30 Nov (its own sound is loud) | its own |
| Gnome: Overclock resets after the peak | none | electrical zap (126580) |
| Gnome: Escape Artist | rocket boots ignition (1168); the speed buff loops their trail (visual 1223) | its own |
| Blood Elf: 10 Arcane Hunger stacks | arcane gathering (1852) | Clarity of Will (40754) |
| Dwarf: Mining / Herbalism / Skinning / Fishing find | 3401 / 254 / 542 / 527 | their own |
| Dwarf: Treasure find | Honor Among Thieves (10918) | Hysteria (10649) |

## Balance notes

- First paper review (13 November): the signatures are big on purpose and fit the server's power level. The ones to
  watch once players try them: Plainsrunning (the strongest; first lever would be half the cap in combat), Ambush
  (PvP burst from Vanish or Shadowmeld), Spellsword's 30%, and Voodoo Regeneration with Troll Berserking.
- Undead (13 November): the ghoul deals and heals 30% less, so dying on purpose into a group isn't worth it, and its
  cooldown came down from 15 to 5 min. Compared with class abilities: weaker than Shaman Reincarnation (30 min, no
  kill needed) and Priest Spirit of Redemption (every death, full healing), so 5 min is fair. In raids it's a
  self-revive every 5 min, but only by killing something, so mostly on adds. Watch Undead Warlocks and Death
  Knights, who can lower their own health (Life Tap, Death Pact) to sit in Grave Defiance on purpose (now capped at 15 sec in every 75).
- Change numbers after player feedback, not before.
