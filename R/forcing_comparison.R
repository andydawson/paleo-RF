# The difference in study-area mean forcing between two finished runs, period by period and part
# by part, for the sensitivity figure (tools/plotting/plot_forcing_sensitivity.R, issue #33).
#
# Sign: alternative minus reference, so a positive difference means the alternative warms more
# (or cools less) than its reference.
#
# reference, alternative: data frames with the columns period, part, domain_mean and area_m2,
# one row per period and part. Rows are matched by period and part, never by position. A
# difference is meaningful only if both runs cover the same periods and parts over the same
# study area, so anything else stops with the rows or areas that disagree.
forcing_difference = function(reference, alternative) {
  key = function(rows) paste(rows$period, rows$part, sep = ', ')
  unmatched = c(setdiff(key(reference), key(alternative)), setdiff(key(alternative), key(reference)))
  if (length(unmatched))
    stop('forcing_difference: in only one of the two runs: ', paste(unmatched, collapse = '; '), call. = FALSE)
  alternative = alternative[match(key(reference), key(alternative)), ]
  if (any(abs(alternative$area_m2 - reference$area_m2) > 1e-9 * reference$area_m2))
    stop('forcing_difference: the two runs have different study areas', call. = FALSE)
  data.frame(period = reference$period, part = reference$part,
             difference = alternative$domain_mean - reference$domain_mean)
}
