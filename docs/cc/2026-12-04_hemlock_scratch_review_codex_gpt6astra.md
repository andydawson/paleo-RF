What this is: Astra's ultra-effort review of the scratch hemlock comparison script (all-days vs snowy vs snow-free). Who wrote it: Astra (OpenAI Codex, gpt-6-astra), 4 December 2026, read-only.

**Verdict.** The arithmetic is conditionally sound; cell completeness remains unverified, and the interpretation needs narrowing.

**Benefit.** This comparison shows whether separating snow states changes the modelled hemlock-decline forcing.

**Hand check.** Illustrative January: two ice-free cells have areas 1 and 2, and albedos 0.30→0.29→0.28→0.27 and 0.30→0.31→0.32→0.33. With kernel −1 W m⁻² per percentage point, their steps are (+1,+1,+1) and (−1,−1,−1). [hemlock3.R:18](/tmp/claude-1000/-home-expert-Documents-contracting-Andria-paleo-RF/912627b7-1f54-4406-9a56-dc38e8ab3d9e/scratchpad/hemlock3.R:18) gives \(3(3-6)/9=-1\), agreeing with the area-weighted cell sums, \((3-6)/3=-1\).

`rf_hadgem_veg_part` correctly equals \(100K(\alpha_y-\alpha_o)(1-f_o)\): vegetation change on the older ice-free share, using HadGEM’s all-sky TOA kernel, level 1. Glacier albedo does not enter. These are regional W m⁻², not global means or accumulated energy. The box is longitude [−80,−66), latitude [40,48).

**Findings.**

- **Should-fix — hemlock3.R:11–20:** common *cell-steps* correctly align participating runs, including the two-run July/August comparison. They do not establish complete three-step histories. Forcing NAs disappear before intersection; area NAs propagate. The output counts only 5500 BP. Multiplying by three reproduces summed step means when their area denominators match; identical cells suffice. Verify identities and areas at all three steps. Replace the shortcut with existing complete-period summation; added wrapper lines are estimated below.
- **Should-fix — packet interpretation, hemlock3.out:** January warming diminishes descriptively, but snowy March warms (+0.51), as does all-days April (+0.29). May/June cool throughout; July/August lack snowy estimates. A winter mixture’s sign is **undetermined**: spatially varying weights cannot be applied to regional averages, and changing weights between slices adds a snow-change contribution. Mix albedos per cell and slice before differencing. This needs replacement wording, approximately no net lines.
- **Should-fix before strong inference — scripts/6_prediction_model.R:55–79:** forcing uses means of 100 simulated responses, not deterministic predictions. Equal seeds ensure repeatability, not negligible Monte Carlo error; month-specific seeds prevent omitted months shifting other streams. Compare saved deterministic predictions before interpreting near-zero winter signs. Lines 25–26 correctly calculate \(\sqrt{V_{ST,ST}+V_{ET,ET}-2V_{ST,ET}}\), but this describes a domain-wide logit exchange at fixed OL, not northeast forcing uncertainty. Changed training geography, location–cover confounding and OL changes are alternative explanations; sparse snowy evergreen support remains a hypothesis.

**What verification misses.** PASS reports do not test this comparison. Through `tools/verify_change.R`, check unequal areas, a missing/NA step, configured July/August absence, and real cell identities/areas. Reuse the existing ice-free endpoint telescoping check.

**Repository implementation — proposal only.** Add `tools/compare_snow_hindcasts.R`, reusing `R/regions.R`, `assign_forcing_periods()` and `period_cell_months()`: sum complete cell histories, intersect across participating runs, then area-average. Save counts, areas, contrasts and input provenance. The CV tool requires identical calibration tables/months; the contrast explorer answers a different question, and script 10 reports different groupings. Estimate: tool +100; `tests/test_hindcast_comparison.R` +30; verification spec +20; README, plan/changelog and report +60: **+210/−0 lines**. Chris’s approval is required before implementation.

**Questions for Chris or Andria.** Approve this narrow tool, or retain exploratory status? Meanwhile retain the requested 6→4.5 ka interval; its scientific choice remains open in question §6.

**Not worth doing.** General frameworks, refits, or speculative guards.

**Not checked.** Exact RDS reproduction, complete 83-cell support, deterministic agreement, training-support explanation.

Files read: rules, README, contract/questions, scratch script/output, relevant pipeline/helpers/tests, specs and run records; tools: read-only shell and delegated inspection; no R, web or writes.