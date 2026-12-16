**Verdict.** Approve the arithmetic in `266c968` subject to verification and two scientific wording corrections.

**Benefit.** The paper can test how vegetation forcing depends on assumed snow cover while holding snow constant across the Holocene.

**Hand check.** Using `tests/test_snow_mixing.R:8–26`, January cells 1 and 3 have weights 0.25 and missing-with-night. Both become 1. Their snowy albedos change from 0.70 to 0.50 and 0.70 to 0.60. With no ice and a kernel of −1 W/m² per 0.01 albedo, forcing is +20 and +10 W/m², averaging +15 for equal areas. Cell 4 remains dropped. July and August return the snow-free source directly. Code agrees.

**Deletions first.** Remove `scripts/6_prediction_model.R:33` (−1). “The night rule fills the rest” incorrectly implies every remaining gap is filled.

**Findings**

1. **Should-fix.** `docs/cc/2026-11-29_methods_draft_from_code.md:101`. “Few snowy cells” overstates November’s deficiency and leaves the geography ambiguous. I recounted the 83 northeast cells in `data/albedo_modis_cells.csv`. Snowy calibration coverage is May 7, June 0, September 0, October 6 and November 42. Report these counts and describe the extrapolation risk locally. The saved calibration manifest confirms 1,737 October and 1,327 November cells domain-wide. (+1/−1)

2. **Should-fix.** `docs/cc/changelog_single_config_migration.md:2315–16`. Qualify the blend claim. A common fraction \(k\) of the distance from modern to fully snowy gives \((1-k)F_\mathrm{modern}+kF_\mathrm{all}\) for forcing with identical coverage and denominators. SDs and quantiles need separate calculation. Avoid implying arbitrary intermediate scenarios qualify. (+2/−2)

3. **Nit.** `README.md:124`. State the July–August exception explicitly, as `config.R:98` does. (+1/−1)

Total recommended edits +4/−5, net −1.

**What verification misses.** Existing tests exercise schema acceptance and helper endpoints separately. Neither executes the new assignment.

- Through `tools/verify_change.R`, run 6–10 including 7a from `85057e2`’s saved predictions. Check the selector, weight-table hash and 44 recorded source hashes. Compare keyed points, draws and summaries against the appropriate source and MOD10CM coverage. The table contains 27,335 valid, 1,339 night-filled, 26 dropped and 5,740 summer cell-months. All drops lie at 78.5°N, outside forcing.
- Check matched script-8 forcing rows against ten snowy and two snow-free months. Retain script 10’s existing sum check.
- Repeat the December 12 legacy spec, seed 1, eight threads, including 13 point hashes.

**Not worth doing.** New guards, helpers or refits. Other selectors and random streams are unchanged by inspection.

**Questions.** None.

**Not checked.** Execution or binary identities.

Files and calls — rules, briefs, records, configs, scripts 6–10, helpers, tests, specs, CSVs and manifests. Read-only shell and fixture inventory, no R.