What this is: Astra's independent code review of the varying-coefficient candidate (6effb04..6bc48d1), 10 December 2026. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

One low-priority verification gap; no production-code defect found in `6effb04..6bc48d1`.

- **Low — Missing agreed far-cell selection check.** [docs/cc/verification/2026-12-04_varying-candidate.R:43](/home/expert/Documents/contracting/Andria/paleo-RF-wt/varcoef/docs/cc/verification/2026-12-04_varying-candidate.R:43) checks the reported coefficient count, but omits the approved comparable **157-versus-198** selection case. Its `all(...)` assertion also passes if candidate rows are absent. Consequently, this check does not fully prove candidate participation and selection by complexity. The production call correctly supplies `CV_COEFFICIENTS`. Add a presence assertion and a deterministic comparable-choice fixture selecting `loc100_varying` over `loc100_tp50`. **Fix adds a few test lines; no production change.**

The remaining checks support the implementation:

- **Deletions:** no existing formula, recovery threshold, or required safeguard was lost.
- **Arithmetic:** \(1+99+49+4+4=157\). The numeric by-smooths contain constant slopes, so separate ET/ST terms would duplicate them. [mgcv documentation](https://stat.ethz.ch/R-manual/R-patched/library/mgcv/html/s.html) confirms this treatment.
- **Planted truth:** \(\Delta\mathrm{logit}=A[0.5z(y)]\,\Delta ET/sd(ET)\). With the fixture’s values, changes are −0.5 and 0; the weighted response contrast is **−0.00520935043**. This matches Chris’s chosen slope.
- **Recovery statistics:** the 18-positive/two-negative fixture gives bias −0.2, RMSE \(\sqrt{0.4}\), and sign-proportion MCSE \(\sqrt{0.9×0.1/20}\). Each varying response is generated once before its three fits; the original twelve-check rule remains unchanged.
- **Reuse and indexing:** matching-hash predictions are retained; only missing model IDs are fitted; repetition exits before writing. Unchanged rows and model-wise scoring preserve the fifteen numerical scores; best-relative fields may change. All affected shorter logical indexes now subset metadata names.
- **Scope and specification:** implementation follows the lean design. Ordinary recovery for a varying winner remains explicitly deferred. The spec checks old predictions/scores, repeat hashes, named seeds and a baseline refit; its target commit contains all reviewed executable changes.

Four non-findings were discarded: hypothetical cache hardening, renewed formula stamping, a supposedly wrong verification SHA, and requiring scientific recovery success. These would add requirements without correcting this implementation.

Static review and hand calculations only; the full verification was not run in this read-only workspace. No files changed.