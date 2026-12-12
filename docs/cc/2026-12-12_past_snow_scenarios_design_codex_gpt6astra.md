**Verdict.** Recommend a MOD10CM-based increased-snow stress test, conditional on Chris approving its explicitly artificial age trajectory.

**Benefit.** This measures how the paper’s albedo and forcing respond when older slices receive more snow.

**Candidates and precedent.**

- **Dated model fractions:** require monthly snow fractions, dated slices and the model’s land/ice mask; none were found locally. Ghimire et al. (2014), *Global albedo change and radiative cooling from anthropogenic land cover change, 1700 to 2005 based on MODIS, land use harmonization, radiative kernels, and reanalysis*, GRL **41**, 9087–9096, [DOI 10.1002/2014GL061671](https://agupubs.onlinelibrary.wiley.com/doi/full/10.1002/2014GL061671), §2.3 supports substituting model snow, but explicitly holds climatology stationary. Monthly TraCE FSNO availability remains unverified. This offers historical plausibility only after obtaining and evaluating suitable fields.
- **MOD10CM scenarios: recommended.** The weights already exist. Barnes and Roy (2010), *Radiative forcing over the conterminous United States due to contemporary land cover land use change and sensitivity to snow and interannual albedo variability*, JGR **115**, G04033, [DOI 10.1029/2010JG001428](https://agupubs.onlinelibrary.wiley.com/doi/full/10.1029/2010JG001428), §4.5 tests zero snow. All-snowy conditions, longer seasons and the proposed age ramp are project judgements. They test sensitivity; they neither reconstruct snow nor bound temporal forcing.
- **NADI-1:** margins are available, but seasonal snow is absent. Dalton et al. (2023), *Deglaciation of the north American ice sheet complex in calendar years based on a comprehensive database of chronological data: NADI-1*, QSR **321**, 108345, [DOI 10.1016/j.quascirev.2023.108345](https://www.sciencedirect.com/science/article/pii/S0277379123003931), introduction, supplies dated ice extents. No checked precedent converts distance from those margins into monthly snow fractions.
- **Other:** temperature-based snow estimation needs additional climate inputs and a supported conversion; no better minimal option was established.

The inspected ERA5 files contain modern `ssrd/fdir` radiation (`tools/prepare_bluesky_albedo.R:479`). HadGEM3/CAM5 supply monthly radiative sensitivities; CACK supplies 2001–2016 sensitivities and climatology (`scripts/8_radiative.R:31,67,81`). None supplies palaeosnow. Archived climate tables have undated indices (`archive/README.md:26`).

**Minimal build.** For each configured BP age \(a\), prescribe

\[
w(a)=w_0+\frac{a-50}{11450}(1-w_0).
\]

Thus 50 BP retains modern weights and 11,500 BP reaches one. July/August remain snow-free. Retain night flags and existing missingness treatment.

Extend `tools/prepare_snow_weights.R` to write one `x,y,month,year,value,night` table. Add only `snow_weights="mod10cm_snowier"` and its catalogue entry. In [R/snow_mixing.R:50](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-scenarios/R/snow_mixing.R:50), match `x,y,year` when `year` exists; otherwise retain today’s lookup. Reuse script 6’s branch, summaries and saved draws.

**Finding—should-fix disclosure.** `R/differences.R:143` assigns changing snow to the “vegetation” contribution. Describe scenario results as vegetation plus prescribed snow change; update methods wording (+6 lines), without inventing another decomposition.

**Hand check.** Two ice-free cells retain unchanged cover fractions summing to one. Their free/snowy albedos are `.2/.6` and `.3/.5`; modern weights are `.25/.5`. From 11,500 to 50 BP, mixtures become `.6→.3` and `.5→.4`. Changes are `−.3,−.1`; a kernel of `−1 W m⁻² per 0.01` gives `+30,+10 W m⁻²`. Areas 2:1 give `23⅓ W m⁻²`. The existing mixture equation agrees; its lookup needs the age change.

**First verification.** Through `tools/verify_change.R`, first require age-repeated modern weights to reproduce `c0c8f13/.rundirs/snow-mixing`. Then run the scenario through 6–10, including 7a, using the saved 100 draws, seed 1549466984. Compare against that mix and `50649fb/.rundirs/full-run-dalton`, reusing the existing spec’s common-support comparison (`2026-12-12_snow-mixing.R:51`) and separate `compare_hemlock_snow.R --fill-missing` invocations.

Assert age-sensitive matching, endpoints, unchanged missingness, [0,1], and telescoping. Seed-1 anchors establish preservation only; no new random draws or historical validation result.

**Estimated lines**, relative paths; `D = docs/cc/`:

| File | +added/−removed |
|---|---:|
| `R/snow_mixing.R` | +6/−1 |
| `scripts/6_prediction_model.R` | +4/−2 |
| `R/config_schema.R` | +1/−1 |
| `config.R` | +1/−1 |
| `R/paths.R` | +1/−0 |
| `tools/prepare_snow_weights.R` | +17/−0 |
| `tests/test_snow_mixing.R` | +18/−0 |
| `tests/test_paths.R` | +1/−0 |
| `tests/test_config.R` | +2/−0 |
| `data/snow_mod10cm_snowier_provenance.txt` | +8/−0 |
| `D/verification/2026-12-12_snow-scenarios.R` | +50/−0 |
| Corresponding `_report.md` | +20/−0 |
| `README.md` | +2/−0 |
| `D/2026-11-29_methods_draft_from_code.md` | +6/−0 |
| `D/questions_for_andria_scientific_from_2026-10-20.md` | +4/−0 |
| `D/changelog_single_config_migration.md` | +8/−0 |
| `D/2026-12-12_past_snow_scenarios_design_codex_gpt6astra.md` | +70/−0 |

Total text **+219/−5**; prepared CSV additionally **861,001 lines**. Architectural additions, including associated tests/records: age matching **+26/−1**; scenario product/selector **+123/−4**. Existing cell-only lookup cannot express changing ages; fixed modern weights are the simpler alternative.

**Questions.** Chris: approve this trajectory/source, or require model-derived snow first? Andria: accept combined vegetation/snow sensitivity, or require vegetation-only attribution? Meanwhile weights remain modern.

**Not worth doing.** Scenario registry, temperature emulator, ice-distance snow rule, calibration refits.

**Not checked.** No execution or edits. Publisher identities/passages checked; journal DOI redirects failed, so DOI verification remains incomplete.

Files read: rules, listed records, configuration, snow/downstream/comparison code, tests and metadata; tools: read-only shell, metadata utilities, web, three delegated evidence checks.