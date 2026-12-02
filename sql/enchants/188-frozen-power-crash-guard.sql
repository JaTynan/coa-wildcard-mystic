-- Frozen Power (Wildcard's ranks 63373 and 63374): the core's script spell_sha_frozen_power reads the talent's
-- second effect for its root chance (spell_shaman.cpp, CheckProc: GetEffect(EFFECT_1)->GetAmount()). This server's
-- data gives these ranks only one effect, so that read finds nothing; the core's proc row for -63373 lets the check
-- run on Frost Shock, and from 15 yards or more it would dereference a null pointer: a world server crash for
-- everyone. Found by the full ability audit (batch 108, 30 Nov). The root clause never worked here anyway (no second
-- effect), so the binding is removed and the talent keeps its first effect, a plain modifier.
-- Not restored by 000-reset; to undo: INSERT INTO spell_script_names VALUES (-63373, 'spell_sha_frozen_power').
-- CoA's own copy (-1163373) has the second effect and keeps its binding.
DELETE FROM `spell_script_names` WHERE `spell_id` = -63373 AND `ScriptName` = 'spell_sha_frozen_power';
