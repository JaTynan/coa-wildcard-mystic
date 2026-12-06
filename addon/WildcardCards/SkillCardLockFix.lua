-- Stops the "attempt to index local 'entry' (a nil value)" UI error at Interface\FrameXML\UIParent.lua:1767 while
-- rerolling. When a skill card is used up (SKILL_CARD_BLOCKED), the client remembers the card's spell
-- (UIParent.recentlyLockedSpellID) and, on the next WILDCARD_ENTRY_LEARNED, looks up that spell's entry to lock the
-- rolled ability. For some cards (Arcane Reloading, spell 274588, for one) that lookup finds nothing and the handler
-- errors (James, 6 December).
-- UIParent handles SKILL_CARD_BLOCKED before any addon, so this frame sees the remembered spell straight after. When
-- the spell has no entry there is nothing the client could lock, so the frame clears the remembered spell and
-- UIParent's handler skips the lookup. Cards whose spell has an entry are left to the client.

local frame = CreateFrame("Frame")
frame:RegisterEvent("SKILL_CARD_BLOCKED")
frame:SetScript("OnEvent", function()
	local spell = UIParent.recentlyLockedSpellID
	if spell and C_CharacterAdvancement and not C_CharacterAdvancement.GetEntryBySpellID(spell) then
		UIParent.recentlyLockedSpellID = nil
	end
end)
