-- Stops the "attempt to index local 'entry' (a nil value)" UI error at Interface\FrameXML\UIParent.lua:1767 while
-- rerolling. When a skill card is used up (SKILL_CARD_BLOCKED), the client remembers the card's spell
-- (UIParent.recentlyLockedSpellID) and, on the next WILDCARD_ENTRY_LEARNED, looks up that spell's entry to lock the
-- rolled ability. For some cards (Arcane Reloading, spell 274588, for one) that lookup finds nothing and the handler
-- errors (James, 6 December).
-- UIParent handles SKILL_CARD_BLOCKED before any addon, so this frame sees the remembered spell straight after. When
-- the client cannot find the card's entry, the frame takes the spell over and clears UIParent's copy, so UIParent's
-- handler skips the lookup whichever frame hears WILDCARD_ENTRY_LEARNED first. On that event it compares the spell
-- with the learned entry's own spells and locks the entry if they match, as the client meant to.

local pendingSpell

local frame = CreateFrame("Frame")
frame:RegisterEvent("SKILL_CARD_BLOCKED")
frame:RegisterEvent("WILDCARD_ENTRY_LEARNED")
frame:SetScript("OnEvent", function(_, event, internalID)
	if not C_CharacterAdvancement then return end
	if event == "SKILL_CARD_BLOCKED" then
		local spell = UIParent.recentlyLockedSpellID
		if spell and not C_CharacterAdvancement.GetEntryBySpellID(spell) then
			pendingSpell = spell
			UIParent.recentlyLockedSpellID = nil
		end
		return
	end

	local spell = pendingSpell or UIParent.recentlyLockedSpellID
	if not spell or C_CharacterAdvancement.GetEntryBySpellID(spell) then return end
	pendingSpell = nil
	UIParent.recentlyLockedSpellID = nil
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
end)
