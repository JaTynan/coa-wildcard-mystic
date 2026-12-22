-- Batch 8 (needs the build with wcme_enchant_teach). Enchants that teach a broken spell, or transform an ability
-- into one, now teach a working spell of the same name instead. A transform adds the new ability next to the old
-- one rather than replacing it.
-- Dragon Charge (852206) and Lava Sweep (852201) no longer teach a namesake (3 Dec 2026, taught-spell doubles option
-- 1): their own spells (271897, 271579) now do their whole tooltips (patch 55, sql 217). Nor does Warbreaker (852368,
-- 21 Dec 2026): 982208 was a movement speed buff, and its own Warbreaker (284476) works since sql 375. Nor do Fire Storm
-- (852322, 1591031), Hailstorm (852320, 1591029), Frost Bomb (852207) and Icy Penance (852199), 22 Dec 2026: what they
-- got was the hidden hit of the real spell, castable by itself; the real spells they teach work (sql 178 and 402). Nor do the two
-- Feral Frenzy enchants (852440, 1180240; 22 Dec 2026): 290242 and 1180242 are the single claw their own Feral Frenzy
-- (290241, 1180241) casts five times, and it came as a second button with no cooldown.
-- Nor do Arcane, Shadow, Burning and Brilliant Slam (851993 to 851995, 852013; 22 Dec 2026): 903242 to 903247 are the
-- hidden strikes their own Slams cast, and those Slams work.
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(983635, 983636, 'Aftershock: teaches working Tectonic Shockwave 983636 (transform)'),
(954081, 954082, 'Deconstruction: teaches working Deconstruct 954082 (transform)'),
(997082, 997083, 'Desolate Wind Bolt: teaches working Desolate Wind Bolt 997083 (transform)'),
(997121, 997476, 'Devastating Pound: teaches working Devastating Pound 997476 (transform)'),
(997220, 997221, 'Glacial Light: teaches working Glacial Light 997221 (transform)'),
(1180520, 1180522, 'Power Word: Barrier: teaches working Power Word: Barrier 1180522 (teaches, instead of broken 1180523)'),
(979237, 979234, 'Beacon of Virtue: teaches working Beacon of Virtue 979234 (teaches, instead of broken 979232)'),
(850090, 280262, 'Divine Charge: teaches working Divine Charge 280262 (teaches, instead of broken 280260)'),
(850143, 280791, 'Entropic Singularity: teaches working Entropic Singularity 280791 (teaches, instead of broken 280790)'),
(850136, 280736, 'Incarnation of Chaos: teaches working Incarnation of Chaos 280736 (teaches, instead of broken 280735)'),
(1591030, 1581052, 'Rain of Arrows: teaches working Rain of Arrows 1581052 (teaches, instead of broken 1581046)'),
(850145, 280822, 'Waves of Time: teaches working Waves of Time 280822 (teaches, instead of broken 280820)'),
(1398215, 2304815, 'Bloodbath: teaches working Bloodbath 2304815 (teaches, instead of broken 2304814)'),
(1398164, 886, 'Enslave Demon: teaches working Enslave Demon 886 (teaches, instead of broken 1100896)'),
(954262, 954270, 'Frost Bomb: teaches working Frost Bomb 954270 (teaches, instead of broken 954263)'),
(1590912, 1569559, 'Frost Bomb: teaches working Frost Bomb 1569559 (teaches, instead of broken 1569556)'),
(1398222, 2304833, 'Healing Rain: teaches working Healing Rain 2304833 (teaches, instead of broken 2304861)'),
(1569697, 954360, 'Hydromancer: Water Bolt: teaches working Water Bolt 954360 (teaches, instead of broken 1569703)'),
(1398220, 2304837, 'Raging Blow: teaches working Raging Blow 2304837 (teaches, instead of broken 2304878)'),
(1398163, 91634, 'Tame Dragonkin: teaches working Tame Dragonkin 91634 (teaches, instead of broken 1441634)'),
(1398162, 91606, 'Tether Elemental: teaches working Tether Elemental 91606 (teaches, instead of broken 1441606)'),
(852290, 277682, 'Beacon of Virtue: teaches working Beacon of Virtue 277682 (teaches, instead of broken 277680)'),
(852219, 966753, 'Bloom: teaches working Bloom 966753 (teaches, instead of broken 273348)'),
(852452, 275448, 'Divine Missiles: teaches working Divine Missiles 275448 (teaches, instead of broken 275434)'),
(1398255, 1154648, 'Focus Magic: teaches working Focus Magic 1154648 (teaches, instead of broken 1504646)'),
(852218, 272958, 'Grasp of Darkness: teaches working Grasp of Darkness 272958 (teaches, instead of broken 272954)'),
(852243, 275051, 'Lightning Blade: teaches working Lightning Blade 275051 (teaches, instead of broken 275047)'),
(852321, 281829, 'Rain of Arrows: teaches working Rain of Arrows 281829 (teaches, instead of broken 281823)'),
(852402, 983049, 'Stone Shard: teaches working Stone Shard 983049 (teaches, instead of broken 285085)'),
(1398256, 1155166, 'Tidal Force: teaches working Tidal Force 1155166 (teaches, instead of broken 1505198)'),
(852345, 901047, 'Wave of Despair: teaches working Wave of Despair 901047 (teaches, instead of broken 283182)'),
(1591156, 1590873, 'Black Widow Strike: teaches working Black Widow Strike 1590873 (transform)'),
(1590905, 1568910, 'Lava Sweep: teaches working Lava Sweep 1568910 (transform)');
