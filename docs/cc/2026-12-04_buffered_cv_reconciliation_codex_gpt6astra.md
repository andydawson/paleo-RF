What this is: Astra's reconciliation of its buffered cross-validation design with Fable's review, 4 December 2026 (one round). Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Core agreed; execution and distance decisions remain unresolved.

**Benefit.** Tests unseen cover mixtures while excluding nearby training observations.

**Reconciliation.**

- **Deletions—AGREE:** retain run-folder plumbing; omit `R/buffered_cv.R`; reuse existing failure, candidate and RNG tests. **DISAGREE:** 56 moved lines becomes 63 after varcoef’s checkpoint reuse.
- **Science—AGREE:** whole-tail exclusion, recomputed geometry, pooled weighting and separate choices; report paired differences alongside `chosen`. Rechecked winter semivariograms justify caution, not a decorrelation range. **DISAGREE** that all precedents prescribe that range: [Valavi §§4.2–5](https://doi.org/10.1111/2041-210X.13107) supports point buffering; [Roberts](https://doi.org/10.1111/ecog.02881) treats residual range as a minimum. [Ploton](https://pmc.ncbi.nlm.nih.gov/articles/PMC7486894/) compares several radii; [Telford–Birks](https://doi.org/10.1016/j.quascirev.2008.12.020) uses detrended residuals. None establishes 250 km.
- **Risk 1—AGREE:** feasibility needs inspection; six slots are a ceiling, not evidence for six simultaneous fits. Execution remains question a.
- **Risk 2—AGREE:** skip splits without scored observations. Rechecked 61 Arctic cells’ winter absence; actual cluster emptiness remains unproved.
- **Risk 3—AGREE:** d3 carries 7.46% of target weight, 95.73% shallow; shrinking hulls can lose represented groups.
- **Risk 4—AGREE:** December allowance is 914−748=166. **UNRESOLVED:** actual ring losses; preparation settles them.
- **Risk 5—AGREE:** `R/cross_validation.R:32–34` would exclude every buffered row. Use frozen `selected`, as designed.
- **Hand check—AGREE:** 222/234 km neighbours leave; 334 km survives unless in the tail. Within one target group, (.01+3×.09)/4=.07, not .05 (`R/cross_validation.R:255–260`).
- **Verification—AGREE:** assert ≥250 km, nonincreasing training counts and nondecreasing cover distances. Zero-buffer geometry equals protocol 2 only for matching tails/cell-months, excluding selection flags.

**Questions.** **a—UNRESOLVED:** authorize staged entry points, or retain one sequential job? The brief forbids modes; meanwhile sequential remains proposed. **b—UNRESOLVED:** retain the 250 km judgement, or review the cheap-check evidence before deciding? A scientifically justified alternative, including proposed 500 km preparation, needs that evidence shown to Chris. Meanwhile the recorded judgement “stands meanwhile.”

**Agreed design.**

- Shared geometry, fitting and scoring in `R/cross_validation.R`; one buffered tool; preserve nearby outputs and varcoef reuse.
- Freeze 80% tails, target and directions; four k-means groups on spherical kilometre coordinates, nstart=25, using `withr_seed()` and direction-derived seeds; record seeds/hashes.
- Exclude whole tail plus <250 km around every group member, including monthly-missing members; then apply completeness and recompute geometry.
- Require 748 training rows per split and ten positive-target blocks per direction/month across usable splits; disclose omissions.
- Pool predictions; retain overlapping appearances, 1,000 paired 5°-block resamples and unchanged one-SE selection. Report coverage, achieved distances, differences and both choices; configuration unchanged.

**Jobs.** Proposed sequential single-thread job through `verify_change.R`: ≤2,304 fits before omissions; retries additional. Staging would expose ≤144 split-month jobs, maximum six concurrent. Peak RAM unmeasured.

**Final estimates:** current tree after varcoef; record paths below relative to `docs/cc/`. Staging’s additional 90 record lines remain unallocated and unapproved.

| File | New/replacement +/− | Moved +/− |
|---|---:|---:|
| `R/cross_validation.R` |20/2|63/0|
| `tools/cross_validate_albedo.R` |10/0|0/63|
| `tools/cross_validate_buffered.R` |95/0|0/0|
| `tests/test_cross_validation.R` |25/0|0/0|
| `tests/test_cross_validation_stages.R` |30/0|0/0|
| `verification/2026-12-04_buffered-cv.R` |65/0|0/0|
| `verification/2026-12-04_buffered-cv_report.md` |40/0|0/0|
| `README.md` |1/0|0/0|
| `2026-12-04_buffered_cv_brief.md` |2/0|0/0|
| Dated changelog entry |8/0|0/0|
| `questions_for_andria_scientific_from_2026-10-20.md` |4/3|0/0|
| `questions_for_andria_general.md` |0/0|0/0|
| This reconciliation |70/0|0/0|

**Total +433/−68 = +365.** Estimates, not measured changes.

**Not worth doing:** projection, duplicate tests, radius-search fits; one rounding-only nit dropped. **Not checked:** execution, buffered feasibility, peak memory, dedicated reference-checker validation.

Files read: packet/rules, contract/questions, CV code/tests/configuration, run records/CSVs, five papers. Tools: 49 read-only shell calls, six literature lookups, three delegates.