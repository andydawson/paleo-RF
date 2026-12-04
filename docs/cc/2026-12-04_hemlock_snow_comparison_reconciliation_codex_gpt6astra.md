What this is: Astra's reconciliation of its revised design with Fable's review, 4 December 2026 (one round). Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Lean core agreed; deterministic forcing remains Chris’s decision.

**Benefit.** Andria gets a monthly comparison of how snowy and snow-free calibration changes northeast hemlock-interval albedo and vegetation forcing.

**Hand check.** Areas 1, 3; albedo changes −0.03, +0.04; kernels −1, −2 per 0.01: mean change = 0.0225; forcing = (3−24)/4 = −5.25 W/m². Excluding B gives −0.03 and +3.

**Reconciliation.** `CV` means `tools/compare_cv_hindcasts.R`.

1. **AGREE—deletion 1.** Remove the two single-caller wrappers. Inline the intersection of finite period sums, using `assign_forcing_periods()` before `period_cell_months()`. The latter alone does not detect absent rows.
2. **AGREE—deletion 2, for these runs.** Recorded input checksums and analysis settings support removing repeated value checks. Numerical code matches between 50649fb and 85057e2; script 7a:183 fills configured slices before differencing.
3. **AGREE—item 3.** Keep `check_full_month_rows()`: `R/cv_separation.R:123–129` compares actual response/predictor rows. Snow-free’s seeded-fit record also confirms copied fits.
4. **AGREE—initialization; DISAGREE—wholesale record move.** CV:105 must accompany readers. CV:576–579 contains CV-specific state. Share common provenance writing; retain descriptive expressions inline. Byte comparison settles preservation. This needs calls/parameters, not zero new lines.
5. **AGREE—item 5.** Report ST−ET and SE = √(VST,ST + VET,ET − 2VST,ET): whole-domain logit exchange, summergreen replacing evergreen, OL fixed.
6. **UNRESOLVED—deterministic forcing.** Chris: retain saved forcing only, or add cellwise deterministic forcing using the existing equation? Regional-average albedo cannot substitute: the hand case gives −3.9375 instead of −5.25. Meanwhile omit the additional quantity.
7. **AGREE—byte-identity proof.** Generate the reference at the pre-refactor commit with `--fill-missing`; hold inputs/environment fixed. Compare five CSVs, four PNGs and records excluding time/version fields. Add one corrupted-prediction rejection test.
8. **AGREE—verification additions; DISAGREE—unconditional historical equality.** Recorded prediction hashes match, but scratch line 20 counts only 5500 BP. First establish complete histories and common cells/area; reproduce the historical all-days result on that domain. Include missing-step, zero-change, telescoping and July-participation checks.
9. **DISAGREE—firm line totals.** Fable’s 247 sums correctly; neither 345 nor extraction savings are measured implementation counts.

**Final agreed core design:**

- Share readers/state, saved-fit checks, endpoint arithmetic and common provenance.
- One script; month-specific participation, common complete cells, identical area denominators.
- One 34-row CSV: counts, area, both albedo changes, saved forcing, coefficient contrast/SE.
- Preserve CV behaviour; no new draws, modes or snow weighting.

Final physical-line **estimates**, including documentation:

| File | Moved | New +/− |
|---|---:|---:|
| `R/hindcast_comparison.R` | +23 | +20/0 |
| CV | −23 | +10/0 |
| `tools/compare_hemlock_snow.R` | 0 | +95/0 |
| `tests/test_hindcast_comparison.R` | 0 | +30/0 |
| Baseline verification spec | 0 | +10/0 |
| Candidate verification spec | 0 | +45/0 |
| `README.md` | 0 | +2/0 |
| Existing design2 document | 0 | +20/−20 |
| This reconciliation report | 0 | +47/0 |
| **Total** | **+23/−23** | **+279/−20** |

Deterministic forcing, if approved: **+15 separately** in the comparison script.

**Not worth doing.** Additional period/support tables, figures or generalized guards.

**Not checked.** Execution, current binary identity, actual implementation counts.

Files read: packet, rules, README, contract, questions, configs, scripts 6–8, helpers, CV/tests/specs, run records; tools: 60 read-only shell calls including delegation; no R, web or writes.