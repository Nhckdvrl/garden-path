"""E020 analysis, as frozen in README.md.
A_none = (GP - NB) - (CUE|none - NC|none)                       garden-path residue on the same run
E_cell = (CUE|cell - CUE|none) - (NC|cell - NC|none), cell in NP / MC / both   implant effect
ratio  = E_NP / A_none (on L)
Two-way bootstrap over prime and target families (1,000 draws, seed 0). Writes results/gp/E020_summary.csv.
"""
import glob
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "research/tools"))
from prime_analysis import bootstrap  # noqa: E402

C = {"A_none": {"GP": 1, "NB": -1, "CUE|none": -1, "NC|none": 1}}
for c in ("NP", "MC", "both"):
    C[f"E_{c}"] = {f"CUE|{c}": 1, "CUE|none": -1, f"NC|{c}": -1, "NC|none": 1}
R = {"ratio_NP": ("E_NP", "A_none")}

rows = []
for f in sorted(glob.glob(str(ROOT / "results/gp/E013/*__implant.scores.csv.gz"))):
    t = Path(f).name.split("__implant")[0]
    df = pd.read_csv(f)
    df["S"] = -df.lpD
    for v in ("L", "S"):
        r = bootstrap(df, C, R if v == "L" else {}, B=1000, value=v)
        rows += [{"model": t, "measure": v, **x} for x in r.to_dict("records")]
    print(t, "done", flush=True)
out = pd.DataFrame(rows)
out.to_csv(ROOT / "results/gp/E020_summary.csv", index=False)
for v in ("L", "S"):
    d = out[out.measure == v].pivot_table(index="model", columns="stat", values=["est", "lo", "hi"])
    print(f"== {v}")
    cols = ["A_none", "E_NP", "E_MC", "E_both"] + (["ratio_NP"] if v == "L" else [])
    for m in d.index:
        print(f"  {m:22s} " + "  ".join(f"{c}={d['est'][c][m]:+.2f}[{d['lo'][c][m]:+.2f},{d['hi'][c][m]:+.2f}]" for c in cols))
k = out[(out.measure == "L") & (out.stat == "E_NP")]
r = out[(out.measure == "L") & (out.stat == "ratio_NP")]
s = out[(out.measure == "S") & (out.stat == "E_NP")]
print(f"\nSufficiency: E_L>0 with CI>0 in {(k.lo > 0).sum()}/{len(k)}; ratio>=0.5 in {(r.est >= 0.5).sum()}/{len(r)}; "
      f"E_S>0 in {(s.est > 0).sum()}/{len(s)} (CI>0 {(s.lo > 0).sum()})")
