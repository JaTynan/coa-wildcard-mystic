"""Points the in-game Report Bug window's "submitted" link at our GitHub instead of the CoA developers' repository.

The client's Help UI (Ascension_HelpUI, in one of the client's own archives) builds the link from a fixed upstream
URL plus the server's report number, and its Open button goes to Ascension's website. The issue number does not
exist yet when the server answers (the sign-up service files the issue within a minute), so the link becomes a
search of our repository for the report number, which the relay writes into every issue it files.

rebuild_client_patch.py calls files() with the client's archives and adds what it returns to patch-ZZW.MPQ, which
the client reads after every other archive. The client's own files are rewritten at build time on the VM and never
stored in the repository. If the client's text has changed so a replacement no longer fits, that file is left out
and the window keeps the client's own link.
"""

SEARCH = 'https://github.com/JaTynan/coa-wildcard-mystic/issues?q='
UPSTREAM = 'https://github.com/jealous-sound/azerothcore-wotlk-coa/issues/'
FOLDER = 'Interface\\AddOns\\Ascension_HelpUI\\BugReport\\'

REPLACEMENTS = {
    FOLDER + 'BugReportFrameMixin.lua': [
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


def files(read):
    """read(name) returns the client's own copy of a file (bytes) or None. Returns [(name, bytes)] and notes."""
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
        out.append((name, text.encode('utf-8')))
    return out, notes
