## Recipe 8. Overflow and units
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** something works on small test data and fails at real sizes, or a figure is absurd or negative.

**Steps**
1. Write the largest real value each quantity can take (bytes of the whole client, milliseconds, rows x rows).
2. Write the type that holds it at each step, including the type the language picks for a literal.
3. Compare with 2,147,483,647 (signed 32-bit: just under 2 GB, or about 24.8 days in milliseconds).
4. Check units at every boundary: seconds or milliseconds, percent or fraction, per mille or percent.

**Worked example.** The friends' launcher computed progress with `[Math]::Max(1, $total)`. With an integer
literal PowerShell chose the `int` version, and the 46 GB install total (49.4 billion bytes, 23 times the
limit) overflowed it. The fix casts both sides to `double` (99f4fa7, PR #73). A small test folder could never
have shown it; only the sum finds it in advance. Sum: `wcalc.py overflow --gb 46`.
