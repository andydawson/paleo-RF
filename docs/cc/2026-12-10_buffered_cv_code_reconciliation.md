What this is: one reconciliation round on the two code reviews of the buffered cross-validation, 10-11 December 2026, and Chris's decisions. Part 1 Astra (OpenAI Codex, gpt-6-astra); part 2 Fable (Claude, science-reviewer role); both read-only.

## Astra
Retain the [approved range design](/home/expert/Documents/contracting/Andria/paleo-RF-wt/buffered-cv/docs/cc/2026-12-10_cv_ranges_reconciliation_codex_gpt6astra.md): signed errors detrended by longitude/latitude, separately per model/month/direction; 100-km bins; nonnegative spherical fits weighted \(N/\bar h^2\), searching 10–2,000 km. Keep peaked fits. No-location median **590 km**, upper quartile **837.5 km**; January d1/October d2 remain unresolved. Chris chooses after preparation.

Primary passages support separation ([Roberts](https://doi.org/10.1111/ecog.02881)), detrending ([Telford–Birks](https://doi.org/10.1016/j.quascirev.2008.12.020)), CV-error variograms ([Ploton](https://doi.org/10.1038/s41467-020-18321-y)) and range assessment ([Valavi](https://doi.org/10.1111/2041-210X.13107)); this exact recipe remains project judgement.

T/C/S/V identify files below; lines refer to `9775754`.

- **D1—AGREE:** T:90–99 becomes six readable lines: save four, not six.
- **D2—AGREE:** C:457–459/T:124 are unnecessary for the approved preparations; all 36 direction-months remain feasible.
- **D3—AGREE:** T:26–27 duplicates `R/paths.R:118`; all seven source directories exist.
- **D4—DISAGREE** deleting T:32,36: negative distance silently becomes zero-buffer; the cut check enforces 80% tails. **AGREE** deleting :110; the following `if` already stops.
- **D5—AGREE:** T:41–42,146–148: character-input `vapply` supplies names; simplify argument checks.
- **D6—AGREE:** V:13–15,73 redundantly tests unchanged registry code.
- **D7—AGREE:** delete C:156–157; `tests/test_cross_validation.R:22` already covers empty rows, with warning suppression.
- **F1—UNRESOLVED, Chris:** T:31 prevents **real destructive overwrite** at :82, orphaning saved fits. Hash checks prevent silent mis-scoring. Explicit approval is required either way.
- **F2—AGREE:** S:222 needs strict increase and identical groups. Hand calculation: **0.051962→0.095263**; copying geometry passes today.
- **F3—AGREE:** snapshot recursively listed source-file MD5s before S:198 and compare after :235.
- **F4—AGREE:** T:67 uses `max(CV_COEFFICIENTS)`; clarify C:8–11,165. **DISAGREE** requiring shadow-name changes: one nit dropped because no defect.
- **Own finding—AGREE:** test T:67–73 through preparation: blocks 1–6 plus 4–9 give **nine**, not twelve; a tenth from 747 rows remains excluded, becoming usable at 748.
- **Convergence—UNRESOLVED, Chris:** retain protocol 2’s rule pending an explicit decision.

Final fix budget; test additions estimated, directory-guard decision excluded:

| ID | File | + / − |
|---|---|---:|
| T | `tools/cross_validate_buffered.R` | 13 / 23 |
| C | `R/cross_validation.R` | 5 / 8 |
| S | `tests/test_cross_validation_stages.R` | 16–24 / 2 |
| V | `docs/cc/verification/2026-12-10_buffered-cv-prepare.R` | 1 / 5 |

Read-only: no changes/push. R execution blocked; formal reference-checker audit uncompleted.
## Fable
Astra's finding (pooled ten-block rule untested): agree on the gap; remedy a recount of distinct blocks of selected rows over usable splits on the real prepared rows in the verification (+6), not a constructed fixture; the smallest real counts are 11 (838 km) and 17 (590 km). Deletions 1, 2, 4, 5, 6 hold; 3 (input paths) and 7 (empty-row handling) withdrawn. Fix list net about -8 lines.

## Main session and Chris's decisions (11 December 2026)
- Applied where both agreed: deletions 1, 2, 5, 6, line 110 of 4; findings 2, 3 and the agreed parts of 4. Kept where they disagreed: input paths (3) and empty-row handling (7).
- Chris kept all three refusals Sol added (output folder not the finished run; buffer distance finite and non-negative; 80% tails).
- Chris chose the recount on real rows for the ten-block rule.
- Chris kept protocol 2's convergence rule (one failed fit makes a candidate ineligible), to be revisited if failures occur in the buffered fits.
Fixes applied by Sol (OpenAI Codex, gpt-6.2-sol).
