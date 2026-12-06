## Recipe 7. Growth arithmetic
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** a file, table or log is far bigger than it should be.

**Steps**
1. Get two sizes and the number of write cycles between them.
2. Decide the shape: **adding** (a fixed amount per cycle) or **multiplying** (part of the content multiplies
   each cycle, so size roughly doubles). Divide growth by cycles: 21.8 MB over 16 writes would be 1.4 MB
   appended per write, which nothing in a settings script does. So it multiplies.
3. Find what is multiplied, solve for the seed, predict what the content must look like, then open the file.

**Worked example (22 Nov).** `playerbots.conf` went from 240 KB to 22 MB after 16 writes (ba59783, PR #229).
Windows PowerShell read the UTF-8 file as Windows-1252 and wrote it back as UTF-8: ASCII is unchanged, each
non-ASCII byte becomes 2 or 3 bytes per write. At x2 per write, 16 writes multiply by 65,536, so about 340
bytes of non-ASCII text at the start (an en dash, a Cyrillic addon prefix) explain all 22 MB: at most 0.15% of
the file. Predictions that held: one SQUID value with that prefix no longer matched, and undoing the same step
restored the file exactly ("back to 243 KB, every restored line identical to the .dist"). Sum:
`wcalc.py mojibake`.
