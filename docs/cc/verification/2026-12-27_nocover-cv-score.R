# No-cover comparison (issue #36), both scores, after the fit job: each design's baselines equal its finished
# scores.csv; nearby loc12_linear minus loc100_linear (finished scores.csv) checks the resample; then the test.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-score', c(cv$score(cv$nearby), cv$score(cv$buffered), list(c('-e', sprintf("
s = read.csv(file.path('%s', 'output', 'cross_validation_v2', 'cover_value', 'cover_value_scores.csv'))
r = s[s$model == 'loc12_linear', ]
stopifnot(abs(r$difference_vs_loc100_linear - 0.00284803345773929) < 1e-12, abs(r$se_difference_vs_loc100_linear - 0.000591146521864609) < 1e-12)", cv$nearby)),
  'tests/test_cross_validation_stages.R')))
