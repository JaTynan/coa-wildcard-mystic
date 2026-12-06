## 4. Choosing anchors
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


The anchor is the only thing tying your code to code that changes every week. Between the two newest cores
1,403 files differ and every one of our anchors still fits; against the three-week-old .83 core 29 of 56 scripts
fail. A good anchor fails when, and only when, the code it depends on has really changed.

Rules:

1. **Short**: one to three lines. Every extra character is another thing upstream can change.
2. **Unique**: exactly one match in the file. Check before you write the script:
   `grep -c -F 'your anchor line' <kept workspace>/core/path/to/File.cpp`.
3. **Structural**: a function's opening line, a registration line, a declaration, an include. Not a comment, not
   wrapped argument lists, not a list of values.
4. **Close to the thing you depend on.** If your code needs variable `m` to be in scope, the anchor should be the
   line that proves it is.
5. **Say what it is** in `$what`, in words a non-programmer can read in a build log.

| Verdict | Real anchor | Why |
|---|---|---|
| Good | `'        Array<uint32, 50> Slots;'` (94) | one line, and it is the very thing being changed: if upstream fixes the limit itself, the patch stops fitting and can be deleted, as CHANGES.md intends |
| Good | ``"void AddSC_AscensionAdventurerCache()`n{`n"`` (22 scripts) | a function opening; survives its own edits, so many scripts share it |
| Good | ``"    new DungeonClearLateJoinerScript();`n"`` (90) | a registration line with its indentation |
| Fragile, and it broke | ``"bool Unit::CanDefendDuringChannel() const`n{`n"`` (60) | upstream added a parameter to the signature. Commit c4b6718 made the script accept either form ahead of the release |
| Fragile, and it breaks | `'id == 271942 \|\| id == 275097;'` (65) | a list of spell ids that upstream extends; it does not fit the .83 core |
| Fragile, and it broke | "exactly 3 occurrences of `victim->IsNonMeleeSpellCast(false, false, true)`" (60, before c4b6718) | counting repeats of a common expression |
| Fragile | the comment `//called when player lists his received mails` inside an anchor (85) | comments get reworded or removed |
| Fragile | whole wrapped statements and lambdas (20: three lines of `HasReadyAbility(...)`) | re-wrapping the same code breaks it |
| Different failure | a new file written into `core/modules/mod-playerbots/src/Ai/Coa/Social/` (96) | the folder does not exist in SQUID v2.9.4: a path error, not an anchor error |

What upstream changes most, from this repository's own failures: function signatures gaining parameters
(c4b6718), lists of ids and allowlists (65), whole files and folders appearing or moving between SQUID versions
(96), and method names (`IsHeadless` became `IsBot`, script 10).
