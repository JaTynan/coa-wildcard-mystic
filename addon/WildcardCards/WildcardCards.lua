-- Wildcard Skill Cards: an "Open all packs" button on the Card Packs and Cards tab.
-- One click asks the server (".openpacks") to open every sealed card pack in the bags, and every free pack their
-- duplicates give, until none are left. The server collects the duplicates at once and leaves only cards new to
-- the collection pending, so the window's own mass reveal shows them, then its usual summary.
-- The server's summary line ("Opened N card packs: ...") tells the window how many packs were opened.

local PACKS = { 97885, 97886, 778998, 97870 } -- Ability, Talent, Golden Ability, Golden Talent sealed card packs

local function PackCount()
	local total = 0
	for _, item in ipairs(PACKS) do
		total = total + (GetItemCount(item) or 0)
	end
	return total
end

local function PendingCount()
	if SkillCardUtil and SkillCardUtil.GetNumPendingCards then
		return SkillCardUtil.GetNumPendingCards() or 0
	end
	return 0
end

local function Busy(unlock)
	local reveal = unlock.MassRevealStatisticsFrame
	return (reveal and reveal:IsVisible()) or (SkillCardsUI and SkillCardsUI:IsWaitingToRevealMultiplePacks())
end

local function OpenAll()
	if SkillCardsUI and SkillCardsUI.SetWaitingForToOpenPacks then
		SkillCardsUI:SetWaitingForToOpenPacks(PackCount())
	end
	SendChatMessage(".openpacks", "SAY")
	if Timer and Timer.After then
		Timer.After(15, function()
			local reveal = SkillCardsFrame and SkillCardsFrame.UnlockFrame and SkillCardsFrame.UnlockFrame.MassRevealStatisticsFrame
			if SkillCardsUI and SkillCardsUI:IsWaitingToRevealMultiplePacks() and not (reveal and reveal:IsVisible()) then
				SkillCardsUI.waitingForToOpenPacks = nil
				SkillCardsUI:UnregisterEvent("PURCHASE_SEALED_CARD_RESULT")
			end
		end)
	end
end

StaticPopupDialogs["WILDCARD_OPEN_ALL_PACKS"] = {
	text = "Open all %d card packs, and every free pack their duplicates give?",
	button1 = YES,
	button2 = NO,
	OnAccept = OpenAll,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

local button

local function Refresh(unlock)
	local count = PackCount()
	if count > 0 and PendingCount() == 0 and not Busy(unlock) then
		button:Enable()
	else
		button:Disable()
	end
	button:SetText(count > 0 and ("Open all packs (" .. count .. ")") or "Open all packs")
end

local function Create()
	if button or not (SkillCardsFrame and SkillCardsFrame.UnlockFrame) then return end
	local unlock = SkillCardsFrame.UnlockFrame
	button = CreateFrame("Button", "WildcardCardsOpenAllButton", unlock, "UIPanelButtonTemplate")
	button:SetSize(170, 26)
	button:SetPoint("TOPRIGHT", unlock, "TOPRIGHT", -16, -16)
	button:SetFrameLevel(unlock:GetFrameLevel() + 10)
	button:SetScript("OnClick", function()
		StaticPopup_Show("WILDCARD_OPEN_ALL_PACKS", PackCount())
	end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Open all packs")
		GameTooltip:AddLine("Opens every card pack in your bags, and every free pack their duplicates give, until none are left. Duplicates are collected straight away; new cards are revealed here.", 1, 1, 1, true)
		if PendingCount() > 0 then
			GameTooltip:AddLine("Reveal your pending cards first.", 1, 0.3, 0.3, true)
		end
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", GameTooltip_Hide)
	local elapsed = 0
	button:SetScript("OnUpdate", function(_, delta)
		elapsed = elapsed + delta
		if elapsed < 0.5 then return end
		elapsed = 0
		Refresh(unlock)
	end)
	Refresh(unlock)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("CHAT_MSG_SYSTEM")
events:SetScript("OnEvent", function(_, event, message)
	if event == "CHAT_MSG_SYSTEM" then
		local opened = message and message:match("^Opened (%d+) card packs:")
		if opened and SkillCardsUI and SkillCardsUI:IsWaitingToRevealMultiplePacks() then
			SkillCardsUI.waitingForToOpenPacks = tonumber(opened)
		end
		return
	end
	Create()
end)
