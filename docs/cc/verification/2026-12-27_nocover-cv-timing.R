# No-cover comparison (issue #36), timing job: one month of one nearby holdout (d1, January) and of one buffered
# split (d1_g2, January; d1_g1 has no feasible January). Each fit prints its minutes; report them to Chris before
# the full fits. The full fit jobs keep these two split-months and do not refit them.
cv = source('docs/cc/verification/2026-12-27_nocover-cv-shared.R', local = TRUE)$value
cv$spec('nocover-cv-timing', list(cv$fit(cv$nearby, 'd1', 'jan'), cv$fit(cv$buffered, 'd1_g2', 'jan')))
