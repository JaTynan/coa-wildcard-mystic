-- Extra lines for spells whose server behaviour differs from the client's own tooltip text. Each note is added once,
-- at the bottom of the spell's tooltip, in our own words (the client text is left as it is).

local COMPANION = "Wildcard: works on any permanent pet. Your pet's auto attacks deal 10% less damage while this is active."

WildcardEnchantsTooltipNotes = {
	-- Companions (James, 2 Dec 2026; patches/24-pet-companions-all-kinds.ps1): talents and Mystic Enchants alike.
	[81418] = COMPANION, [81419] = COMPANION, [81420] = COMPANION, [81421] = COMPANION, [81422] = COMPANION,
	[281958] = COMPANION, [281963] = COMPANION, [281968] = COMPANION, [281973] = COMPANION, [281978] = COMPANION,
	[1581425] = COMPANION, [1581445] = COMPANION, [1581465] = COMPANION, [1581485] = COMPANION, [1581505] = COMPANION,
}

-- Which pets each pet ability, talent and enchant reaches on this server (James, 3 Dec 2026; pet tooltip audit,
-- patches 19, 22-29, 31, 34, 35, 37 and 38, SQL 192-210). Our wording; the client's own text is left as it is.
local PET = {
	L1 = "Wildcard: any living pet counts as having a pet (a tame, demon, the ghoul or the water elemental); guardians, totems and charmed creatures do not.",
	L2 = "Wildcard: makes your Raise Dead ghoul a permanent pet; the Strength bonus then comes from whichever permanent pet you have out.",
	L3 = "Wildcard: raises the share of your stats that any permanent pet takes, not only the ghoul's (an enslaved or charmed creature gets the attack power part).",
	L4 = "Wildcard: sacrifices your own undead first (the Raise Dead ghoul); with none nearby it takes any pet of yours, which dies.",
	L5 = "Wildcard: the Bestial Wrath and Intimidation cooldowns are shortened whatever pet you have, and so are the special abilities of any permanent pet.",
	L6 = "Wildcard: the herd is a temporary summon; the mark and the Bestial Wrath bonus work with any permanent pet, or a creature you have enslaved or charmed.",
	L7 = "Wildcard: works on any permanent pet that uses mana (warlock demons, the water elemental, mana-using tames); focus and energy pets gain nothing.",
	L8 = "Wildcard: works on any permanent pet: tamed pets of every kind, warlock demons, the Master of Ghouls ghoul and the permanent water elemental.",
	L9 = "Wildcard: works on any permanent pet: tamed pets of every kind, warlock demons, the Master of Ghouls ghoul and the permanent water elemental. Also works on a creature you have enslaved or charmed.",
	L10 = "Wildcard: works on tamed pets of every kind (beast, demon, undead, elemental or dragonkin); not warlock demons, the ghoul or the water elemental.",
	L11 = "Wildcard: works on tamed pets of every kind and the Master of Ghouls ghoul (not warlock demons or the water elemental).",
	L12 = "Wildcard: works on tamed pets of every kind and warlock demons (not the ghoul or the water elemental).",
	L13 = "Wildcard: works on tamed pets of every kind, the Felguard and the Master of Ghouls ghoul (not the other warlock demons or the water elemental).",
	L14 = "Wildcard: works on tamed pets of every kind, warlock demons and the Master of Ghouls ghoul (not the water elemental).",
	L15 = "Wildcard: works with any permanent pet; a pet that is not one of the five warlock demons gives the enslaved-demon bonus.",
}
-- Abomination's Limb
for _, id in ipairs({ 288830, 852460 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Agile Coordination
for _, id in ipairs({ 275090 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Aspect of the Beast
for _, id in ipairs({ 13161, 1113161 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Barbed Shot
for _, id in ipairs({ 984828 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Beast Mastery
for _, id in ipairs({ 53270, 1153270 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L10 end
-- Beast Mastery (Mystic Enchant)
for _, id in ipairs({ 1134987 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Beastmaster's Gambit
for _, id in ipairs({ 1180510 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Bestial Discipline
for _, id in ipairs({ 19590, 19592 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L10 end
-- Bestial Wrath
for _, id in ipairs({ 19574, 1119574 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Call Stabled Pet
for _, id in ipairs({ 62757, 1162757 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L10 end
-- Catlike Reflexes
for _, id in ipairs({ 34462, 34464, 34465, 934462, 1134462, 1134464, 1134465 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Cobra Combo
for _, id in ipairs({ 284148, 979106 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Crimson Claws
for _, id in ipairs({ 275093 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Dark Domination
for _, id in ipairs({ 285158, 852405, 983220 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Dark Pact
for _, id in ipairs({ 18220, 18221, 18937, 18938, 27265, 59092 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L7 end
-- Death Pact
for _, id in ipairs({ 48743, 48843, 48844 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L4 end
-- Demonic Influence
for _, id in ipairs({ 272728, 965313 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Demonic Synergy
for _, id in ipairs({ 283397, 954347 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Demonic Tactics
for _, id in ipairs({ 30242, 30245, 30246, 30247, 30248, 930242 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L14 end
-- Endurance Training
for _, id in ipairs({ 19583, 19584, 19585, 19586, 19587, 919585 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L11 end
-- Eyes of the Beast
for _, id in ipairs({ 1002 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Fel Synergy
for _, id in ipairs({ 47230, 47231 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Fel Vitality
for _, id in ipairs({ 18731, 18743, 18744 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L12 end
-- Ferocity
for _, id in ipairs({ 19598, 19599, 19600 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L14 end
-- Fetch Me Their Bones!
for _, id in ipairs({ 284454, 979786, 1587364 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Focused Fire
for _, id in ipairs({ 35029, 35030 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Frenzy
for _, id in ipairs({ 19621, 19622, 19623 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L13 end
-- Frenzy Shot
for _, id in ipairs({ 954587, 954728, 954729, 954730, 954731, 954732, 954733 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Ghoul Frenzy
for _, id in ipairs({ 63560 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Glyph of the Ghoul
for _, id in ipairs({ 118623 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L3 end
-- Group Think
for _, id in ipairs({ 81453, 282009 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Health Funnel
for _, id in ipairs({ 755, 3698, 3699, 3700, 11693, 11694, 11695, 27259, 47856 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Improved Demonic Tactics
for _, id in ipairs({ 54347, 54348, 54349 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L14 end
-- Improved Mend Pet
for _, id in ipairs({ 19572, 19573 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Improved Revive Pet
for _, id in ipairs({ 19575, 24443 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L10 end
-- Intimidation
for _, id in ipairs({ 19577 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Kindred Spirits
for _, id in ipairs({ 56314, 56315, 56316, 56317, 56318 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Lone Wolf
for _, id in ipairs({ 52783, 52785 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L1 end
-- Longevity
for _, id in ipairs({ 53262, 53263, 53264, 953262, 1153262, 1153263, 1153264 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L5 end
-- Mana Feed
for _, id in ipairs({ 30326, 830326 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L7 end
-- Master Demonologist
for _, id in ipairs({ 23785, 23822, 23823, 23824, 23825 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L15 end
-- Master of Ghouls
for _, id in ipairs({ 52143 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L2 end
-- Master's Call
for _, id in ipairs({ 53271 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Master's Meatshield
for _, id in ipairs({ 275965 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Mend Pet
for _, id in ipairs({ 136, 3111, 3661, 3662, 13542, 13543, 13544, 27046, 48989, 48990 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Necromancer's Touch
for _, id in ipairs({ 275963 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- On the Hunt
for _, id in ipairs({ 282164 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Pack Tactics
for _, id in ipairs({ 275089 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Power of the Elements
for _, id in ipairs({ 423785, 423822, 423823, 423824, 423825 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Ravenous Dead
for _, id in ipairs({ 48965, 49571, 49572 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L3 end
-- Serpent's Swiftness
for _, id in ipairs({ 34466, 34467, 34468, 934466 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L11 end
-- Sinister Transfusion
for _, id in ipairs({ 284198, 979119 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Soul Harvest
for _, id in ipairs({ 86395 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Soul Link
for _, id in ipairs({ 19028 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Spirit Bond
for _, id in ipairs({ 19578, 20895 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L8 end
-- Stampede
for _, id in ipairs({ 290060, 852451 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L6 end
-- Tenacious Companion
for _, id in ipairs({ 970087 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L11 end
-- Tesla Coil Collar
for _, id in ipairs({ 286285 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Thick Hide
for _, id in ipairs({ 19609, 19610, 19612, 1119609, 1119610, 1119612, 1319612 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L10 end
-- Unholy Frenzy
for _, id in ipairs({ 91232 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end
-- Unholy Power
for _, id in ipairs({ 18769, 18770, 18771, 18772, 18773, 918769 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L14 end
-- Unleashed Fury
for _, id in ipairs({ 19616, 19617, 19618, 19619, 19620, 919616 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L14 end
-- Unrelenting Wrath
for _, id in ipairs({ 272318, 852213, 965288 }) do WildcardEnchantsTooltipNotes[id] = WildcardEnchantsTooltipNotes[id] or PET.L9 end

local function AddNote(tooltip)
	local _, _, spellID = tooltip:GetSpell()
	local note = spellID and WildcardEnchantsTooltipNotes[spellID]
	if not note then
		return
	end
	local name = tooltip:GetName()
	for i = 1, tooltip:NumLines() do
		local line = _G[name .. "TextLeft" .. i]
		if line and line:GetText() == note then
			return
		end
	end
	tooltip:AddLine(note, 0.4, 0.8, 1, true)
	tooltip:Show()
end

for _, tooltip in ipairs({ GameTooltip, ItemRefTooltip }) do
	tooltip:HookScript("OnTooltipSetSpell", AddNote)
end
