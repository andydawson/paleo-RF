# Methods bullets from the code: draft (29 November 2026)

**What this is.** A draft written from the code, for Chris's methods section. It was first written from the trunk
`chris-dev` at commit `eb2f2e0` (`config.R` MD5 `2dcc081f702f9c7e495258628a1e761c`), then corrected on 3 December
against `50649fb` (`config.R` MD5 `a79cee259b7d9eb358a8e556370f804b`) after reviews by Fable and Astra
(`docs/cc/2026-12-02_methods_wording_*`). Each bullet gives its source as file:line at `50649fb`. "Configured" means
the code and settings specify it. "Run" means a verification report shows it ran.
**[open]** marks a choice the code leaves undecided or a known open question. Nobody has approved this wording yet.
Results are not methods; those noted while drafting are in the last section, each with its configuration.

**Configuration and execution statement.**
- The present configuration selects `loc100_linear` (Chris, 29 November) and the old ice raster. It was run as it stands, scripts 1 to 10, at `50649fb`, with the base seed fixed at 1549466984 instead of random (`docs/cc/verification/2026-12-03_full-run-dalton_report.md`: PASS). A companion run differs only in the ice, NADI-1's best estimate (`2026-12-03_full-run-nadi1_report.md`: PASS); Chris regards it as the best method so far and the closest to publication. **[open]** Which run supplies the paper's numbers is not decided. Their forcing is compared in `docs/cc/2026-12-03_full_runs_ice_comparison.md`.
- In both runs script 4 was not rerun: its fits were copied from the run of 7 November at `1d31cfc`, the same model on a byte-identical calibration table (`docs/cc/verification/2026-12-02_full-run-nadi1.R:4-7`). The runs establish completion and the pipeline's own internal checks; neither has an external numerical reference. Earlier complete runs: at `d0ed354` with model 8 (`2026-11-21_gate-final-full_report.md`), and at `1d31cfc` with `loc100_linear` by override (`2026-11-07_cv2-winner_report.md`).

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
- **Land:** a pixel counts as land if MCD43A2's land/water class is land on more than half of its days with a class. Shoreline pixels are excluded. This is the only satellite water rule in use; no MODIS land-cover product is read (MOD44W was considered for the elevation sea mask and rejected). Sources: `tools/prepare_bluesky_albedo.R:42-47, 144`; `tools/prepare_land_elevation.R:25-28`; `questions_for_andria_scientific_from_2026-10-20.md:167-176, 284-295`.
- **Averaging:** within each year, the mean over all qualifying land pixel-days of the cell; then the years weighted equally. There is no gap filling and no minimum number of days, and the counts are kept beside each value. Source: `tools/prepare_bluesky_albedo.R:52-63`.
- **Snow:** for each day, MCD43A2's snow flag sorts the day into snowy, snow-free or unknown. The all-days value includes the unknown days. Snowy and snow-free values use yearly class means weighted by that class's share of the year's qualifying retrievals, so the snowy, snow-free and unknown parts mix back exactly to the all-days mean. Sources: `tools/prepare_bluesky_albedo.R:48-51, 527-536`.
- **Attaching to cells:** the table is matched to the calibration cells on the exact cell centre, with nothing filled. A cell-month with no value is left out of that month's fit. Albedo values of exactly 0 are set to 1e-4, because the beta model needs values strictly between 0 and 1. Sources: `R/preparation.R:115-140`; `scripts/2_calibration_lct_bluesky.R:169-174, 237`.
- **Sensitivity versions** that can be selected but are not used in the headline: `any_75` (any processed retrieval), `full_70` (70° zenith) and `full_nocut` (no sun-angle rule, for the November-February check). The original 0.25° raster (`legacy_raster`) is kept as the legacy setting; its maker and method are unknown. Sources: `config.R:54-64`; `configs/legacy_config.R`.
- **[open]** Calibration cells resting on very few retrievals enter at full weight; no minimum share and no weights are applied. Sources: `questions_for_andria_scientific_from_2026-10-20.md:199-206, 248-252`; changelog `docs/cc/changelog_single_config_migration.md:1537-1540`.
- **[open]** Whether shoreline pixels should count as land is Chris's call of 22 October; Andria's view is invited (`questions_for_andria_scientific_from_2026-10-20.md:167`).
- **[open]** The kernels respond to a sunlight-weighted albedo, but the input is the noon albedo. The claim that this offset cancels in the slice differences is reasoning, not yet checked (`questions_for_andria_scientific_from_2026-10-20.md:211-220`).
- **[open]** Northern winter gap: from October to February the hindcast predicts albedo north of the northernmost cell that has a calibration albedo (in December, 1,344 of 2,659 past cells). Whether to show, mask or weight these cells is asked. Sources: changelog `:1759-1760`; `questions_for_andria_scientific_from_2026-10-20.md:382-384`.

**Ice: masks and fractions**
- **Calibration ice mask:** modern cells whose centre lies under the 1 ka ice polygon (the first of the 21 glacier outlines, `data/map-data/ice/glacier_shapefiles_21-1k.RDS`) are left out of the calibration. There are 48 such cells: present-day ice caps to which the interpolation gave vegetation fractions. They stay in the prediction domain. Sources: `config.R:80-86`; `scripts/2_calibration_lct_bluesky.R:44-54`; `R/preparation.R:62-68`.
- **Ice fraction for the forcing (default):** `ice$fraction_source = "dalton_ice"`, the raster `data/Dalton_QSR_2020_Ice/dalton_interpolated_LC6k.tif` (MD5 `9f381624…`, equal to `tests/frozen_inputs.md5:46`). It holds the margins of Dalton et al. 2020 interpolated to the slices, one band per slice. Sources: `config.R:123-132`; `R/paths.R:56`; `scripts/7a_alb_diff_full.R:46-84`.
- **Alternatives that can be selected:** NADI-1 (Dalton et al. 2023, Zenodo doi:10.5281/zenodo.8161764) in its optimal, minimum or maximum reconstruction (`data/nadi1_fractions/*.tif`), built by `tools/build_nadi1_fractions.R`; the optimal one is used in the companion full run. Sources: `config.R:127-129`; `R/paths.R:60-62`.
  - Each slice from 1,000 to 11,500 BP takes the snapshot of the same age, with no interpolation.
  - 500, 200 and 50 BP take the 1,000 BP ice.
  - A cell's fraction is ice area over whole-cell area (sea included), measured in an equal-area projection and checked for area conservation; with script 7a's spherical cell areas the ice totals come out 0.5 to 0.8% smaller (`:38-42`).
  - NADI-1's minimum and maximum bracket where the margin could have been; they are not confidence limits.

  Source: `tools/build_nadi1_fractions.R:18-46`.
- Script 7's maps and ice flags follow the same setting: the 21 outlines for `dalton_ice`, or the NADI-1 cells with fraction above 0.5. Source: `scripts/7_plot_preds.R:37-60`.
- **[open]** **Old-ice dating convention unknown.** Dalton et al. 2020 kept an uncalibrated radiocarbon chronology and also gave calibrated equivalents. Nothing on record shows which scale was used to make this project's raster, or who interpolated it and how. Sources: `docs/cc/2026-11-16_ice_comparison_design_codex_gpt6astra.md:34, 384`; `config.R:126-127`; `questions_for_andria_scientific.md:780`.
- **[open]** Whether NADI-1 becomes the default is left with Chris and Andria. Changelog `:2012-2013`.
- **[open]** The land-cover product flags no ice at 50, 200 and 500 BP, while the ice fractions used for the forcing (old raster and NADI-1 alike) keep the 1 ka ice there. Constant retained ice gives no ice-change term, but still reduces the vegetation contribution through the ice-free fraction. The young-slice ice convention remains unresolved (`questions_for_andria_scientific.md:630`).

**Radiative kernels and the modern comparison**
- Three monthly kernels, read through settings:
  - HadGEM3-GA7.1 `albedo_sw` (all-sky, TOA);
  - CAM5 `FSNT` (all-sky, TOA);
  - CACK v1.0 `CACK CM` (all-sky, the 2001-2016 climatological mean).

  The headline is HadGEM3. Sources: `config.R:153-156, 175`; `R/kernels.R:7-16`; `R/paths.R:63-65`; `scripts/8_radiative.R:31, 56-93`.
- Modern forcing agents: IPCC AR6 WG1 Chapter 7 effective radiative forcing for 1750-2019, with 5-95% bounds, year 2019. The agents shown are CO2, CH4, stratospheric water vapour, land-use albedo and aerosols. Sources: `scripts/9_forcing_barplot.R:127-129, 206-224`; `R/paths.R:66-68`.
- The pipeline's global-equivalent value is the direct shortwave albedo effect at the top of the atmosphere. It is shown beside IPCC effective radiative forcing but does not estimate the rapid adjustments included in it (`questions_for_andria_scientific.md:1130`).
- **[open]** The kernel choices (Chris, 14 October) are still to be reviewed by Andria. The clear-sky kernels are kept as a sensitivity (`config.R:147-152`; `questions_for_andria_scientific.md:947, 993`).
- **[open]** The same monthly kernel is used for every slice; Holocene changes in insolation, cloud and atmosphere are not included. Asked and not answered (`questions_for_andria_scientific.md:954-959`). Whether each kernel is read at the right place has not been checked independently: every cell returns a value, which is consistent with a correct reading but does not prove it. Chris chose on 20 November not to add a spot check (`questions_for_andria_scientific.md:940-947`; changelog `:2257-2261`).

**Glacier albedo**
- The headline uses a fixed glacier albedo of **0.68** in every month (`ice_albedo_fixed`). A month-by-month column (`ice_albedo_sc`, 0.56-0.80) feeds the `*_icesc_*` sensitivity variants, and `ice_albedo` (0.6-0.8) feeds script 7's maps only. Sources: `data/albedo_glacier_monthly.csv:1-13` (MD5 `f59add22…`); `config.R:141-143`; `scripts/7a_alb_diff_full.R:117-122`.
- **[open]** The values have no source: Andria said the seasonal columns have no real basis. 0.68 has numerical precedent (Gandy et al. 2023, Table 2; Alexander et al. 2014). Chris decided on 16 November to keep 0.68 with 0.50 and 0.80 as prominent sensitivity cases. On 27 November it was agreed to wait for advice from Andria's Earth-system-modelling colleague before running those cases. They are not yet configured or run. Sources: `questions_for_andria_scientific_from_2026-10-20.md:452-470`; `docs/cc/2026-11-27_handover_to_laptop.md:65-66, 88`.

---

## 2. Calibration: albedo models by month

- **Calibration table:** one row per modern (50 BP) cell, holding the land-cover fractions, the elevation and twelve monthly albedos. Sources: `scripts/1_veg_lct_prep.R:63-68`; `scripts/2_calibration_lct_bluesky.R:239-242`.
- **Twelve separate monthly models**, each a beta-regression GAM with a logit link (`mgcv::bam`, `betar`), fitted to that month's cells with an albedo and every predictor (`na.omit`). Sources: `R/model_registry.R:107-110, 137-144`; `config.R:27`.
- **Prediction model (`loc100_linear`, the default since 29 November):** `s(x, y, bs = "gp", k = 100) + s(elev, k = 50) + ET + ST`, fitted by **REML**: a Gaussian-process smooth of longitude and latitude with basis size 100, a smooth of elevation, and evergreen and summergreen cover as straight-line terms on the logit scale, with open land as the reference. Model 8 (location basis 500, a 200-basis smooth of the three covers), chosen by hand in the original analysis, stays in `configs/legacy_config.R`. Sources: `config.R:69-73, 84`; `R/model_registry.R:33-34, 80-81`; `scripts/4_calibration_model.R:93-103`.
- **Fitting controls:** at most 500 fitting-loop steps. For each ladder fit and the prediction fit, script 4 prints whether the loop stopped before its limit and whether the smoothing-parameter optimiser converged (`bam` always reports converged); it does not stop on a failure, and the seven experiments print nothing. Sources: `R/model_registry.R:118-120, 157-184`; `scripts/4_calibration_model.R:48, 80-83, 101`.
- **Row check:** before fitting, a month with fewer rows than the largest registered model has coefficients stops the run. Source: `scripts/4_calibration_model.R:29-36`.
- **AIC ladder (reported, not used to choose):** eight models (`mod1`-`mod8`): models 2 to 5 each add a term; 6 to 8 replace the cover terms with one joint smooth. They are fitted by ML and compared by conditional AIC (mgcv's AIC with corrected degrees of freedom) per month. The chi-square analysis of deviance was removed because models 5-8 are not nested. Seven spatial experiments are also fitted by REML. Sources: `config.R:74-79`; `R/model_registry.R:15-50, 89-91`; `scripts/4_calibration_model.R:41-86`. **[open]** Whether the paper still reports the ladder and the experiments, now that the prediction model is not one of the eight.
- **Evaluation (in-sample):** at the calibration cells themselves, script 5 reports per month the correlation of the simulated medians with the observations, quantiles of median minus observed, and the share of observed cells inside the simulated 95% interval. This checks the fit, not prediction at new cells or new cover (section 6). Sources: `scripts/5_calibration_eval.R:140-165, 193-224`; changelog `:1455`.
- **Snowy and snow-free calibrations.** The setting `albedo$statistic` can fit the same models to the snow-free or the snowy albedo of the cell table instead of all days. That is a calibration on snow-free (or snowy) retrievals only, not a forcing without snow. Sources: `config.R:57-59`; `R/preparation.R:95-96`.
  - Both were run as separate full pipelines with model 8 before the cross-validation: run 2 (snow-free, all months) and run 7 (snowy, every month but July and August, which have 470 and 360 snowy cells against the largest registered model's 748 coefficients, so the row check stops them). Source: `docs/cc/2026-11-01_refit_runs_log.md:17-24, 214-230`. **[open]** Whether that stop is still wanted: with `loc100_linear` those months have enough rows for the prediction fit.
  - The headline calibration remains all-days.
- Agreed on 27 November: snow is **not** a covariate in the albedo model, because the data are not good enough to support it (handover `:67-68`).
- **Snow mixing.** Script 6 mixes the saved predictions draw by draw as `w × snowy + (1 − w) × snow-free`, using either the cell's monthly MOD10CM snow-cover fraction averaged over 2000–2009 or its monthly share of snowy albedo retrievals. July and August use the snow-free predictions alone, and in other months a missing MOD10CM fraction with a night flag gives `w = 1` while all other missing weights cause the cell-month to be dropped (`scripts/6_prediction_model.R:26-36,53-56`, `R/snow_mixing.R:34-54`). [Barnes and Roy (2010), eq. 3, for the snow-fraction weighting](https://doi.org/10.1029/2010JG001428)
  - A fully snowy level (`snow_weights = "all_snowy"`) sets `w = 1` in every cell-month that the MOD10CM mixing keeps, constant over age, with July and August still snow-free (`scripts/6_prediction_model.R:31-33`).
  - Less or more snow than today (`snow_scale`, default 1): each MOD10CM weight becomes `min(1, snow_scale × w)` before the night fill, so night cell-months stay at `w = 1` and July and August stay snow-free. The levels 0.75 and 1.25 (today's snow −25% and +25%) are Chris's sensitivity choice of 21 December 2026, not a reconstruction (`R/snow_mixing.R:39-42`, `scripts/6_prediction_model.R:54-55`).
  - Weight 1 applies across the whole domain, so the level extrapolates the snowy model wherever it had no snowy data nearby: none of the 247 cells at 27-35°N has a snowy albedo in June or September (48 in January); in the northeast, 7 of 83 cells in May, 0 in June and September, 6 in October and 42 in November (`data/albedo_modis_cells.csv`).
  - The snow level moves the ice part of the forcing more than the vegetation part, because land newly exposed from the ice takes the level's albedo (`R/differences.R:145`): at 8-10 ka (HadGEM3, global equivalent) going from snow-free to today's snow changes the ice part by −0.073 W/m² and the vegetation part by +0.004.
- **[open]** A snow-free winter retrieval under a dense conifer canopy may hide snow on the ground. This would bias the snow-free contrast between evergreen cover and open land. Source: `questions_for_andria_scientific_from_2026-10-20.md:242-247`.
- **[open]** Twelve independent monthly models (`questions_for_andria_scientific.md:602`); the location term's meaning, possibly a proxy for climate and chiefly snow (handover `:86-87, 92-94`).

---

## 3. Interpolation

- **In space:** the land-cover input was spatially interpolated upstream (Dawson et al. 2025). Tools in this repository aggregate three inputs to the 1 degree cells (MODIS albedo, elevation, NADI-1 ice fractions). The pipeline matches the prepared tables by cell centre and extracts ice fractions and kernels at cell locations. Sources: `README.md` item 1; `R/preparation.R:107-110`; `scripts/7a_alb_diff_full.R:64-84`; `scripts/8_radiative.R:64-91`.
- **In time:** albedo is hindcast at each slice and differenced between consecutive slices. The supplied old ice raster was interpolated to the time slices upstream by an undocumented procedure **[open]**. The readvance rule replaces a slice's ice fraction by the mean of its two neighbours (section 4). NADI-1 snapshots are matched by age, and its 1 ka ice is carried to 500, 200 and 50 BP (`tools/build_nadi1_fractions.R:27-29`).
- **Hindcast:** each month's selected model predicts albedo for every cell and slice, the modern 50 BP slice included, from that slice's cover fractions, holding each cell's location and modern elevation. Source: `scripts/6_prediction_model.R:44-46,60-64`.

---

## 4. Slice differences

- **Pairs:** consecutive configured slices (25 slices, 24 pairs). Every albedo change is **younger minus older**. Sources: `config.R:33`; `scripts/7a_alb_diff_full.R:170-199`; `R/differences.R:13-15`.
- **Vegetation albedo used:** the mean of the simulated draws for each cell, slice and month (`alb_mean` of the prediction summary), not the deterministic fitted mean. Sources: `scripts/6_prediction_model.R:84-94`; `scripts/7a_alb_diff_full.R:36, 124`.
- **Domain:** cells west of 170 W are dropped before differencing. Cells with no ice fraction are dropped. Source: `scripts/7a_alb_diff_full.R:86-89` (`config.R:115`).
- **Readvance rule:** where a cell's ice fraction is larger at a slice than at the next older slice, that slice's fraction is replaced by the mean of the fractions at the slices on either side, all in one pass from the original values; readvances need not disappear. Source: `R/differences.R:47-53`.
  - With the old raster this gives 186 readvancing pairs before the averaging and 228 after, 75 of them created by it. Changelog `:2005-2006`.
  - **[open]** Whether to keep the readvance averaging is with Andria (`questions_for_andria_scientific.md:844`; changelog `:2012-2013`).
- **Threshold ("all-or-nothing") family**, `endpoint` method:
  - A slice counts as ice if its adjusted fraction exceeds 0.5. It then takes the glacier albedo; otherwise it takes its vegetation albedo. The change is the difference of the two endpoint states. Sources: `config.R:133, 140`; `R/differences.R:58-60, 76-87, 168-175`.
  - A pair with vegetation at both ends is a vegetation step. A pair with ice at either end is an ice step.
  - The original `legacy_components` arithmetic recorded an advance across the threshold as zero and double-counted some pairs; it is kept only in the legacy configuration. Source: `R/differences.R:28-39`.
  - **[open]** The threshold value 0.5 (`questions_for_andria_scientific.md:703, 844`).
- **Partial-ice ("area share") family**, the headline:
  - Each slice's albedo is f × glacier albedo + (1 − f) × vegetation albedo, where f is the adjusted ice fraction.
  - The total change is (1 − f_old)(a_young − a_old) + (f_old − f_young)(a_young − a_glacier).
  - The glacier albedo depends on the month only, so where ice persists at both ends its own change is zero.

  Source: `R/differences.R:142-149`.

---

## 5. Forcing

- **Per cell, month and pair:** forcing (W m⁻²) = albedo change × kernel. HadGEM3 and CAM5 are in W m⁻² per 1% albedo and stored negative, hence × 100. CACK is per unit albedo and stored positive, hence × (−1). A brighter surface therefore gives a negative forcing; **positive means warming**. Kernels are sampled at the cell centre on 0-360° longitude. Sources: `scripts/8_radiative.R:37-42, 99-139`; `scripts/9_forcing_barplot.R:121`.
- **Latitude window:** only cells strictly between 27 and 74 N are kept. Sources: `scripts/8_radiative.R:95-97`; `config.R:115`.
  - **[open]** The domain limits are inherited, not chosen (`questions_for_andria_scientific.md:1008, 1194`).
- **Headline variant:** `veg_ice_parts`, the partial-ice total with the fixed glacier albedo (Andria's answer of 19 October). The headline must be one of the four totals. Sources: `config.R:164-172`; `scripts/9_forcing_barplot.R:43-50`.
- **The two split rules at an ice advance.** Both split the same partial-ice total into a vegetation part and an ice part, and the two parts add up to the total. Source: `R/differences.R:125-158`.
  - **First rule (`veg_part` / `ice_part`):**
    - vegetation part = (1 − f_old)(a_young − a_old), the vegetation change on the land ice-free at the **older** slice;
    - ice part = (f_old − f_young)(a_young − a_glacier).

    When ice advances, the vegetation part includes land that ends under ice. Sources: `R/differences.R:128-131, 143-145`; `config.R:179`.
  - **Second rule (`veg_part_exposed` / `ice_part_exposed`):**
    - vegetation part = (1 − max(f_old, f_young))(a_young − a_old), the vegetation change only on the smaller of the two ice-free shares;
    - ice part = the rest of the total.

    It is made only with the `endpoint` method. Sources: `R/differences.R:132-139, 156-158`; `config.R:182-186, 190`; `scripts/8_radiative.R:141-152`.
  - The two rules agree wherever ice retreats or stays. The smaller share equals the land ice-free at both slices only if the ice footprints within a cell are nested, so the second rule is an attribution convention, not a measured overlap. Source: `R/differences.R:134-139`.
  - **[open]** Which split the paper uses is Andria's choice (`config.R:182-184`; changelog `:2012-2013`).
- **Threshold split:** `veg_thresh` + `ice_thresh` = `veg_ice_thresh`, by kind of step. Before aggregation the part that does not apply is set to 0, so cells with both kinds of step stay in both bars. Sources: `config.R:176-181`; `R/forcing_components.R:1-46`; `scripts/9_forcing_barplot.R:195-202`.
- **Sensitivity variants (HadGEM3 only):** the ten listed in `sensitivity_variants`:
  - the threshold total and its two parts;
  - the partial-ice total and its two parts under each split rule;
  - the two month-by-month glacier-albedo totals.

  Sources: `config.R:187-190`; `scripts/9_forcing_barplot.R:52-79, 198-203`.
- **Aggregation to periods** (script 9):
  1. Pairs are grouped into seven periods bounded at 50, 500, 2,000, 4,000, 6,000, 8,000, 10,000 and 11,500 BP. The oldest period is labelled 10-11.5 ka. A pair is filed under the period of its younger end, and no pair may cross a boundary.
  2. A cell-month with no row for some pair of a period is dropped for that period; within 27 to 74 N every cell has all 25 slices, so at present this drops nothing.
  3. For each cell and kernel, pair forcings are summed within the period; a pair with no value makes that cell-month's sum missing. Total variants telescope to the period's endpoint albedo change multiplied by that month's kernel; the vegetation and ice parts do not.
  4. The cell's period sums are averaged over the months that have a value, with equal weight; month lengths are not used. CACK has no value in polar night, so there its mean covers fewer months than HadGEM3's and CAM5's.
  5. Domain means use the areas of the cells that have a mean. Global equivalents divide the summed flux anomaly, Σ(rf × area), by Earth's area (5.101×10¹⁴ m²), so a cell with no value adds nothing. The headline plots the global-equivalent value beside the IPCC values.

  Cell area is the whole 1° cell, sea included. Sources: `config.R:103-109, 163`; `R/forcing_periods.R:17-55`; `scripts/9_forcing_barplot.R:86-119, 170-180`; `scripts/7a_alb_diff_full.R:106-113`.
  - **[open]** Equal month weights ignore month length (`scripts/9_forcing_barplot.R:99-106`).
  - **[open]** How CACK's polar-night months should be treated (`questions_for_andria_scientific_from_2026-10-20.md`, section 11).
  - **[open]** The periods are 450, 1,500, 2,000 (four times) and 1,500 years long, and each bar is the total change over its period, not a rate. A fixed reference slice or a rate was asked about and not answered (`questions_for_andria_scientific.md:1132-1136`).
  - **[open]** Coastal and lake cells use whole-cell area (`questions_for_andria_scientific.md:1143`).
- **Breakdown:** script 10 splits each period's total by month and by 10° latitude band. The parts add back to script 9's totals, and the script stops if they do not. Sources: `scripts/10_forcing_breakdown.R:1-37`; `config.R:194`.
- **Coarse differences for maps:** script 7 takes coarse-slice differences for its maps, east-limited at 60 W. These are not the headline. Sources: `scripts/7_plot_preds.R:1, 213-214, 381`; `config.R:112-115`.

---

## 6. Model choice by cross-validation

- **Rule:** the calibration model is chosen by the score on nearby withheld cells of **protocol 2**, the second cross-validation design (`docs/cc/2026-11-06_cv_protocol_v2.md`). The rule chose **`loc100_linear`** (location `k = 100`, linear cover). Sources: changelog `:1744-1745`; decision 5 of 29 November (`docs/cc/2026-11-26_cv_spatial_folds_decisions.md:26-29`).
- **Candidates:** fifteen versions, crossing five location capacities (none, or `s(x, y, bs = "gp")` with k = 12, 30, 100 or 500) with three cover forms (linear `ET + ST`; thin-plate `s(OL, ET, ST)` with k = 50 or 200). Each has an intercept and `s(elev, k = 50)`, a beta logit link and REML. Model 8 is location 500 with the 200-basis cover. Sources: `R/model_registry.R:57-102`; `cv_protocol_v2.md:58-79`.
- **Inputs:** the main refit's calibration table (MODIS, all days, `full_75`), all twelve months. Source: `cv_protocol_v2.md:20-26`.
- **Target:** historical cell-slices (50 BP excluded) outside each month's modern cover range (the convex hull of the training mixes on the triangle of the three fractions), within 27-74 N.
  - Each historical slice and month receives equal weight before the outside-range mixtures are picked out; within a slice, weights follow ice-free area. A slice with a greater share of its ice-free area outside the modern range therefore keeps more weight.
  - Cells are grouped by month, departure direction and cover-distance band (0-0.02, 0.02-0.05, 0.05-0.10, ≥ 0.10).

  Sources: `cv_protocol_v2.md:28-36, 97`; `R/cross_validation.R:22, 66-87`; `tools/cross_validate_albedo.R:145-158`.
- **Holdouts:**
  - Each holdout withholds, everywhere and in every month, the cells beyond the 80th percentile along one of at most three departure directions (70th or 90th if no month is feasible).
  - One tuning level; no buffer and no nested folds.
  - A month and holdout is feasible if it has enough training rows for the largest model and nearby scored cells in at least ten 5° × 5° blocks.

  Sources: `cv_protocol_v2.md:38-56`; `R/cross_validation.R:21-28, 49-57`.
- **Score:** squared error of the deterministic fitted mean on the albedo scale, over withheld cells **less than 250 km** from the nearest training row of that month and fold (exactly 250 km counts as far).
  - Group mean squared errors are combined with the frozen weights, renormalised over the groups that have withheld cells.
  - A fit must converge (500 iterations, one retry at 2,000), or the configuration is ineligible.

  Sources: `cv_protocol_v2.md:81, 87-97`; `R/cross_validation.R:28-34, 222-226`; `R/calibration_fit.R:5-31`.
- **Choice:** 1,000 resamples of the geographic blocks give the standard error of each model's paired difference from the best. Among models within one standard error of the best, the one with the fewest coefficients is chosen, then the earliest in the table. The rule works on paired differences of mean squared error; RMSE is its square root, reported for readability. Base seed 1549466984 generates a separate seed for the block resampling, recorded as 1978221365. Sources: `cv_protocol_v2.md:99-107`; `R/cross_validation.R:342-369`; `R/model_registry.R:93-99`; `tools/cross_validate_albedo.R:31-34`.
- **Run:** all 53 cross-validation jobs at `1d31cfc` passed, including the chosen model's pipeline run, scripts 1-10 (changelog `:1785-1801`; `docs/cc/verification/2026-11-06_cv2-*`, `2026-11-07_cv2-winner*`). A PASS there means the job ran cleanly with its input checks; only the test and holdout jobs check content.
- **Far-cell check, reported beside the choice (it does not choose):** `tools/check_cv_far_cells.R` scores protocol 2's saved predictions on withheld cells 250 km or more from training, with no new fits. Verified at `b140008`: with the distance test reversed it reproduces the nearby scores exactly (`docs/cc/verification/2026-11-29_cv-far-cells-4_report.md`). Source: `tools/check_cv_far_cells.R:1-25`.
- **What it cannot show:**
  - unbiased performance of the selection procedure;
  - historical albedo accuracy;
  - accuracy for deep northeast-direction cover near training;
  - correct separation of vegetation, snow, climate and location effects.

  The vegetation part of the forcing differs between model versions in every period. Sources: `cv_protocol_v2.md:281-287`; `questions_for_andria_scientific_from_2026-10-20.md:327-330`.
- **[open]** Andria has been asked whether she accepts this basis for the choice, or would keep model 8 and show the chosen model as a sensitivity (`questions_for_andria_scientific_from_2026-10-20.md:358-360`); meanwhile `config.R` uses `loc100_linear` (Chris, 29 November). How to present the version-dependent vegetation forcing (question 6 there). Which claim the choice should support: prediction at new places, or the right albedo change at a known place (same file, section 11).

---

## 7. Uncertainty

- **Albedo draws.** The 100 draws per cell, slice and month from `gratia::simulate()` represent residual scatter from the fitted beta distribution at fixed coefficients. The summaries give the mean, standard deviation, and 2.5%, 50% and 97.5% quantiles. The mixed spread depends on how the two runs' paired draws co-vary and captures only part of the uncertainty (`config.R:88-95`, `scripts/6_prediction_model.R:67-91`, `questions_for_andria_scientific.md:74-104`).
- **Seeds:** each month and call gets its own seed derived from a base seed. The default `"random"` base is recorded in each run manifest; the cross-validation, refit and full runs used 1549466984. Finite simulated means make the forcing seed-dependent; its period-level Monte Carlo variation has not been quantified. Sources: `R/random.R:1-30`; `config.R:91-95`.
- **Not propagated:**
  - land-cover posterior spread, since only the mean of 200 draws is used;
  - albedo draws into forcing, since script 7a differences the draw mean `alb_mean` only;
  - so the forcing carries no interval from the pipeline itself.

  Sources: `scripts/1_veg_lct_prep.R:29`; `scripts/7a_alb_diff_full.R:124`.
- **Sensitivities, and the runs that made them:**
  - three kernels, forcing variants and both split rules: every run of the present code, including the two full runs of 3 December (`config.R:175, 187-190`);
  - ice reconstruction: old raster against NADI-1 optimal in those two runs; NADI-1 minimum and maximum only on model 8's hindcast (runs of 18 November; changelog `:2002-2005`);
  - albedo build versions and the snowy and snow-free statistics: runs 2 to 7 of 1 November, model 8 (`config.R:60-64`);
  - model versions: three pipeline runs of 5 to 7 November;
  - glacier albedo 0.50 and 0.80: **[open]**, not configured, not run.
- **[open]**
  - Which uncertainty the paper claims: the manuscript says "posterior samples" (`questions_for_andria_scientific.md:74`).
  - The forcing from the mean of 100 draws, the fitted mean, or 1,000 draws (`questions_for_andria_scientific.md:105`).
  - Land-cover uncertainty propagation, which Andria set aside to revisit after the workflow is complete (`questions_for_andria_scientific.md:16, 72`).

---

## Checks done and not done for this draft

- **Done:**
  - Every cited line was read at `eb2f2e0`; the lines changed on 3 December were re-read at `50649fb`.
  - Input MD5s were computed here for the land cover, the old ice raster, the NADI-1 rasters, the MODIS cell table, the elevation table, the glacier albedo and `config.R`. Land cover and Dalton match `tests/frozen_inputs.md5`.
  - Run status was read from verification reports and the changelog.
  - Independent reviews by Fable and Astra, and their reconciliations (`docs/cc/2026-12-02_methods_wording_*`).
- **Not done:**
  - No pipeline run and no recomputation of any number.
  - Numbers quoted (RMSEs, standard errors, cell counts, forcing values) are copied from reviews, the changelog and the handover note, not recomputed.
  - No approval of the wording by Chris or Andria.

---

## Results noted while drafting (not methods)

Copied from the records cited, not recomputed. Each names the configuration it was measured on.

- **Cross-validation, protocol 2 at `1d31cfc`:** nearby selection RMSE 0.0494 for `loc100_linear`, against 0.0660 for model 8 (3.5 standard errors of the paired difference, on the mean-squared-error scale). The score was recomputed independently with no defect found. 61% of the margin over model 8 comes from four blocks in western and interior Alaska; without them, location 500 with linear cover ties the chosen model. Under the stated truths, synthetic recovery passes 12 of 12 checks for the chosen model and for model 8. Sources: `docs/cc/2026-11-10_cv_protocol_v2_results_review_fable.md:83-91`; changelog `:1745-1764`.
- **Far-cell check on protocol 2's saved predictions (verified at `b140008`):** it picks the same model, and 93.9% of the past outside-range target lies at a fitted cell's own place. Not pinned by the verification, from the first run of 26 November: the nearest simpler model is 1.33 standard errors behind on far cells (4.3 or more on nearby cells), and 153 of 1,000 resamples missed a group; the lead rests on few cells, mostly in Alaska. Sources: handover `:41-46`; `docs/cc/2026-11-26_cv_far_cells_check_reconciliation_fable.md:15, 56, 111`.
- **Split rules, model 8 with old ice and NADI-1 (runs of 18 November; HadGEM3, study-area mean):** the two rules' vegetation parts differed by at most 0.0003 W m⁻² in any period. Changelog `:2004-2005`.
