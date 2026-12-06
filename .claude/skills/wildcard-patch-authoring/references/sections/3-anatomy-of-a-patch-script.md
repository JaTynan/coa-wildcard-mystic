## 3. Anatomy of a patch script
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`patches/94-dungeon-finder-join-limit.ps1`, whole but for its shortened header comment, with what each part is for:

```powershell
# Find a Group did nothing (James, 21 November). The client asks to join with every dungeon in the chosen type: a
# ... (header: the symptom, who reported it and when, the cause, what the patch changes, any setting) ...
# Run by the build from the workspace root. Throws if the anchor is gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'                    # every error ends the script, so the build stops

function Edit-Core($file, $anchor, $replacement, $what) {      # the helper, defined again in each script
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"     # whole file as one string, line endings to LF
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) { throw "Core changed: $what was not found exactly once in $file" }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: the dungeon finder accepts up to 255 dungeons in one join request"   # shows in the build log
Edit-Core 'core/src/server/game/Server/Packets/LFGPackets.h' '        Array<uint32, 50> Slots;' `
    '        Array<uint32, 255> Slots;   // Wildcard: Random Classic Dungeon sends up to 126' 'the LFGJoin slot limit'
```

The larger scripts repeat that with three kinds of edit (read `patches/90-dungeon-clear-auto-start.ps1` or
`93-group-xp.ps1` as the model):

| Edit | Anchor | Replacement |
|---|---|---|
| Add an include | an existing `#include "X.h"` line with its line break | the anchor + your includes, **each ending in a line break** |
| Add a class or helper functions | the first line of an existing function, e.g. ``"void AddSC_dungeon_clear_module()`n{`n"`` | your code + the anchor (your code lands in front of it) |
| Register the class | an existing registration line, e.g. ``"    new DungeonClearLateJoinerScript();`n"`` | the anchor + your `new ...();` line |

PowerShell you need and no more:

- `` `n `` inside double quotes is a line break; inside single quotes nothing is special.
- `@'` ... `'@` is a **here-string**: literal text over several lines. The closing `'@` must start its line. The
  text does **not** end with a line break: if the last line must be a complete line, leave an empty line before
  `'@` (the 21 November build failure, section 8).
- An argument that is an expression needs brackets: `Edit-Core $file $a ($a + @' ... '@) 'what'`.
- `.Replace(old, new)` replaces **every** occurrence. That is why the check is "exactly once".

### The Edit-Core contract

`Edit-Core $file $anchor $replacement $what` (scripts 83-88 and 90-96, word for word the same but for the first
words of the error):

- `$file`: path from the workspace root. It must exist (a missing folder gives a PowerShell path error, not an
  anchor error).
- `$anchor`: literal text, matched case-sensitively, that must occur **exactly once** in the file after its line
  endings are turned into LF. Zero or two matches throws.
- `$replacement`: the text that takes the anchor's place. To insert, include the anchor in it.
- `$what`: plain words naming the place ("the mailbox listing in WorldSession::HandleGetMailList"). It is all a
  reader of a failed build log gets: `Core changed: <what> was not found exactly once in <file>`. Use
  `SQUID changed:` when the file is in mod-playerbots (script 96 does). All anchor error texts in use:
  `Core changed:`, `CoA changed:`, `SQUID changed:`, `SQUID's bots changed:` (script 87), `mod-ollama-chat
  changed:`, and `Battleground Spoils part missing or core changed` (script 40).
- The file is written back whole, LF only, no byte added at the end.
- The anchor itself is **not** LF-normalised. The repository stores scripts with LF, so a multi-line here-string
  anchor matches. Save a script with Windows line endings and that anchor never matches: tested on 2026-11-22, a
  CRLF copy of script 95 failed with a misleading "Core changed". Keep scripts LF.

Older scripts do the same job differently; do not copy their weaker forms into new work:

| Scripts | Form | Note |
|---|---|---|
| 10-82 (most) | `& { ... }` blocks with inline `Get-Content` / check / `Set-Content`; errors `Core changed:`, `CoA changed:`, `SQUID changed:`, `mod-ollama-chat changed:` | 44 checks are `.Contains(...)`: "at least once", so a second match would be replaced too |
| 45, 49 | `Edit-Anchored $file $old $new $what` | as Edit-Core, and it also LF-normalises the anchor |
| 66 | `Edit-Anchored $file @( ,@(old, new) )` | a list of pairs for one file |

**Proposed practice (not yet adopted by James):** new scripts define and use `Edit-Core` exactly as 83-96 do,
never a `.Contains` check. Purpose: one error format and a real uniqueness check. Motivation: `.Replace` changes
every match, and an anchor that has become two places after a core update would be edited twice without a word.

The full per-script table (style, files, dependencies, companions) is `references/patch-catalogue.md`: read it
before you add to an existing script or anchor in a file another script already edits.
