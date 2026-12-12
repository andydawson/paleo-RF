# Snow mixing: Astra's reconciliation of the two code reviews (12 December 2026)

Codex gpt-6-astra, ultra effort, read only. Verbatim.

**Verdict.** Fix before verification. I withdraw my earlier “no scientific implementation defect” conclusion.

**Benefit.** This enables a reproducible comparison of modern-snow mixing with baseline forcing.

**Hand check.** Mixed albedos (.325,.350) and (.50,.40) give changes +.025/−.10; kernel −2 per .01 gives −5/+20 W/m². Code agrees.

**FINAL fix list and reconciliation** — line costs below are estimates, net unless stated.

- **Deletions 2–3 — AGREE.** Restore `rep(month)` in `scripts/6_prediction_model.R:111,115` (**0 lines**). Remove the unused provenance catalogue row, `R/paths.R:54`, and its name from `tests/test_paths.R:27` (**−1**). That entry was approved; its deletion is simplification.
- **Defect 1 — AGREE, should-fix.** Independent CSV comparison confirms four missing centres: (−132.5,69.5), (−114.5,61.5), (−112.5,62.5), (−112.5,63.5), at `data/elev_land_mean_cells.csv:271,951,873,790`. `R/snow_mixing.R:35,51–54` retains only summer; `scripts/9_forcing_barplot.R:175` averages those months as annual forcing. Change `tools/prepare_snow_weights.R:5` to elevation centres; regenerate table/provenance and update `README.md:132` (**0 net text; +48 data rows**).
- **Defect 2 — AGREE.** `tools/compare_hemlock_snow.R:60,62` unconditionally fills historical settings, contrary to `R/config.R:89–100`. The correction awaits Chris’s option decision below.
- **Defect 3 — AGREE, should-fix.** Both verification specs retain `COMMIT`; no reports exist. The mixed spec’s `:37–47` checks table-derived eligibility and calls the retrieval helper, bypassing script 6’s selector. Extend these specs and `tests/test_snow_mixing.R:35`: full-cell coverage, numerical retrieval/routing, baseline/common-support forcing comparison, point-output hashes, asymmetric draw SD/quantiles; pin and execute (**approximately +20**). Endpoint tests alone do not check intermediate spread.
- **Defect 4 — AGREE.** Update `docs/cc/2026-11-29_methods_draft_from_code.md:99,215` and the changelog: implemented mixing, residual-scatter interpretation and covariance-dependent mixed spread (**approximately +10**).
- **Unapproved additions — AGREE.** Remove empty-support handling at `tools/compare_hemlock_snow.R:128,137`, reuse `area_mean` (**−2**); replace `vctrs` matching at `R/snow_mixing.R:50–51` with existing `paste`/`match` practice (**−1**).

**Line cost — AGREE on counts:** excluding CSV, **+341/−98 = +243**, versus estimated +213: tests +13, mixed spec +27, elsewhere −10. Excess alone does not establish unauthorized architecture. Corrections above total approximately **+26**, plus 48 data rows; generated reports remain uncounted.

**Questions only Chris can decide**

- **Deletion 1 — AGREE with evidence; UNRESOLVED change.** Raw July 2001 contains 211 at (−102.5,18.5); valid zeros preserve weight zero. Filling every missing value adds 26 November cell-months at 78.5°N, outside forcing. Retain the approved night rule meanwhile; broadening it requires Chris’s decision.
- Retain retrieval omission/common-support comparison, with summer-only annual contributions, or change annual support/filling? The latter changes results and requires approval.
- Approve reuse of `--fill-missing` in the comparison tool (**approximately +1**, an option addition), or explicitly accept unconditional filling? Simply restoring `FALSE` blocks the supplied historical configurations.

**Not worth doing / limits.** No new runtime gates. No R execution, byte-identity proof or regenerated-output comparison.

Files read: packet, rules, cited code/configuration/tests/records, CSVs and HDF; tools: read-only shell, Python/GDAL, two delegated checks; no writes.