-- Ability review batch 125 (24 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 125, group A (24 Dec 2026): Lich Form to Malignant Jinx. Paraphrased; no tooltip text.
-- 1. Lich Form (138224, 280535): already right, nothing here.
-- 2. Lich's Calling (36961, 277470): Winds of Winter, Glacial Spike, Winterfall Firebreath and the other spells that use
--    Cone of Cold's or Deep Freeze's modifiers put it on the target too. With the build its 8 charges are used up by its
--    owner's Frost damage over time only, not by another player's.
-- 3. Light of Life (36477, 271489): needs the build (the time added to Renew gives ticks).
-- 4. Light of Justice (37433, 283959; Reborn 1586113): Surge of Light did not make it instant. The helper that does so
--    is up together with Surge of Light, and Light of Justice uses the Surge up.
-- 5. Lightning Discharge (37338, 283317; Epic 954035): needs the build.
-- 6. Lightning Strikes Twice (37110): the Epic (81091) had no damage cut, because it used two modifier kinds the core
--    drops; Chain Lightning deals 45% less with it now. Forked Lightning does not fork for a player who wears it.
--    Forked Lightning 81111 does not fork beside any version of Lightning Strikes Twice.
-- 7. Localized Storm (37711): the Reborn ranks (1590790 and up) get the 16% of spell power per hit their text gives.
--    Thousand Cuts needs the build to count it.
-- 8. Low Tide (36407): the Reborn enchant (1567426) gets a proc row and the script of the Epic (81404) so that a critical
--    Healing Wave spreads Riptide. Its critical chance, the check for your own Riptide and the Epic's bonus on Reborn
--    Riptides need the build.
-- 9. Maelstrom Combo (37624, 285495): the Reborn and other versions of the shaman spells and the mage buffs that come
--    with Maelstrom Weapon count. Points from healing spells need the build.
--    The same versions count for Primordial Fury, Encroaching Storm, Pack Leader and Bloody Maelstrom.
-- 10. Malignant Jinx (137852, 280055): already right, nothing here.
-- Rows are live at the next start except where the build is named. Until the build the server names the missing script
-- spell_wcme_lichs_calling_target in its start log.
-- Safe to run again: 000-reset removes the owned rows, the WCME: rules and links and the script bindings and restores the
-- core's Forked Lightning rule; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 81091),
('spell_proc', 1567426),
('spell_bonus_data', 1590796),
('spell_bonus_data', 1590797),
('spell_bonus_data', 1590798),
('spell_bonus_data', 1590799),
('spell_bonus_data', 1590800);

-- 2 and 9. Rules
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 277470 AND `rule` = 249;
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 285495 AND `rule` BETWEEN 245 AND 249;
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (273488, 274083, 277566, 984612, 284252) AND `rule` = 245;
-- The spells both Maelstrom Weapon buffs (53817 and the Reborn 1153817) speed up, but for the core's own list.
SET @speeded = CONCAT(
    '8006 27624 44256 46181 49309 57781 60009 71934 75366 86441 86442 86443 86444 86445 86446 86447 86448 142490 ',
    '143028 150074 170001 254081 254133 271153 271155 271156 271157 271158 271159 271160 271161 274732 274743 ',
    '274744 274745 274746 274747 274748 274749 274750 274751 274752 274753 274754 274755 274766 274769 274770 ',
    '274771 274772 274773 274774 274775 274776 274777 274778 274779 274780 274781 274920 274929 274930 274931 ',
    '274932 274933 274934 274935 274936 278020 278022 278274 278275 278276 278277 278278 278279 278280 278281 ',
    '278282 285672 285675 285676 285677 285678 285679 285680 285681 285682 285683 285684 285685 285686 285687 ',
    '290110 290111 369841 370379 377425 760123 760124 760125 760126 760127 760128 760129 760130 760242 801416 ',
    '908922 908923 908924 908925 908926 908927 908928 908929 908930 908931 908932 908933 908934 908935 909024 ',
    '909025 909026 909027 909028 909029 909030 909031 978665 978690 978884 978885 978886 978887 978888 978889 ',
    '978890 978891 980707 982927 983450 983451 983452 983453 983454 983455 983456 983457 983458 983459 983460 ',
    '983461 983462 983463 992707 992842 992843 992848 992940 997062 997083 997085 997086 997087 997088 997089 ',
    '997090 997091 997092 997093 997094 997095 997096 997097 1100331 1100332 1100403 1100421 1100422 1100529 ',
    '1100547 1100548 1100913 1100915 1100930 1100939 1100943 1100959 1101064 1102860 1106041 1108004 1108005 ',
    '1108008 1108010 1110391 1110392 1110395 1110396 1110466 1110467 1110468 1110605 1110622 1110623 1115207 ',
    '1115208 1125357 1125391 1125396 1125420 1125422 1125423 1125439 1125442 1125448 1125449 1127624 1144256 ',
    '1146181 1149237 1149238 1149270 1149271 1149272 1149273 1149275 1149276 1149309 1151514 1155458 1155459 ',
    '1157781 1160009 1171934 1175366 1400832 1400921 1401047 1401413 1401430 1401439 1401459 1408504 1408505 ',
    '1408508 1410895 1415708 1425920 1574059 1574061 1574062 1574063 1574064 1574065 1574066 1574067 1574068 ',
    '1574069 1574070 1574071 1574072 1574073 1574337 1574339 1574340 1574341 1574342 1574343 1574344 1574345 ',
    '1574346 2110123 2110124 2110125 2110126 2110127 2110128 2110129 2110130 2110131 9931085 10000959 10008005');
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(277470, 0, 249, 'direct_damage', 0, '274118 274121 274129 274130 274131 274132 274133 274134 274135 276473 284177 284179 284180 284181 284182 284183 284184 284185 284186 284599 284601 284602 284603 284604 284605 284606 284607 300160 978120 978122 978123 978124 978125 978126 978127 978128 978846 978847 978848 978849 978850 978851 978852 978853 979122 979123 979124 979125 979126 979127 979128 979129 982491 982492 982493 982494 982495 982496 982497 982498 990057 990071 996512 996513 996514 996515 996516 996517 996518 996519 1573025 1573026 1573027 1573028 1573029 1573030 1573031 1573032 1577168 1586648 1586649 1586650 1586651 1586652 1586653 1586654 1586655 1587697 1587698 1587699 1587700 1587701 1587702 1587703 1587704', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Lich''s Calling: spells that use Cone of Cold''s or Deep Freeze''s modifiers'),
(285495, 0, 245, 'cast', 0, @speeded, 100, 3000, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: other versions of the spells Maelstrom Weapon speeds up'),
(273488, 0, 245, 'cast', 0, @speeded, 100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Primordial Fury: other versions of the spells Maelstrom Weapon speeds up'),
(274083, 0, 245, 'cast', 0, @speeded, 100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Encroaching Storm: other versions of the spells Maelstrom Weapon speeds up'),
(277566, 0, 245, 'cast', 0, @speeded, 100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Pack Leader: other versions of the spells Maelstrom Weapon speeds up'),
(984612, 0, 245, 'cast', 0, @speeded, 100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Pack Leader (Epic): other versions of the spells Maelstrom Weapon speeds up'),
(284252, 0, 245, 'cast', 0, @speeded, 100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Bloody Maelstrom: other versions of the spells Maelstrom Weapon speeds up'),
(285495, 0, 246, 'cast', 0, '29 116 133 143 145 205 837 2120 2121 2948 3140 7322 8400 8401 8402 8406 8407 8408 8422 8423 8444 8445 8446 10148 10149 10150 10151 10179 10180 10181 10205 10206 10207 10215 10216 13878 15241 17195 25304 25306 27070 27071 27072 27073 27074 27086 35377 36807 38391 38692 38697 42832 42833 42834 42841 42842 42858 42859 42925 42926 44614 44660 44661 44662 44663 44664 47610 47723 49512 50183 56938 75412 80648 81226 81227 81228 81229 81230 81231 81232 81233 81234 81246 81247 86461 86464 86465 86486 86487 86491 86493 86496 86498 86501 86505 86510 86511 86513 86514 86517 86519 86521 86522 86524 86525 86527 86528 86530 86531 86533 86534 86536 86537 86539 86540 86542 92660 92661 92662 92663 92664 92665 92666 92667 92668 93042 100115 150470 152249 271205 271212 271213 271214 271215 271216 271217 271218 271219 271220 271221 271222 271223 271224 271225 271226 271227 271235 271237 271239 271241 271243 271245 271247 271249 271251 271253 271255 271257 271259 271261 271263 272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 283012 283013 283014 283015 283016 283017 283018 283019 283020 283021 283203 283297 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 286356 286357 286358 286359 286360 286361 286362 286363 286364 286365 286366 340013 377821 379600 402120 402121 408422 408423 410215 410216 411155 427086 434345 442925 442926 500131 500199 500208 762350 800070 801080 801245 801247 801268 836807 875419 900939 902120 902121 908422 908423 910215 910216 953462 954247 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 967701 972120 975271 978129 982726 982727 982728 982729 982730 982731 982732 982733 982734 982735 982736 982737 982738 982739 982740 982741 991347 991473 992967 997453 999133 1002015 1007118 1100116 1100133 1100143 1100145 1100205 1100837 1102120 1102121 1102948 1103140 1107322 1108400 1108401 1108402 1108406 1108407 1108408 1108422 1108423 1108444 1108445 1108446 1110148 1110149 1110150 1110151 1110179 1110180 1110181 1110205 1110206 1110207 1110215 1110216 1113878 1115241 1117195 1125304 1125306 1127070 1127071 1127072 1127073 1127074 1127086 1135377 1136807 1138391 1138692 1138697 1142832 1142833 1142834 1142841 1142842 1142858 1142859 1142925 1142926 1144614 1144616 1144617 1144618 1147723 1149512 1150183 1156938 1175412 1175419 1181226 1181227 1181228 1181229 1181230 1181231 1181232 1181233 1181234 1181246 1181247 1403640 1410681 1568448 1568450 1568451 1568452 1568453 1568454 1568455 1568456 1568457 1568458 1568459 1568460 1568461 1568462 1568463 1568464 1568465 1568467 1568469 1568471 1568473 1568475 1568477 1568479 1568481 1568483 1568485 1568487 1568489 1568491 1568493 1568495 1583334 1583335 1583336 1583337 1583338 1583339 1583340 1583341 1583342 1583343 1588304 1588306 1588307 1588308 1588309 1588310 1588311 1588312 1588313 1588314 1588315 1588316 1588317 1588318 1588319 1588320 10000029 10008401 10010180', 100, 3000, '', '', 'stacks:853817>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the mage half of Maelstrom Weapon'),
(285495, 0, 247, 'cast', 0, '11366 12505 12522 12523 12524 12525 12526 18809 27132 33938 42890 42891 276742 276743 276752 276753 276754 276755 276756 276757 276758 276759 276760 276761 276762 276763 276764 276765 276766 276767 276768 276769 276770 276771 276772 276773 611366 760381 992933 997700 997701 997702 997703 997704 997705 997706 997707 997708 997709 997710 997711 997712 997713 997714 997715 997716 997717 997718 997719 997720 997721 997722 997723 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1118809 1127132 1133938 1142890 1142891 1211366 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891 1577907 1577908 1577909 1577910 1577911 1577912 1577913 1577914 1577915 1577916 1577917 1577918 1577938 1577939 1577940 1577941 1577942 1577943 1577944 1577945 1577946 1577947 1577948 1577949', 100, 3000, '', '', 'stacks:853818>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the Pyroblast half of Maelstrom Weapon'),
(285495, 0, 248, 'cast', 0, '29 116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 93042 152249 272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 379600 801245 801247 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 967701 975271 978129 982726 982727 982728 982729 982730 982731 982732 982733 982734 982735 982736 982737 982738 982739 982740 982741 997453 1002015 1007118 1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 1142841 1142842 1410681 1588304 1588306 1588307 1588308 1588309 1588310 1588311 1588312 1588313 1588314 1588315 1588316 1588317 1588318 1588319 1588320 10000029 10010180', 100, 3000, '', '', 'stacks:1568939>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the Reborn Frostbolt half of Maelstrom Weapon'),
(285495, 0, 249, 'cast', 0, '133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 25306 27070 38692 42832 42833 42834 49512 80648 86461 86464 86465 86486 86487 86491 86493 86496 86498 86501 86505 86510 86511 86513 86514 86517 86519 86521 86522 86524 86525 86527 86528 86530 86531 86533 86534 86536 86537 86539 86540 86542 100115 150470 271205 271212 271213 271214 271215 271216 271217 271218 271219 271220 271221 271222 271223 271224 271225 271226 271227 271235 271237 271239 271241 271243 271245 271247 271249 271251 271253 271255 271257 271259 271261 271263 377821 434345 500131 500199 500208 762350 800070 801080 801268 900939 999133 1100133 1100143 1100145 1103140 1108400 1108401 1108402 1110148 1110149 1110150 1110151 1125306 1127070 1138692 1142832 1142833 1142834 1149512 1403640 1568448 1568450 1568451 1568452 1568453 1568454 1568455 1568456 1568457 1568458 1568459 1568460 1568461 1568462 1568463 1568464 1568465 1568467 1568469 1568471 1568473 1568475 1568477 1568479 1568481 1568483 1568485 1568487 1568489 1568491 1568493 1568495 10008401', 100, 3000, '', '', 'stacks:1568940>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the Reborn Fireball half of Maelstrom Weapon'),
(285495, 1, 245, 'cast', 0, @speeded, 100, 3000, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: other versions of the spells Maelstrom Weapon speeds up'),
(285495, 1, 246, 'cast', 0, '29 116 133 143 145 205 837 2120 2121 2948 3140 7322 8400 8401 8402 8406 8407 8408 8422 8423 8444 8445 8446 10148 10149 10150 10151 10179 10180 10181 10205 10206 10207 10215 10216 13878 15241 17195 25304 25306 27070 27071 27072 27073 27074 27086 35377 36807 38391 38692 38697 42832 42833 42834 42841 42842 42858 42859 42925 42926 44614 44660 44661 44662 44663 44664 47610 47723 49512 50183 56938 75412 80648 81226 81227 81228 81229 81230 81231 81232 81233 81234 81246 81247 86461 86464 86465 86486 86487 86491 86493 86496 86498 86501 86505 86510 86511 86513 86514 86517 86519 86521 86522 86524 86525 86527 86528 86530 86531 86533 86534 86536 86537 86539 86540 86542 92660 92661 92662 92663 92664 92665 92666 92667 92668 93042 100115 150470 152249 271205 271212 271213 271214 271215 271216 271217 271218 271219 271220 271221 271222 271223 271224 271225 271226 271227 271235 271237 271239 271241 271243 271245 271247 271249 271251 271253 271255 271257 271259 271261 271263 272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 283012 283013 283014 283015 283016 283017 283018 283019 283020 283021 283203 283297 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 286356 286357 286358 286359 286360 286361 286362 286363 286364 286365 286366 340013 377821 379600 402120 402121 408422 408423 410215 410216 411155 427086 434345 442925 442926 500131 500199 500208 762350 800070 801080 801245 801247 801268 836807 875419 900939 902120 902121 908422 908423 910215 910216 953462 954247 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 967701 972120 975271 978129 982726 982727 982728 982729 982730 982731 982732 982733 982734 982735 982736 982737 982738 982739 982740 982741 991347 991473 992967 997453 999133 1002015 1007118 1100116 1100133 1100143 1100145 1100205 1100837 1102120 1102121 1102948 1103140 1107322 1108400 1108401 1108402 1108406 1108407 1108408 1108422 1108423 1108444 1108445 1108446 1110148 1110149 1110150 1110151 1110179 1110180 1110181 1110205 1110206 1110207 1110215 1110216 1113878 1115241 1117195 1125304 1125306 1127070 1127071 1127072 1127073 1127074 1127086 1135377 1136807 1138391 1138692 1138697 1142832 1142833 1142834 1142841 1142842 1142858 1142859 1142925 1142926 1144614 1144616 1144617 1144618 1147723 1149512 1150183 1156938 1175412 1175419 1181226 1181227 1181228 1181229 1181230 1181231 1181232 1181233 1181234 1181246 1181247 1403640 1410681 1568448 1568450 1568451 1568452 1568453 1568454 1568455 1568456 1568457 1568458 1568459 1568460 1568461 1568462 1568463 1568464 1568465 1568467 1568469 1568471 1568473 1568475 1568477 1568479 1568481 1568483 1568485 1568487 1568489 1568491 1568493 1568495 1583334 1583335 1583336 1583337 1583338 1583339 1583340 1583341 1583342 1583343 1588304 1588306 1588307 1588308 1588309 1588310 1588311 1588312 1588313 1588314 1588315 1588316 1588317 1588318 1588319 1588320 10000029 10008401 10010180', 100, 3000, '', '', 'stacks:853817>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the mage half of Maelstrom Weapon'),
(285495, 1, 247, 'cast', 0, '11366 12505 12522 12523 12524 12525 12526 18809 27132 33938 42890 42891 276742 276743 276752 276753 276754 276755 276756 276757 276758 276759 276760 276761 276762 276763 276764 276765 276766 276767 276768 276769 276770 276771 276772 276773 611366 760381 992933 997700 997701 997702 997703 997704 997705 997706 997707 997708 997709 997710 997711 997712 997713 997714 997715 997716 997717 997718 997719 997720 997721 997722 997723 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1118809 1127132 1133938 1142890 1142891 1211366 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891 1577907 1577908 1577909 1577910 1577911 1577912 1577913 1577914 1577915 1577916 1577917 1577918 1577938 1577939 1577940 1577941 1577942 1577943 1577944 1577945 1577946 1577947 1577948 1577949', 100, 3000, '', '', 'stacks:853818>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the Pyroblast half of Maelstrom Weapon'),
(285495, 1, 248, 'cast', 0, '29 116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 93042 152249 272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 379600 801245 801247 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 967701 975271 978129 982726 982727 982728 982729 982730 982731 982732 982733 982734 982735 982736 982737 982738 982739 982740 982741 997453 1002015 1007118 1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 1142841 1142842 1410681 1588304 1588306 1588307 1588308 1588309 1588310 1588311 1588312 1588313 1588314 1588315 1588316 1588317 1588318 1588319 1588320 10000029 10010180', 100, 3000, '', '', 'stacks:1568939>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the Reborn Frostbolt half of Maelstrom Weapon'),
(285495, 1, 249, 'cast', 0, '133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 25306 27070 38692 42832 42833 42834 49512 80648 86461 86464 86465 86486 86487 86491 86493 86496 86498 86501 86505 86510 86511 86513 86514 86517 86519 86521 86522 86524 86525 86527 86528 86530 86531 86533 86534 86536 86537 86539 86540 86542 100115 150470 271205 271212 271213 271214 271215 271216 271217 271218 271219 271220 271221 271222 271223 271224 271225 271226 271227 271235 271237 271239 271241 271243 271245 271247 271249 271251 271253 271255 271257 271259 271261 271263 377821 434345 500131 500199 500208 762350 800070 801080 801268 900939 999133 1100133 1100143 1100145 1103140 1108400 1108401 1108402 1110148 1110149 1110150 1110151 1125306 1127070 1138692 1142832 1142833 1142834 1149512 1403640 1568448 1568450 1568451 1568452 1568453 1568454 1568455 1568456 1568457 1568458 1568459 1568460 1568461 1568462 1568463 1568464 1568465 1568467 1568469 1568471 1568473 1568475 1568477 1568479 1568481 1568483 1568485 1568487 1568489 1568491 1568493 1568495 10008401', 100, 3000, '', '', 'stacks:1568940>=5', '', '', 0, 0, 'WCME: Maelstrom Combo: the Reborn Fireball half of Maelstrom Weapon');

-- 2. The charges of Lich's Calling belong to its owner; 8. the Reborn Low Tide spreads Riptide
DELETE FROM `spell_script_names` WHERE `spell_id` = 277471 AND `ScriptName` = 'spell_wcme_lichs_calling_target';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1567426 AND `ScriptName` = 'spell_wcme_low_tide';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(277471, 'spell_wcme_lichs_calling_target'),
(1567426, 'spell_wcme_low_tide');

DELETE FROM `spell_proc` WHERE `SpellId` = 1567426;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1567426, 0, 0, 0, 0, 0, 16384, 2, 2, 2, 0, 0, 0, 100, 0, 0);

-- 4. Surge of Light (33151, Reborn 1133151) and the two Lights of Justice
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (33151, 1133151) AND `spell_effect` IN (283958, 1577217);
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (283959, 1586113) AND `spell_effect` IN (-33151, -1133151);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(33151, 283958, 2, 'WCME: Surge of Light makes Light of Justice instant'),
(33151, 1577217, 2, 'WCME: Surge of Light makes Light of Justice instant'),
(1133151, 283958, 2, 'WCME: Surge of Light makes Light of Justice instant'),
(1133151, 1577217, 2, 'WCME: Surge of Light makes Light of Justice instant'),
(283959, -33151, 0, 'WCME: Light of Justice uses up Surge of Light'),
(283959, -1133151, 0, 'WCME: Light of Justice uses up Surge of Light'),
(1586113, -33151, 0, 'WCME: Light of Justice uses up Surge of Light'),
(1586113, -1133151, 0, 'WCME: Light of Justice uses up Surge of Light');

-- 6. Epic Lightning Strikes Twice: one modifier on all damage instead of the two the core drops
DELETE FROM `spell_dbc` WHERE `ID` = 81091;
INSERT INTO `spell_dbc` VALUES
(81091, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -101, -46, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 25046, 24991, 0, 'Lightning Strikes Twice', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
-- Forked Lightning (1579746, also behind 81111 and 281363) stays off while the Epic is worn. The text of the enchant
-- 81111 names Lightning Strikes Twice without a rarity, so it also stays off beside 281324 and 1579580 (rule 200).
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'stacks:81091=0 stacks:81111=0' WHERE `enchant_spell` = 1579746 AND
    `effect` = 0 AND `rule` = 0;
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 1579746 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1579746, 0, 200, 'damage', 0, '421 492 493 930 2860 10605 25439 25442 49270 49271 142490 369841 982179 1100421 1100422 1100930 1102860 1110605 1125439 1125442 1145297 1145298 1145299 1145300 1145301 1145302 1145303 1149268 1149269 1149270 1149271 1400921 1401430 9931085', 100, 0, '', '', 'stacks:81111>=1 stacks:81091=0 stacks:281324=0 stacks:1579580=0', '', '', 0, 0, 'WCME: Forked Lightning (81111): not beside any Lightning Strikes Twice');

-- 7. Reborn Localized Storm
DELETE FROM `spell_bonus_data` WHERE `entry` BETWEEN 1590796 AND 1590800;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1590796, 0.16, 0, 0, 0, 'WCME: Localized Storm (Reborn)'),
(1590797, 0.16, 0, 0, 0, 'WCME: Localized Storm (Reborn)'),
(1590798, 0.16, 0, 0, 0, 'WCME: Localized Storm (Reborn)'),
(1590799, 0.16, 0, 0, 0, 'WCME: Localized Storm (Reborn)'),
(1590800, 0.16, 0, 0, 0, 'WCME: Localized Storm (Reborn)');

-- 9, second part. Maelstrom Weapon (53817) speeds up Lava Burst, Elemental Blast, Healing Rain, Earthquake, Frostflame
-- Shock and Glacial Burst, but the core's proc row lists only the stock spells, so these never used it up. The row now
-- names every spell the buff speeds up (same class mask as the modifier). It still counts only a cast the buff did
-- speed up (AttributesMask 0x8), so an instant Flame Shock or a Hex leaves the stacks alone. The Reborn buff 1153817
-- names its own spells and speeds up no Lava Burst: unchanged. The mage half (853817, 853818) and Twilight Maelstrom
-- (9990085) are unchanged. 000-reset puts the core row back.
-- What a five stack Maelstrom Weapon gives (rule 250) counts these spells too, but not with the Reborn buff, which the
-- stack check would take for the stock one: it does not speed them up and is not spent. Live at the next start.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 53817);
DELETE FROM `spell_proc` WHERE `SpellId` = 53817;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(53817, 0, 11, 0x100001C3, 0x9000, 0xA4000000, 0, 0, 1, 0, 0x8, 0, 0, 0, 0, 0);
SET @spenders = CONCAT(
    '86441 86442 86443 86444 86445 86446 86447 86448 271153 271155 271156 271157 271158 271159 271160 271161 ',
    '51505 51559 60043 272429 272434 272435 272436 272437 272438 272439 272440 272441 278145 278146 ',
    '278147 278148 278149 278150 278151 954524 954570 954571 954572 954573 954574 954575 954807 954861 ',
    '954862 954863 954864 954865 954866 954867 954891 954892 954893 954894 954895 954954 954955 954956 ',
    '954957 990171 990172 990173 990174 990175 990176 990177 990178 990179 992354 992934 1151505 1160043 ',
    '1570545 1570547 1570548 1570549 1570550 1570551 1570552 1570553 1570554 1954524 1954570 1954571 ',
    '1954572 1954573 1954574 1954575 1954807 1954861 1954862 1954863 1954864 1954865 1954866 1954867 ',
    '1954891 1954892 1954893 1954894 1954895 2304570 2304571 2304572 2304573 2304574 2304575 2304807 ',
    '2304861 2304862 2304863 2304864 2304865 2304866 2304867 2304891 2304892 2304893 2304894 2304895');
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (273488, 274083, 277566, 984612, 284252, 285495, 288821) AND
    `rule` = 250;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(273488, 0, 250, 'cast', 0, @spenders, 100, 0, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Primordial Fury: Lava Burst and the other spells Maelstrom Weapon speeds up'),
(274083, 0, 250, 'cast', 0, @spenders, 100, 0, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Encroaching Storm: Lava Burst and the other spells Maelstrom Weapon speeds up'),
(277566, 0, 250, 'cast', 0, @spenders, 100, 0, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Pack Leader: Lava Burst and the other spells Maelstrom Weapon speeds up'),
(984612, 0, 250, 'cast', 0, @spenders, 100, 0, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Pack Leader (Epic): Lava Burst and the other spells Maelstrom Weapon speeds up'),
(284252, 0, 250, 'cast', 0, @spenders, 100, 0, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Bloody Maelstrom: Lava Burst and the other spells Maelstrom Weapon speeds up'),
(285495, 0, 250, 'cast', 0, @spenders, 100, 3000, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Maelstrom Combo: Lava Burst and the other spells Maelstrom Weapon speeds up'),
(285495, 1, 250, 'cast', 0, @spenders, 100, 3000, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Maelstrom Combo: Lava Burst and the other spells Maelstrom Weapon speeds up'),
(288821, 0, 250, 'cast', 0, @spenders, 100, 0, '', '', 'stacks:53817>=5 stacks:1153817=0', '', '', 0, 0, 'WCME: Runic Maelstrom: Lava Burst and the other spells Maelstrom Weapon speeds up');

-- Part B
-- Ability review batch 125, group B (24 Dec 2026): Martial Crescendo to Multi-Multi-Shot. Paraphrased; no tooltip text.
-- 1. Martial Crescendo (36447, 271051): abilities that strike through a second spell (Mutilate, Stormstrike) gave no stack
--    and magic from triggered spells did not reset the stacks. The proc row is now the one its Legendary twin has. With the
--    build an ability counts once by name: main hand, off-hand and every rank or version together (Tools of War too).
--    Wand shots reach the script too, so they reset the stacks; until the build Auto Shot gives one stack.
-- 2. Masochistic Rage (137872, 280185): the share of health it costs (280186) was cut by your own armor. It ignores armor.
-- 3. Mass Grave (138200, 280475): already right, nothing here.
-- 4. Mass Slow (37157, 281627; 1580437 from the Epic enchant): it added up with Slow, Curse of Tongues and the like. It
--    joins their group (1096), where only the strongest counts. Impeccable Timing (283275) counts it as a spell cast.
-- 5. Master's Meatshield (36832, 275965): needs the build. The spells with Drain Life's class flag heal the pet too.
-- 6. Methodical Approach (37622): talent already right. Reborn (1589946): the buff (1589947) had no proc row, so Eviscerate
--    never lengthened Rupture nor used the buff up, and the extension (1589948) named only the Classless Rupture 1101943.
--    The Sniper Shot that uses Ambush's modifiers gives the buff. Epic (986046): its lower damage against players needs the build.
-- 7. Molten Outburst (37367, 283471): the eruption (283472) knocked up only the main target, now everyone in its 5 yards.
--    The Reborn eruption (1584712) had no spell power; it gets the 20% of the talent's. With the build every version of
--    Earthquake counts.
-- 8. Momentum (37713, 286217): the 10% damage left out damage over time (286218). Epic (901006): did nothing; Grappling Hook
--    gives its buff (901008), whose third effect repeated the speed and is the damage over time half now.
-- 9. Mortal Wounds (37263, 282322): Hateful Strike and Demolishing Strike slow too. Epic (84464): did nothing; it has its
--    rules now, and its slow (84465) used an aura that cannot slow.
-- 10. Multi-Multi-Shot (42425, 970114): the Focused Bursts of the enchants got no extra shots. Three more each: 978761 and
--    978787 to 978792 by the talent's own 0.9 seconds, 1586444 (a shot every 0.5 seconds) by 1.5 seconds from helper 1193570.
-- All rows here are live at the next start. The parts marked "build" wait for patches/55-talent-fixes.ps1.
-- Safe to run again: 000-reset removes the owned rows, the WCME: rules and links; this file deletes its own rows before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 283472),
('spell_dbc', 286218),
('spell_dbc', 901008),
('spell_dbc', 84465),
('spell_dbc', 1589948),
('spell_dbc', 1193570),
('spell_proc', 271051),
('spell_proc', 84464),
('spell_proc', 901006),
('spell_proc', 1589947),
('core_script', 84464),
('core_script', 901006),
('spell_custom_attr', 280186),
('spell_bonus_data', 1584712),
('spell_group', 281627),
('spell_group', 1580437);

DELETE FROM `spell_dbc` WHERE `ID` IN (283472, 286218, 901008, 84465, 1589948, 1193570);
INSERT INTO `spell_dbc` VALUES
(283472, 0, 0, 0, 0, 136, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 1, 0, 27, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 64, 98, 1, 1, 1, 2.0, 0.0, 0.0, 1, -1, 129, 0, 0, 0, 6, 0, 6, 16, 0, 16, 8, 0, 8, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 283473, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21917, 0, 5789, 0, 50, 'Eruption', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286218, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 39, 9, 9, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 31, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 647103246, 537133327, 3760193536, 647103246, 537133327, 3760193536, 0, 0, 3773, 0, 0, 'Momentum', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(901008, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 39, 9, 9, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 31, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 647103246, 537133327, 4028628992, 647103246, 537133327, 4028628992, 2776, 0, 3773, 0, 0, 'Momentum', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(84465, 0, 0, 0, 69206016, 0, 0, 262144, 0, 0, 0, 0, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 13, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -26, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 33, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 372, 0, 4842, 6102, 0, 'Mortal Wounds', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1589948, 0, 0, 0, 384, 0, 0, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 177, 177, 0, 1, 1, 1, 0.0, 0.0, 0.0, 7999, 7999, -1, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1101943, 1943, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Rupture duration increase', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1193570, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 1499, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65100, 41211, 0, 'Multi-Multi-Shot: Focused Burst channel', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (271051, 84464, 901006, 1589947);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`,
    `Chance`, `Cooldown`, `Charges`) VALUES
(271051, 0, 0, 0, 0, 0, 0x51150, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(84464, 0, 0, 0, 0, 0, 0x15550, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(901006, 0, 0, 0, 0, 0, 0x15550, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(1589947, 0, 8, 0x20000, 0, 0, 0x10, 1, 2, 0, 0, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (84464, 901006) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84464, 'spell_ascension_mystic_enchant_proc'),
(901006, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (282322, 84464, 901006, 1589946, 283275)
    AND `rule` IN (200, 201, 202, 245, 248) AND `comment` LIKE 'WCME: %';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`, `target_aura`,
    `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`, `comment`) VALUES
(282322, 0, 245, 'hit', 0,
    '276117 276122 276153 276154 276155 276156 947486 947487 947488 947489 947490 947491 947492 947493 984203 984223 984781 984782 984783 984784 984785 984786 984787 984981 1576500 1576523 1576524 1576525 1576526 1576527 1576528 1576529',
    100, 0, '', '', 'target_health>50', '', '', 0, 0, 'WCME: Mortal Wounds: Hateful Strike and Demolishing Strike, which use the modifiers of Mortal Strike'),
(84464, 0, 200, 'hit', 0,
    '12294 12302 21551 21552 21553 25248 27580 30330 44268 47485 47486 980501 982155 982196 1112294 1121551 1121552 1121553 1125248 1127580 1130330 1144268 1147485 1147486 1212294',
    100, 0, '', '', 'target_health>50', '', '', 0, 0, 'WCME: Mortal Wounds (Epic): Mortal Strike slows a target above half health'),
(84464, 0, 201, 'hit', 0,
    '913252 913253 913254 913255 913256 913257 913258 913259 913260 913261 913262 913263 913264 913265 913266 913267 913268 913269 913270 913271 913272 913273 913274 913275 913276 913277 913278 913279 913280 913281 913282 913283 913284 913285 913286 913287 913288 913289 913290 913291 913292 913293 913294 913295 913296 913297 913298 913299 913300 913301 913302 913303 913304 913305',
    100, 0, '', '', 'target_health>50', '', '', 0, 0, 'WCME: Mortal Wounds (Epic): the elemental Severs'),
(84464, 0, 202, 'hit', 0,
    '276117 276122 276153 276154 276155 276156 947486 947487 947488 947489 947490 947491 947492 947493 984203 984223 984781 984782 984783 984784 984785 984786 984787 984981 1576500 1576523 1576524 1576525 1576526 1576527 1576528 1576529',
    100, 0, '', '', 'target_health>50', '', '', 0, 0, 'WCME: Mortal Wounds (Epic): Hateful Strike and Demolishing Strike'),
(901006, 0, 200, 'cast', 0,
    '760056 2110056',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Momentum (Epic): Grappling Hook gives the buff'),
(1589946, 0, 200, 'damage', 0,
    '1588673 1588674 1588675 1588676 1588677 1588678 1588679 1588680 1588681 1588682',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Methodical Approach (Reborn): the Syndicate Sniper Shot that uses the modifiers of Ambush'),
(283275, 0, 248, 'cast', 0,
    '281627 1580437',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Impeccable Timing: Mass Slow');

DELETE FROM `spell_custom_attr` WHERE `spell_id` = 280186;
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES (280186, 32768);

DELETE FROM `spell_bonus_data` WHERE `entry` = 1584712;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1584712, 0.2, 0, 0, 0, 'WCME: Molten Outburst (Reborn): Eruption');

DELETE FROM `spell_group` WHERE `id` = 1096 AND `spell_id` IN (281627, 1580437);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1096, 281627), (1096, 1580437);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 988380 AND 988679;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(988380, 970114, 978761),
(988381, 970114, 978787),
(988382, 970114, 978788),
(988383, 970114, 978789),
(988384, 970114, 978790),
(988385, 970114, 978791),
(988386, 970114, 978792),
(988387, 1193570, 1586444);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 970114 AND `spell_effect` = 1193570;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(970114, 1193570, 2, 'WCME: Multi-Multi-Shot: three more shots for the channeled Focused Burst');
