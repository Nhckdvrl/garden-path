"""E023 analysis, as frozen in README.md. Writes results/gp/E023_summary.csv."""
import glob
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
KS = [0, 2, 8]


def arrays(df):
    df = df.copy()
    df[["c", "rest"]] = df.cond.str.split("@", expand=True)
    df["k"] = df.rest.str.extract(r"k(\d+)")[0].astype(int)
    g = df.groupby(["c", "k", "prime_family", "target_family"])[["L", "S"]].mean()
    P = sorted(df.prime_family.unique()); T = sorted(df.target_family.unique())
    out = {}
    for (c, k), x in g.groupby(level=[0, 1]):
        x = x.droplevel([0, 1])
        for v in ("L", "S"):
            out[(c, k, v)] = x[v].unstack().reindex(index=P, columns=T).to_numpy()
    return P, T, out


def stats(A, pi, ti):
    r = {}
    for v in ("L", "S"):
        for k in KS:
            a = A[("GP", k, v)] - A[("NB", k, v)] - A[("CUE", k, v)] + A[("NC", k, v)]
            r[f"{v}_k{k}"] = np.nanmean(a[np.ix_(pi, ti)])
        r[f"{v}_change"] = r[f"{v}_k8"] - r[f"{v}_k0"]
    return r


rows = []
for f in sorted(glob.glob(str(ROOT / "results/gp/E023/*.scores.csv.gz"))):
    t = Path(f).name[: -len(".scores.csv.gz")]
    df = pd.read_csv(f); df["S"] = -df.lpD
    P, T, A = arrays(df)
    full = stats(A, np.arange(len(P)), np.arange(len(T)))
    rng = np.random.default_rng(0)
    bs = pd.DataFrame([stats(A, rng.integers(0, len(P), len(P)), rng.integers(0, len(T), len(T))) for _ in range(1000)])
    for k, v in full.items():
        lo, hi = np.nanpercentile(bs[k], [2.5, 97.5])
        rows.append({"model": t, "stat": k, "est": v, "lo": lo, "hi": hi, "n_prime": len(P), "n_target": len(T)})
    print(t, "done", flush=True)
out = pd.DataFrame(rows)
out.to_csv(ROOT / "results/gp/E023_summary.csv", index=False)
w = out.set_index(["model", "stat"])
for m in out.model.unique():
    print(f"{m:22s} " + "  ".join(f"{s} {w.loc[(m, s)].est:+.2f}[{w.loc[(m, s)].lo:+.2f},{w.loc[(m, s)].hi:+.2f}]"
                                   for s in ["S_k0", "S_k8", "S_change", "L_k8"]))
for s, cond in [("S_change", "lo"), ("S_k8", "lo"), ("L_k8", "lo")]:
    x = out[out.stat == s]
    print(s, "interval above 0 in", int((x.lo > 0).sum()), "of", len(x))
