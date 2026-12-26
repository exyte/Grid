# Selective occupancy, PR #56

Unconditional Set was rejected after the [original study](a09-paired.md)
and [small-grid follow-up](a09-sweep.md). Even when absolute cost was low,
100 unit dense was slower in all six original standard pairs and three of
four expanded pairs. At 250 and 500 all 24 dense comparisons in the expanded
study favored Set. Use 250 input items as a conservative lower bound for dense
only. This is not an estimate of the exact crossover. Choose once before the
three placement phases. Sparse tasks and smaller dense tasks retain the array.

Before the selective sweep, keep the [existing rule](a09-paired.md#decision-rule-declared-before-the-follow-up)
for small inputs and apply it to all other array cases as well. Flag each
median increase above 100 µs or above both 50 µs and 20%. Report all partial
breaches. A breach in both orders on both hosts for one case blocks acceptance.
Check whether dense scaling persists separately. No timing assertions in CI.

Two hosts only, adjacent AB and BA pairs on each, with the second host starting
in BA. Keep one warmup and five measurements, using unit spans and an unseen
mixed seed of 941 at 25, 50, 100, 249, 250, 251, 300 and 500 items. Compare
against the original array. The two 20-minute job limits and four fresh builds
per host leave uncertain headroom for a third variant. Keep the older
unconditional Set data separate.
