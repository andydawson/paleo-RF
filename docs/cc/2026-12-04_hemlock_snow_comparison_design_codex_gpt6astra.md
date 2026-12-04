What this is: Astra's first design (extend tools/compare_cv_hindcasts.R with a snow-comparison mode), 4 December 2026. Chris rejected it: the design should rest on reusable modular functions, not a mode inside one tool. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Extend the existing tool’s monthly comparison; retain its arithmetic and the original model-comparison behaviour.

**Benefit.** This shows how the three calibrations change the hemlock-decline result while preserving comparable cells, July/August coverage and each calibration’s support information.

**Design.** Line numbers refer to `a41e4ba`.

In `tools/compare_cv_hindcasts.R`:

- **117–139:** Infer the snow comparison when albedo statistics differ. Name these runs `loc100_linear:all_days`, `loc100_linear:snowy`, `loc100_linear:snow_free`; retain model-only names otherwise. For snow comparisons, remove only `albedo$statistic` and `months` from the settings comparison: **model, seed, draws, ice, kernels and everything else must match**. Keep the twelve-month baseline requirement. Use all-days first. Keep the CLI positions; pass `-` as the unused CV directory.
- **135–169:** Read calibration tables into a named list. Keep their equality check for ordinary comparisons; skip it for snow because the responses and complete fitting rows deliberately differ. Build each run’s monthly hull from its own `complete_rows()`. Store `outside` and `distance` in matrices parallel to `simulated`.
- **145–202:** Match predictions and forcing against baseline rows restricted to each run’s **configured months**. Retain row-count, predictor, area, ice and forcing-component checks; ignore incidental dataframe row names when comparing matched metadata. After checking, pad only configured absent months with NA to preserve baseline indexing. Apply finite-prediction and common-forcing-availability checks separately within each month’s participating runs. Never intersect away unexpected missing cells.
- **216–299:** Keep monthly albedo output. Keep baseline period assignment and `pairs$row`; calculate endpoint support and `period_support()` separately for each run. Reuse the existing sums and weights. Retain private annual forcing results until the script-9 checks finish; retain script-10 monthly checks. Then remove snow-case annual rows **before** calculating differences. This avoids comparing ten-month and twelve-month means.
- **304–403:** Filter telescoping inputs and iced-cell counts to each run’s configured months. Retain both saved-fit endpoint checks and `check_full_month_rows(fit, calibration[[name]], month)`. For snow, retain northeast endpoint albedos, deterministic/simulated changes, cell counts and support columns. Skip swaps, observed-range comparisons and curves: their shared calibration ranges no longer apply.
- **206–212, 407–595:** Skip snow-case geography, CV diagnostics and all figures. Adjust headers and printed columns accordingly; remove references to omitted products. Keep input hashes and record each run’s configured months. July/August contain all-days and snow-free rows only; never fabricate snowy estimates. Output three monthly tables plus `record.txt`.

In `R/hindcast_comparison.R:77–85`, retain matching and subtraction. Replace only the global rectangular row-count check with the same check separately per month when `month` belongs to `by`; otherwise retain the whole-table check. No new helper or argument.

**Hand check.** Two ice-free cells, areas 1 and 3; three steps; kernel −1 W m⁻² per 0.01 albedo:

| Run | Cell A albedos | Cell B albedos | Regional forcing |
|---|---|---|---:|
| All-days | .30→.29→.28→.27 | .30→.31→.32→.33 | (3−9)/4 = −1.5 |
| Snowy | .40→.38→.36→.34 | .40→.40→.40→.40 | 6/4 = +1.5 |
| Snow-free | .20→.20→.20→.20 | .20→.19→.18→.17 | 9/4 = +2.25 |

Existing summation agrees algebraically; contrasts are +3 and +3.75. July retains the first and third rows.

**Verification.** Extend tests with this fixture, unequal monthly participation, unexpected January missingness, missing/NA steps, and different training hulls. Through `verify_change.R`, parse changed files; run focused tests and the three real runs; assert 34 northeast rows, three-step identities, common cells/areas, component additivity, baseline zeros and reversed contrasts. Check run-specific support. Repeat the earlier CV checks unchanged. Report deterministic–simulated gaps without imposing a tolerance. Anchors alone cannot establish these properties.

**Estimated line costs** (including follow-up records):

| File | +Added / −Removed |
|---|---:|
| Tool | +160 / −90 |
| Helper | +7 / −2 |
| Tests | +35 / −0 |
| New dated verification spec | +85 / −0 |
| Generated verification report | +100 / −0 |
| README tool row | +3 / −1 |
| This saved design | +65 / −0 |
| **Total** | **+455 / −93 = +362** |

**Not worth doing.** Snow weighting, refitting, redesigned swaps, annual estimators, label options or another wrapper.

**Questions.** Existing §6 remains: 6→4.5 ka, 6→5 ka, or another interval? Meanwhile retain 6→4.5 ka.

**Not checked.** RDS contents or executable results. No random draws change.

Files read: brief/review, rules, code/helpers/tests, specs, configs/questions and run CSV headers; tools: 24 read-only shell calls and delegated inspection; no R, web or writes.