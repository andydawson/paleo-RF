**Verdict.** Revise before relying on the source attribution; the headline gap is supported.

**Benefit.** This note helps Andria explain which monthly calibration differences produce the hemlock forcing gap.

**Hand check.** Two equal-area cells with weights `(0,1)`, all-days forcing `(0,0)`, snow-free `(-2,0)` and snowy `(0,-4)` give mixed forcing `(-2,-4)`. The regional gap is **−3**, with shares **−1 and −2**. The note’s summary instead produces **−0.5 and −1**. Its cellwise assertion still passes.

**Findings.**

1. **Blocker — [note:99](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-gap/docs/cc/2026-12-12_hemlock_snow_mix_gap_by_month.md:99).** Within `summarise()`, `all_days`, `snowy` and `snow_free` become regional means before the share calculations use them. Those calculations therefore multiply regional means, losing the spatial association between snow weight and forcing. Evidence: March’s shares sum to **3.63**, versus gap **3.60**; December’s sum to **−0.71**, versus **−0.75**—beyond rounding. Calculate both shares before overwriting the source columns; regenerate their totals and revisit the source attribution and correction. Reordering existing lines has **net zero line cost**.

2. **Should-fix — [note:34](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-gap/docs/cc/2026-12-12_hemlock_snow_mix_gap_by_month.md:34).** “Stronger darkening” reverses the interpretation. The negative HadGEM3 kernel converts brightening into cooling. The CSV’s June simulated albedo changes are **+0.01567** snow-free versus **+0.00935** all-days. Replace “darkening” with “brightening” or “cooling”; **net zero lines**. Check against those albedo columns and script 8’s sign convention.

3. **Should-fix — [note:59](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-gap/docs/cc/2026-12-12_hemlock_snow_mix_gap_by_month.md:59).** The seasonal correction remains misleading. March–May gaps sum to **+1.33 W/m²**: March offsets April–May cooling. December–March sum to **+0.50**, so attributing the negative gap broadly to “snowy months” is unsupported. Replace seasonal labels with named monthly contributions and offsets, separating these from the corrected source attribution; **net zero lines**. Verify using the saved monthly gaps.

**What the proposed verification misses.** Line 97 checks before the faulty aggregation. Check that unrounded shares sum to the gap for every month and annually; the two-cell example exposes the defect.

**Questions for Chris or Andria.** None needed to repair these errors.

**Not worth doing.** Two extensions dropped: new fit-comparison and uncertainty analyses. At line 37, “similar regional forcing” states the demonstrated result more precisely than “nearly the same fit.”

**Not checked.** Binary cell-level outputs and corrected shares were not recomputed. CSV annual means verify **−0.832934**, **−1.202584**, and gap **−0.369650**; coefficient entries and June’s 1.3-SE calculation agree.

Files read: note, rules/contract/questions, relevant code/configs/tests, MOD10CM CSV/provenance, four run configs, hemlock CSV/record; tools: read-only shell, arithmetic, delegated read-only check; no R or writes.