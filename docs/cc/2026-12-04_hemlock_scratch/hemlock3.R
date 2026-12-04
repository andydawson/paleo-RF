# Hemlock decline (NE box, steps ending 5500/5000/4500 BP), HadGEM vegetation forcing: all-days vs snowy vs snow-free
# loc100_linear runs. Each month uses the cell-steps present in every run that has that month (the snowy run
# has no July or August fits, so those months compare all-days with snow-free only). Scratch, unreviewed.
source('R/regions.R')
V = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
runs = c(all_days = '50649fb/.rundirs/full-run-dalton', snowy = '85057e2/.rundirs/loc100-snowy-full',
         snow_free = '85057e2/.rundirs/loc100-snowfree-full')
key = function(x) paste(x$x, x$y, x$month, x$year)
X = lapply(runs, function(r) {
  x = readRDS(file.path(V, r, 'output/forcing/RF_holocene_all_cases.RDS'))
  x = x[x$year %in% c(4500, 5000, 5500) & region_of(x$x, x$y) == 'Northeast (hemlock box)' & !is.na(x$rf_hadgem_veg_part), ]
  x$k = key(x); x })
months = c('jan','feb','mar','apr','may','jun','jul','aug','sep','oct','nov','dec')
common = lapply(setNames(months, months), function(m) {
  k = lapply(X, function(x) x$k[x$month == m]); Reduce(intersect, k[lengths(k) > 0]) })
tab = sapply(X, function(x) sapply(months, function(m) {
  d = x[x$k %in% common[[m]], ]; if (!nrow(d)) return(NA)
  a = as.numeric(d$area_km2); 3 * sum(d$rf_hadgem_veg_part * a) / sum(a) }))   # mean step x 3 steps, common cells
print(round(t(tab), 2))
cat('cells per month (step ending 5500):', sapply(common, function(k) sum(grepl(' 5500$', k))), '\n')
cat('\nST-ET logit coefficient (SE):\n')
for (r in names(runs)) { cat(sprintf('%-9s', r))
  for (m in months) { f = file.path(V, runs[[r]], sprintf('output/calibration/calibration_mod_interp_selected_%s_bluesky.RDS', m))
    if (!file.exists(f)) { cat('    --     '); next }
    g = readRDS(f); b = coef(g); v = vcov(g); d = b['ST'] - b['ET']
    cat(sprintf(' %+.2f(%.2f)', d, sqrt(v['ST','ST'] + v['ET','ET'] - 2 * v['ST','ET']))) }
  cat('\n') }
