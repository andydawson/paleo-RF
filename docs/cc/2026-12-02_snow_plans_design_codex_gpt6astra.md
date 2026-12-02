**What this is.** Design for snow maps and prediction weighting, against `plans-1202` at `9f1a336`: `chris-dev` `50649fb` plus the briefs. Nothing was changed or run.

**Who wrote it.** Codex/Astra, acting as designer. Three delegated tasks traced repository evidence; they did not provide an independent scientific review.

**Verdict.** Recommend the modern maps and fixed-modern-snow mixture below; support handling and its relationship to the current model need Chris’s explicit decisions before implementation.

**Benefit.** This gives the hindcast a stated, data-based mixture of snowy and snow-free albedo predictions and shows where the snow weights and calibration support are weak.

**Recommended design — snow maps.**

Reuse `scripts/2_calibration_lct_bluesky.R`. Its MODIS branch already reads the cell table and provenance and draws twelve-month maps using the shared boundaries and configured window (`:170–172`, `:199–225`). A separate figure script is unnecessary.

Produce one monthly snow diagnostic PDF, with January–December in calendar order:

| Page | Quantity | Interpretation |
|---|---|---|
| First, available without downloading | `full_75_share_snowy` | Snow-flagged share of qualifying albedo retrievals |
| Retrieval-quality comparison | `any_75_share_snowy − full_75_share_snowy`, on common observed cells | Sensitivity of that share to retrieval selection |
| After MOD10CM preparation | MOD10CM snow fraction | The proposed modern weighting field |
| Comparison | MOD10CM fraction minus `full_75_share_snowy`, on common cells | Difference between two differently selected MODIS products |
| Support | Contributing MOD10CM years and the two panel-support counts proposed below | Where the displayed fractions and calibrations have limited support |

Use a common 0–1 scale for fractions and a zero-centred scale for differences. Missing cells must look different from zero. Plot the raw cell coordinates, rather than inheriting script 2’s calibration ice-mask exclusions. Those exclusions occur before its current plotting block (`scripts/2_calibration_lct_bluesky.R:45–53`).

The existing share is specifically

\[
q_{cm}=\frac{1}{Y_{cm}}\sum_{y:N_{\mathrm{all},cmy}>0}
\frac{N_{\mathrm{snow},cmy}}{N_{\mathrm{all},cmy}}.
\]

It averages the annual retrieval shares equally. It is neither the pooled decade share nor the fraction of calendar days or land area covered by snow. The code establishes this at [tools/prepare_bluesky_albedo.R:529](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/tools/prepare_bluesky_albedo.R:529). Its snowy, snow-free and unknown shares sum to one; the first two alone need not.

Label the period **2000–2009**, with January–February beginning in 2001 and the albedo record beginning on 5 March 2000 (`tools/prepare_bluesky_albedo.R:118–119`, `:941`). Northern winter gaps partly reflect the 75° solar-angle screen (`:36–41`); they cannot be presented as absence of snow.

For past slices, recommend **no separate reconstructed snow-extent atlas in this first implementation**. The chosen weights remain identical across ages. Existing script 7 maps will show the resulting past albedo and ice overlays; their captions should state that seasonal snow weights are modern. Repeated modern snow maps beneath changing ice outlines would illustrate an assumption, not reconstruct past snow.

The retrieval-share field remains useful as a documented fallback candidate. Do not automatically substitute it wherever MOD10CM is missing: that would create a spatial mixture of weight definitions. Any fallback should be a separately approved, explicitly labelled comparison.

**Recommended design — preparing the weights.**

Add one fixed-input preparation tool, provisionally `tools/prepare_snow_weights.R`, producing:

- `data/snow_mod10cm_cells.csv`;
- its ordinary provenance text file, following the existing prepared-input convention.

Register those two inputs in `R/paths.R`, alongside the existing albedo table and provenance entries (`:49–52`). No new catalogue system or document type is needed.

For each project cell, year and month:

1. Decode the product’s snow-cover field and documented invalid/quality codes. Valid zero snow remains zero; invalid values become missing, never clipped into 0–1.
2. Take the **plain mean of valid land CMG sub-cells** within the 1° cell.
3. Average those annual monthly cell means equally over years with a value.
4. Divide percentage by 100 once.

Thus

\[
w_{cm}=\frac{1}{|Y_{cm}|}\sum_{y\in Y_{cm}}
\left(\frac{1}{|V_{cmy}|}\sum_{p\in V_{cmy}}\frac{S_{pmy}}{100}\right).
\]

The denominators are valid CMG sub-cells within a year, then contributing years. Water and invalid observations do not enter as snow-free land.

This follows the simpler aggregation described in the decision record (`docs/cc/2026-11-04_snow_mixing_decision.md:23`), rather than reviving the older design’s extra land-area weighting. Equal-year averaging is an explicit project choice; the cited papers do not establish every detail of this recipe.

Keep `x`, `y`, `month`, `snow_fraction`, contributing-year count, and minimum/mean valid-sub-cell counts. Record the actual years and source granules in provenance. These counts describe product availability, not the number of independently observed snow days.

Prepare weights for the prediction grid, including cells omitted from calibration. Match exact cell centres; do not move missing cells to neighbours. No valid estimate means `NA`, not zero.

**Recommended design — mixing predictions.**

Implement the mixture in **script 6**, retaining its ownership of the prediction products. `R/paths.R:82–86` assigns all those products to `6_prediction_model`; a second tool writing them would require unnecessary producer changes.

The initial implementation should use the saved predictions from runs 2 and 7, as Chris specified:

- Both source configurations use `mod8`, `full_75`, 100 draws and seed `1549466984`.
- Their script-6 manifests record the same paleo predictor-table hash.
- Script 6 saved actual individual draws, identified by `year,x,y,elev,ET,OL,ST,iter`, rather than only summaries.

Sources: `results/run2-snowfree-2/config_used.R:7–10`, `results/run7-snowy/config_used.R:7–10`, their script-6 manifests `:5–10`, and [scripts/6_prediction_model.R:55](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/scripts/6_prediction_model.R:55).

Those recorded samples were not available in this worktree. Their existence in the source run directories and their hashes must be checked before reuse. Missing samples would require a separately specified regeneration from the saved fits, not reconstruction from summary quantiles.

For cell \(c\), month \(m\), slice \(t\), draw \(j\):

\[
a^{\mathrm{mix}}_{cmtj}
=(1-w_{cm})a^{\mathrm{free}}_{cmtj}
+w_{cm}a^{\mathrm{snow}}_{cmtj}.
\]

Use one tested function in `R/snow_mixing.R`. Join by cell, slice and draw identifier, and check that predictor values agree. Row position is insufficient.

Apply these rules explicitly:

| Case | Result |
|---|---|
| July or August | Snow-free prediction alone, whatever MOD10CM reports |
| \(w=0\) | Snow-free prediction; the snowy value is irrelevant |
| \(w=1\) | Snowy prediction; the snow-free value is irrelevant |
| \(0<w<1\) | Both component predictions required |
| Missing weight, outside July/August | Missing mixture |

Endpoint branches avoid `0 × NA`. Preserve the measured July/August snow fractions in the weight table and maps, while recording that their **effective prediction weight is zero**.

Mix deterministic point predictions separately by the same formula. Recompute means, SDs and quantiles from the mixed draws; never average the component SDs or quantiles. Entirely missing groups need explicitly missing summaries: the present `quantile()` calls would otherwise error (`scripts/6_prediction_model.R:72–79`). Do not silently drop missing draws within a group.

A minimal configuration proposal is two nullable source-run paths under `analysis$prediction`: `snow_free_run` and `snowy_run`. Both `NULL` retain the existing path; both supplied select this mixture. The weight product and its period are fixed for this implementation. This adds no scenario menu and does not overload `albedo$statistic` with a fictitious mixed-observation calibration.

There is one necessary input-handling addition. The current reader checks products against the **current run’s** producer record and whole analysis configuration (`R/run_manifest.R:95–108`, `:160–194`). The source runs intentionally differ in snow statistic and months. A bounded source reader should:

- check each artifact against its actual source manifest and hash;
- establish compatible predictor inputs, model, retrieval version and draw identifiers;
- allow the recorded snow-statistic/month difference;
- record both source configurations, commits and hashes in the destination manifest.

Reuse `check_producer()`, `read_manifest()` and `run_record()` where applicable. Do not solve this by globally enabling `allow_stale`, or by introducing a general workflow framework.

Script 6’s monthly points, samples and summaries, and its combined point/summary files change. Then rerun **7, 7a, 8, 9 and 10**. Both 7 and 7a consume the draw-summary mean; the forcing currently does not propagate individual draws (`scripts/7_plot_preds.R:118`; `scripts/7a_alb_diff_full.R:104–124`). Keep the mixture in its own run directory.

**Recommended design — minimum panel support.**

The present table cannot support a panel-specific threshold. Its `_years`, `_coverage` and `_days` describe **all qualifying retrievals**, explicitly documented in [R/preparation.R:158](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/R/preparation.R:158). Multiplying these averages by the average snowy share does not recover panel support.

The monthly accumulators already contain `n_snow`, `n_free` and land-pixel counts (`tools/prepare_bluesky_albedo.R:512–516`, `:858–862`, `:906–926`). Extend the existing cell-table reduction to expose support for each panel, without rebuilding the daily albedo.

Propose the following **diagnostic minimum**, for Chris’s approval:

> A panel has repeated local support when at least three years each contain at least one equivalent qualifying day per land pixel: \(N_{\mathrm{panel},y}/P_{\mathrm{land},y}\ge1\).

Store the qualifying-year count for each panel. Require the diagnostic only for components with positive effective weight. July/August require only the snow-free panel.

Both cutoffs are **judgements**, not established thresholds from the checked literature. The rule excludes a panel resting on a few pixel-days in a large cell or a single year. It does not establish spatial representativeness, independent observations or reliable extrapolation.

For the specified **no-refit experiment**, recommend displaying this diagnosis and retaining the existing predictions. This is not a calibration filter. If Chris intends “minimum support” to remove thin observations from fitting, the two calibrations must be refitted under that rule. Masking their predictions afterwards cannot remove those observations’ influence on the fitted models.

That distinction must be settled before reporting results; it is not resolved by this recommendation.

**Recommended design — past snow and precedent.**

For the first mixture, hold \(w_{cm}\) fixed at every past slice. Seasonal snow enters the vegetation albedo; glacier fraction remains a separate quantity:

\[
A_{cmt}=i_{ct}g_m+(1-i_{ct})
\{w_{cm}a^{\mathrm{snow}}_{cmt}+(1-w_{cm})a^{\mathrm{free}}_{cmt}\}.
\]

The three surface weights sum to one. Do not add seasonal snow to glacier fraction or apply the snow mixture twice.

This supports the claim **vegetation-associated albedo change under modern snow conditions**. It does not estimate historical snow change. Chris’s recorded wording is “until/if we start including past snow changes in the model” (`questions_for_andria_scientific_from_2026-10-20.md:443–446`).

The repository contains checked precedent:

- **Barnes, C. A., and Roy, D. P. (2010).** *Radiative forcing over the conterminous United States due to contemporary land cover land use change and sensitivity to snow and interannual albedo variability.* Journal of Geophysical Research: Biogeosciences, **115**, G04033. DOI: **10.1029/2010JG001428**. Equation 3 mixes snowy and snow-free class albedos with MOD10CM; §4.5 sets the fraction to zero for a sensitivity comparison.
- **Ghimire, B., Williams, C. A., Masek, J., Gao, F., Wang, Z., Schaaf, C., and He, T. (2014).** *Global albedo change and radiative cooling from anthropogenic land cover change, 1700 to 2005 based on MODIS, land use harmonization, radiative kernels, and reanalysis.* Geophysical Research Letters, **41**, 9087–9096. DOI: **10.1002/2014GL061671**. §2.3 holds a modern monthly snow climatology stationary through its historical reconstruction and compares an alternative climate-model snow product.

Identity checks are recorded in `docs/cc/2026-10-29_refit_references_identity_check.md:25–28,64–67`; supporting passages and equations are reproduced in `...claims_check_part2.md:104–109,158–163`. I read those stored passages, not freshly retrieved papers. Neither establishes the GAM uncertainty pairing or the proposed support cutoff.

For later scenarios, the simplest evidenced extension is to substitute **dated monthly climate-model snow-cover fractions**, using the same mixture equation. Ghimire supports product substitution in broad form, not a particular Holocene reconstruction.

I do **not** recommend building the modern snow–temperature regression and temperature-shift scheme now. No checked supporting passage for that conversion was found here. It also needs aligned modern monthly temperature and snow, dated past-minus-modern temperature fields, and an explicit treatment of precipitation and seasonal snow persistence.

The committed `tmax_GCM.csv`, `tmin_GCM.csv` and `ppt_GCM.csv` are insufficient: their stored slice indices are not BP dates (`archive/README.md:26–31`). The archive identifies Lorenz et al. (2016), *Scientific Data* **3**, 160048, DOI **10.1038/sdata.2016.48**, data DOI **10.5061/dryad.1597g**, as their climate source. That identifies climate data, not a snow-conversion method. The handover records ERA5 snow/climate elsewhere on the workstation (`2026-11-27_handover_to_laptop.md:130`); its contents were not inspected.

**MOD10CM download proposal for Chris.**

| Item | Proposed acquisition |
|---|---|
| Product | Terra MOD10CM, Collection 6.1 (`MOD10CM.061`), monthly global 0.05° CMG |
| Product reference | Hall and Riggs, MODIS/Terra Snow Cover Monthly L3 Global 0.05Deg CMG, Version 61; DOI **10.5067/MODIS/MOD10CM.061** |
| Period | March 2000–December 2009 |
| Count | **118 science granules:** 10 in 2000, plus \(9\times12=108\) |
| Files | Original HDF-EOS files, retaining source filenames and accompanying metadata/checksums |
| Proposed location | `data/mod10cm/061/`, raw downloads excluded from git |
| Prepared outputs | The cell CSV and provenance file specified above |

Expected filename form is `MOD10CM.AYYYYDDD.061.<production-stamp>.hdf`, with the date identifying the month’s start. For example, the requested endpoints would have date tokens `A2000061` and `A2009335`. **These are expected naming tokens, not verified catalogue filenames.** Production stamps and exact available granule names remain to be obtained.

Still unknown: actual sizes, production revisions, catalogue completeness, exact subdataset names and quality-code decoding, and observed spatial/temporal support. The monthly period/count is already recorded at `docs/cc/2026-11-04_snow_mixing_decision.md:10–14`; Collection 6.1 and product details are recorded in the preceding design at `:30–44`. No size estimate or fresh catalogue verification is asserted here.

**Hand check.**

These are synthetic fixtures, not recomputed project results.

First, two CMG sub-cells have percentages `(100, 0)` in one year and `(0, invalid)` in another. Their annual cell fractions are `0.5` and `0`; equal-year averaging gives **0.25**. Pooling all three valid sub-cell values would give **1/3**, the wrong result for the proposed recipe.

For one month and two slices:

| Cell | Weight | Older free draws | Older snowy draws | Older mixture | Younger free draws | Younger snowy draws | Younger mixture |
|---|---:|---|---|---|---|---|---|
| A | 0.25 | 0.10, 0.30 | 0.90, 0.50 | 0.30, 0.35 | 0.20, 0.40 | 0.70, 0.30 | 0.325, 0.375 |
| B | 0.50 | 0.20, 0.40 | 0.60, 0.80 | 0.40, 0.60 | 0.10, 0.30 | 0.50, 0.70 | 0.30, 0.50 |

All albedos remain in [0,1]. Possible fixture cover fractions `(ET,ST,OL)` are A `(0.6,0.3,0.1)` → `(0.4,0.5,0.1)` and B `(0.5,0.2,0.3)` → `(0.3,0.2,0.5)`; each sums to one.

The mean changes, younger minus older, are:

- A: `0.350 − 0.325 = +0.025`;
- B: `0.400 − 0.500 = −0.100`.

A hypothetical HadGEM3/CAM5 kernel of `−2 W m−2 per 0.01 albedo` gives **−5** and **+20 W m−2**. A CACK value of `+200 W m−2 per unit albedo`, with the code’s sign reversal, gives the same answers. Darkening warms.

With areas \(2\times10^{10}\) and \(10^{10}\) m², the domain mean is

\[
\frac{-5(2)+20(1)}{3}=3.333\ \mathrm{W\,m^{-2}},
\]

and the global equivalent is

\[
\frac{10^{11}}{5.101\times10^{14}}
=1.9604\times10^{-4}\ \mathrm{W\,m^{-2}}.
\]

These are one-month values. Twelve months with the other eleven exactly zero would divide them by twelve.

For an ice advance in A, take **already adjusted** ice fractions `0.2 → 0.4` and glacier albedo `0.68`:

- Older surface: `0.2×0.68 + 0.8×0.325 = 0.396`.
- Younger surface: `0.4×0.68 + 0.6×0.350 = 0.482`.
- Change: **+0.086**.
- Existing split: vegetation `0.8×0.025 = 0.020`; ice `(0.2−0.4)×(0.350−0.680) = 0.066`; sum **0.086**.

This agrees algebraically with `R/differences.R:142–158`. The outer function adjusts readvances first (`:47–53`), so this fixture must test the arithmetic helper directly.

The downstream signs, scaling and denominators agree with `scripts/8_radiative.R:99–139` and `scripts/9_forcing_barplot.R:170–179`. No mixing implementation yet exists to execute against these examples.

**Findings.**

1. **Blocker for treating this as the current headline — `config.R:69–85`; both saved source configurations `:7–10`.**  
   Runs 2 and 7 use `mod8`; the current default is `loc100_linear`. Mixing the saved runs implements the November decision but does not produce the current model’s snowy/snow-free result. Recommend retaining it as the explicitly labelled model-8 experiment. Verify source model identities and destination labelling. **Fix adds provenance/description lines; changing to the current model requires separately approved fits.**

2. **Blocker to claiming a support-filtered calibration — `R/preparation.R:158–165`; `2026-11-04_snow_mixing_decision.md:7,10–11`.**  
   Panel support is absent, and “no refit” prevents retroactively filtering the fitted observations. The proposed diagnostic resolves disclosure, not fit contamination. Verify support counts from synthetic annual accumulators and confirm that the diagnostic alone leaves predictions unchanged. **Fix adds support columns and disclosure; exclusion would add a different scientific operation.**

3. **Should-fix in implementation — `R/run_manifest.R:160–194`.**  
   Ordinary current-run input checks cannot directly establish the lineage of both historical sources. An unrestricted stale-input override could conceal a mismatched source. Verify that the bounded import accepts the intended pair and rejects a changed artifact or incompatible predictor/model source. **Fix adds the narrowly scoped source reader and tests.**

4. **Should-fix in uncertainty wording — `R/random.R:8–15`; `scripts/6_prediction_model.R:55–79`.**  
   Identical seeds do not establish a scientifically justified joint posterior for separately fitted models. In cell A’s older example, matched draws have SD **0.03536**; reversing the snowy draw order gives `(0.20,0.45)`, with the same mean **0.325** but SD **0.17678**. Preserve the prescribed pairing, but describe intervals as the central range of those mixed simulations, conditional on fixed weights and pairing. They are not demonstrated uncertainty bounds for the forcing. **Fix adds a focused test and replaces overstrong wording; it does not add a new stochastic method.**

5. **Should-fix in missingness disclosure — `scripts/6_prediction_model.R:76–78`; `R/forcing_breakdown.R:43–51`.**  
   Missing weights require explicit missing summaries. Downstream, a missing month drops from the cell’s annual denominator; it is not equivalent to zero forcing. For two monthly values `(12,0)`, the mean is `6`; `(12,NA)` produces `12`. Verify this consequence and report valid months/area beside affected comparisons. **Fix adds missing-summary handling and disclosure; changing annual aggregation is outside this proposal.**

The mixture arithmetic itself has no defect identified by the hand check. Its principal limitations concern the estimand, support and uncertainty interpretation.

**What the proposed verification misses.**

Use `tools/verify_change.R` at the exact implementation commit in its separate worktree. No ad hoc driver is needed. Its `checks` interface already supports focused executable fixtures (`:17–23`).

The verification should cover:

- **Preservation:** the untouched prediction path against the appropriate legacy seed-1 anchor, with the recorded environment/thread requirements. Historical unseeded tolerances apply only to their original comparison, not to the new mixture.
- **Weight preparation:** the unequal-support two-year example; percentage scaling; valid zero versus invalid code; geographic cell assignment; empty support remaining missing.
- **Mixing:** the table above, shuffled input rows, exact endpoint selection, July/August with no snowy input, correct draw count, and summaries recomputed from mixed draws.
- **Support:** the approved threshold from known annual panel counts; existing albedo/share columns unchanged when support columns are added.
- **Downstream behaviour:** zero change gives zero forcing; consecutive complete differences telescope; the ice-advance identity above; script 10’s contributions sum to script 9; missingness has the documented denominator effect.
- **Source use:** genuine source manifests/hashes and the new import path. A test using only seeded/copied inputs is insufficient: the verifier automatically enables `allow_stale` when it copies products (`tools/verify_change.R:115`).

Passing anchors proves preservation of the old path. It cannot establish that MOD10CM detects ground snow correctly, that thin panels are adequate, that the fixed-modern assumption holds in the Holocene, or that the mixed intervals have calibrated coverage.

For the scientific comparison, use twelve months and the same downstream settings for the mixture and its snow-free control. Do not compare the mixture’s annual total directly with run 7’s ten-month mean (`2026-11-01_refit_runs_log.md:215–217`).

**Architectural additions and line cost.**

These are design estimates, including code, tests/specifications and documentation. Actual changes in this session are **+0/−0 = 0**. Documentation allowances include this report when saved, updates to existing records and verification reports; they do not imply a second design-document system.

| Part / architectural addition | Code added | Tests/specs added | Documents added | Removed | Net |
|---|---:|---:|---:|---:|---:|
| Extend script 2’s maps; conditional inclusion of the prepared snow input | 40 | 10 | 25 | 0 | +75 |
| New `tools/prepare_snow_weights.R`, fixed CSV/provenance inputs and path entries | 90 | 30 | 35 | 0 | +155 |
| Panel-support columns and the proposed diagnostic rule in the existing albedo reduction | 20 | 15 | 35 | 0 | +70 |
| One mixing function and script-6 branch, reusing existing output/summary flow | 75 | 40 | 70 | 20 | +165 |
| Two source-run settings, schema/historical defaults, bounded source-import checks | 60 | 25 | 25 | 0 | +110 |
| Explicit missing-summary handling | 10 | 15 | 15 | 0 | +40 |
| Existing verifier specifications and reports | 0 | 35 | 20 | 0 | +55 |
| Fixed-modern interpretation and precedent | 0 | 0 | 35 | 0 | +35 |
| Download record and raw-data ignore entry | 2 | 0 | 25 | 0 | +27 |
| Shared report context, questions, README/changelog links | 0 | 0 | 60 | 0 | +60 |
| **Total** | **297** | **170** | **345** | **20** | **+792** |

The estimated removal is relocation of script-6 statements into shared output flow, not deletion of scientific behaviour. No unrelated deletion is claimed as an offset.

Each named addition requires Chris’s specific approval under the supplied architecture rule. Existing tools cannot currently read MOD10CM, mix two source runs, or expose panel-specific support. The simpler alternatives are respectively the existing retrieval-share maps, keeping the two predictions separate, and reporting support as unknown. Those alternatives do not fully deliver the requested weighting.

No temperature emulator, scenario registry, new dependency, separate map script or new document type is proposed.

**Questions for Chris or Andria.**

These are proposed entries for the living question files; neither file was edited.

1. **Chris: is the first mixture the specified model-8 experiment, or should it instead use `loc100_linear`?**  
   Recommend the specified saved pair first. The alternative requires matching snowy and snow-free fits for the current model. Meanwhile the trunk runs the configured model with one calibration statistic; it performs no mixture.

2. **Chris/Andria: should minimum support describe predictions, or exclude observations from fitting?**  
   Recommend the diagnostic rule of three years with at least one equivalent qualifying day per land pixel, with its judgement status explicit. Alternatively choose a calibration exclusion rule and approve refitting. Meanwhile all nonmissing panel responses enter fitting without this threshold.

3. **Chris: approve the concrete preparation, map and prediction additions costed above?**  
   They enable the requested MOD10CM mixture while retaining the existing pipeline outputs and verifier. The simpler alternative is maps and separate runs only. No addition has been implemented.

4. **Chris: approve the 118-granule MOD10CM.061 acquisition into `data/mod10cm/061/`, once the separate size/catalogue check is supplied?**  
   Alternatively defer acquisition and produce the retrieval-share maps alone. Meanwhile there is no MOD10CM input.

5. **Andria: is detection-based MODIS snow acceptable for the first comparison, with canopy limitations stated?**  
   MOD10CM and the albedo snow flag share MODIS reflectance information; their agreement is not independent validation. The alternative is to require a ground-snow product or additional evidence before interpreting winter contrasts. Meanwhile the existing calibrations retain that detection limitation.

6. **Andria: retain the fixed-modern-snow claim for this result, or require changing past snow before it can support the paper?**  
   Recommend fixed modern weights now. The alternative requires dated monthly snow fields or a separately evidenced conversion method. Meanwhile neither the calibration nor the hindcast reconstructs past snow.

7. **Chris/Andria: retain the prescribed draw pairing with conditional interval wording, or require a new uncertainty model?**  
   Recommend retaining the pairing for this experiment and limiting the claim. A joint uncertainty treatment would be additional scientific work. Meanwhile script 6 simulates each fitted model separately, and forcing uses summary means.

**Not worth doing.**

Seven possible additions were excluded from the recommended implementation:

- Observation mixing followed by a ninth refit: explicitly rejected by Chris (`2026-11-04_snow_mixing_decision.md:4–8`).
- A separate snow-map script: script 2 already supplies the required plotting infrastructure.
- Automatic local fallback from MOD10CM to retrieval shares: would obscure which snow definition each result uses.
- A temperature-based palaeosnow model before its precedent and dated inputs are established.
- The archived water-balance model, 75 mm rule and distant gap filling (`archive/README.md:15–20`).
- GlobAlbedo as a mandatory new validation workflow: the archived extraction is one year, 2004, at pollen sites, rather than the current cell climatology (`archive/archive_2_monthly_GLOBALB.R:25–41`). It may later support a limited comparison if the source files and units are recovered.
- General scenario machinery, configurable threshold menus or a new approval/status register.

**Not checked.**

No R, pipeline, downloads, web searches, data-content reads, edits, commits or pushes were performed. The access restriction was taken conservatively: the actual albedo CSV header and provenance file were not opened; their schema and construction were traced from code and repository documentation. Raw product flags, source-run artifact availability/hashes, actual support counts and numerical results remain unchecked. The project skill’s paper-tools profile was not located.

The required historical design and decision were read; the decision contains a condensed earlier review. No current parallel reviewer’s conclusions were consulted. Agreement among delegated source traces is not validation.

The worktree remained clean. Unmerged branches are `plans-1202` (this design awaits review/decisions), `full-runs-1202` (full-run specifications; execution state not inspected), `annotated-interp` (retained annotation reference), and `northeast-forest-check` (dropped work, retained historically). Occupied named worktrees are the main checkout on `i16b-calibration`, `feature` on `feature/single-config`, `plans` on `plans-1202`, and `questions` on `full-runs-1202`; numerous detached verification worktrees also remain. Their running/retention state was not audited, so no cleanup is proposed.

Files read: project rules and specified skill; snow brief/decision/design, refit decisions/log, methods draft, question files, reference-check records, README/archive records, configuration, scripts 2/3/6/7/7a/8/9/10, relevant preparation/path/manifest/random/difference/kernel/forcing helpers, tests/verifier/specifications, and run-2/run-7 configurations/manifests; tools: 35 `functions.exec` batches containing 126 read-only shell calls across the team, plus three delegated evidence tasks and coordination messages.