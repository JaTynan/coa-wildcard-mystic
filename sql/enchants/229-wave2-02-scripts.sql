-- Fix wave 2, batch 02 (4 Dec 2026), part 2 of 2: Mystic Enchant action rows and script bindings. Part 1 (228) holds
-- the rebuilt spell rows and the proc rules.
--
-- Echoing Power (talent 285510, the tank copy 1590069 and the Epic Mystic Enchant 986090): each shock should give its
--   own boon, and only the Frost one fired (and from any shock), with no proc rule at all. A data proc trigger cannot
--   pick by shock, so the three rows per spell below go through spell_wcme_enchant_action (in every build since
--   build6): Earth Shock -> the Earth boon on you; Frost Shock -> the Frost boon on you and the attack power cut on the
--   target; Flame Shock -> the Flame shield on you. Every copy of each shock with the Shaman family flag is listed (27
--   Earth, 16 Frost, 26 Flame, stock and CoA). The tank copy has no Frost boon of its own (its tooltip names only the
--   attack power cut). The enchant's boons need Booming Echoes rank 3 (863372, the only rank with the capstone its
--   tooltip names). Boon numbers are the client data's own.
-- Script bindings (patch 55, fix wave 2 batch 02 section; until a build with it, these names are missing scripts and
--   the server logs an error for each and ignores it):
--   spell_wcme_taste_of_success on the three Victory Rush copies (34428, 634428, 1134428): the talent's damage bonus.
--   spell_wcme_wind_gate on Wind Gate 280125: one gate at a time.
--   spell_wcme_wind_gate_evacuate on Wind Gate: Evacuate 280126: pulls the ally to the gate.
--   spell_wcme_build_spider_bomb on Build: Spider Bomb, all four ranks (289180, 289300-289302): sends the bomb.
--   spell_wcme_xorothian_sigil on Xorothian Sigil 280380: casts the sigil buff 302555 on each party member it hits.
-- Safe to run again: 000-reset empties wcme_enchant_action and removes every spell_wcme_ binding; the deletes below do
-- the same for these rows. Not tested in game: unverified.
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (285510, 1590069, 986090);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(285510, 0, '8042 8044 8045 8046 10412 10413 10414 25454 49230 49231 150115 377466 1108042 1108044 1108045 1108046 1110412 1110413 1110414 1125454 1149230 1149231 1408546 2100665 2100666 2100667 10008046', 0, '', '', 100, 0, 'cast_self', '285512', 0, 'WCME: Echoing Power: Earth Shock gives Echoing Earth'),
(285510, 1, '8056 8058 10472 10473 25464 49235 49236 1108056 1108058 1110472 1110473 1125464 1149235 1149236 1408556 1408558', 0, '', '', 100, 0, 'cast_target', '285511 285513', 0, 'WCME: Echoing Power: Frost Shock gives Echoing Frost and cuts the target attack power'),
(285510, 2, '8050 8052 8053 10447 10448 25457 29228 49232 49233 55613 58971 150122 377473 1108050 1108052 1108053 1110447 1110448 1125457 1129228 1149232 1149233 1155613 1158971 1408550 1408553', 0, '', '', 100, 0, 'cast_self', '285514', 0, 'WCME: Echoing Power: Flame Shock gives Echoing Flame'),
(1590069, 0, '8042 8044 8045 8046 10412 10413 10414 25454 49230 49231 150115 377466 1108042 1108044 1108045 1108046 1110412 1110413 1110414 1125454 1149230 1149231 1408546 2100665 2100666 2100667 10008046', 0, '', '', 100, 0, 'cast_self', '1590070', 0, 'WCME: Echoing Power (tank copy): Earth Shock gives Echoing Earth'),
(1590069, 1, '8056 8058 10472 10473 25464 49235 49236 1108056 1108058 1110472 1110473 1125464 1149235 1149236 1408556 1408558', 0, '', '', 100, 0, 'cast_target', '1590071', 0, 'WCME: Echoing Power (tank copy): Frost Shock cuts the target attack power'),
(1590069, 2, '8050 8052 8053 10447 10448 25457 29228 49232 49233 55613 58971 150122 377473 1108050 1108052 1108053 1110447 1110448 1125457 1129228 1149232 1149233 1155613 1158971 1408550 1408553', 0, '', '', 100, 0, 'cast_self', '1590072', 0, 'WCME: Echoing Power (tank copy): Flame Shock gives Echoing Flame'),
(986090, 0, '8042 8044 8045 8046 10412 10413 10414 25454 49230 49231 150115 377466 1108042 1108044 1108045 1108046 1110412 1110413 1110414 1125454 1149230 1149231 1408546 2100665 2100666 2100667 10008046', 0, '', '863372', 100, 0, 'cast_self', '986091', 0, 'WCME: Echoing Power enchant: with Booming Echoes rank 3, Earth Shock gives Echoing Earth'),
(986090, 1, '8056 8058 10472 10473 25464 49235 49236 1108056 1108058 1110472 1110473 1125464 1149235 1149236 1408556 1408558', 0, '', '863372', 100, 0, 'cast_target', '986095 986092', 0, 'WCME: Echoing Power enchant: with Booming Echoes rank 3, Frost Shock gives Echoing Frost and cuts the target attack power'),
(986090, 2, '8050 8052 8053 10447 10448 25457 29228 49232 49233 55613 58971 150122 377473 1108050 1108052 1108053 1110447 1110448 1125457 1129228 1149232 1149233 1155613 1158971 1408550 1408553', 0, '', '863372', 100, 0, 'cast_self', '986093', 0, 'WCME: Echoing Power enchant: with Booming Echoes rank 3, Flame Shock gives Echoing Flame');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (285510, 1590069, 986090) AND `ScriptName` = 'spell_wcme_enchant_action';
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_taste_of_success', 'spell_wcme_wind_gate',
    'spell_wcme_wind_gate_evacuate', 'spell_wcme_build_spider_bomb', 'spell_wcme_xorothian_sigil');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285510, 'spell_wcme_enchant_action'), (1590069, 'spell_wcme_enchant_action'), (986090, 'spell_wcme_enchant_action'),
(34428, 'spell_wcme_taste_of_success'), (634428, 'spell_wcme_taste_of_success'), (1134428, 'spell_wcme_taste_of_success'),
(280125, 'spell_wcme_wind_gate'), (280126, 'spell_wcme_wind_gate_evacuate'),
(289180, 'spell_wcme_build_spider_bomb'), (289300, 'spell_wcme_build_spider_bomb'), (289301, 'spell_wcme_build_spider_bomb'),
(289302, 'spell_wcme_build_spider_bomb'), (280380, 'spell_wcme_xorothian_sigil');
