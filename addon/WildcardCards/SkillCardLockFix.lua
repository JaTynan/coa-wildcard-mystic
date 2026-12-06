-- Stops the "attempt to index local 'entry' (a nil value)" UI error at Interface\FrameXML\UIParent.lua:1767 while
-- rerolling. When a skill card is used up, the client remembers the card's spell (UIParent.recentlyLockedSpellID)
-- and, on the next WILDCARD_ENTRY_LEARNED, looks up that spell's entry to lock the rolled ability. For some cards
-- (Arcane Reloading, spell 274588, for one) that lookup finds nothing, the handler errors before it clears the
-- remembered spell, and every later learned entry errors again until /reload (James, 6 December).
-- This frame registers for the event before UIParent does, so it runs first: when the client cannot find the
-- card's entry, it compares the card's spell with the learned entry's own spells, locks the entry if they match,
-- as the client meant to, and clears the remembered spell so UIParent's handler skips it.

local frame = CreateFrame("Frame")
frame:RegisterEvent("WILDCARD_ENTRY_LEARNED")
frame:SetScript("OnEvent", function(_, _, internalID)
	local spell = UIParent.recentlyLockedSpellID
	if not spell or not C_CharacterAdvancement or C_CharacterAdvancement.GetEntryBySpellID(spell) then return end
	local learned = internalID and C_CharacterAdvancement.GetEntryByInternalID(internalID)
	if learned and type(learned.Spells) == "table" then
		for _, learnedSpell in pairs(learned.Spells) do
			if learnedSpell == spell then
				if not C_CharacterAdvancement.IsLockedID(internalID) then
					C_CharacterAdvancement.LockID(internalID)
				end
				break
			end
		end
	end
	UIParent.recentlyLockedSpellID = nil
end)
