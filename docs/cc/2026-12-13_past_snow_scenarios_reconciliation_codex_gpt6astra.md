**Verdict.** Do not build the proposed ramp now. Fixed-snow comparisons are useful; they do not fulfil the brief’s age-varying objective.

**Benefit.** Establish how snow assumptions affect the paper’s forcing without misidentifying prescribed snow change as vegetation change.

**Hand check.** Fable’s example agrees with the code: weights 0.545852→0.510917 give mixed albedo change **0.019039 = 0.025852 vegetation − 0.006812 snow**. At −1 W m⁻² per 0.01 albedo, forcing is −1.904 W m⁻². `R/differences.R:143` assigns both terms to “vegetation.”

**Findings—reconciliation.**

1. **AGREE partly; blocker for vegetation-only interpretation.** Withdraw my proposed ramp/table package. However, **DISAGREE** that its benefit is necessarily zero: combined vegetation/snow sensitivity is explicitly contemplated in `docs/cc/2026-12-12_past_snow_scenarios_brief.md:7,40`. The intended quantity remains **UNRESOLVED**. Fable’s “ten times” estimate compares a cell-month illustration with regional, annually averaged periods; it is not an established magnitude.

   The fixed-weight row identity **is correct**, including ice components, with identical support, ice and kernels: `R/snow_mixing.R:52`, `R/differences.R:143`, `scripts/8_radiative.R:111`. Spatially varying weights cannot generally blend already aggregated totals; `scripts/9_forcing_barplot.R:175` also changes denominators with missingness. Existing snowy totals cover ten months, not an annual ten-snowy-plus-two-free scenario (`R/snow_mixing.R:35`). Fix: qualify the comparison; no code.

2. **AGREE; simplification.** If Chris chooses the artificial ramp, compute it after `R/snow_mixing.R:50`; replicated age tables, provenance product, catalogue entry and age matching are unnecessary. Fable’s approximately +13 code/test lines are not a complete task cost: disclosures and verification still need costing. No addition approved here.

3. **AGREE; should-fix interpretation, no code.** Independently counted: **7/83** northeast snowy observations in May; **0/83** in June and September. Matching input/calibration checksums establish applicability to the current run (`docs/cc/2026-11-01_refit_runs_log.md:226`). These are locally unsupported predictions, not models without data anywhere. Increased weights amplify that extrapolation.

4. **AGREE on omitted HadCM3; qualify TraCE.** [Hopcroft et al. (2026)](https://agupubs.onlinelibrary.wiley.com/doi/full/10.1029/2025GL118518) includes Andria; its [deposit](https://zenodo.org/records/16748474) covers **10–0 ka**, with temperature/land-use files, not established monthly snow. [TraCE lists FSNO](https://gdex.ucar.edu/datasets/d651050/filelist/131/?fl=glade) under **decadal averages**; monthly suitability remains unverified, exactly as the October record states at `:128`. Rechecked [Barnes–Roy](https://agupubs.onlinelibrary.wiley.com/doi/full/10.1029/2010JG001428) and [Ghimire](https://wordpress.clarku.edu/wp-content/uploads/sites/22/2015/01/Ghimire_GRL_2014_GlobalAlbedoChange_RadiativeForcing_LandCoverChange.pdf) support fixed-snow comparisons, not the ramp.

**What verification misses.** AGREE: drop the replicated-age run and duplicate telescoping check; retain the existing check (`tools/compare_hemlock_snow.R:92`). If a ramp is approved, verify modern/oldest endpoints on common support, July/August exceptions, and the hand decomposition above. Endpoint agreement cannot validate intervening history. Saved-draw mixing moves no random stream; anchors prove preservation only.

**Minimal agreed interim plan.** Build nothing: every implementation/test/record change listed in the design’s lines 34–52 is **+0/−0**; architectural additions: **none**. Main session saves this report only, approximately **+35/−0** lines. Next session runs existing `tools/compare_hemlock_snow.R --fill-missing` on the four saved runs and examines monthly outputs. No refits or annual endpoint construction.

**Questions for Chris or Andria.**

- Andria: vegetation under fixed snow, or combined vegetation/snow change?
- Chris: artificial ramp, or require dated model snow first?
- Chris: request monthly HadCM3 fields now, or defer?
- Chris: monthly comparisons suffice, or commission an annual endpoint?

Meanwhile existing settings remain unchanged.

**Not worth doing.** Replicated CSV, duplicate tests, new decomposition or registry.

**Not checked.** No R execution; monthly palaeosnow files unavailable; Boisier passage checked only against stored records.

Files read: packet, rules, README, configuration, methods/questions, pipeline/helpers, tests, CSV/manifests; tools: read-only shell/web and three delegated checks.