"""E013 as a 2 x 2 intervention: noun-phrase states (original / replaced) x main-clause states (original / replaced).

For each model and measure (L, S = -lpD) the residue in a cell is A_cell = (GP|cell - NB|cell) - (CUE - NC).
Effects of the interventions, in nats, relative to the unpatched prime:
  d_NP   = A_NP - A_none          (replace the noun-phrase states only)
  d_MC   = A_MC - A_none          (replace the main-clause states only)
  d_both = A_both - A_none        (replace both)
  I      = A_both - A_NP - A_MC + A_none   (interaction; 0 if the two effects add)
Intervals: two-way bootstrap over prime and target families (1,000 draws), as in the other patching analyses.
Writes paper/tables/patching_2x2.csv.
"""
import glob
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "research/tools"))
from prime_analysis import bootstrap  # noqa: E402


def cell(c, w=1):
    return {f"GP|{c}": w, f"NB|{c}": -w}


def combine(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = out.get(k, 0) + v
    return {k: v for k, v in out.items() if v != 0}


C = {
    "A_none": combine(cell("none"), {"CUE": -1, "NC": 1}),
    "d_NP": combine(cell("NP"), cell("none", -1)),
    "d_MC": combine(cell("MC"), cell("none", -1)),
    "d_both": combine(cell("both"), cell("none", -1)),
    "I": combine(cell("both"), cell("NP", -1), cell("MC", -1), cell("none")),
}

rows = []
for f in sorted(glob.glob(str(ROOT / "results/gp/E013/*.scores.csv.gz"))):
    t = Path(f).name[: -len(".scores.csv.gz")]
    if "__" in t:  # variants (bf16, NB donor, depth) are analysed elsewhere
        continue
    df = pd.read_csv(f)
    df["S"] = -df.lpD
    for v in ("L", "S"):
        r = bootstrap(df, C, B=1000, value=v)
        rows += [{"model": t, "measure": v, **x} for x in r.to_dict("records")]
    print(t, "done", flush=True)
out = pd.DataFrame(rows)
out.to_csv(ROOT / "paper/tables/patching_2x2.csv", index=False)
for v in ("L", "S"):
    d = out[out.measure == v].pivot_table(index="model", columns="stat", values=["est", "lo", "hi"])
    print(f"== {v}")
    for st in ("d_NP", "d_MC", "d_both", "I"):
        e, lo, hi = d["est"][st], d["lo"][st], d["hi"][st]
        print(f"{st:7s} median {e.median():+.2f} range [{e.min():+.2f}, {e.max():+.2f}]  >0 {int((e > 0).sum())}  "
              f"CI>0 {int((lo > 0).sum())}  CI<0 {int((hi < 0).sum())}  of {len(e)}")
