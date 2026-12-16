**Verdict.** Keep the approved `all_snowy` endpoint. Add one snowier-April option and derive intermediate levels without further pipeline runs.

**Benefit.** The paper can show how much its vegetation forcing depends on snow persisting into spring, while keeping snow constant across ages.

## Fixed levels

Let \(w\) be the existing MOD10CM fraction for each cell and month. Define \(h=\max(w_{\rm March},w_{\rm April})\) for each cell.

| Level | Effective weight | Interpretation |
|---|---|---|
| Snow-free | 0 | Existing snow-free calibration. Lower endpoint for the weight. |
| Modern | \(w\) | Existing modern-snow mixture. |
| Moderately snowier | April \((w+h)/2\) | Half the observed spring contrast retained. |
| Snowier | April \(h\) | March snow extent persists into April wherever March is snowier. |
| `all_snowy` | 1 | Extreme sensitivity to the snowy calibration. |

The two spring levels retain modern weights outside April. July and August always use snow-free predictions. Apply every level to **all** slices, including 50 BP (`R/snow_mixing.R:34–54`).

**Evidence.** Hall and Riggs (2021), *MODIS/Terra Snow Cover Monthly L3 Global 0.05Deg CMG, Version 61*, NSIDC DAAC, [DOI 10.5067/MODIS/MOD10CM.061](https://doi.org/10.5067/MODIS/MOD10CM.061), supplies monthly mean extent. The project's March 2000–December 2009 table contains both endpoints and complete March and April fractions (`data/snow_mod10cm_cells.csv:2,9218–9229`).

Brown and Robinson (2011), *Northern Hemisphere spring snow cover variability and change over 1922–2010 including an assessment of uncertainty*, The Cryosphere 5, 219–229, [DOI 10.5194/tc-5-219-2011](https://doi.org/10.5194/tc-5-219-2011), Table 3, found a significant North American April decline over 1970–2010, with no significant March decline. This supports examining April separately.

Northeast observed mean weights fall from .68 in March to .22 in April (`docs/cc/2026-12-12_hemlock_snow_mix_gap_by_month.md:21–22`). The proposed levels use each cell's own seasonal range. **Their sizes are project judgements.** I found no checked evidence establishing a corresponding mid-Holocene increase. They test a snowier spring assumption without reconstructing historical snow or specifying melt dates.

## Hand check

At 75.5°W, 45.5°N, April and March weights are .11698 and .789025 (`data/snow_mod10cm_cells.csv:30374,30381`). The midpoint is .4530025.

Suppose an ice-free cell's snow-free albedo changes .20→.21 and snowy albedo .50→.47. Then \(\Delta a=.01-.04w\). A kernel of −1 W/m² per .01 gives modern **−.53208**, midpoint **+.81201**, snowier **+2.15610 W/m²**. The midpoint equals the average endpoint forcing. Existing arithmetic agrees (`R/differences.R:143`, `scripts/8_radiative.R:111`).

## Findings and minimal build

**Should-fix disclosure.** Northeast snowy observations cover 61/83 cells in April, 7 in May and none in June or September (`docs/cc/2026-11-01_refit_runs_log.md:226–231`). Read `all_snowy` by month as an extrapolation stress test. Neither endpoint bounds regional forcing.

In `scripts/6_prediction_model.R:31–35`, retain the retrieval branch and otherwise read MOD10CM. Set `weights$value = 1` for `all_snowy`. For `snowier_april`, select April rows, retrieve their March values with `column_by_month()` (`R/preparation.R:145–155`), and replace April values with `pmax(april, march)`. Existing night and omission rules remain for modern and spring levels.

## First runs and verification

Run `snowier_april` and `all_snowy` through 6–10 including 7a. Reuse `docs/cc/verification/2026-12-12_snow-mixing.R:2–5,51–63,95–107`, the saved 100 draws, seed 1549466984, modern `c0c8f13` and all-days `50649fb`. No random stream moves.

Compare HadGEM3 `veg_part` in script 9's variant CSV (`:192–202`) and run `tools/compare_hemlock_snow.R --fill-missing` separately per mixture. The headline includes ice.

The midpoint blends modern and snowier forcing exactly, including aggregates with identical support, areas, kernels, ice and denominators, because its interpolation coefficient is everywhere ½. Spatially varying MOD10CM weights cannot blend regional snow-free and snowy means. Never blend SDs or quantiles.

Check April predictions against the formula, unchanged other months, and ten snowy plus two free endpoint months. Seed-1 anchors establish preservation only.

## Estimated lines

`D` denotes `docs/cc/`, `V` its verification directory. Each column includes its associated work.

| File | Approved endpoint | April addition |
|---|---:|---:|
| `scripts/6_prediction_model.R` | +3/−1 | +5/−0 |
| `R/config_schema.R` | +1/−1 | +1/−0 |
| `config.R` | +1/−1 | +1/−0 |
| `tests/test_config.R` | +1/−0 | +1/−0 |
| `README.md` | +1/−1 | +1/−0 |
| `D/2026-11-29_methods_draft_from_code.md` | +2/−0 | +5/−0 |
| `D/changelog_single_config_migration.md` | +4/−0 | +6/−0 |
| `V/2026-12-13_all-snowy.R` | +36/−0 | |
| Corresponding report | +50/−0 | |
| `V/2026-12-13_snowier-april.R` | | +26/−0 |
| Corresponding report | | +54/−0 |
| **Total** | **+99/−4** | **+100/−0** |

This design record approximately +50/−0. Overall **+249/−4 = +245**.

**Question for Chris.** Approve the April option and derived midpoint, or retain only the approved extreme? Existing settings remain unchanged meanwhile.

**Not worth doing.** New tables, registry, midpoint selector, refits, ramp or snow decomposition.

**Not checked.** No execution, binary products or historical validation. Both cited DOIs resolved and supporting passages were checked.

Files read: rules, briefs, prior designs and reconciliations, methods, questions, configuration, pipeline, helpers, tests, verification records and saved CSVs. Tools: read-only shell, web and two delegated evidence checks.