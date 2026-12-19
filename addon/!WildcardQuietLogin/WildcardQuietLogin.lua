-- A quiet login (James, 13 Dec 2026: "like 20 lines of addon spam" at every login). From the moment the UI loads
-- until 20 seconds after you enter the world, lines that addons print and server notices are held back, except the
-- weekly event, bot and player counts, party and group news, and anything that looks like an error or warning.
-- Channel join notices are always held. Only the main chat window is touched, never the combat log. An addon line
-- printed in the same frame as a chat event slips through, unless it is one of the bot addon and server banners in
-- DROP (James, 19 Dec 2026: players do not need the CoA Bots, AzerothCore, SquidBots Lite or CoA Bots UI lines),
-- which are held even when a keep pattern matches. The folder name starts with "!" so the addon loads before the
-- others and sees their load-time prints. Every DROP pattern is anchored to the start of the line, so chat from
-- people, which the client prefixes with a channel or name, never matches. The rename (19 Dec) started a new saved
-- variables file, so /loginmsgs off had to be set again.
-- Chat from people (say, whispers, party, guild, channels and so on) is never held. When the window closes, one line
-- says how many were held; /loginmsgs shows them, /loginmsgs off turns the filter off for the account (on again with
-- /loginmsgs on).

local WINDOW_SECONDS = 20
local MAX_HELD = 100

local KEEP = {
	"this event", "weekly event", "week's event",
	"%d+%s+%a*%s*bots?", "bots?[%a%s]*:%s*%d", "playerbot", "players? online",
	"part[yi]", "group", "raid", "leader", "invit", "loot", "difficulty",
	"error", "fail", "cannot", "can't", "not found", "missing", "outdated", "warning", "invalid",
}

local DROP = {
	"^coa bots v%d", "^%[coabotui", "^squidbots lite:", "^azerothcore", "^welcome to an azerothcore",
	"^this server runs on azerothcore",
}

local HELD_EVENTS = {
	CHAT_MSG_SYSTEM = true,
	CHAT_MSG_CHANNEL_NOTICE = true,
	CHAT_MSG_CHANNEL_NOTICE_USER = true,
}

local PASSED_EVENTS = {
	"CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_WHISPER",
	"CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
	"CHAT_MSG_RAID_WARNING", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_CHANNEL", "CHAT_MSG_BATTLEGROUND",
	"CHAT_MSG_BATTLEGROUND_LEADER", "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE",
	"CHAT_MSG_MONSTER_WHISPER", "CHAT_MSG_MONSTER_PARTY", "CHAT_MSG_RAID_BOSS_EMOTE", "CHAT_MSG_RAID_BOSS_WHISPER",
	"CHAT_MSG_LOOT", "CHAT_MSG_MONEY", "CHAT_MSG_SKILL", "CHAT_MSG_COMBAT_XP_GAIN", "CHAT_MSG_COMBAT_HONOR_GAIN",
	"CHAT_MSG_COMBAT_FACTION_CHANGE", "CHAT_MSG_TRADESKILLS", "CHAT_MSG_OPENING", "CHAT_MSG_PET_INFO",
	"CHAT_MSG_COMBAT_MISC_INFO", "CHAT_MSG_BG_SYSTEM_NEUTRAL", "CHAT_MSG_BG_SYSTEM_ALLIANCE",
	"CHAT_MSG_BG_SYSTEM_HORDE", "CHAT_MSG_ACHIEVEMENT", "CHAT_MSG_GUILD_ACHIEVEMENT", "CHAT_MSG_AFK", "CHAT_MSG_DND",
	"CHAT_MSG_IGNORED", "CHAT_MSG_RESTRICTED", "CHAT_MSG_FILTERED", "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE",
	"CHAT_MSG_CHANNEL_LIST",
}

local quiet = true
local held = {}
local heldCount = 0
local fromEventAt

local function Settings()
	WildcardQuietLoginDB = WildcardQuietLoginDB or {}
	return WildcardQuietLoginDB
end

local function Plain(text)
	return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1"))
end

local function Dropped(text)
	local plain = Plain(text):lower():gsub("^%s+", "")
	for _, pattern in ipairs(DROP) do
		if plain:find(pattern) then return true end
	end
	return false
end

local function Wanted(text)
	if Dropped(text) then return false end
	if text:lower():find("|cffff[0-5]%x[0-5]%x") then return true end
	local plain = Plain(text):lower()
	for _, pattern in ipairs(KEEP) do
		if plain:find(pattern) then return true end
	end
	return false
end

local lastHeld, lastHeldAt

local function Hold(text)
	local now = GetTime()
	if text == lastHeld and now == lastHeldAt then return end
	lastHeld, lastHeldAt = text, now
	heldCount = heldCount + 1
	if #held < MAX_HELD then
		held[#held + 1] = text
	end
end

local function Holding()
	return quiet and not Settings().off
end

local function OnHeldEvent(_, event, message)
	fromEventAt = GetTime()
	if Holding() and type(message) == "string" and (event ~= "CHAT_MSG_SYSTEM" or not Wanted(message)) then
		Hold(message)
		return true
	end
end

local function OnPassedEvent()
	fromEventAt = GetTime()
end

for event in pairs(HELD_EVENTS) do
	ChatFrame_AddMessageEventFilter(event, OnHeldEvent)
end
for _, event in ipairs(PASSED_EVENTS) do
	ChatFrame_AddMessageEventFilter(event, OnPassedEvent)
end

local originals = {}

local function Hook(frame)
	if not frame or originals[frame] then return end
	local original = frame.AddMessage
	originals[frame] = original
	frame.AddMessage = function(self, text, ...)
		if Holding() and type(text) == "string" and Dropped(text) then
			Hold(text)
			return
		end
		if fromEventAt == GetTime() then
			return original(self, text, ...)
		end
		if Holding() and type(text) == "string" and not Wanted(text) then
			Hold(text)
			return
		end
		return original(self, text, ...)
	end
end

Hook(DEFAULT_CHAT_FRAME)

local function Say(text)
	local frame = DEFAULT_CHAT_FRAME
	;(originals[frame] or frame.AddMessage)(frame, "|cffffd100Wildcard:|r " .. text)
end

local function EndWindow()
	if not quiet then return end
	quiet = false
	if heldCount > 0 then
		Say(heldCount .. " login messages hidden. /loginmsgs shows them.")
	end
end

local timer = CreateFrame("Frame")
timer:Hide()
timer:SetScript("OnUpdate", function(self, elapsed)
	self.left = self.left - elapsed
	if self.left <= 0 then
		self:Hide()
		EndWindow()
	end
end)
timer:RegisterEvent("PLAYER_ENTERING_WORLD")
timer:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	self.left = WINDOW_SECONDS
	self:Show()
end)

SLASH_WILDCARDQUIETLOGIN1 = "/loginmsgs"
SlashCmdList.WILDCARDQUIETLOGIN = function(arg)
	arg = (arg or ""):lower():match("^%s*(.-)%s*$")
	if arg == "off" then
		Settings().off = true
		Say("login messages are no longer hidden. /loginmsgs on hides them again.")
	elseif arg == "on" then
		Settings().off = nil
		Say("login messages are hidden again from your next login.")
	elseif #held == 0 then
		Say("no login messages were hidden this session.")
	else
		Say("login messages hidden this session (" .. heldCount .. "):")
		local frame = DEFAULT_CHAT_FRAME
		local add = originals[frame] or frame.AddMessage
		for _, text in ipairs(held) do
			add(frame, text)
		end
	end
end
