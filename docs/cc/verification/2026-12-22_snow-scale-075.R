# Today's snow times 0.75 (issue #32): scripts 6 to 10 on the mix, checked as a blend of the snow-free and
# fully snowy runs. Spec and check text are shared with the other level: 2026-12-22_snow-scale-shared.R.
# Run from the repository root, like every spec.
source('docs/cc/verification/2026-12-22_snow-scale-shared.R', local = TRUE)$value(0.75, 'snow-scale-075')
