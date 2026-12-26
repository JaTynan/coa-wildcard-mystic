# Legendary Mystic Enchants: reference

Every legendary on the archived Ascension builder (snapshot of 14 June 2026, area-52 realm), matched to the copies in
our client and what our server does with each. The tooltip text itself is Ascension's and is not kept here; a private
copy lives on the game server (`C:\Games\CoA Server\ascension-mystic-enchants.json`). Built from that copy, the
tracker and the November 2026 deep audit; update a row when an enchant is fixed or tested.

170 legendaries on the site, 199 copies in our client (several enchants have more than one version).

**Status** of each copy (refreshed by `scripts/legendary_history.py`; pull requests in brackets):
- **changed, awaiting in-game test**: fixed in the pull requests shown; nobody has reported testing it yet.
- **tested (see test notes)** or **changed after its last test, retest needed**: a result is recorded in
  `enchants/test-checklist.csv` or the tracker.
- **works from its data** / **handled by the core**: checked; nothing needed changing.
- **unchanged: working (audit)**: the audit found nothing missing; never changed and not yet tested in game.
- **left as is (decision)**: deliberately not changed.

The full history of each copy (commits, pull requests, builds, the date it went live, tests, assumptions and sources)
is in `enchants/legendary-history.csv` and `enchants/legendary-notes.md`.


| Site ID | Enchant | Worldforged | Our copies |
|---|---|---|---|
| 84805 | Abiding Fel Energy |  | 84805: changed, awaiting in-game test (#805) |
| 991030 | Adorned by Light |  | 991030: works (checked in #171) (#805) |
| 81448 | Aimed Explosive Shot |  | 81448: changed, awaiting in-game test (through its shot 81449, #171) (#805) |
| 84512 | Amal'thazad's Curse |  | 84512: changed, awaiting in-game test (#805) |
| 977771 | Ambidextrous |  | 977771: changed, awaiting in-game test (#805)<br>1572215: changed, awaiting in-game test (#805) |
| 902185 | Apostle of Eredath |  | 902185: changed, awaiting in-game test (#805) |
| 978227 | Arcane Gunslinger |  | 978227: changed on an unmerged branch (#805) |
| 997055 | Arcane Thunder Seer | yes | 997055: changed, awaiting in-game test (#805) |
| 965334 | Assuaging Shadows |  | 965334: changed, awaiting in-game test (#805)<br>1571129: changed, awaiting in-game test (#805) |
| 978235 | Astral Bomber |  | 978235: changed, awaiting in-game test (#805) |
| 832617 | Astral Storm |  | 832617: changed after its last test (2026-11-03), retest needed (#805) |
| 81479 | Astral Tempest |  | 81479: changed, awaiting in-game test (#805) |
| 81497 | Atonement |  | 81497: changed, awaiting in-game test (#805)<br>1567777: unchanged: working (audit) |
| 84459 | Battle Fervor |  | 84459: changed on an unmerged branch (#805) |
| 81258 | Battlemage |  | 81258: changed, awaiting in-game test (#805) |
| 978237 | Beast and Blade |  | 978237: changed, awaiting in-game test (#805) |
| 81251 | Benevolent Crusader |  | 81251: changed, awaiting in-game test (#805) |
| 965862 | Blademaster |  | 965862: changed, awaiting in-game test (#805) |
| 965476 | Blessing of the Divines |  | 965476: changed, awaiting in-game test (#805)<br>1571465: changed, awaiting in-game test (#805) |
| 977906 | Blood and Guts |  | 977906: changed on an unmerged branch (#805) |
| 983070 | Blood for the Blood God | yes | 983070: changed on an unmerged branch (#805) |
| 978219 | Blood Venom |  | 978219: changed on an unmerged branch (#805) |
| 965280 | Blooming Growth |  | 965280: changed, awaiting in-game test (#805) |
| 965305 | Booming Thunder |  | 965305: changed, awaiting in-game test (core patch 71) (#805)<br>1570759: changed, awaiting in-game test (#805) |
| 978724 | Bulwark |  | 978724: changed, awaiting in-game test (#805)<br>1590962: changed, awaiting in-game test (#805) |
| 990190 | Burning Darkness |  | 990190: changed, awaiting in-game test (#805) |
| 986008 | Carnage Incarnate |  | 986008: changed on an unmerged branch (#805)<br>1590982: changed on an unmerged branch |
| 86460 | Cauterizing Flames |  | 86460: changed, awaiting in-game test (#805) |
| 986000 | Champion of Justice |  | 986000: changed, awaiting in-game test (#805) |
| 301000 | Circle of Life | yes | 301000: changed on an unmerged branch (#805) |
| 979740 | Compound Power |  | 979740: changed, awaiting in-game test (#805) |
| 965295 | Consecrated Strikes |  | 965295: changed, awaiting in-game test (#805) |
| 414080 | Consumed by Fire |  | 414080: changed on an unmerged branch |
| 81407 | Controlled Burn |  | 81407: changed, awaiting in-game test (#805) |
| 99634 | Corrupted Bear Form |  | 99634: changed, awaiting in-game test (#805) |
| 84529 | Crazy Cultist |  | 84529: changed, awaiting in-game test (#805)<br>1568195: changed, awaiting in-game test (#805) |
| 977727 | Crimson Champion |  | 977727: changed after its last test (2026-11-03), retest needed (#805) |
| 86576 | Cryotherapist | yes | 86576: changed on an unmerged branch (#805) |
| 982806 | Curse of Arugal | yes | 982806: changed on an unmerged branch (#805) |
| 980056 | Dark Apotheosis | yes | 980056: changed on an unmerged branch (#805) |
| 997115 | Dark Ranger | yes | 997115: changed, awaiting in-game test (#805) |
| 978209 | Dark Surgeon |  | 978209: changed on an unmerged branch (#805) |
| 983180 | Darkmaster | yes | 983180: changed, awaiting in-game test (#805) |
| 965292 | Deadly Bite |  | 965292: changed, awaiting in-game test (#805) |
| 965501 | Deathbringer |  | 965501: changed, awaiting in-game test (#805) |
| 997047 | Defias Gunslinger | yes | 997047: changed, awaiting in-game test (#805) |
| 977864 | Demolisher |  | 977864: changed, awaiting in-game test (#805) |
| 965313 | Demonic Influence |  | 965313: handled (PvE by its data, PvP part by patch 65) |
| 990130 | Demonic Persistence |  | 990130: changed, awaiting in-game test (#805) |
| 84531 | Deranged Druid |  | 84531: changed, awaiting in-game test (#805)<br>1568216: changed, awaiting in-game test (#805) |
| 982980 | Disciple of Arugal | yes | 982980: changed, awaiting in-game test (#805) |
| 978234 | Disciple of the Tides |  | 978234: changed, awaiting in-game test (#805) |
| 965421 | Divine Purpose |  | 965421: changed, awaiting in-game test (#805) |
| 81472 | Dominant Word: Shield |  | 81472: changed on an unmerged branch (#805) |
| 978742 | Double Down |  | 978742: changed, awaiting in-game test (#805) |
| 954252 | Dragon Warrior |  | 954252: changed, awaiting in-game test (#805) |
| 84533 | Eccentric Elementalist |  | 84533: changed, awaiting in-game test (#805)<br>1568237: changed, awaiting in-game test (#805) |
| 986234 | Edge of Fury | yes | 986234: changed, awaiting in-game test (#805) |
| 81116 | Eldritch Knight |  | 81116: changed, awaiting in-game test (#805) |
| 978229 | Elemental Assassin |  | 978229: changed on an unmerged branch (#805) |
| 978231 | Elemental Destruction |  | 978231: changed on an unmerged branch (#805) |
| 990200 | Elemental Lord |  | 990200: changed on an unmerged branch (#805) |
| 965311 | Endless Agony |  | 965311: changed, awaiting in-game test (#805)<br>1570908: changed, awaiting in-game test (#805) |
| 953308 | Evoker |  | 953308: changed, awaiting in-game test (#805) |
| 92438 | Fel Charge |  | 92438: changed, awaiting in-game test (#805) |
| 984165 | Fel Corruption | yes | 984165: changed on an unmerged branch (#805) |
| 84806 | Fel Strike |  | 84806: changed, awaiting in-game test (#805) |
| 101086 | Felborne |  | 101086: changed, awaiting in-game test (#805) |
| 965301 | Festering Wound |  | 965301: changed, awaiting in-game test (#805)<br>1570737: changed, awaiting in-game test (#805) |
| 978208 | Fingers of Death |  | 978208: changed on an unmerged branch (#805) |
| 978220 | Fire Watch |  | 978220: changed on an unmerged branch (#805) |
| 965293 | Flame On! |  | 965293: changed, awaiting in-game test (#805) |
| 984448 | Flashpoint Operative |  | 984448: changed on an unmerged branch (#805) |
| 954326 | Forbidden Technique |  | 954326: changed, awaiting in-game test (#805) |
| 954262 | Frost Bomb |  | 954262: changed, awaiting in-game test (#805)<br>1590912: changed on an unmerged branch (#805) |
| 965504 | Frost Lich |  | 965504: changed, awaiting in-game test (#805) |
| 980673 | Frozen Chaos |  | 980673: changed, awaiting in-game test (#805) |
| 977810 | Fury of the Titans |  | 977810: changed, awaiting in-game test (#805) |
| 997124 | Grove Ranger | yes | 997124: changed, awaiting in-game test (#805) |
| 81520 | Growing Light |  | 81520: changed, awaiting in-game test (#805) |
| 81467 | Guardians of the Grove |  | 81467: changed, awaiting in-game test (#805)<br>1567585: handled by the core (checked 2026-11-16) (#805) |
| 954077 | Guerilla Trapper |  | 954077: changed, awaiting in-game test (#805) |
| 983135 | Gurubashi Berserker | yes | 983135: changed on an unmerged branch (#805) |
| 965505 | Harbinger of Flame |  | 965505: changed, awaiting in-game test (#805) |
| 990020 | Harbinger of Pestilence |  | 990020: changed, awaiting in-game test (#805) |
| 977700 | Heavyweight |  | 977700: changed on an unmerged branch (#805)<br>1571904: unchanged: working (audit) |
| 965858 | Holy Ascension |  | 965858: changed on an unmerged branch<br>1571664: changed, awaiting in-game test (#805) |
| 965473 | Holy Radiance |  | 965473: changed, awaiting in-game test (#805)<br>1571400: changed, awaiting in-game test (#805) |
| 977921 | Holy Spirit |  | 977921: changed, awaiting in-game test (#805) |
| 81190 | Holy Supernova |  | 81190: changed on an unmerged branch (#805) |
| 978217 | Hoplite |  | 978217: changed, awaiting in-game test (#805) |
| 979765 | Hot Hands |  | 979765: changed, awaiting in-game test (#805)<br>1575104: changed, awaiting in-game test (#805) |
| 954359 | Hydromancer |  | 954359: changed, awaiting in-game test (#805) |
| 965294 | Ice Barrage |  | 965294: changed on an unmerged branch (#805)<br>1570523: changed, awaiting in-game test (#805) |
| 977764 | Ice Lash |  | 977764: changed on an unmerged branch (#805) |
| 978226 | Knight of the Eclipse |  | 978226: changed on an unmerged branch (#805) |
| 417700 | Lava Sweep |  | 417700: changed, awaiting in-game test (#805)<br>1590905: changed, awaiting in-game test (#805) |
| 984117 | Legacy of the Arcanist | yes | 984117: changed, awaiting in-game test (#805) |
| 997129 | Lei Shen's Legacy | yes | 997129: changed, awaiting in-game test (#805) |
| 954044 | Locust Ranger |  | 954044: changed, awaiting in-game test (#805) |
| 81404 | Low Tide |  | 81404: changed, awaiting in-game test (#805) |
| 978218 | Lucifur |  | 978218: changed on an unmerged branch |
| 977870 | Mana Fiend |  | 977870: changed, awaiting in-game test (#805) |
| 84752 | Martial Crescendo |  | 84752: changed, awaiting in-game test (#805) |
| 980046 | Master of Shadows |  | 980046: changed, awaiting in-game test (#805) |
| 965309 | Mending Tide |  | 965309: changed, awaiting in-game test (#805)<br>1570865: changed, awaiting in-game test (#805) |
| 978228 | Midnight Flames |  | 978228: changed on an unmerged branch (#805) |
| 965307 | Molten Earth |  | 965307: changed on an unmerged branch (#805) |
| 965283 | Nature's Fervor |  | 965283: changed, awaiting in-game test (#805)<br>1570238: changed, awaiting in-game test (#805) |
| 979748 | One With The Light |  | 979748: changed on an unmerged branch (#805)<br>1575034: changed, awaiting in-game test (#805) |
| 979240 | Oracle of the Eclipse | yes | 979240: changed, awaiting in-game test (#805) |
| 977710 | Overflow |  | 977710: changed, awaiting in-game test (#805)<br>1571951: changed, awaiting in-game test (#805) |
| 81119 | Overheating |  | 81119: changed, awaiting in-game test (#805) |
| 81122 | Overloaded Froststorm |  | 81122: changed, awaiting in-game test (#805) |
| 956445 | Paratrooper |  | 956445: changed on an unmerged branch (#805) |
| 81399 | Plague Bearer |  | 81399: changed on an unmerged branch (#805) |
| 986033 | Prayer of Preservation |  | 986033: changed, awaiting in-game test (#805) |
| 977802 | Predator's Wrath |  | 977802: changed, awaiting in-game test (#805) |
| 977717 | Primordial Fury |  | 977717: changed, awaiting in-game test (#805) |
| 979796 | Prophet of Wrath |  | 979796: changed, awaiting in-game test (#805) |
| 977713 | Pure Shadow |  | 977713: changed, awaiting in-game test (#805) |
| 84508 | Purification By Light |  | 84508: changed, awaiting in-game test (#805) |
| 977817 | Razor Claws |  | 977817: changed on an unmerged branch (#805) |
| 986052 | Relentless |  | 986052: changed, awaiting in-game test (#805) |
| 81298 | Righteous Flames |  | 81298: changed, awaiting in-game test (#805) |
| 965502 | Righteous Zealot |  | 965502: changed, awaiting in-game test (#805) |
| 965937 | Seed of Life |  | 965937: changed on an unmerged branch (#805)<br>1571863: unchanged: working (audit) |
| 84515 | Seething Flames |  | 84515: changed on an unmerged branch (#805) |
| 982400 | Serpent Form | yes | 982400: changed, awaiting in-game test (#805) |
| 977967 | Shadow Counter |  | 977967: changed, awaiting in-game test (#805) |
| 965299 | Shadow Visions |  | 965299: changed, awaiting in-game test (#805)<br>1570700: changed, awaiting in-game test (#805) |
| 990055 | Snowblind |  | 990055: changed, awaiting in-game test (#805) |
| 81102 | Social Distancing |  | 81102: changed, awaiting in-game test (#805) |
| 984200 | Son of Gruul | yes | 984200: changed, awaiting in-game test (#805) |
| 81168 | Soul of The Warden |  | 81168: changed, awaiting in-game test (#805) |
| 978233 | Spell Shredder |  | 978233: changed on an unmerged branch (#805) |
| 965503 | Spell Slinger |  | 965503: changed, awaiting in-game test (#805) |
| 986162 | Steward of Eternity | yes | 986162: changed, awaiting in-game test (#805) |
| 977991 | Stormborn |  | 977991: changed on an unmerged branch (#805) |
| 965500 | Stormbringer |  | 965500: changed, awaiting in-game test (#805) |
| 977928 | Stormhammer |  | 977928: works (checked in #171) (#805) |
| 997127 | Swashbuckler: Bloodsail Captain | yes | 997127: changed, awaiting in-game test (#805) |
| 954424 | Templar of Flame |  | 954424: changed, awaiting in-game test (#805) |
| 977972 | Temporal Shift |  | 977972: changed, awaiting in-game test (#805) |
| 983739 | Thermal Void | yes | 983739: changed on an unmerged branch (#805) |
| 978236 | Thunder Slam |  | 978236: changed on an unmerged branch (#805) |
| 954074 | Tidecaller |  | 954074: changed on an unmerged branch (#805) |
| 965245 | Time Warp |  | 965245: changed, awaiting in-game test (#805) |
| 954067 | Titanic Mutilate |  | 954067: changed on an unmerged branch (#805) |
| 84750 | Tools of War |  | 84750: changed, awaiting in-game test (#805) |
| 965282 | Total Eclipse |  | 965282: changed on an unmerged branch |
| 86438 | Tree of Wrath |  | 86438: changed, awaiting in-game test (#805) |
| 977824 | Twilight Paragon |  | 977824: changed, awaiting in-game test (#805)<br>1572527: changed on an unmerged branch |
| 84506 | Unbounded Deathbringer |  | 84506: changed, awaiting in-game test (#805) |
| 84510 | Unbounded Spell Slinger |  | 84510: changed, awaiting in-game test (#805) |
| 978727 | Unchained |  | 978727: changed, awaiting in-game test (#805) |
| 978721 | Undaunted |  | 978721: changed, awaiting in-game test (#805) |
| 965288 | Unrelenting Wrath |  | 965288: changed, awaiting in-game test (#805) |
| 997126 | Vampire Lord | yes | 997126: changed, awaiting in-game test (#805) |
| 902122 | Verdant Convergence | yes | 902122: changed on an unmerged branch (#805) |
| 965442 | Wacky Wizardry |  | 965442: changed, awaiting in-game test (#805)<br>1571306: changed, awaiting in-game test (#805) |
| 965337 | Warcry |  | 965337: changed, awaiting in-game test (#805) |
| 997113 | Warden of Demonreach | yes | 997113: changed, awaiting in-game test (#805) |
| 965445 | Whispers of the Old Gods |  | 965445: changed, awaiting in-game test (#805) |
| 978202 | White Walker |  | 978202: changed, awaiting in-game test (#805) |
| 965315 | Wild Felfire |  | 965315: changed on an unmerged branch |
| 978232 | Wind Rager |  | 978232: changed on an unmerged branch (#805) |
| 81470 | Words of Healing |  | 81470: changed, awaiting in-game test (#805) |
| 902137 | Zandalari Windreaver | yes | 902137: changed, awaiting in-game test (#805) |
| 84527 | Zany Zealot |  | 84527: changed, awaiting in-game test (#805)<br>1568174: changed, awaiting in-game test (#805) |

## Legendaries in our client that the site does not list

106 copies. Older or removed Ascension enchants, so there is no tooltip to check them against; their own spell
text in our client is the only record.

| Our ID | Enchant | Status |
|---|---|---|
| 1134967 | Affliction Mastery | changed on an unmerged branch |
| 1398218 | Air Ascendance | unchanged: working (audit) |
| 1134962 | Arcane Mastery | changed on an unmerged branch |
| 1398224 | Arcane Orb | changed, awaiting in-game test (#805) |
| 1100170 | Arcane Reverberation | changed, awaiting in-game test (#805) |
| 1582341 | Armor of Faith | changed, awaiting in-game test (#805) |
| 1134995 | Arms Mastery | unchanged: working (audit) |
| 1143164 | Aspect of the Fox | changed, awaiting in-game test (#805) |
| 1134972 | Assassination Mastery | unchanged: working (audit) |
| 1134979 | Balance Mastery | changed on an unmerged branch |
| 1180019 | Bane of Havoc | changed, awaiting in-game test (#805) |
| 1398205 | Barbed Shot | unchanged: working (audit) |
| 1579308 | Barrage Overload | changed, awaiting in-game test (#805) |
| 1134987 | Beast Mastery | changed on an unmerged branch (#805) |
| 1181400 | Blazing Flame | changed, awaiting in-game test (#805) |
| 1570395 | Blood Tracker: Deadly Bite | changed, awaiting in-game test (#805) |
| 1398215 | Bloodbath | changed on an unmerged branch (#805) |
| 1180500 | Cataclysmic Burst | changed, awaiting in-game test (#805) |
| 1181330 | Celestial Power | changed on an unmerged branch (#805) |
| 1589486 | Chasin' the Rush | unchanged: working (audit) |
| 1398174 | Chosen of Elune | changed, awaiting in-game test (#805) |
| 1186362 | Colossus Smash | changed on an unmerged branch (#805) |
| 1134973 | Combat Mastery | changed on an unmerged branch |
| 1573649 | Cremation | tested (see test notes) (#805) |
| 1572131 | Crimson Defense | changed, awaiting in-game test (#805) |
| 1398214 | Crimson Hunger | changed, awaiting in-game test (#805) |
| 1570995 | Demonic Reoccurence | changed, awaiting in-game test (#805) |
| 1134965 | Demonology Mastery | changed, awaiting in-game test (#805) |
| 1134964 | Destruction Mastery | changed on an unmerged branch |
| 1134969 | Discipline Mastery | works from its data (checked in #171 and again 2026-11-16) (#805) |
| 1398178 | Divine Star | changed, awaiting in-game test (#805) |
| 1590910 | Dragon Roar | changed, awaiting in-game test (#805) |
| 1134980 | Earthen Guardian Mastery | unchanged: working (audit) |
| 1186386 | Efflorescence | unchanged: working (audit) |
| 1134981 | Elemental Mastery | changed on an unmerged branch |
| 1584825 | Enduring Aegis | changed, awaiting in-game test (#805) |
| 1134983 | Enhancement Mastery | changed on an unmerged branch |
| 1398164 | Enslave Demon | changed on an unmerged branch (#805) |
| 1398216 | Execution Sentence | changed, awaiting in-game test (#805) |
| 1568152 | Explosive Charge | handled by the core (checked 2026-11-18) (#805) |
| 1584001 | Expunge | changed, awaiting in-game test (#805) |
| 1154364 | Feeding the Abyss | changed, awaiting in-game test (#805) |
| 1180240 | Feral Frenzy | changed, awaiting in-game test (#805) |
| 1134976 | Feral Mastery | changed on an unmerged branch |
| 1134960 | Fire Mastery | changed on an unmerged branch |
| 1398169 | Flame Ascendance | changed, awaiting in-game test (#805) |
| 1591051 | Flare Strike | changed, awaiting in-game test (#805) |
| 1586133 | Flow of Life | changed on an unmerged branch |
| 1134961 | Frost Mastery | changed on an unmerged branch (#805) |
| 1398171 | Frozen Orb | unchanged: working (audit) |
| 1134994 | Fury Mastery | works from its data (checked 2026-11-16) (#805) |
| 1181280 | Fury Unleashed | changed, awaiting in-game test (#805) |
| 1277670 | Gift of Light | changed, awaiting in-game test (#805) |
| 1180850 | Gladiator Stance | unchanged: working (audit) |
| 1180300 | Glimmer of Light | changed, awaiting in-game test (#805) |
| 1134977 | Guardian Mastery | changed on an unmerged branch |
| 1180100 | Guardian of Ancient Kings | unchanged: working (audit) |
| 1398211 | Halo | unchanged: working (audit) |
| 1591108 | Hammerstorm | unchanged: working (audit) |
| 1398206 | Hand of Gul'dan | works from its data (checked 2026-11-16) (#805) |
| 1398222 | Healing Rain | changed, awaiting in-game test (#805) |
| 1134968 | Holy Mastery | changed on an unmerged branch |
| 1134990 | Holy Mastery | changed on an unmerged branch |
| 1554908 | Holy Templar | changed, awaiting in-game test (#805) |
| 1569697 | Hydromancer: Water Bolt | changed, awaiting in-game test (#805) |
| 1180220 | Incarnation: King of the Jungle | unchanged: working (audit) |
| 1398180 | Ironfur | unchanged: working (audit) |
| 1591097 | Kingsbane | unchanged: unverified |
| 1591146 | Light of the Guardian | changed, awaiting in-game test (#805) |
| 1134985 | Marksmanship Mastery | changed on an unmerged branch |
| 1398172 | Meteor | unchanged: working (audit) |
| 1180440 | Nether Portal | changed, awaiting in-game test (#805) |
| 1133070 | Powershot | unchanged: working (audit) |
| 1572260 | Predator's Wrath: Wrathful Strikes | handled by the core (checked 2026-11-16) (#805) |
| 1134989 | Protection Mastery | changed on an unmerged branch (#805) |
| 1134996 | Protection Mastery | changed on an unmerged branch |
| 1398220 | Raging Blow | changed after its last test (2026-11-03), retest needed (#805) |
| 1143179 | Ravager | unchanged: working (audit) |
| 1134978 | Restoration Mastery | changed on an unmerged branch |
| 1134982 | Restoration Mastery | changed on an unmerged branch |
| 1134991 | Retribution Mastery | changed on an unmerged branch |
| 1398179 | Roll the Bones | changed, awaiting in-game test (#805) |
| 1180009 | Rune of Power | changed, awaiting in-game test (#805) |
| 1587050 | Rush of Blood | changed, awaiting in-game test (#805) |
| 1180002 | Shadow Blades | changed, awaiting in-game test (#805) |
| 1572059 | Shadow Crash | unchanged: working (audit) |
| 1134970 | Shadow Mastery | changed on an unmerged branch (#805) |
| 1585038 | Sinister Flurry | changed, awaiting in-game test (#805) |
| 1180480 | Soul Erosion | changed, awaiting in-game test (#805) |
| 1398159 | Soul Harvest | changed, awaiting in-game test (#805) |
| 1591060 | Spirit of the Forest | changed, awaiting in-game test (#805) |
| 1180059 | Stampede | unchanged: working (audit) |
| 1590930 | Storm Bolt | unchanged: working (audit) |
| 1181360 | Stormbound Instinct | changed, awaiting in-game test (#805) |
| 1134974 | Subtlety Mastery | changed on an unmerged branch |
| 1591061 | Sunfire | unchanged: working (audit) |
| 1134986 | Survival Mastery | changed on an unmerged branch |
| 1398163 | Tame Dragonkin | changed after its last test (2026-11-03), retest needed (#805) |
| 1398162 | Tether Elemental | changed after its last test (2026-11-03), retest needed (#805) |
| 1591076 | Touch of the Magi | changed, awaiting in-game test (#805) |
| 1583831 | Transcendental Embrace | changed, awaiting in-game test (core patch 71) (#805) |
| 1180460 | Twist of Faith | unchanged: working (audit) |
| 1398184 | Void Eruption | changed, awaiting in-game test (#805) |
| 1571327 | Void Herald: Whispers of the Old Gods | unchanged: unverified |
| 1760200 | Wind Lash | changed, awaiting in-game test (#805) |
| 1544910 | Wraithweaver: Shadow Orbs | changed, awaiting in-game test (#805) |

Copy totals (all 305): changed, awaiting in-game test: 186, changed on an unmerged branch: 77, unchanged: working: 25, changed after its last test: 5, works from its data: 3, handled by the core: 3, works: 2, unchanged: unverified: 2, tested: 1, handled: 1.
