"""E019 analysis, as frozen in README.md.
For each model and distance k in {0, 1, 2, 4, 8} (filler sets averaged within a prime-target pair):
  R(k) = verb x comma interaction on L:  mean over prime and target families of (GP - NB) - (CUE - NC)
  D(k) = slope of the family-level interaction on S (= -lpD) on the prime's standardized garden-path strength
         (err = CUE_dis - GP_dis from the model's E002 probes), least squares across prime families
Retained fractions R(8)/R(0), D(8)/D(0) and their difference, two-way bootstrap over prime and target families
(1,000 draws, seed 0). Filler-set check: R(8)/R(0) and D(8)/D(0) per filler set (point estimates).
Writes results/gp/E019_summary.csv.
"""
import glob
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
KS = [0, 1, 2, 4, 8]


def arrays(df, sets):
    """cell arrays [prime, target] per (cond, k) for the given filler sets (k = 0 has no set)."""
    df = df.copy()
    df[["c", "rest"]] = df.cond.str.split("@", expand=True)
    df["k"] = df.rest.str.extract(r"k(\d+)").astype(int)
    df["s"] = df.rest.str.extract(r"s(\d+)").fillna(0).astype(int)
    df = df[(df.k == 0) | df.s.isin(sets)]
    g = df.groupby(["c", "k", "prime_family", "target_family"])[["L", "S"]].mean()
    P = sorted(df.prime_family.unique()); T = sorted(df.target_family.unique())
    out = {}
    for (c, k), x in g.groupby(level=[0, 1]):
        x = x.droplevel([0, 1])
        for v in ("L", "S"):
            out[(c, k, v)] = x[v].unstack().reindex(index=P, columns=T).to_numpy()
    return P, T, out


def stats(A, pi, ti, z):
    res = {}
    for k in KS:
        fam = {}
        for v in ("L", "S"):
            a = A[("GP", k, v)] - A[("NB", k, v)] - A[("CUE", k, v)] + A[("NC", k, v)]
            fam[v] = np.nanmean(a[np.ix_(pi, ti)], axis=1)            # per resampled prime family
        res[f"R{k}"] = np.nanmean(fam["L"])
        zz = z[pi]; ok = ~np.isnan(fam["S"]) & ~np.isnan(zz)
        res[f"D{k}"] = np.polyfit(zz[ok], fam["S"][ok], 1)[0]
    res["R_ret"] = res["R8"] / res["R0"]; res["D_ret"] = res["D8"] / res["D0"]
    res["diff"] = res["R_ret"] - res["D_ret"]
    return res


rows, sets_rows = [], []
for f in sorted(glob.glob(str(ROOT / "results/gp/E019/*.scores.csv.gz"))):
    t = Path(f).name[: -len(".scores.csv.gz")]
    if "__" in t:                                                   # E019b patching outputs (run_patch.py)
        continue
    df = pd.read_csv(f); df["S"] = -df.lpD
    p = pd.read_csv(ROOT / f"results/gp/E002/{t}.probes.csv").pivot_table(index="family", columns="probe", values="lp")
    P, T, A = arrays(df, [1, 2, 3])
    err = (p.CUE_dis - p.GP_dis).reindex(P).to_numpy()
    z = (err - np.nanmean(err)) / np.nanstd(err)
    full = stats(A, np.arange(len(P)), np.arange(len(T)), z)
    rng = np.random.default_rng(0)
    bs = pd.DataFrame([stats(A, rng.integers(0, len(P), len(P)), rng.integers(0, len(T), len(T)), z) for _ in range(1000)])
    for k_, v in full.items():
        lo, hi = np.nanpercentile(bs[k_], [2.5, 97.5])
        rows.append({"model": t, "stat": k_, "est": v, "lo": lo, "hi": hi})
    for s in (1, 2, 3):
        _, _, As = arrays(df, [s])
        st = stats(As, np.arange(len(P)), np.arange(len(T)), z)
        sets_rows.append({"model": t, "set": s, "R_ret": st["R_ret"], "D_ret": st["D_ret"]})
    print(t, "done", flush=True)
out = pd.DataFrame(rows)
out.to_csv(ROOT / "results/gp/E019_summary.csv", index=False)
pd.DataFrame(sets_rows).to_csv(ROOT / "results/gp/E019_sets.csv", index=False)
w = out.pivot_table(index="model", columns="stat", values="est")
print(w[[f"R{k}" for k in KS] + [f"D{k}" for k in KS]].round(3).to_string())
c = out.set_index(["model", "stat"])
for m in w.index:
    r, d, df_ = c.loc[(m, "R_ret")], c.loc[(m, "D_ret")], c.loc[(m, "diff")]
    print(f"{m:22s} R(8)/R(0) {r.est:.2f} [{r.lo:.2f},{r.hi:.2f}]  D(8)/D(0) {d.est:.2f} [{d.lo:.2f},{d.hi:.2f}]  "
          f"diff {df_.est:+.2f} [{df_.lo:+.2f},{df_.hi:+.2f}]")
print(pd.DataFrame(sets_rows).round(2).to_string(index=False))
