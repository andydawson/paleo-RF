What this is: Astra's independent code review of the hemlock snow comparison (diff a182855..555c764), 4 December 2026. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Should-fix: restore the approved telescoping check. No arithmetic error found for the supplied runs.

**Benefit.** Andria gets monthly comparisons of how snowy and snow-free calibration changes northeast hemlock-interval albedo and vegetation forcing.

**Deletions.** The shared helper now loads config, paths and manifests. Redundant sources at `tools/compare_cv_hindcasts.R:75–77` and `tools/compare_hemlock_snow.R:46–47` can therefore go: −5 lines.

**Hand check.** Areas 1 and 3; albedo histories A=(.30,.29,.28,.27), B=(.20,.22,.21,.24); kernels −1 and −2 W/m² per 0.01 albedo:

- Mean change: `(−.03 + 3×.04)/4 = .0225`.
- Step forcings: A=(1,1,1), B=(−4,2,−6); regional sum `(3−24)/4 = −5.25 W/m²`.
- Missing B’s middle step in one run leaves A for every participant: −.03 and +3.
- With old ice fraction .25, A’s first step gives `.01×.75×100 = .75 W/m²`.

The code agrees with `scripts/8_radiative.R:111` and `R/differences.R:143`. On advance it retains the older ice-free share, as that split requires. Supplied configurations select HadGEM3 `albedo_sw`, all-sky TOA; weighting is regional. ST−ET SE correctly includes covariance: variances .04,.09 and covariance .01 give `√.11=.3317`.

**Findings.**

1. **Should-fix — `tools/compare_hemlock_snow.R:82–87`.** Reproducing saved steps does not replace telescoping. `R/forcing_periods.R:45` counts available years. Remove **every** 5000 BP forcing row from one run: its remaining steps reproduce, but the hand example reports −7 instead of −5.25 while endpoint change remains .0225. This is a constructed counterexample, not an observed corruption. Reuse `step_sum_gap()` on the retained steps and endpoints; verify rejection of this case. **Fix adds lines using the already approved check.**

2. **Nit — `R/hindcast_comparison.R:245`.** `common_cells()` reinstates the single-production-caller intersection wrapper the reconciliation explicitly said to inline. No numerical consequence. Inline it at tool line 97; remove four helper/comment lines and adjust the focused tests without duplicating production logic.

**What the proposed verification misses.** Add the globally missing-step case and a nonzero partial-ice case; the existing zero-change test cannot detect omission of the ice multiplier.

The CV refactor preserves arithmetic order, writer arguments and input-record order by inspection. The two specs correctly compare five CSVs, four PNGs and non-version record contents. Completed PASS evidence remains outstanding; the supplied trial records dirty commit `9c8b25f`, not verified `30fa212`.

**Not worth doing.** No duplicate-statistic guard or `--fill-missing` extension for these three specified runs. Moving `write_table()` is straightforward reuse; sourcing `run_manifest.R` introduces no executed randomness.

**Questions for Chris or Andria.** The existing interval question remains: 6–4.5 or 6–5 ka? Meanwhile this tool uses 6–4.5.

**Not checked.** Binary inputs, execution, literature or scientific validity of the calibration. No draws change; seed-1 anchors cannot validate this new comparison. Submitted diff: +334/−40 = +294 lines.

Files read: seven changed files, rules, approved design, contract, questions, relevant helpers/scripts/configs and trial records; tools: 14 local read-only shell calls plus delegated audit; no R, web or writes.