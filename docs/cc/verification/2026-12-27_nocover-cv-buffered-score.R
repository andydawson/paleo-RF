# No-cover comparison (issue #36), buffered design at 590 km: the score table, and the baselines checked against
# the finished buffered scores.csv. Start after the three fit jobs have finished.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-buffered-score', cv$score(cv$buffered))
