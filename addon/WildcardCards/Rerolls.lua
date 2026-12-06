-- Wildcard rerolls without the confirmation: every ability or talent reroll asks "Are you sure you want to unlearn
-- X? It will cost 1 Scroll of Fortune". A "Don't ask again" box under that prompt turns it off for the account;
-- /wcreroll turns it back on. Only a single reroll whose only cost is scrolls skips the prompt: anything else the
-- client warns about (a mastery spell, gold, marks, resetting everything) still asks.

local function Settings()
	WildcardCardsDB = WildcardCardsDB or {}
	return WildcardCardsDB
end

local function InWildcard()
	return C_GameMode and Enum.GameMode and C_GameMode:IsGameModeActive(Enum.GameMode.WildCard)
end

local function OnlyScrollCost(reasons)
	if type(reasons) ~= "table" or not next(reasons) then return false end
	for _, reason in pairs(reasons) do
		if type(reason) ~= "table" or reason.Error ~= Enum.CAConfirmReason.Token then
			return false
		end
	end
	return true
end

local patched

local function Patch()
	if patched or not (C_CharacterAdvancement and C_CharacterAdvancement.ShouldConfirmUnlearnID) then return end
	patched = true
	local original = C_CharacterAdvancement.ShouldConfirmUnlearnID
	C_CharacterAdvancement.ShouldConfirmUnlearnID = function(internalID, ...)
		local shouldConfirm, reasons = original(internalID, ...)
		if shouldConfirm and Settings().skipRerollConfirm and type(internalID) == "number" and InWildcard()
			and OnlyScrollCost(reasons) then
			return false, reasons
		end
		return shouldConfirm, reasons
	end
end

local box

local function AttachBox(dialog)
	if not box then
		box = CreateFrame("CheckButton", "WildcardCardsSkipRerollConfirm", UIParent, "UICheckButtonTemplate")
		box:SetSize(24, 24)
		_G[box:GetName() .. "Text"]:SetText("Don't ask again for rerolls (/wcreroll to undo)")
		box:SetScript("OnClick", function(self)
			Settings().skipRerollConfirm = self:GetChecked() and true or nil
		end)
	end
	box:SetParent(dialog)
	box:ClearAllPoints()
	box:SetPoint("TOPLEFT", dialog, "BOTTOMLEFT", 16, 2)
	box:SetChecked(Settings().skipRerollConfirm)
	box:Show()
end

local function PatchDialog()
	local dialog = StaticPopupDialogs and StaticPopupDialogs["CONFIRM_UNLEARN_S"]
	if not dialog or dialog.WildcardCardsBox then return end
	dialog.WildcardCardsBox = true
	local onShow, onHide = dialog.OnShow, dialog.OnHide
	dialog.OnShow = function(self, ...)
		if onShow then onShow(self, ...) end
		if InWildcard() then AttachBox(self) end
	end
	dialog.OnHide = function(self, ...)
		if box then box:Hide() end
		if onHide then onHide(self, ...) end
	end
end

SLASH_WILDCARDREROLL1 = "/wcreroll"
SlashCmdList["WILDCARDREROLL"] = function()
	Settings().skipRerollConfirm = nil
	DEFAULT_CHAT_FRAME:AddMessage("|cffffd100Wildcard:|r rerolls ask for confirmation again.")
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
	Patch()
	PatchDialog()
end)
