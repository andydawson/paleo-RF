**What this is.** One reconciliation of the snow design and Fable’s review, read against `plans-1202` at `0b9b4ec`, with production code based on `50649fb`. This supersedes the recommendations in the original design. Nothing was changed or run.

**Who wrote it.** Codex/Astra, as designer responding to review. Three delegated tasks checked source evidence; they were not another independent review round.

**Verdict.** Accept the main corrections and simplify the implementation; missing weights, panel support and the remaining snow-shift work still require explicit decisions.

**Benefit.** The paper would have a stated snowy/snow-free albedo mixture, with maps showing its weights and disclosures showing where it depends on predictions without local calibration observations.

**Findings accepted**

Each acceptance follows a source check, not agreement alone.

- **ACCEPT 1 — blocker:** withdraw automatic missing mixtures as the default; first measure missing weights and compare cell-month coverage with the control separately for each kernel (`scripts/9_forcing_barplot.R:103–106,175`).
- **ACCEPT 2 — blocker:** restore the all-days gap check, the amount/melt-timing sensitivity and the question about “no snow-free days, share 1”; select weights through an explicit table input (`questions_for_andria_scientific.md:354–365`).
- **ACCEPT 3 — should-fix:** remove the separate source-reader abstraction and proposed manifest-core changes; check the named source configurations, manifests and files locally in script 6 (`R/run_manifest.R:165–184`; `tools/compare_cv_hindcasts.R:112–125`).
- **ACCEPT 4 — should-fix:** remove panel-support columns, the invented threshold and the albedo-table rebuild; propose disclosure using existing information, with filtering left as a question requiring refits (`R/preparation.R:158–164`).
- **ACCEPT 5 — should-fix:** move snow maps to one diagnostic tool using `R/map_helpers.R`; remove changes to scripts 2 and 7 (`scripts/2_calibration_lct_bluesky.R:45–53,199–225`).
- **ACCEPT 6 — should-fix:** use source-matched settings and test current-tail reproduction before comparing saved controls; label these predictions `mod8`, not `loc100_linear` (`results/run2-snowfree-2/config_used.R:8–21`).
- **ACCEPT 7 — should-fix, interpretation:** describe SDs and quantiles as spread of weighted simulated observations at fixed coefficients; measure the pairing’s effect (`questions_for_andria_scientific.md:74–103`).
- **ACCEPT 8 — should-fix:** compare prediction identifiers and predictor columns exactly, then mix by position; remove the large prediction join and unused endpoint branches, retaining July/August explicitly (`scripts/6_prediction_model.R:60–66`).
- **ACCEPT 9a/b/g — records:** call the aggregation recipe proposed, withdraw the claimed precedent for time-varying snow, and remove the case-study quotation as authority for weighting decisions (`2026-11-04_snow_mixing_design_codex_gpt6astra.md:71`; reference claims check `:160`; live scientific questions `:435–446`).
- **ACCEPT 9c — records:** remove the unsupported ERA5 snow-data lead and correct the handover’s description to the documented radiation download (`tools/download_era5_radiation.R:6–17`).
- **ACCEPT 9d/e/f — records:** itemise files and architectural additions, ask separately about coherent proposals, and update existing question entries.
- **ACCEPT 10 — acquisition:** restore the recorded Earthdata route and qualified size estimate; specify operator, granule inventory, checksum evidence and an initial HDF read (`2026-11-04_snow_mixing_design_codex_gpt6astra.md:34–44`).

These changes mainly remove proposed work. They do not identify existing production code to delete.

**Findings disputed or qualified**

1. **Should-fix: do not use the independent-draw SD formula as a pass criterion.**  
   Fable leaves independence unchecked (`2026-12-02_snow_plans_review_fable.md:120–124`). The exact sample identity includes covariance:

   \[
   s_{\rm mix}^{2}=(1-w)^2s_f^2+w^2s_s^2+
   2w(1-w)\operatorname{cov}(a_f,a_s).
   \]

   Same seeds establish neither independence nor a scientifically justified joint uncertainty distribution. Verify this identity from the saved paired samples; report the zero-covariance formula as a comparison. **Fix: replace test wording; no production addition.**

2. **Should-fix: omit the proposed approximate panel-day count.**  
   Fable correctly qualifies it as approximate, but its error cannot be bounded from the available columns. The build separately averages annual days and annual shares (`tools/prepare_bluesky_albedo.R:538–549,915–926`). For annual days `(1,9)` and snowy shares `(1,0)`, their product is `5 × 0.5 = 2.5`; actual mean snowy support is `(1×1 + 9×0)/2 = 0.5`. Report panel presence and existing all-retrieval support instead. **Fix: removes proposed lines.**

3. **Should-fix: missing weights change denominators, but do not necessarily increase every result.**  
   Fable’s example is correct; its direction is conditional on the omitted months. Existing CACK coverage also already differs from HadGEM3/CAM5 (`scripts/9_forcing_barplot.R:103–106,173–178`). Compare actual cell-month identities per kernel; equal `valid_area_m2` alone could conceal different cells. **Fix: qualify the claim and replace the coverage comparison.**

4. **Qualification: downstream linearity has conditions.**  
   It holds for numerical albedo/forcing columns with fixed cell-month weights and identical ice treatment, kernels, rows and downstream settings (`R/differences.R:143–158,169–171`; `scripts/8_radiative.R:105–139`). It does not justify mixing aggregated totals with one regional weight. **Fix: narrow the verification statement; no production addition.**

5. **Qualification: line savings are estimates.**  
   I accept the simpler source handling, but have not established that configuration comparison, artifact verification and recording fit into ten lines. The revised budget below counts them separately.

**Hand check**

For two cells and one month:

| Cell | Snow weight | Older free / snowy means | Younger free / snowy means | Mixed older → younger | Change |
|---|---:|---|---|---|---:|
| A | 0.25 | 0.20 / 0.70 | 0.30 / 0.50 | 0.325 → 0.350 | +0.025 |
| B | 0.50 | 0.30 / 0.70 | 0.20 / 0.60 | 0.500 → 0.400 | −0.100 |

A kernel of `−2 W m⁻² per 0.01 albedo` gives `−5` and `+20 W m⁻²`. CACK at `+200 W m⁻² per unit albedo`, with the code’s minus sign, gives the same values. Darkening warms.

With cell areas `2×10¹⁰` and `1×10¹⁰ m²`, the domain mean is `10/3 = 3.333 W m⁻²`; the global equivalent is `10¹¹ / 5.101×10¹⁴ = 1.9604×10⁻⁴ W m⁻²`. These agree with scripts 8 and 9.

For A, using **already adjusted** ice fractions `0.2 → 0.4` and glacier albedo `0.68`:

- Surface albedo: `0.396 → 0.482`; change `+0.086`.
- Vegetation part: `0.8 × 0.025 = 0.020`.
- Ice part: `(0.2−0.4) × (0.350−0.680) = 0.066`.
- Surface weights change from `(ice, free, snowy) = (0.20,0.60,0.20)` to `(0.40,0.45,0.15)`; each sums to one.

This checks `partial_ice_differences()`, not an end-to-end advance: the caller first adjusts readvances (`R/differences.R:47–53`). C2 remains open.

Two other checks expose the unresolved choices:

- Ten monthly values totalling 60 plus two zero months give `60/12 = 5`; replacing those zeros with missing values gives `60/10 = 6`.
- Component SDs of `0.04`, mixed equally, give `0.028284` if covariance is zero, but `0.04` if perfectly positively correlated.

No mixture implementation exists to execute against these cases.

**Revised consolidated plan**

**1. Make the modern maps separately.**

Add `tools/plotting/plot_snow_weights.R`, reusing existing boundary helpers and map settings. It reads raw cell centres, before calibration ice exclusions.

Show January–December:

- `full_75_share_snowy`;
- `any_75_share_snowy − full_75_share_snowy` on common observed cells;
- when an explicit weight-file argument is supplied, the MOD10CM fraction, its difference from the retrieval share, and contributing years.

Fractions use 0–1; differences use a zero-centred scale; missing cells have a distinct colour. Titles identify retrieval shares correctly and state the period, including nine possible January/February years. Do not choose behaviour from whether a file happens to exist.

Do not generate repeated past-snow maps for weights held constant through time.

**2. Prepare explicit weight tables.**

Add `tools/prepare_snow_weights.R` with two named operations: export the existing retrieval share, and prepare MOD10CM. Both produce `x,y,month,snow_fraction`; MOD10CM also carries contributing years and one valid-subcell support measure. These are explicit operations, without a scenario registry.

Proposed prepared files:

- `data/snow_retrieval_cells.csv`
- `data/snow_retrieval_cells_provenance.txt`
- `data/snow_mod10cm_cells.csv`
- `data/snow_mod10cm_cells_provenance.txt`

Register and commit the prepared inputs together, updating `R/paths.R` and `tests/test_paths.R`. The existing path test requires the files to exist.

For MOD10CM, propose valid-land-subcell means within each cell/year/month, followed by equal means across contributing years, with percentage conversion once. This remains a **project judgement requiring approval**. Invalid codes remain missing in the raw prepared table; water is not snow-free land.

The two-year fixture `(100,0)` and `(0,invalid)` gives annual fractions `0.5` and `0`, hence `0.25`; pooling the three valid observations would give `1/3`.

The retrieval share remains a share of qualifying retrievals. Its snowy, snow-free and unknown shares form the build’s exact identity; a two-component mixture need not reproduce all-days observations exactly (`tools/prepare_bluesky_albedo.R:529–549`).

**3. Mix the saved predictions in script 6.**

Recommend retaining script 6’s ownership of prediction outputs, with one mixture branch and the existing shared summary/output lines.

Add three nullable settings under `analysis$prediction`: `snow_free_run`, `snowy_run`, `snow_weights_file`. All absent retains ordinary prediction; supplying the three selects the mixture. Add their schema and historical/legacy defaults.

Use the specified runs 2 and 7 first: `mod8`, `full_75`, 100 draws, seed `1549466984`. This is a labelled model-8 comparison, not a result for today’s `loc100_linear`.

Within script 6:

- Read the named source configurations with historical defaults filled.
- Compare their analysis settings except the intended statistic/month differences.
- Check each consumed file against its own script-6 manifest and hash; record source configurations, commits, hashes and the weight file.
- Compare identifiers and predictors exactly, then mix corresponding rows by position.
- Use one numerical function in `R/snow_mixing.R` for `(1−w)free + w×snowy`.
- Mix deterministic predictions separately; recompute sample means, SDs and quantiles from mixed draws.
- Use run 2 alone for July/August, retaining the measured snow fractions in the input maps.

The mixture makes no new random draws. The ordinary path retains its existing simulation calls and seed derivation.

Do not extend `R/run_manifest.R`. Direct source reads and their local checks are a separately named addition; destination-run `check_producer()` cannot substitute for them. Likewise, explicitly selected weight files are read and recorded locally rather than broadening the catalogue reader.

Missing-weight treatment and application of the share-1 rule remain unresolved below. No automatic fill is selected here.

**4. Disclose support without rebuilding calibration inputs.**

Record panel presence, correctly labelled all-retrieval support, and the mixture weight placed on cells lacking local observations of the relevant panel, by month and the existing regional definitions.

Use these to expose extrapolation, especially the northeast months identified in `2026-11-01_refit_runs_log.md:226–231`. Do not invent a support cutoff or call the fitted models support-filtered.

The 4 November instruction to settle minimum support still needs Chris’s answer: disclosure alone does not silently satisfy a request for filtering.

**5. Compare with consistent controls.**

First test whether the current tail reproduces run 2’s saved `forcing_by_period.csv` from its saved prediction summary under its historical settings. If it does not, establish the reason and regenerate comparison controls consistently before interpreting differences.

Run 7 supplies ten months. A weight-one endpoint check therefore covers those ten months; July/August still use run 2. Do not compare its saved ten-month annual mean directly with a twelve-month mixture.

Run scripts 7, 7a, 8, 9 and 10 on the mixture in its own directory. Report the modern-mixture gap against run 1 without an invented pass threshold. Recommend a separate retrieval-share mixture as well as the MOD10CM mixture; the interpretation of “compared beside it” remains Chris’s choice.

**6. Retain the past-snow task explicitly.**

The first case holds modern weights fixed across slices. It estimates vegetation-associated albedo change under that snow assumption.

The amount and melt-timing sensitivity remains requested work. Its sizes and construction are not established by the stored literature; no values are chosen here. A later approved shifted table can use the same mixture code. This first delivery does **not** complete the live snow programme.

The stored checks support:

- Barnes, C. A., and Roy, D. P. (2010), *Radiative forcing over the conterminous United States due to contemporary land cover land use change and sensitivity to snow and interannual albedo variability*, **JGR: Biogeosciences 115**, G04033, DOI **10.1029/2010JG001428**: the mixture equation and a zero-snow comparison.
- Ghimire, B., Williams, C. A., Masek, J., Gao, F., Wang, Z., Schaaf, C., and He, T. (2014), *Global albedo change and radiative cooling from anthropogenic land cover change, 1700 to 2005 based on MODIS, land use harmonization, radiative kernels, and reanalysis*, **GRL 41**, 9087–9096, DOI **10.1002/2014GL061671**: stationary modern snow and substitution of another snow product.

Identity and supporting passages are recorded in the repository’s 29 October reference checks. Neither establishes time-varying Holocene snow, the exact aggregation recipe, shift sizes or draw covariance.

**7. Complete the MOD10CM acquisition proposal.**

Proposed operator: Chris, using his Earthdata Login through NSIDC/Earthdata Search.

| Item | Proposal |
|---|---|
| Product | Terra MOD10CM.061, monthly global 0.05° CMG |
| Recorded dataset DOI | `10.5067/MODIS/MOD10CM.061` |
| Period/count | March 2000–December 2009; `10 + 9×12 = 118` granules |
| Destination | `data/mod10cm/061/`, excluded from git |
| Format | Native HDF-EOS, original filenames |
| Expected naming | `MOD10CM.AYYYYDDD.061.<production-stamp>.hdf`; endpoint date tokens `A2000061`, `A2009335` |
| Recorded volume | About 3.3 GB nominal, conditional on interpreting the guide’s ambiguous “Mb” as megabytes |

Retain actual granule identifiers, provider URLs, revisions, sizes and supplied checksums/algorithms in ordinary provenance. A local digest establishes subsequent identity; it does not replace a provider checksum.

Read one acquired file’s subdataset, scale, invalid codes and grid against its documentation before completing the decoder. Existing HDF4 installation instructions do not prove this read works.

Actual catalogue names, bytes, checksum availability and decoding remain unverified. The final acquisition question cannot be completed under this review’s no-web instruction.

**Files touched and architectural line costs**

These are implementation estimates, not measured savings or authorization. Each architectural addition is named separately. No production deletion is claimed. Generated CSV rows are data and must be reported separately from code/document lines.

| Addition or necessary work | Files | Code + | Tests/specs + | Docs + | Removed | Net |
|---|---|---:|---:|---:|---:|---:|
| New diagnostic map tool | `tools/plotting/plot_snow_weights.R` | 60 | 0 | 6 | 0 | 66 |
| Explicit optional weight-file argument for maps | Same tool | 6 | 0 | 2 | 0 | 8 |
| Retrieval-share export operation | `tools/prepare_snow_weights.R`, `tests/test_snow_weights.R` | 10 | 4 | 4 | 0 | 18 |
| MOD10CM reading and aggregation operation | Same tool/test | 90 | 30 | 12 | 0 | 132 |
| Prepared CSV/provenance pairs and catalogue entries | Four data paths above, `R/paths.R`, `tests/test_paths.R` | 4 | 4 | 20 | 0 | 28 |
| Raw acquisition location and exclusion | `.gitignore`, existing decision record | 1 | 0 | 10 | 0 | 11 |
| Mixing function and script-6 branch | `R/snow_mixing.R`, `scripts/6_prediction_model.R`, `tests/test_snow_mixing.R` | 70 | 32 | 14 | 0 | 116 |
| Three settings, combination validation and historical defaults | `config.R`, `configs/legacy_config.R`, `R/config_schema.R`, `tests/test_config.R` | 30 | 12 | 6 | 0 | 48 |
| Source-configuration compatibility check | Script 6, mixing test | 8 | 6 | 3 | 0 | 17 |
| Source-file hash checks and provenance recording | Script 6, mixing test | 16 | 8 | 4 | 0 | 28 |
| Exact prediction-row identity check | Mixing helper/test | 4 | 4 | 1 | 0 | 9 |
| Weight-key and fraction validation | Mixing helper/test | 8 | 6 | 2 | 0 | 16 |
| Panel-presence and weight-exposure disclosure | Script 6’s existing run record | 10 | 0 | 6 | 0 | 16 |
| Existing-verifier specs and control comparisons | `docs/cc/verification/2026-12-02_snow-{weights,mixing,control,legacy}.R`, mixing test, generated reports | 0 | 55 | 30 | 0 | 85 |
| Remaining record corrections and links | Paths below | 0 | 0 | 60 | 18 | 42 |
| **Total** | | **317** | **161** | **180** | **18** | **640** |

The document allowance is itemised by destination: `README.md` +12; snow decision +20; methods draft +18/−6; current scientific questions +38/−8; general questions +8/−3; handover +1/−1; `changelog_single_config_migration.md` +25; refit runs log +6; the two provenance files +20; verification reports +30; original design’s supersession link +2. These allocations total +180/−18. They exclude this delivered reconciliation report.

Two **conditional rules**, excluded from the total and not approved:

| Possible addition | Files | Code + | Tests + | Docs + | Removed | Net |
|---|---|---:|---:|---:|---:|---:|
| Apply weight 1 where qualifying observations establish no snow-free retrievals | Mixing helper/test; existing scientific question/method record | 3 | 6 | 6 | 0 | 15 |
| Apply weight 1 specifically to decoded night gaps | Same paths | 3 | 8 | 6 | 0 | 17 |

Neither applies to all unexplained missing values. Refits, a common-support analysis, and snow-shift construction are not costed as selected implementations: their scientific rules remain unspecified.

**What the proposed verification must show**

Use `tools/verify_change.R` at the exact implementation commit in its separate worktree.

- **Old path:** seed-1 preservation under the contract’s environment/thread settings. Historical unseeded tolerances establish only their original comparison.
- **Weights:** the unequal-support fixture; percentage scaling once; valid zero versus invalid/water/night; exact cell assignment; maximum nine January/February years and ten otherwise. Report seasonal patterns and product agreement; do not make “highest in winter” a pass criterion.
- **Saved inputs:** hashes against source manifests, compatible source settings, exact row identity and correct model labels. The verifier’s copied-input `allow_stale` setting must not bypass these checks.
- **Mixture:** weight zero reproduces run 2; weight one reproduces run 7 for its ten months; July/August reproduce run 2. Check points separately from sample summaries.
- **Summaries:** mixed means equal weighted source means to numerical precision; SD satisfies the covariance identity; quantiles are recomputed.
- **Comparison:** reproduce the historical control or regenerate consistent controls; check row-level tail linearity under its stated conditions.
- **Coverage:** compare the actual finite cell-month sets for each kernel and report missing-weight counts by month and latitude band.
- **Scientific result:** report the gap against run 1, without a pass threshold.

Reuse existing tests for telescoping, ice splitting and forcing breakdown. Do not add duplicate fixtures for unchanged arithmetic.

Passing these checks would not establish canopy accuracy, adequate panel support, valid historical snow, or calibrated uncertainty intervals.

**Questions for Chris or Andria**

These are proposed updates for the main session, not edits made here. Each architectural proposal requires explicit approval under the supplied rule; reviewer agreement supplies none.

For the implementation choices, the table above supplies the affected paths and separate costs:

1. **Chris — maps:** approve the diagnostic map tool and its explicit weight-file argument, or retain existing calibration maps only? The existing maps omit masked cells and cannot show these fields unchanged.
2. **Chris — retrieval comparison:** should “compared beside it” include a retrieval-share mixture and measured gap against run 1, or only maps? The export operation enables the former; neither comparison currently exists.
3. **Chris — MOD10CM preparation:** approve plain valid-land-subcell means followed by equal-year means, or require another specified aggregation? The existing preparation code does not read MOD10CM.
4. **Chris — prepared inputs:** approve committing and cataloguing the two weight/provenance pairs, or keep the comparison inputs outside the catalogue with their provenance recorded? Existing catalogue checks require committed prepared files.
5. **Chris — mixture location:** approve the script-6 branch and numerical helper, or use a standalone trial tool? Script 6 reuses its summaries and output ownership; a standalone tool would need shared summary code and recorded stale-input handling downstream.
6. **Chris — settings:** approve the three explicit input paths, or keep this as a fixed one-off comparison? The paths permit the already requested alternative weight tables without another mixture implementation.
7. **Chris — source checks:** approve the separately costed configuration, hash and row checks? Existing destination-run checks cannot establish these historical sources; the simpler alternative is a manually verified fixed source pair.
8. **Chris — weight validation:** approve the key/fraction check for supplied tables? Existing albedo validation excludes exactly 1 and cannot be reused unchanged for snow fractions.
9. **Chris — acquisition:** approve the stated Earthdata acquisition once the actual granule list, sizes and checksum information are supplied, or defer it? No MOD10CM transfer is authorized by this report.

Update the scientific questions in place:

10. **Chris/Andria — support, existing §5.2 (`:248–252`):** accept disclosure without filtering for this no-refit comparison, or require a specified exclusion/down-weighting method and refits? Meanwhile the saved fits retain all their nonmissing responses.
11. **Chris — missing weights, extend existing §8.4:** after counting gaps, use the snowy prediction for decoded night gaps, use another evidenced treatment, or defer affected results? Neither automatic missing mixtures nor blanket snow filling is accepted here.
12. **Chris — share 1, extend §8.4 and link frozen B2d:** retain “no snow-free days, share 1” when MOD10CM supplies the fraction, or let MOD10CM determine it? Distinguish observed zero snow-free retrievals from no usable retrievals at all; July/August retain their explicit exception.
13. **Chris — model, update §8.1:** keep runs 2 and 7 as the specified model-8 trial, require matching `loc100_linear` fits, or do both? The current default alone cannot turn saved model-8 predictions into current-model results.
14. **Chris — snow shifts, extend §8.4:** deliver the decided amount/melt-timing sensitivity in this work, retain it for later, or explicitly drop it? If retained, sizes still require the requested precedent check; meanwhile each supplied weight table is fixed across slices.
15. **Andria — historical claim, split the existing §8.4 question locally:** accept vegetation-associated change under fixed modern snow, or require changing past snow for the paper’s result? The code presently reconstructs neither past snow extent nor past snow timing.
16. **Andria — canopy, update §5.1 (`:242–247`):** accept the shared MODIS detection limitation as a caveat, restrict the interpretation, or require independent ground-snow evidence? Product agreement alone is not independent validation.

Keep A2 open and link it from the live snow discussion rather than duplicating its uncertainty question. Update the existing general HadCM3 request at `:87–88`; do not create another request. Do not edit the frozen scientific question file.

**Not worth doing**

Nine proposed elements are removed: the source-reader abstraction; panel-support columns; the unsupported threshold; insertion into script 2; script-7 captions; unused endpoint branches; the large prediction join; duplicate unchanged-tail tests; and the second valid-subcell support column.

Also omit the approximate panel-day product. No temperature emulator, past-snow atlas, GlobAlbedo workflow, scenario registry, approval register or new dependency is proposed. The row-level linearity check is not a production shortcut.

**Not checked**

No R, pipeline, web, download, scientific-data-content read, hash recomputation, edit, commit or push was performed. Actual missingness, source-file equality, draw covariance, HDF decoding and MOD10CM catalogue details remain unchecked. Agreement on those points is not evidence.

The worktree is clean. Unmerged branches are `plans-1202` awaiting decisions, `full-runs-1202` containing run work whose execution state was not inspected, `annotated-interp` retained as a reference, and `northeast-forest-check` retained historically. Named occupied worktrees are the main checkout on `i16b-calibration`, `feature` on `feature/single-config`, `plans` on `plans-1202`, and `questions` on `full-runs-1202`; detached verification worktrees also remain. Their running and retention status was not audited.

Files read: project rules and supplied skill, design/brief/review, decision and question records, methods/reference checks, README, relevant configuration/helpers/scripts/tests/verifier, and source-run configurations/manifests; tools: 25 `functions.exec` batches containing 44 read-only shell calls across the team, plus three delegated evidence tasks.