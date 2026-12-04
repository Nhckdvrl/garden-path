"""E019b analysis, as frozen in README.md (section E019b).
At distance k in {0, 2, 8}: A_cell(k) = (GP|cell - NB|cell) - (CUE - NC), cell in none / NP / MC / both / all.
d_NP(k) = A_NP - A_none, d_MC(k) = A_MC - A_none, d_all(k) = A_all - A_none, on S (= -lpD) and L.
Persistence on S: ret_NP = d_NP(8)/d_NP(0), ret_MC = d_MC(8)/d_MC(0), difference ret_MC - ret_NP.
Two-way bootstrap over prime and target families (1,000 draws, seed 0). Writes results/gp/E019b_summary.csv.
"""
import glob
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
KS = [0, 2, 8]
CELLS = ["none", "NP", "MC", "both", "all"]


def build(df, v):
    P = sorted(df.prime_family.unique()); T = sorted(df.target_family.unique())
    piv = df.pivot_table(index=["prime_family", "target_family"], columns="cond", values=v)
    arr = {c: piv[c].unstack("target_family").reindex(index=P, columns=T).to_numpy() for c in piv.columns}
    return P, T, arr


def stats(arr, pi, ti):
    m = {c: np.nanmean(np.nanmean(a[np.ix_(pi, ti)], axis=1)) for c, a in arr.items()}
    out = {}
    for k in KS:
        A = {c: (m[f"GP|{c}@k{k}"] - m[f"NB|{c}@k{k}"]) - (m[f"CUE@k{k}"] - m[f"NC@k{k}"]) for c in CELLS}
        out[f"A_none_k{k}"] = A["none"]
        for c in ("NP", "MC", "both", "all"):
            out[f"d_{c}_k{k}"] = A[c] - A["none"]
    out["ret_NP"] = out["d_NP_k8"] / out["d_NP_k0"]
    out["ret_MC"] = out["d_MC_k8"] / out["d_MC_k0"]
    out["ret_all"] = out["d_all_k8"] / out["d_all_k0"]
    out["diff_MC_minus_NP"] = out["ret_MC"] - out["ret_NP"]
    return out


rows = []
for f in sorted(glob.glob(str(ROOT / "results/gp/E019/*__patch.scores.csv.gz"))):
    t = Path(f).name.split("__patch")[0]
    df = pd.read_csv(f); df["S"] = -df.lpD
    for v in ("S", "L"):
        P, T, arr = build(df, v)
        full = stats(arr, np.arange(len(P)), np.arange(len(T)))
        rng = np.random.default_rng(0)
        bs = pd.DataFrame([stats(arr, rng.integers(0, len(P), len(P)), rng.integers(0, len(T), len(T))) for _ in range(1000)])
        for k_, val in full.items():
            lo, hi = np.nanpercentile(bs[k_], [2.5, 97.5])
            rows.append({"model": t, "measure": v, "stat": k_, "est": val, "lo": lo, "hi": hi})
    print(t, "done", flush=True)
out = pd.DataFrame(rows)
out.to_csv(ROOT / "results/gp/E019b_summary.csv", index=False)
for (m, v), g in out.groupby(["model", "measure"]):
    g = g.set_index("stat")
    print(f"== {m} {v}")
    for c in ("NP", "MC", "all"):
        print("   d_" + c + ": " + "  ".join(f"k{k} {g.est[f'd_{c}_k{k}']:+.2f}[{g.lo[f'd_{c}_k{k}']:+.2f},{g.hi[f'd_{c}_k{k}']:+.2f}]" for k in KS))
    if v == "S":
        for s in ("ret_NP", "ret_MC", "ret_all", "diff_MC_minus_NP"):
            print(f"   {s}: {g.est[s]:+.2f} [{g.lo[s]:+.2f},{g.hi[s]:+.2f}]")
