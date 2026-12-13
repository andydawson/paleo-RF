# Snow mixing: Astra's refreshed design (12 December 2026)

Codex gpt-6-astra, ultra effort, read only, from the brief `2026-12-12_snow_mixing_build_brief.md`. Verbatim.

**Verdict.** Refresh the reconciled plan with the minimal implementation below; nothing built.

**Benefit.** This gives Andria a stated snowy/snow-free hindcast and measures its difference from the all-days baseline.

**Design.** Move `plot_snow_weights.R:43–62` into `R/snow_weights.R::mod10cm_weights()`, called by both the map tool and script 6. Compute once per invocation: valid 0–100 subcell means, equal means across available 2000–2009 years, then divide by 100; retain the July-2001 duplicate exclusion. Return an ordinary cell/month table, without committing another dataset.

Preserve code **211** before masking. Proposed coarsening convention: where the final fraction is missing and any contributing subcell/year records night, use weight 1; otherwise drop the missing cell-month. Apply this after aggregation, never by averaging 211 as 100. The code’s meaning is documented in the [MOD10CM guide, Table 1](https://nsidc.org/sites/default/files/mod10cm-v061-userguide_0.pdf); the coarsening convention is a project judgement.

For retrieval weights, read `<version>_share_snowy` directly through `column_by_month()` (`R/preparation.R:145`). Missing shares remain missing: they cannot identify night. These are equal-year retrieval shares, not area fractions (`tools/prepare_bluesky_albedo.R:537`).

Add three settings under `analysis$prediction`: `snow_free_run=NULL`, `snowy_run=NULL`, `snow_weights="mod10cm"` or `"retrieval_share"`. Both NULL retain ordinary prediction; both populated select mixing. Supply schema, legacy and historical defaults.

`R/snow_mixing.R::mix_snow_predictions()` reads saved monthly points and samples. Require identical ordered `year,x,y,elev,ET,OL,ST`, plus `iter` for samples; then mix corresponding rows:
\[
a_j=(1-w)a_{\mathrm{free},j}+wa_{\mathrm{snowy},j}.
\]
Match weights by exact coordinates/month. Use the same draw index, without simulation. July/August copy snow-free products without opening snowy files. Omit missing-weight cell-months at every age before summarising.

The short script-6 branch must also bypass its predictor/fit reads (`:34–42`). Mix points separately; reuse its summary/output blocks (`:72–109`) for draw means, SDs and quantiles. Record source paths/hashes with `run_record()`; check source settings/hashes in verification. Scripts **7, 7a, 8, 9, 10 remain unchanged**.

**First verification.** Use `tools/verify_change.R` at the implementation commit, staged MOD10CM inputs, 100 draws and seed 1549466984. Sources: `85057e2/.rundirs/loc100-{snowfree,snowy}-full`; baseline: `50649fb/.rundirs/full-run-dalton`. Reuse saved predictions; saved fits verify their provenance, without refitting. Run 6–10, including 7a.

Check weight-0/1 endpoints, summer copying, aggregation/night/drop rules, row identity and recomputed summaries. Separately repeat the ordinary-path seed-1 anchor.

Extend `tools/compare_hemlock_snow.R` with an optional mixed run and historical-default loading. Skip its single-GAM checks/coefficient fields for that run (`:114–127`); reuse `R/hindcast_comparison.R` unchanged. Compare 6–4.5 ka on common complete cells, then period and monthly/latitude forcing. Report missing counts and retained area/months: script 9 averages available months (`:175`). Baseline closeness is descriptive, without a pass threshold.

**Hand check.** Two cells, one month: A has weight .25, free means .20→.30 and snowy .70→.50, giving .325→.350. B has weight .5, free .30→.20 and snowy .70→.60, giving .50→.40. A kernel −2 W/m² per .01 gives −5 and +20 W/m² respectively: darkening warms.

**Estimated lines**, including follow-up work; `D=docs/cc`, `V=D/verification`:

| File | + / − |
|---|---:|
| `R/snow_weights.R` | 40 / 0 |
| `tools/plotting/plot_snow_weights.R` | 3 / 21 |
| `R/snow_mixing.R` | 65 / 0 |
| `scripts/6_prediction_model.R` | 30 / 15 |
| `config.R` | 6 / 0 |
| `configs/legacy_config.R` | 2 / 0 |
| `R/config_schema.R` | 14 / 0 |
| `tests/test_snow_mixing.R` | 50 / 0 |
| `tools/compare_hemlock_snow.R` | 28 / 12 |
| `V/2026-12-12_snow-mixing.R` | 40 / 0 |
| `V/2026-12-12_snow-mixing-legacy.R` | 20 / 0 |
| `V/2026-12-12_snow-mixing_report.md` | 25 / 0 |
| `V/2026-12-12_snow-mixing-legacy_report.md` | 25 / 0 |
| `README.md` | 4 / 2 |
| `D/changelog_single_config_migration.md` | 12 / 0 |
| `D/2026-11-29_methods_draft_from_code.md` | 8 / 2 |
| `D/questions_for_andria_scientific_from_2026-10-20.md` | 2 / 0 |
| `D/2026-12-12_snow_mixing_design_codex_gpt6astra.md` | 70 / 0 |
| **Total** | **444 / 52 = +392** |

Included architectural additions, with tests/documentation: shared provider +47/−21; night convention +19/−0; mixture +122/−15; identity check +10/−0; settings +33/−0; comparison extension +40/−12. Remaining lines cover shared verification and records.

**Precedent.** Retain the checked full references in `2026-12-02_snow_plans_reconciliation_codex_gpt6astra.md:164–165`: Barnes–Roy, DOI **10.1029/2010JG001428**, equation 3; Ghimire et al., DOI **10.1002/2014GL061671**, §2.3. Neither validates retrieval weighting or paired-draw uncertainty.

**Question for Chris.** Keep retrieval gaps missing, or reuse MOD10CM’s night mask? Recommend missing; meanwhile trunk remains single-calibration.

**Not worth doing.** Exported retrieval tables, support thresholds, source-reader frameworks, scenario machinery or duplicated tail tests.

**Not checked.** Binary contents, hashes, covariance or execution; MOD10CM is absent here.

Files read: brief’s reading list, regression/question/reference records, tests and run metadata. Tools: read-only shell/web calls and three delegated traces.