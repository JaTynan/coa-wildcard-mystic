## 5. Client patch
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Read `references/client-patch.md` before building or changing it: each builder's exact usage, inputs and outputs,
the crash lesson, the test checklist.

- `patch-ZZW.MPQ` is an archive in the client's `Data` folder that overrides the client's spell list (it sorts
  after `patch-T.MPQ`, the list this realm type reads, so it wins).
- **It is built from the client's own files and is never published.** No `.mpq`, `.dbc` or `.blp` file, and no
  verbatim client tooltip text, may enter this repository. Only the builders and our own data are here.
- It carries: the 1,206 enchant spells this realm's list lacked (copied from the Area 52 list), our own spells
  (ids 9990001-9990068), racial changes the client must agree with, our icon rows, and optional visuals and charges.
- **The class-family crash (7 Nov, `dc2a5da`)**: added spells that kept their class family and flags crashed the
  character-creation screen. The builder zeroes them. After any patch change, open character creation first.
- `client-patch/custom_spells.py` is the single source for our spells in BOTH places. It prints
  `sql/enchants/150-custom-spells.sql`, which is therefore a **generated file: never edit it by hand**.
- It reaches friends by a manual copy to `F:\CoAClient\Data\` on the VM, then the normal manifest sync.
