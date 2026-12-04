source('R/regions.R')
V = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
runs = c(loc100 = '50649fb/.rundirs/full-run-dalton', mod8 = 'd0ed354/.rundirs/gate-final-full')
ne = function(d) region_of(d$x, d$y) == 'Northeast (hemlock box)'
for (r in names(runs)) {
  p = readRDS(file.path(V, runs[[r]], 'output/prediction/paleo_interp_predict_gam_bluesky.RDS'))
  p = p[ne(p) & p$year %in% c(6000, 4500), ]
  if (r == 'loc100') { c6 = colMeans(p[p$year == 6000 & p$month == 'jan', c('ET','OL','ST')]); c45 = colMeans(p[p$year == 4500 & p$month == 'jan', c('ET','OL','ST')])
    cat('NE cover 6 ka:', round(c6, 3), ' 4.5 ka:', round(c45, 3), ' change:', round(c45 - c6, 3), ' cells:', sum(p$year == 6000 & p$month == 'jan'), '\n') }
  a = tapply(p$alb_mean, list(p$month, p$year), mean)
  cat(r, 'NE mean albedo change 6 -> 4.5 ka (positive = brighter):\n'); print(round(a[, '4500'] - a[, '6000'], 4))
}
cat('\nloc100_linear cover coefficients (logit scale; OL is the reference):\n')
for (m in c('jan','feb','mar','apr','may','jun','jul','aug','sep','oct','nov','dec')) {
  f = readRDS(file.path(V, runs[['loc100']], sprintf('output/calibration/calibration_mod_interp_selected_%s_bluesky.RDS', m)))
  b = coef(f)[c('ET','ST')]; se = sqrt(diag(vcov(f)))[c('ET','ST')]
  cat(m, ' ET', round(b[1], 3), '(', round(se[1], 3), ')  ST', round(b[2], 3), '(', round(se[2], 3), ')  ST-ET', round(b[2]-b[1], 3), ' n', nrow(f$model), '\n')
}
cal = readRDS(file.path(V, runs[['loc100']], 'data/calibration_modern_lct_interp_bluesky.RDS'))
cal = cal[ne(cal), ]
cat('\nModern NE cells, observed albedo by dominant forest type (ET>ST vs ST>ET, forest > 50%):\n')
for (m in c('jan','feb','mar','jun','jul','dec')) {
  d = cal[!is.na(cal[[m]]) & cal$ET + cal$ST > 0.5, ]
  cat(m, ' evergreen-dominated', round(mean(d[[m]][d$ET > d$ST]), 3), '(n', sum(d$ET > d$ST), ')  summergreen-dominated', round(mean(d[[m]][d$ST > d$ET]), 3), '(n', sum(d$ST > d$ET), ')  mean lat', round(mean(d$y[d$ET > d$ST]),1), '/', round(mean(d$y[d$ST > d$ET]),1), '\n')
}
