# Snow mixing: Astra's reconciliation with Fable's review (12 December 2026)

Codex gpt-6-astra, ultra effort, read only. Verbatim. The final agreed design is its section "Final minimal design"; open points go to Chris.

**Verdict.** Accept the simplifications below; unresolved choices remain Chris’s decisions.

**Benefit.** This supplies a stated snow mixture and measures its difference from all-days forcing.

**Hand check.** A: `0.75×(.20,.30)+0.25×(.70,.50)=(.325,.350)`; B: `0.5×(.30,.20)+0.5×(.70,.60)=(.50,.40)`. Kernel −2 W/m² per .01 gives −5 and +20 W/m², matching `scripts/8_radiative.R:105`.

**Reconciliation.**

- **Deletions—AGREE:** one helper file; `"none"` selects ordinary prediction, including historical defaults (`R/config_schema.R:204`).
- **1—AGREE** staging/provenance are unresolved; **DISAGREE** raw reads are impossible: the map already reads directly (`tools/plotting/plot_snow_weights.R:43,51`). Recommend a committed table.
- **2—AGREE** counts: 4,144/34,392 retrieval gaps; December 1,438, including 620 at 54–63°N. **DISAGREE** estimated night fills: overlap is unmeasured. Two in-domain cells have only six observed months, worsening the denominator problem (`data/albedo_modis_cells.csv`, counted; `scripts/9_forcing_barplot.R:175`).
- **3—AGREE** residual-scatter wording; **DISAGREE** guaranteed independence or equivalence to resimulation. Reordering saved draws preserves means; fresh simulation can change forcing. Mixed variance includes covariance (`docs/cc/2026-11-29_methods_draft_from_code.md:215–219`).
- **4—AGREE:** one ordered-row identity stop. Matching input hashes alone do not establish saved-row identity (`scripts/6_prediction_model.R:60–66`).
- **5—AGREE:** preserve 211 before masking; never average it as 100. [MOD10CM Table 1](https://nsidc.org/sites/default/files/mod10cm-v061-userguide_0.pdf) confirms 211 means night. Coarsening remains project judgement.
- **6—AGREE:** unchanged tail; explicitly label the mixed run and skip its calibration/fit/coefficient reads (`tools/compare_hemlock_snow.R:62,97,114–128`).
- **Verification misses—AGREE** mean-identity and real retrieval checks. **DISAGREE** a baseline rerun is needed for code drift: `git diff 50649fb..HEAD` shows only a comment changed in the tail.
- **Line table—DISAGREE** exact savings: 392−208=184; catalogue, provenance and comparison work were understated.

**Final minimal design.**

Use only `R/snow_mixing.R`:

- `mod10cm_weights(directory,cells)` returns `x,y,month,value,night`. Move the map’s aggregation unchanged: valid subcell means, equal available-year means, divide by 100, exclude A2001184. Preserve a separate “any 211” flag.
- `mix_snow_predictions(snow_free_run,snowy_run,weights,month)` returns points, samples and source-file records. Check ordered predictors/identifiers, including sample `iter`; mix `(1−w)free+w×snowy`. July/August return snow-free products before opening snowy files. Drop other missing-weight cell-months at every age.

A preparation tool commits `data/snow_mod10cm_cells.csv`; the map reuses the aggregation helper and retains unfilled fractions.

Settings under `analysis$prediction`: `snow_weights="none"|"mod10cm"|"retrieval_share"`, `snow_free_run=NULL`, `snowy_run=NULL`. Reuse `column_by_month()` for `<version>_share_snowy`. Script 6 bypasses fitting/simulation, records source hashes through `run_record()`, and retains its summaries/writers.

Proposed night rule: only when the final MOD10CM fraction is missing and `night=TRUE`, use 1; otherwise omit. Never alter valid fractions.

**Verification outline.** Existing verifier; brief’s saved sources; no refits. Test endpoints, summer copying, ordered rows, intermediate mixed means/SDs/quantiles, equal-year aggregation, exposed 211 and missingness; exercise real retrieval weights. Verify source settings/hashes; run MOD10CM through 6–10. Compare hemlock and forcing on common cell-months, reporting coverage. Separately retain seed-1 ordinary-path verification; anchors establish preservation only.

**Questions—AGREE unresolved.** Chris: approve the committed table rather than runtime raw staging, and the proposed night coarsening? Retrieval gaps: omit/common-support comparison; MOD10CM fallback introduces hybrid weights; weight 1 assumes snow. Recommend omission without claiming equivalent annual coverage. Meanwhile ordinary prediction remains unchanged.

**Estimated lines**; `D=docs/cc`, `V=D/verification`; dated new records use `2026-12-12_`.

| File | +/− |
|---|---:|
| `R/snow_mixing.R` | 75/0 |
| `tools/plotting/plot_snow_weights.R` | 3/21 |
| `tools/prepare_snow_weights.R` | 12/0 |
| `R/paths.R` | 2/0 |
| `tests/test_paths.R` | 2/0 |
| `scripts/6_prediction_model.R` | 25/15 |
| `config.R` | 5/0 |
| `configs/legacy_config.R` | 2/0 |
| `R/config_schema.R` | 12/1 |
| `tests/test_snow_mixing.R` | 35/0 |
| `tools/compare_hemlock_snow.R` | 26/12 |
| `V/snow-mixing.R` | 35/0 |
| `V/snow-mixing-legacy.R` | 15/0 |
| `V/snow-mixing_report.md` | 25/0 |
| `V/snow-mixing-legacy_report.md` | 20/0 |
| `README.md` | 4/2 |
| `D/changelog_single_config_migration.md` | 10/0 |
| `D/2026-11-29_methods_draft_from_code.md` | 6/2 |
| `D/questions_for_andria_scientific_from_2026-10-20.md` | 2/0 |
| `data/snow_mod10cm_cells_provenance.txt` | 8/0 |
| `.gitignore` | 1/0 |
| This reconciliation record | 80/0 |
| **Subtotal** | **405/53 = +352** |
| `data/snow_mod10cm_cells.csv`, including header | **34,393/0** |

Architectural additions, included with tests/documentation: settings **25/1**; shared reader **36/21**; night rule **12/0**; mixture **80/15**; identity stop **6/0**; comparison **37/12**; table preparation/catalogue **26/0**.

**Not worth doing:** resimulation, source-reader framework, runtime settings/hash gates.

**Not checked:** binary rows, HDF decoding/night overlap, covariance, execution.

Files read: packet, rules, README, cited code/configuration/tests/method/question records, CSV and run manifests. Tools: read-only shell/web and three delegated traces; no writes or R.