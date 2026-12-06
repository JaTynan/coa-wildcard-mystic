## 3. House style (from the repository's own history)
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Evidence base: the 487 non-merge commits and 205 merged PRs on `main`, 30 Oct to 22 Nov 2026.

### Prose (docs, comments, PR text, messages to James)

- **Plain English, the "kitchen test":** would it make sense read aloud to a friend who plays but does not program?
- **What the player sees first**, then how it is done. CHANGES.md rows describe behaviour ("Bots without a
  resurrection raise dead group members after a fight"), not code.
- **Short sentences. No jargon without a few words of explanation.** If you must name a table or function, say what
  it does in the same sentence.
- **Measured numbers, with units and the conditions.** "24.6 s became 1.7 s in the test" (commit d802f8c). "Worst
  ticks of 2-5 seconds with 2 players on (median 36 ms)" (commit 6a3e017). Never "faster", "much better", "a lot".
- **Say what is not done.** "The pet-specials-give-energy part needs a hook ... and is not done" (commit aa674b7).
  Guesses are called guesses ("missing chances and sequences are best guesses, marked in each row's comment").
- **Old value next to the new one:** "150 yards (was the default 100)", "750 instead of 1,000".
- **Dates:** in prose and comments, day then short month: `22 Nov` (62 uses in `server-settings.txt`); add the year in
  a heading or where it could be unclear: `7 Nov 2026`. In tables and CSV columns, ISO: `2026-11-16`. The tracker's
  `tested` column starts with the ISO date: `2026-10-31 pass: <what happened>`.
- **Builds take about 3½ hours.** Never call a build slow, stuck or hung because it has run for hours (James's
  own instruction, not written in the repository; README's "about 1.5-3 hours" is out of date).
- **Spelling:** Australian/British, as the docs already use: honour, armour, customisation.
- **Numbers:** thousands with a comma (1,250); `sec`, `min`, `ms`, `yards`, `%` as CHANGES.md does.
- **For James on his phone:** the answer in the first line, at most about 12 short lines, no wide tables, no code
  unless he asked. The patch-night checker's reply shape (`.claude/agents/patch-night-checker.md`) is the model.

### Commit messages

What the history shows (not a rule anyone wrote down; follow it so the log stays readable):

- **Subject = "Area: what changed, in the player's or operator's words".** 305 of 487 subjects have this shape. The
  area is a thing a player or James would name: `Race kits:`, `Bots:`, `Build:`, `Settings:`, `Patch night:`,
  `AI chat:`, `Website:`, `Linux launcher:`, or the ability itself (`Plainsrunning:`, `Arcane Charge:`).
  Not used here: `feat:`, `fix(scope):` and similar prefixes.
- **Subjects may be long** when the detail matters (average 70 characters; 210 run past 72). Old and new values and
  setting names go in the subject: "View distance in the open world: 150 yards (was the default 100)".
- **No full stop at the end.** Sentence case.
- **Body = why, with the evidence, then what was checked.** Symptom with numbers or the exact error text, the cause,
  the change, how it was tested, what is left. Example to imitate: `git show -s 01159e2` (a start-up failure, its
  cause, the fix, "checked against the listed commits: checksums match and both apply cleanly").
- A one-line change that the subject fully explains may have no body (`git show -s 6c4bba6`).
- **End with the attribution lines your session was given** (the history ends each message with a `Co-Authored-By:`
  line and a `Claude-Session:` line).

Template B has the shape. See real ones with:
`git log origin/main --no-merges -8 --format='%h %s%n%b%n----'`.

### Pull request titles

Write the title **for players**: it is the line they read on the website (section 4). Good titles from history:

- "Dungeon finder: Find a Group works again" (#226)
- "Bots: 750 instead of 1,000 for now" (#217)
- "Triple mana regeneration while resting" (#189)

Titles that are fine for James but mean nothing to a player ("Fix the build: patch 90's includes end with a line
break", #210; "Settings: four new core options set on purpose", #230) are the ones that need a `Changelog:` line.
