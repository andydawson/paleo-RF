# Northeast vegetation forcing over the hemlock decline (steps ending 5500, 5000, 4500 BP), HadGEM kernel,
# area-weighted mean per month, summed over the three steps; from finished runs' script-8 tables only.
source('R/regions.R')
V = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
runs = c(model8_dalton = 'd0ed354/.rundirs/gate-final-full', loc100_dalton = '50649fb/.rundirs/full-run-dalton',
         loc100_nadi1 = '50649fb/.rundirs/full-run-nadi1')
out = NULL
for (r in names(runs)) {
  x = readRDS(file.path(V, runs[[r]], 'output/forcing/RF_holocene_all_cases.RDS'))
  if (r == names(runs)[1]) print(names(x)[1:9])
  x = x[x$year %in% c(4500, 5000, 5500) & region_of(x$x, x$y) == 'Northeast (hemlock box)', ]
  a = as.numeric(x$area_km2)
  m = sapply(split(seq_len(nrow(x)), x$month), function(i) {
    ok = i[!is.na(x$rf_hadgem_veg_part[i])]
    3 * sum(x$rf_hadgem_veg_part[ok] * a[ok]) / sum(a[ok]) })   # mean step x 3 steps = 6 -> 4.5 ka
  out = rbind(out, data.frame(run = r, t(round(m, 3)), annual = round(mean(m), 3)))
}
print(out, row.names = FALSE)
