"""Fits the in-game Report Bug window to Wildcard: shorter form, automatic details, and a link to our GitHub.

The form drops the two questions the client can answer itself (where you are, and "is it gamebreaking", which the
Priority list already asks) and starts Priority at Medium. Each report then carries, below the player's text: the
character (name, level, race, class), zone, sub-zone and instance, group size, the current target with its NPC
number, the client's version line, the date patch-ZZW.MPQ was built, and the Wildcard addons loaded with their
versions. The client also fills in every category field now, not just the last one.

The "submitted" link:

The client's Help UI (Ascension_HelpUI, in one of the client's own archives) builds the link from a fixed upstream
URL plus the server's report number, and its Open button goes to Ascension's website. The issue number does not
exist yet when the server answers (the sign-up service files the issue within a minute), so the link becomes a
search of our repository for the report number, which the relay writes into every issue it files.

rebuild_client_patch.py calls files() with the client's archives and adds what it returns to patch-ZZW.MPQ, which
the client reads after every other archive. The client's own files are rewritten at build time on the VM and never
stored in the repository. If the client's text has changed so a replacement no longer fits, that file is left out
and the window keeps the client's own form and link.
"""

import time

SEARCH = 'https://github.com/JaTynan/coa-wildcard-mystic/issues?q='
UPSTREAM = 'https://github.com/jealous-sound/azerothcore-wotlk-coa/issues/'
FOLDER = 'Interface\\AddOns\\Ascension_HelpUI\\BugReport\\'
STAMP = '@WILDCARD_PATCH_BUILT@'
ADDONS = ('WildcardEnchants', 'WildcardMastery', 'WildcardAngler', 'WildcardCards',
          'WildcardCombatLogFix', 'CoABotUI', 'SquidBotsLite')

REPORT_HELPERS = """local function WildcardDefaultPriority(dropdown)
\tdropdown.selectedValue = Enum.BugReport.Priority.Medium
\tUIDropDownMenu_SetText(dropdown, BUG_REPORT_PRIORITY_MEDIUM or "Medium")
end

local function WildcardReportDetails()
\tlocal lines = {}
\tlocal race = UnitRace("player") or "?"
\tlocal class = UnitClass("player") or "?"
\ttinsert(lines, format("**Character:** %s, level %d %s %s", UnitName("player") or "?", UnitLevel("player") or 0, race, class))
\tlocal zone, subZone = GetRealZoneText() or "?", GetSubZoneText() or ""
\tlocal x, y, z, m = GetCurrentPlayerPosition()
\tlocal where = (subZone ~= "" and subZone ~= zone) and (zone .. ", " .. subZone) or zone
\ttinsert(lines, format("**Where:** %s (map %s at %.1f %.1f %.1f)", where, m or -1, x or 0, y or 0, z or 0))
\tlocal instance, instanceType, _, difficultyName, maxPlayers = GetInstanceInfo()
\tif instanceType and instanceType ~= "none" then
\t\ttinsert(lines, format("**Instance:** %s, %s (%s players)", instance or "?", difficultyName or "?", maxPlayers or "?"))
\tend
\tlocal raid, party = GetNumRaidMembers() or 0, GetNumPartyMembers() or 0
\ttinsert(lines, "**Group:** " .. (raid > 0 and ("raid of " .. raid) or party > 0 and ("party of " .. (party + 1)) or "solo"))
\tif UnitExists("target") then
\t\tlocal guid = UnitGUID("target") or ""
\t\tlocal kind = guid:sub(3, 5)
\t\tif UnitIsPlayer("target") then
\t\t\ttinsert(lines, "**Target:** a player")
\t\telseif kind == "F13" or kind == "F15" then
\t\t\ttinsert(lines, format("**Target:** %s (NPC %d)", UnitName("target") or "?", tonumber(guid:sub(7, 12), 16) or 0))
\t\telse
\t\t\ttinsert(lines, "**Target:** " .. (UnitName("target") or "?"))
\t\tend
\tend
\ttinsert(lines, "**Client patch built:** """ + STAMP + """")
\tlocal addons = {}
\tfor _, addon in ipairs({""" + ', '.join(f'"{a}"' for a in ADDONS) + """}) do
\t\tif IsAddOnLoaded(addon) then
\t\t\ttinsert(addons, addon .. " " .. (GetAddOnMetadata(addon, "Version") or "?"))
\t\tend
\tend
\ttinsert(lines, "**Addons:** " .. (#addons > 0 and table.concat(addons, ", ") or "none"))
\treturn table.concat(lines, "\\n")
end

"""

REPLACEMENTS = {
    FOLDER + 'BugReportFrameMixin.lua': [
        ('\t{ key = "IS_GAMEBREAKING", type = "oneline" },\n'
         '\t{ key = "LOCATION", type = "oneline", gps = true },\n', ''),
        ('function BugReportFrameMixin:OnLoad()', REPORT_HELPERS + 'function BugReportFrameMixin:OnLoad()'),
        ('UIDropDownMenu_Initialize(self.Priority, GenerateClosure(self.InitializePriorityDropDown, self))',
         'UIDropDownMenu_Initialize(self.Priority, GenerateClosure(self.InitializePriorityDropDown, self))\n'
         '\tWildcardDefaultPriority(self.Priority)'),
        ('UIDropDownMenu_SetSelectedValue(self.Priority, nil)\n\tUIDropDownMenu_SetText(self.Priority, '
         'BUG_REPORT_PRIORITY_INSTRUCTION)', 'WildcardDefaultPriority(self.Priority)'),
        ('fields = field:GetTextBlock(markdown).."\\n\\n"',
         'fields = fields .. field:GetTextBlock(markdown).."\\n\\n"'),
        ('body = body .. "\\n\\n" .. location .. "\\n" .. class .. "\\n" .. format(BUG_REPORT_VERSION,',
         'body = body .. "\\n\\n" .. WildcardReportDetails() .. "\\n" .. format(BUG_REPORT_VERSION,'),
        ('SendSystemMessage(format("Click to View: |cffFFFFFF|Hascensionweb:bugtracker/view/%1$s|h['
         + UPSTREAM + '%1$s]|h|r", reportID))',
         'SendSystemMessage(format("Your report will be on GitHub within a minute: |cffFFFFFF' + SEARCH
         + '%1$s|r", reportID))'),
        ('"' + UPSTREAM + '"..reportID', '"' + SEARCH + '"..reportID'),
    ],
    FOLDER + 'BugReport.xml': [
        ('OpenAscensionURL("bugtracker/view/"..self:GetParent().ReportID)',
         'Internal_CopyToClipboard("' + SEARCH + '"..self:GetParent().ReportID)\n'
         '                                SendSystemMessage("Link copied: paste it into your browser.")'),
        ('"' + UPSTREAM + '"..self:GetParent().ReportID', '"' + SEARCH + '"..self:GetParent().ReportID'),
    ],
}


def rewrite(text, replacements):
    for old, new in replacements:
        if text.count(old) != 1:
            return None
        text = text.replace(old, new)
    return text


def files(read, built=None):
    """read(name) returns the client's own copy of a file (bytes) or None; built is the patch's build time, shown in
    each report (default: now, server time). Returns [(name, bytes)] and notes."""
    built = built or time.strftime('%Y-%m-%d %H:%M server time')
    out, notes = [], []
    for name, replacements in REPLACEMENTS.items():
        data = read(name)
        if data is None:
            notes.append(f'{name}: not in the client, left out')
            continue
        text = rewrite(data.decode('utf-8'), replacements)
        if text is None:
            notes.append(f'{name}: the client text changed, left out')
            continue
        out.append((name, text.replace(STAMP, built).encode('utf-8')))
    return out, notes
