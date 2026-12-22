# paleo-RF

Estimating Holocene radiative forcing from land-cover change in North
America, using land cover inferred from fossil pollen, a modern
satellite-albedo calibration, and radiative kernels.

**Status: research code under active development.** The pipeline runs end
to end as of 2026-09-21 and its outputs are frozen as regression anchors.
Since 2026-09-24 the trunk carries the interp flavour only (see below).
Every setting the scripts read is in `config.R`; `configs/legacy_config.R`
holds the original analysis's settings and reproduces the anchors.
This README was last brought up to date on 2026-11-01, after the
calibration was moved to the rebuilt MODIS albedo (2026-10-29). Its script
tables are the current map of the code; working documents are in
`docs/cc/` (index at the end).

## What the pipeline does

1. Land-cover fractions per 1-degree cell and time slice, three classes:
   evergreen trees (ET), summergreen trees (ST), open land (OL). These
   come from the REVEALS pollen-vegetation model followed by a Bayesian
   spatial interpolation with an ice mask, both done outside this
   repository (Dawson et al., Climate of the Past); the product is a
   fixed input here.
2. A modern monthly blue-sky albedo (2000-2009) is attached to the modern
   cells. By default (`analysis$albedo` in `config.R`) it is the MODIS
   albedo rebuilt over each 1-degree cell's land pixels,
   `data/albedo_modis_cells.csv`, made once by
   `tools/prepare_bluesky_albedo.R` from MODIS MCD43A3/A2 and ERA5; the
   legacy configuration reads the original 0.25-degree raster at each cell
   centre.
3. Calibration models (beta-regression GAMs, `mgcv::bam`), one per
   analysis month, relate albedo to location, elevation and the three
   cover fractions: a ladder of eight models compared by AIC (fitted by ML
   by default), and the prediction model (`loc100_linear` by default) fitted again
   by REML for the hindcast.
4. The models hindcast albedo for every Holocene slice from the paleo
   cover fractions, with posterior draws.
5. Albedo differences between consecutive slices are split into
   vegetation and ice-sheet contributions and multiplied by a radiative
   kernel to give forcing in W/m² per cell and month.
6. The per-cell forcing is aggregated to continental values by period and
   set beside the modern IPCC forcing agents.

Diagram: `docs/cc/2026-09-17_methodology_schematic.png`.

## Repository layout

| Path | Holds |
|---|---|
| `scripts/` | the R pipeline, numbered in run order |
| `config.R` | every setting the pipeline reads (the current analysis) |
| `configs/` | `legacy_config.R`: the same settings for the original analysis |
| `R/` | functions the scripts share: settings and their checks (`config.R`, `config_schema.R`), file locations (`paths.R`), run records (`run_manifest.R`), model formulas (`model_registry.R`), months, seeds, preparation, differencing, kernels and maps; and script 1's optional diagnostics (`land_cover_diagnostics.R`) |
| `tools/` | not part of the pipeline: preparation of fixed inputs (`prepare_*.R`), development checks (verification, regression anchors, table comparison), and diagnostic figures run by hand after a run (`tools/plotting/`, written to `figures/diagnostics/`); mostly R, with a few older shell and Python helpers |
| `data/` | inputs, plus some intermediates the scripts still write here |
| `output/` | fitted models, predictions, forcing (git-ignored except small summary tables) |
| `figures/` | figures (git-ignored; regenerable) |
| `runs/` | one provenance manifest per script run |
| `tests/anchors/` | frozen outputs a refactor must reproduce |
| `docs/cc/` | reviews, plans, question lists and other generated documents |
| `writing/` | the draft manuscript, the EGU talk and the reference papers |

## The point flavour, and where it went

The pipeline originally ran on the ~505 cells that contain pollen sites
(the point, or non-interp, flavour). Shortly before the EGU talk it was
switched to the spatially complete, interpolated maps (the interp
flavour, files carrying `_interp`), which is the analysis in the talk
and the draft paper. By agreement with Andria (2026-09-17) the point
flavour is not developed further, and on **2026-09-24 it was removed
from `chris-dev`**: each script now contains its interp code only, every
line unchanged, with the point blocks, the guards that skipped them and
the commented-out dead code gone. Script 1 went from 258 lines to 37.

The point code is preserved and reachable: tag `v0-legacy` (as
received), tag `v1-both-flavours` (the last trunk commit with both
flavours, immediately before the removal), branch `legacy`, and
`origin/run-nointerp` / `origin/run-may` (the two runs made of it). Its
outputs are anchored in `tests/anchors/nointerp-*` and its scripts and
data are documented in `docs/cc/README_nointerp.md`, whose line numbers
refer to `v1-both-flavours`.

Months: `analysis$months` in `config.R` selects any subset of months for
scripts 4 to 8 (script 2 always prepares all twelve).

## Scripts (`scripts/`)

Files are named as the scripts write them, with `<month>` standing for
`jan` ... `dec`. Everything the
pipeline writes goes under `output/` except where a script still writes
into `data/`.

| Script | Does |
|---|---|
| `1_veg_lct_prep.R` | mean over the 200 posterior draws; ET/ST/OL per cell and slice; elevation per cell, by default the land mean from `data/elev_land_mean_cells.csv` (made once by `tools/prepare_land_elevation.R`; the original centre point from a committed cache is the legacy setting); modern (age 50) vs paleo split. With `diagnostic = TRUE` in the run section of `config.R` it also reports on the discarded ice flag, the absent cell-slices and mean-versus-median, and maps the ice flag at every slice into `figures/diagnostics/`
| `2_calibration_lct_bluesky.R` | monthly blue-sky albedo at the modern cells, all twelve months: by default from the MODIS cell table (config.R `albedo`: source, statistic, version); in the legacy configuration from the raster, at the native pixel and as a 1-degree mean (the coarse table). Leaves out of the calibration the modern cells under the 1 ka ice (`calibration$ice_mask`) |
| `3_plot_cal_lct_albedo.R` | diagnostic plots of the calibration data (optional) |
| `4_calibration_model.R` | model ladder mod1-mod8 for every month, by ML by default (`calibration$comparison_method`); AIC table; spatial-effects experiment; the prediction model (`calibration$model_id`, `loc100_linear` by default; model 8 in the legacy configuration) fitted by REML into its own file per month |
| `5_calibration_eval.R` | fit diagnostics; saves script 4's prediction fit as the selected model per month |
| `6_prediction_model.R` | hindcast albedo per slice and month with 100 draws |
| `7_plot_preds.R` | albedo, uncertainty and difference maps with ice overlays; coarse (7-period) albedo differences |
| `7a_alb_diff_full.R` | consecutive-slice albedo differences split into vegetation and ice parts, from the ice fractions of the file that `ice$fraction_source` in `config.R` names (the old raster by default, or a NADI-1 reconstruction); with the `endpoint` method also the second split of the partial-ice total (the vegetation change only on the smaller of the two slices' ice-free shares, 1 - max(f_old, f_young), which is the land ice-free at both slices only if the ice footprints within a cell are nested, the smaller inside the larger; fractions do not say where in a cell the ice lies) |
| `8_radiative.R` | forcing = albedo change x kernel, three kernels, ten variants (twelve with the second split of the partial-ice total) |
| `9_forcing_barplot.R` | continental forcing by period beside the IPCC AR6 agents, plus kernel-spread and variant-sensitivity figures; every aggregation choice is an explicit assumption in its header |
| `10_forcing_breakdown.R` | script 9's period totals broken down by month and latitude band (where the forcing comes from, for the snow question); stops unless the parts add up to script 9 |

What each script reads and writes:

| Script | Reads | Writes |
|---|---|---|
| `1_veg_lct_prep.R` | `data/veg_posts_interp_ice.RDS` | `data/lct_modern_reveals_interp.RDS`<br>`data/lct_paleo_reveals_interp.RDS` |
| `2_calibration_lct_bluesky.R` | `data/albedo_modis_cells.csv` and its provenance note (current setting)<br>`data/blue_sky_monthly_2000-2009.tif` and `data/grid.RDS` (legacy setting)<br>`data/lct_modern_reveals_interp.RDS`<br>`glacier_shapefiles_21-1k.RDS` (the ice mask)<br>`pbs_ll.RDS` | `data/calibration_modern_lct_interp_bluesky.RDS`<br>`..._coarse.RDS` (legacy setting only)<br>albedo maps |
| `3_plot_cal_lct_albedo.R` | `data/calibration_modern_lct_interp_bluesky.RDS`<br>`scripts/make_grid.R` (a reconstruction; the original is not in the repo) | figures (`figures/LCT_*_interp.*`); the albedo scatter plots print to `Rplots.pdf` |
| `4_calibration_model.R` | `data/calibration_modern_lct_interp_bluesky.RDS` | `output/calibration/calibration_mod{1..8}_interp_<month>_bluesky.RDS`<br>`AIC_table.csv`<br>spatial-experiment fits<br>`calibration_prediction_fit_<month>_bluesky.RDS` (the REML fit for prediction) |
| `5_calibration_eval.R` | the fits above and the calibration table | `output/calibration/calibration_mod_interp_selected_<month>_bluesky.RDS` (a copy of the prediction fit)<br>`calibration_model_stats.csv`<br>figures |
| `6_prediction_model.R` | selected models and `data/lct_paleo_reveals_interp.RDS`, or saved monthly predictions from the two source runs and their snow weights | `output/prediction/paleo_interp_predict_gam{_samps,_summary}_<month>_bluesky.RDS` and the merged `..._bluesky.RDS` files |
| `7_plot_preds.R` | `output/prediction/paleo_interp_predict_gam_summary_bluesky.RDS`<br>`data/grid.RDS`<br>`data/map-data/ice/glacier_shapefiles_21-1k.RDS` (`ice$fraction_source = "dalton_ice"`) or `data/nadi1_fractions/nadi1_{optimal,minimum,maximum}.tif`<br>`data/albedo_glacier_monthly.csv`<br>`pbs_ll.RDS` | figures<br>`data/ice_fort*.RDS`<br>`data/alb_interp_preds_diffs_bluesky.RDS` |
| `7a_alb_diff_full.R` | `output/prediction/paleo_interp_predict_gam_summary_bluesky.RDS`<br>`data/Dalton_QSR_2020_Ice/dalton_interpolated_LC6k.tif` (`ice$fraction_source = "dalton_ice"`) or `data/nadi1_fractions/nadi1_{optimal,minimum,maximum}.tif`<br>`data/albedo_glacier_monthly.csv`<br>`data/grid.RDS` | `data/ALB_diffs_bluesky.RDS` |
| `8_radiative.R` | `data/ALB_diffs_bluesky.RDS`<br>kernels | `output/forcing/RF_holocene_all_cases.RDS` |
| `9_forcing_barplot.R` | `output/forcing/RF_holocene_all_cases.RDS`<br>`data/alb_interp_preds_diffs_bluesky.RDS`<br>`data/ipcc-ar6/*.csv` | `output/forcing/forcing_by_period*.csv`<br>`modern_ipcc_ar6_erf.csv`<br>figures |
| `10_forcing_breakdown.R` | `output/forcing/RF_holocene_all_cases.RDS`<br>`output/forcing/forcing_by_period.csv` | `output/forcing/forcing_by_month_latitude.csv`<br>`figures/forcing_by_month_latitude.pdf` |

Under `analysis$prediction`, `snow_weights` selects `none` (ordinary prediction), `mod10cm`, `retrieval_share` or `all_snowy` (weight 1 wherever `mod10cm` mixes, July and August snow-free; a fixed fully snowy level). For mixing, `snow_free_run` and `snowy_run` name the source run folders. `snow_scale` (default 1) multiplies each `mod10cm` weight, capped at 1, for less or more snow than today (e.g. 0.75 or 1.25); polar night stays at weight 1.

The cross-validation that chooses the calibration model is a tool, not a pipeline script.
Protocol 2 is [the approved 6 November protocol](docs/cc/2026-11-06_cv_protocol_v2.md);
the first experiment remains reproducible at the commits in its verification specs.

| Tool | Reads | Writes |
|---|---|---|
| `tools/prepare_snow_weights.R` | `data/mod10cm/061/` granules and manifest; hindcast cell centres in `data/elev_land_mean_cells.csv` | `data/snow_mod10cm_cells.csv` and its provenance note |
| `tools/cross_validate_albedo.R` (`holdouts`, `fit`, `score`) | run configuration; calibration table; historical cover; script 7a's area and ice fractions | `output/cross_validation_v2/`: frozen holdouts and target weights, predictions, fit summaries, selection scores, distance/direction reports and winner/model-8 in-range diagnostic |
| `tools/cross_validate_buffered.R` (`prepare`, `fit`, `score`) | finished protocol 2 run and frozen holdouts; buffer distance in km for preparation | separate output directory with frozen geographic splits, feasibility, predictions, fit summaries and status, target coverage, achieved distances, and nearby and buffered scores and choices side by side |
| `tools/check_cv_far_cells.R` (a protocol 2 run and an output folder) | saved holdouts and withheld predictions; the run's calibration table, historical cover and cell areas | scores under and over 100, 250 and 500 km from training, feasibility and far-cell tables, raw and detrended error semivariograms (CSV, PDF and PNG), and detrended spherical fits in `semivariogram_ranges.csv` |
| `tools/check_cv_separation.R` (`prepare`, `capacity`, `recovery`, `summarize`) | the same inputs; run 1's April–May REML prediction fits; the CV winner | `output/cross_validation_v2/separation/`: frozen exchanges and synthetic responses, full-data capacity contrasts and conditional AIC, recovery replicates and pass rules |
| `tools/compare_cv_hindcasts.R` (an output folder, the cross-validation's output folder, then the baseline run and one or more other runs) | each finished run's settings, calibration table, monthly prediction fits, prediction tables and forcing tables; the cross-validation's `by_distance.csv` and `nearby_coverage.csv` | nothing in a run folder; in its own output folder: the runs side by side as tables (albedo by month and slice; forcing by period with the vegetation part, the ice part and the total; the northeast by month; tested limits; geographic support by month), four figures and a record of inputs |
| `tools/compare_hemlock_snow.R` (an output folder, then the all-days, snowy, snow-free and optional mixed run) | settings, prediction tables and forcing from each run; calibration table and monthly fits from the three calibration runs | `hemlock_by_month_and_run.csv` (6 to 4.5 ka albedo changes and vegetation forcing on common northeast cells, with coverage and available fit contrasts) and a record of inputs |
| `tools/explore_cover_contrasts.R` (`fit`, `case-studies`, `report`, `duveiller`) | a finished run's configuration, calibration table and script 7a's cell areas; `data/albedo_modis_cells.csv`; `docs/cc/2026-11-10_published_albedo_contrasts.csv`; for `case-studies`, also the fits and fit status tables that `fit` saved for the run's albedo table, and the four case-study boxes of `docs/cc/2026-11-10_case_study_candidates/candidates.csv`; for `duveiller`, the all-days cases (those `fit` saved or, given a case folder, those `case-studies` saved) and fits that `fit` saved (twelve months) and Duveiller et al.'s `albedo_IGBPdet.nc` (Figshare doi:10.6084/m9.figshare.5217709, version 1; kept in `data/duveiller2018/` with its provenance note, not in git) | nothing in the run: an output folder of its own (outside git) with, per albedo table and month, the six versions' fits and exchange cases (`.rds`), contrasts, fit records and a record of inputs; `case-studies` writes the same for the four case-study boxes into a folder of its own without fitting: exchange cases, contrasts from the saved fits, the saved fit status tables copied unchanged and a record of inputs, and no fits; the report stacks either into `cover_contrasts.csv`, `fits.csv`, `published_guide.csv` and `cover_contrasts.pdf`; `duveiller` writes `cover_contrasts_duveiller.csv`, `cover_contrasts_duveiller.pdf` and `record_duveiller.txt` into a folder of its own: the six versions' all-days changes beside the change Duveiller et al. published for the matched transitions, on the cells both cover, without refitting. An exploration of the fitted cover response beside published forest albedo contrasts: no pass or fail ([design](docs/cc/2026-11-10_cover_contrast_test_design_fable.md); [comparison design](docs/cc/2026-11-16_duveiller_comparison_design_codex_gpt6astra.md); [case-study design](docs/cc/2026-11-18_case_study_contrasts_design_codex_gpt6astra.md)) |
| `tools/check_cover_contrasts.R` (`inputs`, `exchanges`, `job`, `duveiller`, `case-studies`, `duveiller-case-studies`) | the three runs the exploration reads; protocol 2's frozen exchanges; the output of a snowy July and August job; the `duveiller` output with the saved run and the published file it read; the `case-studies` output with the saved run and the all-days run; the `duveiller` output on the case-study cases with the comparison verified on 17 November | nothing: checks of the exploration's implementation for its verification specs |

These tools stop on a run whose `config_used.R` lacks a setting added since; with `--fill-missing` (from R, `load_config(path,
fill_missing = TRUE)`) they fill it with what the pipeline did before (`HISTORICAL_SETTINGS`, `R/config_schema.R`) and warn.

The comparison of the old ice raster with the NADI-1 reconstruction (Dalton et al. 2023; Chris,
16 November 2026; [design](docs/cc/2026-11-16_ice_redesign_simpler_codex_gpt6astra.md),
[implementation note](docs/cc/2026-11-17_ice_implementation_note.md)) is made by the first two tools below, the next two check it, and the last two animate the NADI-1 ice with a run's vegetation and April albedo; the forcing
with NADI-1 ice is the pipeline's own, chosen by `ice$fraction_source` in `config.R`.

| Tool | Reads | Writes |
|---|---|---|
| `tools/build_nadi1_fractions.R` (run once; the NADI-1 shapefile folder) | the NADI-1 shapefiles (not in git; `data/nadi1/PROVENANCE.txt` in the checkout that downloaded them); the old ice raster as the grid; `data/elev_interp_cells.RDS` for a check | `data/nadi1_fractions/nadi1_{optimal,minimum,maximum}.tif` and `nadi1_fractions_provenance.txt` (committed) |
| `tools/compare_ice.R` (an output folder, then finished runs of scripts 7a to 10: one on the old ice, up to one per NADI-1 reconstruction) | the four ice-fraction files; each run's script 7a and 9 run records, script 7a's table, script 9's two forcing tables; the old-ice run's forcing table (its cells); `pbs_ll.RDS` | nothing in a run folder; in its own folder: `ice_by_slice.csv`, `readvance_inventory.csv` (every exact positive increase in a cell's ice fraction from one slice to the next younger, however small: not a count of established readvances), `forcing_comparison.csv`, five figures and `record.txt` |
| `tools/check_compare_ice.R` (the comparison's folder and the old-ice run) | the comparison's tables, the old-ice run's forcing tables and the old raster | nothing: checks of the comparison for its verification specs |
| `tools/check_ice_split.R` (a finished run of scripts 7a to 9 with the `endpoint` method) | the run's script 7a and 8 tables and script 9's variant table | nothing: checks of the second split's new columns (their values from the existing columns; both splits add up for every kernel and in every period) for the verification specs |
| `tools/animate_holocene.R` (a finished run of scripts 1 to 6) | the run's `config_used.R`, cover table and April prediction summary; `nadi1_optimal.tif`; `data/albedo_glacier_monthly.csv`; `pbs_ll.RDS` | nothing in the run folder; `figures/animations/`: one PNG per source slice and per illustrative midpoint blend, `frames.csv` (order, file, display time) and `caption.txt` |
| `tools/make_holocene_gif.py` (the animation folder; Python 3 with Pillow) | its `frames.csv` and PNG frames | `holocene_nadi_april.gif` in that folder, with one shared 256-colour palette |

The [CV2 run order](docs/cc/2026-11-06_cv2_run_order.md) gives the verification specs and
dependencies for single-thread jobs. Scripts 1–10 still run unchanged for the selected model.

Scripts from earlier stages (the abandoned climate and snow branch, early
pollen scripts and the model-structure check) are kept unchanged in
`archive/`, which says what each did and what replaced it.

Run order is 1 -> 2 -> 4 -> 5 -> 6 -> 7 -> 7a -> 8 -> 9 -> 10; 3 is
optional, and 7 and 7a are independent of each other.
Every numbered script logs a provenance manifest (see below).

Diagnostics: script 1 has a diagnostic switch (`run$diagnostic` in
`config.R`, off by default) that adds checks and plots without changing
any output (`R/land_cover_diagnostics.R`); the plots go to `figures/diagnostics/`. The
pattern is meant to be extended to the other scripts.

Measured runtimes on this machine (48 cores, capped as noted, one R thread
in the loops): script 1 ~4 min (mostly the elevation lookup); 2 ~20 min;
4 ~27 h on 8 cores, four fifths of it model 7 (the Gaussian-process cover
smooth) at ~2 h per month, every other model 1 to 5 min; 5 ~4 min; 6
~15 min; 7 62 min; 7a 52 min; 8 20 s; 9 seconds. Scripts 7 and 7a are
dominated by a per-cell `rbind` loop that is quadratic in output rows,
which is a planned consolidation.

(Fixed: script 5 used to look for the spatial-experiment models in a directory script 4
never wrote; both now use the path catalogue in `R/paths.R`.)

## Data assets, interp flavour (`data/`, `output/`)

Legend: <mark>unknown</mark> = provenance not yet confirmed with Andria.
Roles: **input** (external, no script here produces it), **derived**
(produced by a numbered script), **result** (end product). No required
input is missing as of 2026-09-21.

### External inputs

| File | Used by | Status |
|---|---|---|
| `data/veg_posts_interp_ice.RDS` (334 MB, Git LFS) | input to 1 | present |
| `data/blue_sky_monthly_2000-2009.tif` | input to 2 (legacy setting) | present |
| `data/albedo_modis_cells.csv`, `albedo_modis_cells_provenance.txt` | input to 2 (current setting; the raster above is the legacy setting) | present (7.8 MB, committed; made by `tools/prepare_bluesky_albedo.R`) |
| `data/grid.RDS` | input to 2, 7, 7a | present |
| `data/map-data/geographic/pbs.RDS`, `pbs_ll.RDS`, `PoliticalBoundaries/` | input to 2 and 7 (`pbs_ll` only) and 3 | present |
| `data/elev_interp_cells.RDS` | input to 1 (legacy setting) | present (16 KB, committed) |
| `data/elev_land_mean_cells.csv` | input to 1 (current setting) | present (59 KB, committed; made by `tools/prepare_land_elevation.R`) |
| `data/map-data/ice/glacier_shapefiles_21-1k.RDS` | input to 7 (`ice$fraction_source = "dalton_ice"`) | present |
| `data/albedo_glacier_monthly.csv` | input to 7, 7a | present |
| `data/Dalton_QSR_2020_Ice/dalton_interpolated_LC6k.tif` | input to 7a (`ice$fraction_source = "dalton_ice"`, the default) | present |
| `data/nadi1_fractions/nadi1_{optimal,minimum,maximum}.tif`, `nadi1_fractions_provenance.txt` | input to 7 and 7a when `ice$fraction_source` names one | present (68, 55 and 68 KB, committed; made by `tools/build_nadi1_fractions.R`) |
| `data/radiative-kernels/HadGEM3-GA7.1_TOA_kernel_L19.nc` | input to 8 | present (157 MB, Git LFS) |
| `data/radiative-kernels/CAM5/alb.kernel.nc` | input to 8 | present (21 MB) |
| `data/radiative-kernels/CACKv1.0/CACKv1.0.nc` | input to 8 | present (126.5 MB, Git LFS) |
| `data/ipcc-ar6/AR6_ERF_1750-2019{,_pc05,_pc95}.csv` | input to 9 | present |
| `scripts/make_grid.R` | sourced by 3 | present (reconstructed) |

What each input is and where it came from:

| File | What | Provenance |
|---|---|---|
| `veg_posts_interp_ice.RDS` | interpolated land-cover posteriors: 2,860 cells x 25 slices x 200 draws x 3 classes, plus `cell_area` and a binary `ice` flag (7.2% of rows). Script 1 averages the draws and **drops `cell_area` and `ice`**, so neither reaches the rest of the pipeline | Andria, 2026-09-17; REVEALS + Bayesian spatial interpolation with ice mask, from the Climate of the Past land-cover paper |
| `blue_sky_monthly_2000-2009.tif` | 12-band monthly blue-sky albedo, 0.25 degree, 2000-2009 mean | MODIS MCD43A3 v061 + ERA5 as described in manuscript §2.1; <mark>unknown</mark> who built it and with what code |
| `albedo_modis_cells.csv` | monthly blue-sky albedo 2000-2009 over the land pixels of each 1-degree cell (34,392 cell-months): per version (`full_75`, `any_75`, `full_70`, `full_nocut`) the all-days, snow-free, snowy and unknown-snow albedos, their shares, and the years, coverage and days behind them; `albedo_modis_cells_provenance.txt` beside it records the land rule, settings and script versions | `tools/prepare_bluesky_albedo.R` (its header gives every choice and its source), cell step run 2026-10-29 from MODIS MCD43A3/A2 collection 6.1 via AppEEARS and ERA5 diffuse fraction |
| `grid.RDS` | 1-degree lon/lat raster with cell ids (-172 to 127 E, 17 to 79 N) | <mark>unknown</mark> (committed 2023-05-16, no generating code) |
| `pbs.RDS` | political boundaries, projected and lon/lat; includes ocean polygons | <mark>unknown</mark> |
| `elev_interp_cells.RDS` | point elevation (m) at each of the 2,870 cell centres: x, y, elev | fetched once from AWS terrain tiles by `elevatr` on 2026-09-25 and committed, so no network is needed; `tools/prepare_centre_elevation.R` remakes it if it is ever lost |
| `elev_land_mean_cells.csv` | mean elevation (m) over each of the 2,870 cells' non-ocean area, lakes kept: x, y, elev, non_ocean_share (diagnostic) | `tools/prepare_land_elevation.R` on 2026-10-15 from GMTED2010 30-arc-second mean elevation (Danielson & Gesch 2011, doi:10.3133/ofr20111073; `mn30_grd.zip`, SHA-256 dfd0d6c6...149d) the sea being GMTED's own 0 m pixels; method after New et al. 2002 and ISLSCP II HYDRO1k. The raw input is not committed; the tool's header says how to obtain it |
| `glacier_shapefiles_21-1k.RDS` | 21 ice-margin polygon sets, 1,000-year steps, 21 to 1 ka, lon/lat. **The project's ice chronology**: a point-in-polygon test reproduces the `ice` flag above exactly (69/69 cells at 6 ka, 213/213 at 8 ka, 596/596 at 10 ka, 780/780 at 11 ka), so the flag was derived from these | Andria, 2026-09-17; <mark>unknown</mark> original source of the margins, but pre-dates Dalton 2020 |
| `albedo_glacier_monthly.csv` | monthly albedo assigned to ice-covered cells; three columns offering alternative conventions (`ice_albedo` seasonal 0.6-0.8, `ice_albedo_fixed` constant 0.68, `ice_albedo_sc` smoothly varying 0.56-0.80) | Andria, 2026-09-20; <mark>unknown</mark> literature source for the values and which column is preferred |
| `dalton_interpolated_LC6k.tif` | continuous ice **fraction** per cell and slice, used to mix vegetation and ice albedo by area; needed because the polygons above are binary. 26 layers named `yr<n>bp`, 12,000 to 50 BP, 116 x 62 cells, lon/lat WGS84, values 0 to 1; every one of the 25 pipeline ages matches a layer | Dalton et al. 2020 margins interpolated to the slices; Andria, 2026-09-20; <mark>unknown</mark> who did the interpolation and by what method |
| `nadi1_fractions/nadi1_{optimal,minimum,maximum}.tif` | the same kind of ice fraction from NADI-1, one file per reconstruction of the margin: the share of each cell's whole area under ice, on the grid and with the missing cells of the raster above; 25 layers `yr11500bp` ... `yr50bp`, the 1,000 BP fractions carried to 500, 200 and 50 BP; double precision | `tools/build_nadi1_fractions.R` on 2026-11-17 from Dalton et al. 2023 (Quaternary Science Reviews 321, 108345, doi:10.1016/j.quascirev.2023.108345), data set doi:10.5281/zenodo.8161764, CC-BY-4.0; areas in an equal-area projection on the WGS84 ellipsoid (EPSG:6931), in which the fractions conserve area, whereas script 7a weights cells by their area on a sphere (s2), with which whole-mask ice totals come out 0.5 to 0.8% smaller; the provenance note lists the sources, checks and checksums |
| `HadGEM3-GA7.1_TOA_kernel_L19.nc` | HadGEM3 albedo kernels, clear-sky and all-sky, top of atmosphere, W/m² per 1%; the pipeline reads all-sky `albedo_sw` (the original read clear-sky `albedo_sw_cs`) | Smith (2019), Zenodo doi:10.5281/zenodo.3594673, CC-BY-4.0 |
| `alb.kernel.nc` | CAM5 albedo kernels; the pipeline reads `FSNT` (all-sky, top of atmosphere); the original read `FSNSC`, a clear-sky **surface** flux (question C3) | Pendergrass (2017), doi:10.5065/D6F47MT6, CC-BY-4.0 |
| `CACKv1.0.nc` | CACK all-sky TOA albedo kernel, 180 x 360 x 12 months x 16 years, W/m² per unit albedo. The pipeline reads the 2001-2016 climatological mean `CACK CM`; the original read one year, 2003 (`band=3`; the file's Year dimension starts at 2001), not a sky condition; uncertainty layers are in the same file (question C3) | Bright and O'Halloran (2019), EDI doi:10.6073/pasta/d77b84b11be99ed4d5376d77fe0043d8; downloaded by hand 2026-09-21 |
| `AR6_ERF_1750-2019{,_pc05,_pc95}.csv` | IPCC AR6 WG1 Chapter 7 effective radiative forcing 1750-2019, best estimate and 5-95% bounds, by agent | github.com/IPCC-WG1/Chapter-7 `data_output/`, downloaded 2026-09-21 |
| `make_grid.R` | helper building a 2-degree grid for the diagnostic maps | original not in repo; the copy present is a reconstruction (2026-09-16) |

### A note on ice

The pipeline needs to know where the ice was at each time slice, and it
answers that question from two files rather than one.

`glacier_shapefiles_21-1k.RDS` is the chronology. It supplies the mask
that stopped the vegetation interpolation inventing plants under ice
(the `ice` flag inside `veg_posts_interp_ice.RDS`, verified identical to
a point-in-polygon test of the polygons), and it supplies the ice
outlines that `7_plot_preds.R` draws on the maps when
`ice$fraction_source = "dalton_ice"`. That part is self-consistent.
With a NADI-1 file, script 7 takes its ice from that file instead:
the cells whose fraction exceeds `ice$threshold`.

Since 17 November 2026 the fraction can also come from the NADI-1 reconstruction of 2023 (one
setting, `ice$fraction_source` in `config.R`; `tools/build_nadi1_fractions.R` makes the files from
its polygons), so the two reconstructions can be compared with everything else unchanged.

The Dalton raster is used by `7a_alb_diff_full.R` for one narrow reason:
to split a cell's albedo change into a vegetation part and an ice part,
that script needs a *fraction* of the cell covered by ice, and the
polygons give only yes or no. Dalton supplies a fraction.

Rasterising the polygons already in the repository onto the 1-degree
grid with fractional coverage would produce the same quantity and leave
the pipeline with a single source of truth for ice. The trade-off is
chronology rather than method: Dalton et al. 2020 updates the older
reconstruction the polygons appear to come from, so deriving the
fraction ourselves means using the older margins consistently instead of
newer margins for the fraction and older ones for everything else. That
choice is with Andria, as question C0 in
`docs/cc/questions_for_andria_scientific.md`.

A second, separate point: `1_veg_lct_prep.R` discards the `ice` and
`cell_area` columns when it averages the posterior draws, which is why
the later scripts have to go looking for ice again at all.

### Derived files and results

The anchored versions were produced on this machine between 2026-09-19
and 2026-10-14 under the original analysis's settings (now
`configs/legacy_config.R`) and frozen in `tests/anchors/`, whose README
says what each set covers. The current configuration (`config.R`: MODIS cell
albedo, land-mean elevation, ML ladder, ice mask, partial-ice headline)
gives different numbers by design. The copies in `data/` and `output/` are
regenerable and git-ignored.

| File | Written by | Read by | Anchor |
|---|---|---|---|
| `data/lct_modern_reveals_interp.RDS`<br>`data/lct_paleo_reveals_interp.RDS` | 1 | 2, 6 | `interp-allmonths-2026-09-20` |
| `data/calibration_modern_lct_interp_bluesky.RDS`<br>`..._coarse.RDS` (legacy setting only) | 2 | 3, 4, 5 | `interp-allmonths-2026-09-20` |
| `output/calibration/calibration_mod{1..8}_interp_<month>_bluesky.RDS`<br>`AIC_table.csv`<br>spatial-experiment fits | 4 | 4, 5 | AIC table and stats only (models are 3.6 GB) |
| `output/calibration/calibration_prediction_fit_<month>_bluesky.RDS` | 4 | 5; the diagnostic figures of `tools/plotting/` (May) | not anchored |
| `output/calibration/calibration_mod_interp_selected_<month>_bluesky.RDS`<br>`calibration_model_stats.csv` | 5 | 6 | stats only |
| `output/prediction/paleo_interp_predict_gam{_samps,_summary}_<month>_bluesky.RDS`; merged `..._bluesky.RDS`<br>`..._summary_bluesky.RDS` | 6 | 7, 7a | summaries in `interp-allmonths-2026-09-20` |
| `data/ice_fort.RDS`<br>`ice_fort_diff_young.RDS`<br>`ice_fort_diff_old.RDS`<br>`data/alb_interp_preds_diffs_bluesky.RDS` | 7 | the coarse differences by 9 (the EGU 2024 recipe); the `ice_fort` files by no script | `interp-tail-2026-09-21` |
| `data/ALB_diffs_bluesky.RDS` (result: albedo differences) | 7a | 8 | `interp-tail-2026-09-21`, reproduced byte for byte on re-run |
| `output/forcing/RF_holocene_all_cases.RDS` (result: forcing) | 8 | 9, 10, `tools/plotting/plot_forcing_vs_training_support.R` | `interp-tail-2026-09-21` (Git LFS) |
| `output/forcing/forcing_by_period*.csv`<br>`modern_ipcc_ar6_erf.csv` | 9 | 10 (`forcing_by_period.csv`) | `interp-forcing-2026-10-08`; tracked in git (small) |
| `output/forcing/forcing_by_month_latitude.csv` | 10 |  | not anchored |

### Other files in `data/`

Everything else in `data/` belongs to the point flavour (see
`docs/cc/README_nointerp.md`) or to abandoned branches: the `_albclim`,
`calibration_model*`, `cal_data`, `calibration-albedo-climate*`,
`lct_albedo_snow_modern_*`, `lct_paleo.RDS`, `pollen-modern-slice`,
`*_CRU.csv`, `*_GCM.csv` and `climate_CRU.csv` files are read by no
current script and are candidates for removal once confirmed.

Large files: anything over 50 MB is tracked with Git LFS; install
`git-lfs` before cloning or you will get pointer files. `.lfsconfig`
excludes `tests/anchors/**` from fetches, so a fresh clone downloads the
three data inputs (617 MB) and leaves the 139 MB anchored forcing table
as a pointer; fetch it when needed with
`git lfs pull --include="tests/anchors/**"`. The two
downloadable kernels can also be re-fetched with
`bash tools/download_kernels.sh`; CACK must be downloaded by hand from
the EDI portal (link in the table above) and unzipped into
`data/radiative-kernels/CACKv1.0/`.

## Environment

R 4.5 (4.5.3 on the development machine) with `mgcv`, `terra`, `raster`, `sp`, `sf`, `dplyr`, `tidyr`,
`reshape2`, `ggplot2`, `patchwork`, `gratia`, `tidyterra`, `scico`,
`ggtern`, `tricolore`, `scatterpie`, `fields`, `brms`; `elevatr` (needs the network) only
for `tools/prepare_centre_elevation.R`. On the development machine there is no system R; a user-space
environment is used:

```
micromamba create -n paleo-rf -c conda-forge r-base r-terra r-raster r-sp r-sf \
  r-dplyr r-tidyr r-ggplot2 r-reshape2 r-mgcv r-gam r-scales r-ggally r-rastervis \
  r-scico r-scatterpie r-ggtern r-brms r-fields r-units r-ggbreak r-ncdf4 r-maps \
  r-geosphere r-patchwork
micromamba run -n paleo-rf Rscript -e 'install.packages(c("gratia","tidyterra","elevatr","tricolore"))'
```

For the albedo rebuild (reading MODIS HDF4 and ERA5 netCDF files; added 2026-10-15, existing
packages frozen, pipeline outputs checked unchanged against the regression anchors):

```
micromamba install -n paleo-rf -c conda-forge --freeze-installed libgdal-hdf4 libgdal-netcdf \
  r-getpass r-keyring r-rstudioapi r-filelock r-yaml
micromamba run -n paleo-rf Rscript -e 'install.packages("ecmwfr", dependencies = FALSE)'
```

**Running a script.** From the repository root, on any system with R:

```
Rscript scripts/1_veg_lct_prep.R                                    # current analysis (config.R)
Rscript scripts/1_veg_lct_prep.R --config configs/legacy_config.R   # the original analysis
```

or open the repository in RStudio with the repository root as the working directory and run
or step through a script; it uses `config.R`. Scripts run in order 1, 2, 3, 4, 5, 6, 7, 7a,
8, 9, 10 (script 3 only draws figures; script 7 draws the maps and also writes the
coarse albedo differences that script 9 reads).

On a many-core Linux machine, **cap the BLAS threads to the cores you give the job** or the
fits oversubscribe the machine: an uncapped run on 2026-09-17 sat for 2.5 hours producing
nothing. A typical launch on the development machine:

```
OPENBLAS_NUM_THREADS=8 OMP_NUM_THREADS=8 MKL_NUM_THREADS=8 \
  nice taskset -c 0-7 micromamba run -n paleo-rf Rscript scripts/7_plot_preds.R
```

The thread settings are recorded in the run manifest (they can change results in the
last bit). They are the only environment variables involved, and the pipeline only
records them: every setting it reads is in `config.R` (issue I06). A package lockfile
(`renv`) is planned.

## Run provenance (`runs/`)

Every run of a script that uses `R/run_manifest.R` writes
`runs/<script>/<start time>_<process id>.md` (in the run directory, for a
run with `run$dir` set) and updates it as the run goes: status `started`,
then `completed` or `failed` with the error (a run that is killed stays
`started`). That holds for a batch run (`Rscript`), which writes the file
as soon as it starts. A script stepped through in RStudio writes it only
when it first saves an output or finishes, and an error there is left to
the session, so the file is missing or stays `started`. It records the full commit and any
uncommitted changes to `config.R`, `scripts/` or `R/`, the whole
configuration, every file read and written with its md5, the figures
written, and R, package and thread settings. The top of the file is a
readable summary; the full record is JSON at the end.

Before a script reads a file made by an earlier script it checks that
script's latest manifest: the file must be the one that run wrote, and the
run must have used the same `analysis` settings. If not, the script stops
and lists what differs; rerun the earlier script, or set
`run$allow_stale = TRUE` in the config to go on regardless (each such file
is listed in the manifest). A script uses it with `run_begin()` at the top,
`read_input()` and `write_output()` for its files, and `run_finish()` at
the end; every numbered script has it (issues I05, I04a, I06), with
`run_begin()` before the packages are loaded so that a missing package is
recorded as a failed run. Older manifests in `runs/` (flat, named by minute) are kept as they
are; three were written by hand after the fact and are marked
`RECONSTRUCTED`.

## Regression anchors (`tests/anchors/`)

Frozen outputs that a refactor must still reproduce, each set with its
md5s and a README entry saying how it was made and what it does not
cover. Six sets (`tests/anchors/README.md` lists them): `nointerp-mar-2026-09-16` and `nointerp-may-2026-09-17`
(the point flavour; reproducible only from `v1-both-flavours` or earlier
now that the trunk is interp only), `interp-allmonths-2026-09-20` (scripts 1 to 6),
`interp-tail-2026-09-21` (scripts 7, 7a, 8; 187 MB, determinism
demonstrated by a byte-identical re-run of 7a), `interp-forcing-2026-10-08`
(script 9's four tables) and `interp-seed1-2026-10-14` (scripts 5 and 6
with seed 1, checksums only). The interp sets were made under the
original analysis's settings, now `configs/legacy_config.R`. Andria's own outputs are
preserved at the `v0-legacy` tag rather than copied;
`bash tools/restore_original_outputs.sh` brings them back.

## Working practices

See `CONTRIBUTING.md` (branches, commits, merges, where generated
material lives) and `AGENTS.md` (notes for AI-assisted sessions).
Branches: `main` (upstream, merged only by pull request), `legacy`
(frozen copy of the code as received, also tagged `v0-legacy`),
`chris-dev` (working trunk, interp only since 2026-09-24; Andria reviews
and edits here directly), `annotated-interp` (a teaching copy of the
interp scripts of late September with a comment on every line, kept for
its annotations only and no longer the same code as `chris-dev`; read it,
do not merge it), and
topic branches off `chris-dev` that are deleted when merged. Tags:
`v0-legacy`, `v1-both-flavours`.

## Documents (`docs/cc/`)

- `questions_for_andria_scientific_from_2026-10-20.md`, `questions_for_andria_general.md`: living lists of open questions, kept current. `questions_for_andria_scientific.md` is the earlier list, sent to Andria on 20 October 2026 (one addition of 22 October).
- `2026-09-16_known_issues_missing_data_and_code.md`: defects, missing data, missing code (items 37-41 are the ones found in September 2026).
- `README_nointerp.md`: the point flavour's scripts and data (line numbers as of `v1-both-flavours`).

Further working documents (code map, code review, staged plan, glossary,
walkthrough, run logs) were removed from the repository on 2026-09-25 to
reduce clutter; they remain in git history before that date and in a
local archive on Chris's workstation.
