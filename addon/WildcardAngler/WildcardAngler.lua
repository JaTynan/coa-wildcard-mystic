-- Wildcard Angler: the fish journal. Data.lua (generated) lists every zone's trophies; the server whispers what this
-- character has caught as addon messages with prefix "WCAJ": "B", then "C:<item>,...", "F:<zone>=<catches>,...",
-- "R:<rank thresholds>,...", "K:<fishing skill with gear>" and "E". The addon asks with "REQ" after loading.
-- Without the server part, the journal shows every trophy as not caught.

local PREFIX = "WCAJ"
local GOLD, GREEN, GREY, BLUE = "|cffffd100", "|cff40ff40", "|cff808080", "|cff66ccff"
local RANK_NAMES = { "Stranger", "Visitor", "Regular", "Local", "Native" }
local thresholds = { 0, 50, 150, 400, 1000 }
local ROWS = 19

local caught, familiarity, skill = {}, {}, 0
local incoming

local function RankName(catches)
	local name = RANK_NAMES[1]
	for index, threshold in ipairs(thresholds) do
		if catches >= threshold and RANK_NAMES[index] then name = RANK_NAMES[index] end
	end
	return name
end

local function Parse(message)
	if message == "B" then
		incoming = { caught = {}, familiarity = {}, skill = 0, thresholds = { 0 } }
		return false
	end
	if not incoming then return false end
	if message == "E" then
		caught, familiarity, skill = incoming.caught, incoming.familiarity, incoming.skill
		if #incoming.thresholds > 1 then thresholds = incoming.thresholds end
		incoming = nil
		return true
	end
	local tag, body = message:match("^(%a):(.*)$")
	if tag == "C" then
		for item in body:gmatch("%d+") do incoming.caught[tonumber(item)] = true end
	elseif tag == "F" then
		for zone, catches in body:gmatch("(%d+)=(%d+)") do incoming.familiarity[tonumber(zone)] = tonumber(catches) end
	elseif tag == "R" then
		for threshold in body:gmatch("%d+") do table.insert(incoming.thresholds, tonumber(threshold)) end
	elseif tag == "K" then
		incoming.skill = tonumber(body) or 0
	end
	return false
end

local function FishText(fish)
	local text = fish.name
	if fish.when then text = text .. " (" .. fish.when .. ")" end
	if fish.gate then
		text = text .. " (" .. fish.gate .. (skill >= fish.gate and "" or (", you " .. skill)) .. ")"
	end
	return (caught[fish.item] and GREEN or GREY) .. text .. "|r"
end

local function ZoneDone(zone)
	for _, fish in ipairs(zone.fish) do
		if not caught[fish.item] then return false end
	end
	return true
end

local function Counts(continent)
	local got, all, zones, done = 0, 0, 0, 0
	for _, zone in ipairs(WildcardAnglerData.zones) do
		if not continent or zone.continent == continent then
			zones = zones + 1
			if ZoneDone(zone) then done = done + 1 end
			for _, fish in ipairs(zone.fish) do
				all = all + 1
				if caught[fish.item] then got = got + 1 end
			end
		end
	end
	return got, all, done, zones
end

-------------------------------------------------------------------------- The journal window
local frame, title, summary, rows, tabs
local page = 1

local function Refresh()
	if not frame or not frame:IsShown() then return end
	for i, tab in ipairs(tabs) do
		if i == page then tab:LockHighlight() else tab:UnlockHighlight() end
	end
	local shown = 0
	if page <= #WildcardAnglerData.continents then
		local got, all, done, zones = Counts(page)
		summary:SetText(string.format("%s: %d of %d trophies, %d of %d zones. Fishing %d.",
			WildcardAnglerData.continents[page], got, all, done, zones, skill))
		for _, zone in ipairs(WildcardAnglerData.zones) do
			if zone.continent == page and shown < ROWS then
				shown = shown + 1
				local catches = familiarity[zone.id] or 0
				local parts = {}
				for _, fish in ipairs(zone.fish) do parts[#parts + 1] = FishText(fish) end
				rows[shown].head:SetText(string.format("%s%s|r  %s%s, %d catches|r%s", GOLD, zone.name, BLUE,
					RankName(catches), catches, ZoneDone(zone) and ("  " .. GREEN .. zone.title .. "|r") or ""))
				rows[shown].fish:SetText(table.concat(parts, "   "))
			end
		end
	else
		summary:SetText("Legends: the two capital catfish.")
		for _, legend in ipairs(WildcardAnglerData.legends) do
			shown = shown + 1
			rows[shown].head:SetText(GOLD .. legend.where .. "|r")
			rows[shown].fish:SetText((caught[legend.item] and GREEN or GREY) .. legend.name .. "|r")
		end
	end
	for i = shown + 1, ROWS do
		rows[i].head:SetText("")
		rows[i].fish:SetText("")
	end
end

local function Build()
	frame = CreateFrame("Frame", "WildcardAnglerFrame", UIParent)
	frame:SetSize(720, 560)
	frame:SetPoint("CENTER")
	frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 } })
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetScript("OnShow", Refresh)
	tinsert(UISpecialFrames, "WildcardAnglerFrame")

	title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	title:SetPoint("TOP", 0, -18)
	title:SetText("Fish Journal")
	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -6, -6)

	tabs = {}
	local names = { WildcardAnglerData.continents[1], WildcardAnglerData.continents[2], "Legends" }
	for i, name in ipairs(names) do
		local tab = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
		tab:SetSize(150, 22)
		tab:SetPoint("TOPLEFT", 20 + (i - 1) * 156, -44)
		tab:SetText(name)
		tab:SetScript("OnClick", function() page = i; Refresh() end)
		tabs[i] = tab
	end

	summary = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	summary:SetPoint("TOPLEFT", 22, -74)

	rows = {}
	for i = 1, ROWS do
		local head = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		head:SetPoint("TOPLEFT", 22, -94 - (i - 1) * 24)
		head:SetJustifyH("LEFT")
		local fish = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		fish:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 12, -1)
		fish:SetJustifyH("LEFT")
		rows[i] = { head = head, fish = fish }
	end
	frame:Hide()
end

-------------------------------------------------------------------------- Wiring
local function Request()
	SendAddonMessage(PREFIX, "REQ", "WHISPER", UnitName("player"))
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("CHAT_MSG_ADDON")
events:SetScript("OnEvent", function(_, event, prefix, message, channel, sender)
	if event == "CHAT_MSG_ADDON" then
		if prefix == PREFIX and channel == "WHISPER" and sender == UnitName("player") and Parse(message or "") then
			Refresh()
		end
	else
		Request()
	end
end)

SLASH_WILDCARDANGLER1 = "/angler"
SLASH_WILDCARDANGLER2 = "/fishjournal"
SlashCmdList.WILDCARDANGLER = function()
	if not frame then Build() end
	if frame:IsShown() then frame:Hide() else frame:Show() end
	Request()
end
