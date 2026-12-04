"""Cell means of L and S (= -lpD) for the four primes of the 2 x 2 design (GP, CUE, NB, NC) and the real-object
prime TB, per model, on the discovery set (E002): mean over target families within a prime family, then over prime
families. Writes paper/tables/cell_means.csv (used by the interaction plot in figures.R)."""
import glob
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
rows = []
for f in sorted(glob.glob(str(ROOT / "results/gp/E002/*.scores.csv.gz"))):
    t = Path(f).name[: -len(".scores.csv.gz")]
    d = pd.read_csv(f, usecols=["prime_family", "cond", "L", "lpD"])
    d = d[d.cond.isin(["GP", "CUE", "NB", "NC", "TB"])]
    d["S"] = -d.lpD
    m = d.groupby(["cond", "prime_family"])[["L", "S"]].mean().groupby("cond").mean()
    for c, r in m.iterrows():
        rows.append({"model": t, "cond": c, "L": r.L, "S": r.S})
pd.DataFrame(rows).to_csv(ROOT / "paper/tables/cell_means.csv", index=False)
print(pd.DataFrame(rows).pivot_table(index="model", columns="cond", values="L").round(2).head())
