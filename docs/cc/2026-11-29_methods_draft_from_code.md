# Methods bullets from the code: draft (29 November 2026)

**What this is.** A draft written from the code, for Chris's methods section. Every bullet comes from the trunk
`chris-dev` at commit `eb2f2e0`, read in the worktree `paleo-RF-wt/questions`. The effective configuration is
`config.R` (MD5 `2dcc081f702f9c7e495258628a1e761c`). Nothing was run for this draft. Each bullet gives its source as
file:line. "Configured" means the code and settings specify it. "Run" means a verification report shows it ran.
**[open]** marks a choice the code leaves undecided or a known open question. Nobody has approved this wording yet.

**Configuration and execution statement.**
- The final configuration was run from scratch, scripts 1 to 10, at `d0ed354` (`docs/cc/verification/2026-11-21_gate-final-full_report.md`: PASS). There is no anchor for this configuration, so that run shows the pipeline runs end to end; it does not check numbers.
- Pipeline code changed after `d0ed354` only by dead-code deletions and a comment fix, each verified (`2026-11-20_gate-fixes-tail_report.md`, `2026-11-21_gate-fixes-script4-2_report.md`, `2026-11-21_gate-fixes-script9_report.md`).
- The chosen cross-validation model (`loc100_linear`) has its own full pipeline run, a settings override of `config.R` at `1d31cfc` (`docs/cc/verification/2026-11-07_cv2-winner.R:14`, report `_report.md`).
- **Discrepancy to resolve:** `config.R:83` still sets `model_id = "mod8"`, and its comment (`config.R:71-72`) says cross-validation "is to choose it". As committed, the trunk therefore predicts with model 8, not with the model the cross-validation chose. See section 6.

---

## 1. Data inputs

**Land cover (pollen-based reconstruction)**
- Land cover is the fraction of each 1° cell in three classes: evergreen trees (ET), summergreen trees (ST) and open land (OL). There are 25 time slices: 50, 200 and 500 BP, then every 500 years from 1,000 to 11,500 BP. Sources: `config.R:33`; `README.md` ("What the pipeline does", item 1).
- The fractions come from REVEALS pollen-vegetation modelling followed by a Bayesian spatial (GMRF) interpolation with an ice mask (Dawson et al. 2025, Climate of the Past 21, 2031-2060, §2.3). This was done outside this repository and is a fixed input: `data/veg_posts_interp_ice.RDS`, MD5 `7bb1d2da…`, equal to `tests/frozen_inputs.md5:94`. Sources: `R/paths.R:44`; `docs/cc/2026-11-06_cv_protocol_v2.md:295`.
- The input holds 200 posterior draws per cell, slice and class. Script 1 reduces them to their **mean** (`land_cover$reduction = "mean"`). A median option exists, rescaled so the three classes sum to 1. Sources: `config.R:39`; `scripts/1_veg_lct_prep.R:29`; `R/preparation.R:22-38`.
- Every cell and slice must have finite, non-negative fractions with ET + OL + ST = 1 to within 1e-9. Otherwise the run stops; nothing is rescaled silently. Sources: `scripts/1_veg_lct_prep.R:34`; `R/preparation.R:76-87`.
- The slices are named intervals following the PAGES LandCover6k bins. Each name from 1,000 to 11,500 BP stands for the bin from 200 years older to 300 years younger. 50 BP covers about 1850 CE to the present. Source: `docs/cc/questions_for_andria_general.md:24-47` (Andria's answer, checked against Dawson et al. 2025 §2.2).
- **[open]** Calibrating the 50 BP slice (about 1850-2024) against 2000-2009 albedo is an assumption to be stated in the methods (Chris, 16 November). A summary of the sample ages in that bin is parked. Source: `questions_for_andria_general.md:47-49`.
- **[open]** Land-cover uncertainty is not carried forward past script 1 (see section 7).

**Elevation**
- Each cell's elevation is the mean of the GMTED2010 30-arc-second mean-elevation grid over the cell's non-sea area. A pixel at exactly 0 m is taken as sea, and lakes are kept. Precedents: New et al. 2002; ISLSCP II HYDRO1k. The table is `data/elev_land_mean_cells.csv` (MD5 `d07cd1cb…`), made once by `tools/prepare_land_elevation.R`. Sources: `config.R:47`; `scripts/1_veg_lct_prep.R:44-55`; `tools/prepare_land_elevation.R:1-45`.
- Known limitations, which Chris chose to state rather than fix:
  - four cells read 31-179 m low where GMTED carries land heights over sea inlets;
  - land at exactly 0 m is treated as sea (at most about 7% of a cell's area);
  - a coastal pixel that is part sea holds the mean of land and 0 m.

  Source: `tools/prepare_land_elevation.R:29-39`.

**Satellite albedo (MODIS)**
- **Calibration target:** monthly blue-sky albedo for 2000-2009 over the land pixels of each 1° cell (`albedo$source = "modis_cells"`, `statistic = "all_days"`, `version = "full_75"`). The table is `data/albedo_modis_cells.csv`, MD5 `d73c54cc…`, written 29 October 2026, with its provenance note. Sources: `config.R:49-67`; `R/paths.R:51-52`; `data/albedo_modis_cells_provenance.txt:1-5`.
- **Product:** MCD43A3 and MCD43A2 collection 6.1, daily, 500 m, shortwave broadband (0.3-5 µm), from 5 March 2000 to 31 December 2009. Source: `tools/prepare_bluesky_albedo.R:19-24, 118-119`.
- **Blue-sky albedo:** (1 − f) × black-sky + f × white-sky (Lucht et al. 2000). f is ERA5's all-sky diffuse fraction, (ssrd − fdir)/ssrd, in the hour containing local solar noon. The result is therefore the noon blue-sky albedo. Source: `tools/prepare_bluesky_albedo.R:25-32`.
- **Quality:** full BRDF inversions only (QA 0, 2, 4, 6). Source: `tools/prepare_bluesky_albedo.R:33-35, 125`.
- **Low sun:** noon solar zenith at most 75°, following Jia et al. 2022. The rule removes the north in winter: in December only cells south of about 53 N keep a value. Source: `tools/prepare_bluesky_albedo.R:36-41, 130-132`.
- **Land:** a pixel counts as land if MCD43A2's land/water class is land on more than half of its days with a class. Shoreline pixels are excluded. Sources: `tools/prepare_bluesky_albedo.R:42-47, 144`; `questions_for_andria_scientific_from_2026-10-20.md:167-176`.
- **Averaging:** within each year, the mean over all qualifying land pixel-days of the cell; then the years weighted equally. There is no gap filling and no minimum number of days, and the counts are kept beside each value. Source: `tools/prepare_bluesky_albedo.R:52-63`.
- **Snow:** for each day, MCD43A2's snow flag sorts the day into snowy, snow-free or unknown. The all-days value includes the unknown days. Source: `tools/prepare_bluesky_albedo.R:48-51`.
- **Attaching to cells:** the table is matched to the calibration cells on the exact cell centre, with nothing filled. A cell-month with no value is left out of that month's fit. Albedo values of exactly 0 are set to 1e-4, because the beta model needs values strictly between 0 and 1. Sources: `R/preparation.R:115-140`; `scripts/2_calibration_lct_bluesky.R:169-174, 237`.
- **Sensitivity versions** that are configured but not used in the headline: `any_75` (any processed retrieval), `full_70` (70° zenith) and `full_nocut` (no sun-angle rule, for the November-February check). The original 0.25° raster (`legacy_raster`) is kept as the legacy setting; its maker and method are unknown. Sources: `config.R:54-64`; `configs/legacy_config.R`.
- **[open]** Calibration cells resting on very few retrievals enter at full weight; no minimum share and no weights are applied. Sources: `questions_for_andria_scientific_from_2026-10-20.md:199-206, 248-252`; changelog `docs/cc/changelog_single_config_migration.md:1537-1540`.
- **[open]** Whether shoreline pixels should count as land is Chris's call of 22 October; Andria's view is invited (`questions_for_andria_scientific_from_2026-10-20.md:167`).
- **[open]** The kernels respond to a sunlight-weighted albedo, but the input is the noon albedo. The claim that this offset cancels in the slice differences is reasoning, not yet checked (`questions_for_andria_scientific_from_2026-10-20.md:211-220`).
- **[open]** Northern winter gap: from October to February the hindcast predicts albedo north of the northernmost cell that has a calibration albedo (in December, 1,344 of 2,659 past cells). Whether to show, mask or weight these cells is asked. Sources: changelog `:1759-1760`; `questions_for_andria_scientific_from_2026-10-20.md:382-384`.

**Land-cover products (MODIS)**
- The pipeline on `chris-dev` reads no MODIS land-cover product. MCD12Q1 was used only in the northeast forest-albedo check, which was dropped (branch `northeast-forest-check`). MOD44W was considered for the elevation sea mask and rejected. Sources: grep of `R/`, `scripts/`, `tools/` (only `tools/prepare_land_elevation.R:25-28` names MOD44W); `questions_for_andria_scientific_from_2026-10-20.md:284-295`.
- The MCD43A2 land/water class (above) is the only satellite water rule in use.

**Ice: masks and fractions**
- **Calibration ice mask:** modern cells whose centre lies under the 1 ka ice polygon (the first of the 21 glacier outlines, `data/map-data/ice/glacier_shapefiles_21-1k.RDS`) are left out of the calibration. There are 48 such cells: present-day ice caps to which the interpolation gave vegetation fractions. They stay in the prediction domain. Sources: `config.R:79-85`; `scripts/2_calibration_lct_bluesky.R:44-54`; `R/preparation.R:62-68`.
- **Ice fraction for the forcing (headline):** `ice$fraction_source = "dalton_ice"`, the raster `data/Dalton_QSR_2020_Ice/dalton_interpolated_LC6k.tif` (MD5 `9f381624…`, equal to `tests/frozen_inputs.md5:46`). It holds the margins of Dalton et al. 2020 interpolated to the slices, one band per slice. Sources: `config.R:122-131`; `R/paths.R:56`; `scripts/7a_alb_diff_full.R:46-84`.
- **Alternatives configured:** NADI-1 (Dalton et al. 2023, Zenodo doi:10.5281/zenodo.8161764) in its optimal, minimum or maximum reconstruction (`data/nadi1_fractions/*.tif`), built by `tools/build_nadi1_fractions.R`. Sources: `config.R:126-128`; `R/paths.R:60-62`.
  - Each slice from 1,000 to 11,500 BP takes the snapshot of the same age, with no interpolation.
  - 500, 200 and 50 BP take the 1,000 BP ice.
  - A cell's fraction is ice area over whole-cell area (sea included), measured in an equal-area projection and checked for area conservation.
  - NADI-1's minimum and maximum bracket where the margin could have been; they are not confidence limits.

  Source: `tools/build_nadi1_fractions.R:18-46`.
- Script 7's maps and ice flags follow the same setting: the 21 outlines for `dalton_ice`, or the NADI-1 cells with fraction above 0.5. Source: `scripts/7_plot_preds.R:37-60`.
- **[open]** **Old-ice dating convention unknown.** Dalton et al. 2020 kept an uncalibrated radiocarbon chronology and also gave calibrated equivalents. Nothing on record shows which scale was used to make this project's raster, or who interpolated it and how. Sources: `docs/cc/2026-11-16_ice_comparison_design_codex_gpt6astra.md:34, 384`; `config.R:125`; `questions_for_andria_scientific.md:780` (C0b).
- **[open]** Whether NADI-1 becomes the default, and how to treat the ice of the young slices, are both left with Chris and Andria. Changelog `:2012-2013`.
- **[open]** The two ice sources disagree at the modern slice: the 1 ka ice is carried to 50 BP. The forcing is unaffected. Source: `questions_for_andria_scientific.md:630`.

**Radiative kernels and the modern comparison**
- Three monthly kernels, read through settings:
  - HadGEM3-GA7.1 `albedo_sw` (all-sky, TOA);
  - CAM5 `FSNT` (all-sky, TOA);
  - CACK v1.0 `CACK CM` (all-sky, the 2001-2016 climatological mean).

  The headline is HadGEM3. Sources: `config.R:152-155, 174`; `R/kernels.R:7-16`; `R/paths.R:63-65`; `scripts/8_radiative.R:31, 56-93`.
- Modern forcing agents: IPCC AR6 WG1 Chapter 7 effective radiative forcing for 1750-2019, with 5-95% bounds, year 2019. The agents shown are CO2, CH4, stratospheric water vapour, land-use albedo and aerosols. Sources: `scripts/9_forcing_barplot.R:127-129, 206-224`; `R/paths.R:66-68`.
- **[open]** The kernel choices (Chris, 14 October) are still to be reviewed by Andria. The clear-sky kernels are kept as a sensitivity (`config.R:146-151`; `questions_for_andria_scientific.md:947, 993`).

**Glacier albedo**
- The headline uses a fixed glacier albedo of **0.68** in every month (`ice_albedo_fixed`). A month-by-month column (`ice_albedo_sc`, 0.56-0.80) feeds the `*_icesc_*` sensitivity variants, and `ice_albedo` (0.6-0.8) feeds script 7's maps only. Sources: `data/albedo_glacier_monthly.csv:1-13` (MD5 `f59add22…`); `config.R:140-142`; `scripts/7a_alb_diff_full.R:117-122`.
- **[open]** The values have no source: Andria called the seasonal columns essentially made up. 0.68 has numerical precedent (Gandy et al. 2023, Table 2; Alexander et al. 2014). Chris decided on 16 November to keep 0.68 with 0.50 and 0.80 as prominent sensitivity cases. On 27 November it was agreed to wait for advice from Andria's Earth-system-modelling colleague before running those cases. They are not yet configured or run. Sources: `questions_for_andria_scientific_from_2026-10-20.md:452-470`; `docs/cc/2026-11-27_handover_to_laptop.md:57-58, 80`.

---

## 2. Calibration: albedo models by month

- **Calibration table:** one row per modern (50 BP) cell, holding the land-cover fractions, the elevation and twelve monthly albedos. Sources: `scripts/1_veg_lct_prep.R:63-68`; `scripts/2_calibration_lct_bluesky.R:239-242`.
- **Twelve separate monthly models**, each a beta-regression GAM with a logit link (`mgcv::bam`, `betar`), fitted to that month's cells with an albedo and every predictor (`na.omit`). Sources: `R/model_registry.R:107-110, 137-144`; `config.R:27`.
- **Prediction model as configured (`mod8`):** `s(x, y, bs = "gp", k = 500) + s(elev, k = 50) + s(OL, ET, ST, bs = "tp", k = 200)`, fitted by **REML**. Sources: `R/model_registry.R:33-34`; `config.R:83`; `scripts/4_calibration_model.R:93-103`.
- **Prediction model as chosen by cross-validation (`loc100_linear`):** `s(x, y, bs = "gp", k = 100) + s(elev, k = 50) + ET + ST`, so cover is linear on the logit scale with open land as the reference. Source: `R/model_registry.R:80-81`. See section 6 and the discrepancy above.
- **Fitting controls:** at most 500 iterations, 8 threads. Convergence is checked from the loop count and the smoothing-parameter optimiser, because `bam` always reports converged. Sources: `R/model_registry.R:120, 157-184`.
- **Row check:** before fitting, a month with fewer rows than the largest model has coefficients stops the run. Source: `scripts/4_calibration_model.R:29-36`.
- **AIC ladder (reported, not used to choose):** eight nested-in-spirit models (`mod1`-`mod8`) are fitted by ML and compared by conditional AIC per month. The chi-square analysis of deviance was removed because models 5-8 are not nested. Seven spatial experiments are also fitted by REML. Sources: `config.R:73-78`; `R/model_registry.R:15-50, 89-91`; `scripts/4_calibration_model.R:41-86`.
- **Evaluation:** script 5 compares simulated with observed albedo per month: correlation, error quantiles, and the share of observed cells inside the 95% simulated interval (observed cells only). Sources: `scripts/5_calibration_eval.R:22-56`; changelog `:1455`.
- **Snowy and snow-free calibrations.** The setting `albedo$statistic` can fit the same models to the snow-free or the snowy albedo of the cell table instead of all days. That is a calibration on snow-free (or snowy) retrievals only, not a forcing without snow. Sources: `config.R:57-59`; `R/preparation.R:95-96`.
  - Both were run as separate full pipelines with model 8 before the cross-validation: run 2 (snow-free, all months) and run 7 (snowy, every month but July and August). Source: `docs/cc/2026-11-01_refit_runs_log.md:19, 214-230`.
  - The headline calibration remains all-days.
- Agreed on 27 November: snow is **not** a covariate in the albedo model, because the data do not support it (handover `:59-60`).
- **[open]** How to weight or mix the snowy and snow-free predictions. The 4 November plan mixes the two runs' predictions draw by draw using MOD10CM's monthly snow-cover fraction for 2000-2009, with snow-free alone in July and August. No mixing code exists on the trunk (no MOD10CM reference in `R/`, `scripts/`, `tools/`). On 27 November Chris took on working out the weighting. Sources: `docs/cc/2026-11-04_snow_mixing_decision.md:1-14`; handover `:61-64`.
- **[open]** A snow-free winter retrieval under a dense conifer canopy may hide snow on the ground. This would bias the snow-free contrast between evergreen cover and open land. Source: `questions_for_andria_scientific_from_2026-10-20.md:242-247`.
- **[open]** Twelve independent monthly models (`questions_for_andria_scientific.md:602`, B7); the location term's meaning, possibly a proxy for climate and chiefly snow (handover `:84-86`).

---

## 3. Interpolation

- **In space:** the only spatial interpolation is upstream, in the land-cover product (REVEALS plus Bayesian GMRF interpolation; Dawson et al. 2025) and in the old ice raster (Dalton 2020 margins interpolated to the slices, by an unknown party). The pipeline itself only reads values at cell centres. Sources: `README.md` item 1; `config.R:125`; `scripts/7a_alb_diff_full.R:64-84`.
- **In time:** the pipeline does not interpolate between slices. Albedo is hindcast at each reconstructed slice, and differences are taken between consecutive slices (section 4). NADI-1 snapshots are matched to slices by age, without interpolation (`tools/build_nadi1_fractions.R:27-29`).
- **Hindcast:** each month's selected model predicts albedo for every cell and slice from that slice's cover fractions, holding each cell's location and modern elevation. Source: `scripts/6_prediction_model.R:34-58`.

---

## 4. Slice differences

- **Pairs:** consecutive configured slices (25 slices, 24 pairs). Every albedo change is **younger minus older**. Sources: `config.R:33`; `scripts/7a_alb_diff_full.R:170-199`; `R/differences.R:13-15`.
- **Vegetation albedo used:** the mean of the simulated draws for each cell, slice and month (`alb_mean` of the prediction summary), not the deterministic fitted mean. Sources: `scripts/6_prediction_model.R:72-79`; `scripts/7a_alb_diff_full.R:36, 124`.
- **Domain:** cells west of 170 W are dropped before differencing. Cells with no ice fraction are dropped. Source: `scripts/7a_alb_diff_full.R:86-89` (`config.R:114`).
- **Readvance smoothing:** where a cell's ice fraction grows from the older to the younger slice, the fraction is replaced once by the mean of its neighbouring slices. Source: `R/differences.R:47-53`.
  - With the old raster this gives 186 readvancing pairs before the averaging and 228 after, 75 of them created by it. Changelog `:2005-2006`.
  - **[open]** Whether to keep the readvance averaging is with Andria (`questions_for_andria_scientific.md:868`, C2; changelog `:2012-2013`).
- **Threshold ("all-or-nothing") family**, `endpoint` method:
  - A slice counts as ice if its adjusted fraction exceeds 0.5. It then takes the glacier albedo; otherwise it takes its vegetation albedo. The change is the difference of the two endpoint states. Sources: `config.R:132, 139`; `R/differences.R:58-60, 76-87, 168-175`.
  - A pair with vegetation at both ends is a vegetation step. A pair with ice at either end is an ice step.
  - The original `legacy_components` arithmetic recorded an advance across the threshold as zero and double-counted some pairs; it is kept only in the legacy configuration. Source: `R/differences.R:28-39`.
  - **[open]** The threshold value 0.5 (questions C0 and C2).
- **Partial-ice ("area share") family**, the headline:
  - Each slice's albedo is f × glacier albedo + (1 − f) × vegetation albedo, where f is the adjusted ice fraction.
  - The total change is (1 − f_old)(a_young − a_old) + (f_old − f_young)(a_young − a_glacier).
  - The glacier albedo depends on the month only, so where ice persists at both ends its own change is zero.

  Source: `R/differences.R:142-149`.

---

## 5. Forcing

- **Per cell, month and pair:** forcing (W m⁻²) = albedo change × kernel. HadGEM3 and CAM5 are in W m⁻² per 1% albedo and stored negative, hence × 100. CACK is per unit albedo and stored positive, hence × (−1). A brighter surface therefore gives a negative forcing; **positive means warming**. Kernels are sampled at the cell centre on 0-360° longitude. Sources: `scripts/8_radiative.R:37-42, 99-139`; `scripts/9_forcing_barplot.R:121`.
- **Latitude window:** only cells strictly between 27 and 74 N are kept. Sources: `scripts/8_radiative.R:95-97`; `config.R:114`.
  - **[open]** The domain limits are inherited, not chosen (questions D3, C5).
- **Headline variant:** `veg_ice_parts`, the partial-ice total with the fixed glacier albedo (Andria's answer of 19 October). The headline must be one of the four totals. Sources: `config.R:163-171`; `scripts/9_forcing_barplot.R:43-50`.
- **The two split rules at an ice advance.** Both split the same partial-ice total into a vegetation part and an ice part, and the two parts add up to the total. Source: `R/differences.R:125-158`.
  - **First rule (`veg_part` / `ice_part`):**
    - vegetation part = (1 − f_old)(a_young − a_old), the vegetation change on the land ice-free at the **older** slice;
    - ice part = (f_old − f_young)(a_young − a_glacier).

    When ice advances, the vegetation part includes land that ends under ice. Sources: `R/differences.R:128-131, 143-145`; `config.R:178`.
  - **Second rule (`veg_part_exposed` / `ice_part_exposed`):**
    - vegetation part = (1 − max(f_old, f_young))(a_young − a_old), the vegetation change only on the smaller of the two ice-free shares;
    - ice part = the rest of the total.

    It is made only with the `endpoint` method. Sources: `R/differences.R:132-139, 156-158`; `config.R:181-185, 189`; `scripts/8_radiative.R:141-152`.
  - The two rules agree wherever ice retreats or stays. The smaller share equals the land ice-free at both slices only if the ice footprints within a cell are nested, so the second rule is an attribution convention, not a measured overlap. Source: `R/differences.R:134-139`.
  - On the old-ice and NADI-1 runs the two rules' vegetation parts differed by at most 0.0003 W m⁻² in any period. Changelog `:2003-2004`.
  - **[open]** Which split the paper uses is Andria's choice (`config.R:181-183`; changelog `:2012-2013`).
- **Threshold split:** `veg_thresh` + `ice_thresh` = `veg_ice_thresh`, by kind of step. Before aggregation the part that does not apply is set to 0, so cells with both kinds of step stay in both bars. Sources: `config.R:175-180`; `R/forcing_components.R:1-46`; `scripts/9_forcing_barplot.R:195-202`.
- **Sensitivity variants (HadGEM3 only):** the ten listed in `sensitivity_variants`:
  - the threshold total and its two parts;
  - the partial-ice total and its two parts under each split rule;
  - the two month-by-month glacier-albedo totals.

  Sources: `config.R:186-189`; `scripts/9_forcing_barplot.R:52-79, 198-203`.
- **Aggregation to periods** (script 9):
  1. Pairs are grouped into seven periods bounded at 50, 500, 2,000, 4,000, 6,000, 8,000, 10,000 and 11,500 BP. The oldest period is labelled 10-11.5 ka. A pair is filed under the period of its younger end, and no pair may cross a boundary.
  2. A cell-month missing any pair within a period is dropped for that period.
  3. Forcing is **summed** over the pairs in each period; the sum telescopes to the endpoint change.
  4. The months are averaged with equal weight.
  5. The cells are combined in two ways: area-weighted to a domain mean, and summed as Σ(rf × area)/5.101×10¹⁴ m² for a **global-equivalent** value. The headline plots the global-equivalent value beside the IPCC values.

  Cell area is the whole 1° cell, sea included. Sources: `config.R:102-108, 162`; `R/forcing_periods.R:17-55`; `scripts/9_forcing_barplot.R:86-119, 170-180`; `scripts/7a_alb_diff_full.R:106-113`.
  - **[open]** Equal month weights ignore month length and insolation (`scripts/9_forcing_barplot.R:99-106`, A6).
  - **[open]** Coastal and lake cells use whole-cell area (`questions_for_andria_scientific.md:1143`, C8).
- **Breakdown:** script 10 splits each period's total by month and by 10° latitude band. The parts add back to script 9's totals, and the script stops if they do not. Sources: `scripts/10_forcing_breakdown.R:1-37`; `config.R:193`.
- **Coarse differences for maps:** script 7 takes coarse-slice differences for its maps and for the EGU 2024 recipe, east-limited at 60 W. These are not the headline. Sources: `scripts/7_plot_preds.R:1, 213-214, 381`; `config.R:111-113`.

---

## 6. Model choice by cross-validation

- **Rule:** the calibration model is chosen by **protocol 2's score on nearby withheld cells**. The rule chose **`loc100_linear`** (location `k = 100`, linear cover). Sources: `docs/cc/2026-11-06_cv_protocol_v2.md`; changelog `:1744-1745`; decision 5 of 29 November on branch `cv-spatial-folds` (`docs/cc/2026-11-26_cv_spatial_folds_decisions.md:26-29`, commit `7f72a26`).
- **Candidates:** fifteen versions, crossing five location capacities (none, or `s(x, y, bs = "gp")` with k = 12, 30, 100 or 500) with three cover forms (linear `ET + ST`; thin-plate `s(OL, ET, ST)` with k = 50 or 200). Each has an intercept and `s(elev, k = 50)`, a beta logit link and REML. Model 8 is location 500 with the 200-basis cover. Sources: `R/model_registry.R:57-102`; `cv_protocol_v2.md:58-79`.
- **Inputs:** the main refit's calibration table (MODIS, all days, `full_75`), all twelve months. Source: `cv_protocol_v2.md:20-26`.
- **Target:** historical cell-slices (50 BP excluded) outside each month's modern cover range (the hull on the cover triangle), within 27-74 N.
  - Each slice and month has equal weight; within a slice, cells are weighted by area × ice-free fraction.
  - Cells are grouped by month, departure direction and cover-distance band (0-0.02, 0.02-0.05, 0.05-0.10, ≥ 0.10).

  Sources: `cv_protocol_v2.md:28-36, 97`; `R/cross_validation.R:22`.
- **Holdouts:**
  - Each holdout withholds, everywhere and in every month, the cells beyond the 80th percentile along one of at most three departure directions (70th or 90th if no month is feasible).
  - One tuning level; no buffer and no nested folds.
  - A month and holdout is feasible if it has enough training rows for the largest model and nearby scored cells in at least ten 5° × 5° blocks.

  Sources: `cv_protocol_v2.md:38-56`; `R/cross_validation.R:21-28, 49-57`.
- **Score:** squared error of the deterministic fitted mean on the albedo scale, over withheld cells **less than 250 km** from the nearest training row of that month and fold (exactly 250 km counts as far).
  - Errors are averaged within each group and combined with the frozen historical weights; the score is reported as RMSE.
  - A fit must converge (500 iterations, one retry at 2,000), or the configuration is ineligible.

  Sources: `cv_protocol_v2.md:81, 87-97`; `R/cross_validation.R:28-34`; `R/calibration_fit.R:5-31`.
- **Choice:** 1,000 resamples of the geographic blocks give the standard error of each model's paired difference from the best. Among models within one standard error of the best, the one with the fewest coefficients is chosen, then the earliest in the table. The fixed seed is 1549466984. Sources: `cv_protocol_v2.md:99-107`; `R/cross_validation.R:26, 342-369`; `R/model_registry.R:93-99`; `tools/cross_validate_albedo.R:30`.
- **Result:** nearby selection RMSE 0.0494 for `loc100_linear`, against 0.0660 for model 8 (3.5 standard errors). The score was recomputed independently with no defect found.
  - 61% of the margin over model 8 comes from four blocks in western and interior Alaska.
  - Without them, location 500 with linear cover ties the chosen model.
  - Under the stated truths, synthetic recovery passes 12 of 12 checks for the chosen model and for model 8.

  Sources: `docs/cc/2026-11-10_cv_protocol_v2_results_review_fable.md:83-91`; changelog `:1745-1764`.
- **Run:** all 53 cross-validation jobs at `1d31cfc` passed, including the chosen model's pipeline run, scripts 1-10 (changelog `:1785-1801`; `docs/cc/verification/2026-11-06_cv2-*`, `2026-11-07_cv2-winner*`). A PASS there means the job ran cleanly with its input checks; only the test and holdout jobs check content.
- **Far-cell check, reported beside the choice (it does not choose):** `tools/check_cv_far_cells.R` scores protocol 2's saved predictions on withheld cells 250 km or more from training, with no new fits. Source: branch `cv-spatial-folds`, `tools/check_cv_far_cells.R:1-25` at `8af92d1`.
  - First results: it picks the same model, but the lead is thin. The nearest simpler model is 1.33 standard errors behind on far cells, against 4.3 or more on nearby cells.
  - The lead rests on few cells, mostly in Alaska. 153 of 1,000 resamples missed a group.
  - 93.9% of the past outside-range target lies at a fitted cell's own place.

  Sources: handover `:33-38`; `2026-11-26_cv_far_cells_check_reconciliation_fable.md:8-18` (branch).
  - **[open]** Not yet verified, and not on the trunk: there is no verification spec or report. Chris's decision 7 is to trim it, verify it, then decide whether to merge.
- **Not built:** the buffered, spatially separated protocol (protocol 3, up to 2,160 fits). Chris decided on 29 November not to build it now; protocol 2 plus the far-cell check is the method, and the design stays on record. Source: `2026-11-26_cv_spatial_folds_decisions.md:30-31` (branch).
- **What it cannot show:**
  - unbiased performance of the selection procedure;
  - historical albedo accuracy;
  - accuracy for deep northeast-direction cover near training;
  - correct separation of vegetation, snow, climate and location effects.

  The vegetation part of the forcing differs between model versions in every period. Sources: `cv_protocol_v2.md:281-287`; `questions_for_andria_scientific_from_2026-10-20.md:327-330`.
- **[open]** Set `config.R`'s `model_id` to `loc100_linear`, or keep model 8 and show the chosen model as a sensitivity (`questions_for_andria_scientific_from_2026-10-20.md:358-360`, question 1). How to present the version-dependent vegetation forcing (question 6 there). Which claim the choice should support: prediction at new places, or the right albedo change at a known place (handover `:84-85`, not yet in the questions file).

---

## 7. Uncertainty

- **Albedo draws:** 100 draws per cell, slice and month from `gratia::simulate()` on the fitted model. These are new observations from the fitted beta distribution at fixed coefficients: residual scatter, **not** coefficient uncertainty. The summaries are the mean, sd, 2.5%, 50% and 97.5% quantiles. Sources: `config.R:87-94`; `scripts/6_prediction_model.R:21-26, 54-79`; `questions_for_andria_scientific.md:74-104` (A2).
- **Seeds:** each month and call gets its own seed derived from a base seed. The default `"random"` base is recorded in each run manifest; the cross-validation and refit runs used 1549466984. Sources: `R/random.R:1-30`; `config.R:90-93`.
- **Not propagated:**
  - land-cover posterior spread, since only the mean of 200 draws is used;
  - albedo draws into forcing, since script 7a differences the draw mean `alb_mean` only;
  - so the forcing carries no interval from the pipeline itself.

  Sources: `scripts/1_veg_lct_prep.R:29`; `scripts/7a_alb_diff_full.R:124`.
- **Spreads reported instead, each as a sensitivity:**
  - three kernels (`config.R:174`);
  - forcing variants and split rules (`config.R:186-189`);
  - ice reconstruction: old raster and NADI-1 optimal, minimum and maximum (`config.R:131`; changelog `:2002-2004`);
  - glacier albedo 0.50 and 0.80 ([open], not yet run);
  - albedo build versions (`config.R:60-64`);
  - model versions from the cross-validation.
- **[open]**
  - Which uncertainty the paper claims: the manuscript says "posterior samples" (A2).
  - 100 or 1,000 draws for the final results (A3; `questions_for_andria_scientific.md:109`).
  - Land-cover uncertainty propagation, which Andria called "a can of worms" and pinned to revisit after the workflow is complete (A1; `questions_for_andria_scientific.md:72`).

---

## Checks done and not done for this draft

- **Done:**
  - Every cited line was read at `eb2f2e0`.
  - Input MD5s were computed here for the land cover, the old ice raster, the NADI-1 rasters, the MODIS cell table, the elevation table, the glacier albedo and `config.R`. Land cover and Dalton match `tests/frozen_inputs.md5`.
  - Run status was read from verification reports and the changelog.
- **Not done:**
  - No pipeline run and no recomputation of any number.
  - Numbers quoted (RMSEs, standard errors, cell counts, forcing values) are copied from reviews, the changelog and the handover note, not recomputed.
  - No independent review by Fable or Astra, as the skill requires before these bullets are final.
  - No approval of the wording by Chris or Andria.
