-- Extra lines for spells whose server behaviour differs from the client's own tooltip text. Each note is added once,
-- at the bottom of the spell's tooltip, in our own words (the client text is left as it is).

local COMPANION = "Wildcard: works on any permanent pet. Your pet's auto attacks deal 10% less damage while this is active."

WildcardEnchantsTooltipNotes = {
	-- Companions (James, 2 Dec 2026; patches/24-pet-companions-all-kinds.ps1): talents and Mystic Enchants alike.
	[81418] = COMPANION, [81419] = COMPANION, [81420] = COMPANION, [81421] = COMPANION, [81422] = COMPANION,
	[281958] = COMPANION, [281963] = COMPANION, [281968] = COMPANION, [281973] = COMPANION, [281978] = COMPANION,
	[1581425] = COMPANION, [1581445] = COMPANION, [1581465] = COMPANION, [1581485] = COMPANION, [1581505] = COMPANION,
}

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
