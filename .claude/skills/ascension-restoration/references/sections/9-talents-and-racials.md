## 9. Talents and racials
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Talents are restored the same way, in `patches/55-talent-fixes.ps1` plus `sql/enchants/140-talent-fixes.sql`
(one shipped so far: Backdraft, issue #152). Racials are James's own designs (`docs/race-kits.md`), built with
the same machinery: one patch per racial and our own spells generated into `150-custom-spells.sql`.
Issues #148-#151 are open with no fix (as read from the GitHub issue page on 22 Nov, not re-checked through the
API; all opened 14 Nov by JaTynan, labels talent + warlock): #148 Demonic Recurrence (272730) does nothing; #149
Demonic Persistence (276506) does nothing; #150 Nemesis (63123): no second Hand of Gul'dan cast; #151 Master
Summoner (18710): Wild Imps do not last longer.

The Backdraft worked example, a "how you would start" plan for each open issue, and the racial file map:
[references/talents-racials-and-open-issues.md](../talents-racials-and-open-issues.md) (read it when the
broken thing is a talent or racial, or you pick up one of those issues).
