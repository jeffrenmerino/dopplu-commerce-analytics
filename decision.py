"""Reconcile the simulated sales snapshot and first-visit experiment."""
import csv
from math import erfc, hypot, sqrt
from pathlib import Path
from statistics import NormalDist

DATA = Path(__file__).parent / "datos"
def rows(filename):
    with (DATA / filename).open() as source:
        return list(csv.DictReader(source))

def wilson(rate, n):
    z = NormalDist().inv_cdf(0.975)
    adjustment = z*z/n
    center = rate + adjustment/2
    radius = z * sqrt((rate*(1-rate) + adjustment/4)/n)
    return tuple((center + sign*radius)/(1+adjustment) for sign in (-1, 1))

orders = rows("Dopplu_Simulated_Orders.csv")
units = sum(int(row["quantity"]) for row in orders)
revenue = sum(int(row["quantity"])*int(row["unit_price"]) for row in orders)
assert (len(orders), units, revenue) == (60, 66, 7194)
print(f"{len(orders)} orders | {units} units | revenue ${revenue:,} | AOV ${revenue/len(orders):.2f}")
visits = rows("visits.csv")
counts = []
for variant in ("A", "B"):
    group = [row for row in visits if row["variant"] == variant]
    counts.append((sum(bool(row["pay_min"]) for row in group), len(group)))
assert counts == [(24, 500), (26, 500)]
(a, na), (b, nb) = counts
pa, pb = a/na, b/nb
delta = pb-pa
pooled = (a+b)/(na+nb)
pvalue = erfc(abs(delta)/sqrt(2*pooled*(1-pooled)*(1/na+1/nb)))
al, au = wilson(pa, na)
bl, bu = wilson(pb, nb)
low = delta-hypot(pb-bl, au-pa)
high = delta+hypot(bu-pb, pa-al)
print(f"B minus A: {delta*100:+.2f} pp | 95% CI [{low*100:+.2f}, {high*100:+.2f}] pp | p={pvalue:.4f}")
