# No-cover comparison (issue #36), nearby design: the score table, and the baselines checked against the finished
# scores.csv. Start after the three fit jobs have finished.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-score', cv$score(cv$nearby))
