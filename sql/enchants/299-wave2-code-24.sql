-- Fix wave 2, code batch 24 (10 Dec 2026): the code part that data batch 24 (files 297 and 298) left out. Switches on the script
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 24":
--   Shadow Embrace (40793, ranks 32385, 32387, 32392-32394): each tick of Drain Life and Drain Soul applies the caster's rank
--     debuff (32386, 32388-32391), as the tooltip says. Bound to the stock chains (Drain Life 689-47857, Drain Soul
--     1120-47855) and the CoA copies (1100689 and 1101120 with their ranks); the Drain Soul chains keep their core script
--     (spell_warl_drain_soul) beside this one. Also the Unbounded Drain Life and Drain Soul enchant spells (81353 and 81364 with
--     their ranks) and the single-rank copies 1581110 and 1581160. Not bound (no known way to get them): the skill-line copies
--     281859-281867, 281880-281885 and Drain Soul (Malefic Grasp) 81431-81436. CoA's Shadow Embrace (1132385 and its ranks) names only Shadow Bolt and Haunt
--     and is not covered.
--
-- Until that build the bindings below name a script the server does not have (it logs it and goes on). Safe to run again:
-- 000-reset removes every spell_wcme_ binding. Not tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_w2c24_shadow_embrace_drain';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-689, 'spell_wcme_w2c24_shadow_embrace_drain'),
(-1120, 'spell_wcme_w2c24_shadow_embrace_drain'),
(-1100689, 'spell_wcme_w2c24_shadow_embrace_drain'),
(-1101120, 'spell_wcme_w2c24_shadow_embrace_drain'),
(-81353, 'spell_wcme_w2c24_shadow_embrace_drain'),
(-81364, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581110, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581160, 'spell_wcme_w2c24_shadow_embrace_drain');
