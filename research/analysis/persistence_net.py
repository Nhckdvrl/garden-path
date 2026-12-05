"""Post-hoc (2026-12-05, after the GPT review): how the net residue changes with distance.

E019 (9 models): net verb x comma interaction on S and L at k = 0, 1, 2, 4, 8 (filler sets averaged within a pair),
and the change from k = 0 to k = 8.
E019b (2 models): the same for the unpatched cell, plus the absolute change of the NP and MC contributions
(d(8) - d(0)) on S.
Two-way bootstrap over prime and target families (1,000 draws, seed 0). Writes results/gp/E019_net.csv.
"""
import glob
import sys
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "research/experiments/E019_persistence"))
KS = [0, 1, 2, 4, 8]


def arrays(df):
    df = df.copy()
    df[["c", "rest"]] = df.cond.str.split("@", expand=True)
    df["k"] = df.rest.str.extract(r"k(\d+)").astype(int)
    g = df.groupby(["c", "k", "prime_family", "target_family"])[["L", "S"]].mean()
    P = sorted(df.prime_family.unique()); T = sorted(df.target_family.unique())
    out = {}
    for (c, k), x in g.groupby(level=[0, 1]):
        x = x.droplevel([0, 1])
        for v in ("L", "S"):
            out[(c, k, v)] = x[v].unstack().reindex(index=P, columns=T).to_numpy()
    return P, T, out


def net(A, pi, ti, ks, cells=("GP", "NB", "CUE", "NC")):
    gp, nb, cue, nc = cells
    r = {}
    for v in ("L", "S"):
        for k in ks:
            a = A[(gp, k, v)] - A[(nb, k, v)] - A[(cue, k, v)] + A[(nc, k, v)]
            r[f"{v}_k{k}"] = np.nanmean(a[np.ix_(pi, ti)])
        r[f"{v}_change"] = r[f"{v}_k8"] - r[f"{v}_k0"]
    return r


def boot(A, P, T, f):
    full = f(A, np.arange(len(P)), np.arange(len(T)))
    rng = np.random.default_rng(0)
    bs = pd.DataFrame([f(A, rng.integers(0, len(P), len(P)), rng.integers(0, len(T), len(T))) for _ in range(1000)])
    return [{"stat": k, "est": v, "lo": np.nanpercentile(bs[k], 2.5), "hi": np.nanpercentile(bs[k], 97.5)} for k, v in full.items()]


rows = []
for f in sorted(glob.glob(str(ROOT / "results/gp/E019/*.scores.csv.gz"))):
    t = Path(f).name[: -len(".scores.csv.gz")]
    df = pd.read_csv(f); df["S"] = -df.lpD
    if "__patch" in t:
        t = t.replace("__patch", "")
        df = df.copy()
        # cond = "<rec>|<cell>@k<k>" or "<CUE|NC>@k<k>"; map to pseudo-cells per patch cell
        P, T, A = arrays(df)

        def patched(A, pi, ti):
            r = {}
            for v in ("L", "S"):
                for k in (0, 2, 8):
                    m = {c: np.nanmean(A[(c, k, v)][np.ix_(pi, ti)]) for c in
                         ["GP|none", "NB|none", "GP|NP", "NB|NP", "GP|MC", "NB|MC", "GP|both", "NB|both", "CUE", "NC"]}
                    base = m["CUE"] - m["NC"]
                    An = m["GP|none"] - m["NB|none"] - base
                    r[f"{v}_k{k}"] = An
                    r[f"{v}_dNP_k{k}"] = m["GP|NP"] - m["NB|NP"] - base - An
                    r[f"{v}_dMC_k{k}"] = m["GP|MC"] - m["NB|MC"] - base - An
                    r[f"{v}_dboth_k{k}"] = m["GP|both"] - m["NB|both"] - base - An
                    r[f"{v}_I_k{k}"] = r[f"{v}_dboth_k{k}"] - r[f"{v}_dNP_k{k}"] - r[f"{v}_dMC_k{k}"]
                    r[f"{v}_A11_k{k}"] = An + r[f"{v}_dboth_k{k}"]
                r[f"{v}_change"] = r[f"{v}_k8"] - r[f"{v}_k0"]
                r[f"{v}_dNP_change"] = r[f"{v}_dNP_k8"] - r[f"{v}_dNP_k0"]
                r[f"{v}_dMC_change"] = r[f"{v}_dMC_k8"] - r[f"{v}_dMC_k0"]
                r[f"{v}_sum_change"] = r[f"{v}_dNP_change"] + r[f"{v}_dMC_change"]
                r[f"{v}_I_change"] = r[f"{v}_I_k8"] - r[f"{v}_I_k0"]
                r[f"{v}_A11_change"] = r[f"{v}_A11_k8"] - r[f"{v}_A11_k0"]
            return r
        rows += [{"exp": "E019b", "model": t, **x} for x in boot(A, P, T, patched)]
    else:
        P, T, A = arrays(df)
        rows += [{"exp": "E019", "model": t, **x} for x in boot(A, P, T, lambda A, pi, ti: net(A, pi, ti, KS))]
    print(t, "done", flush=True)
out = pd.DataFrame(rows)
out.to_csv(ROOT / "results/gp/E019_net.csv", index=False)
for (e, m), g in out.groupby(["exp", "model"]):
    g = g.set_index("stat")
    keys = [k for k in g.index if k.startswith("S_") or k.startswith("L_change")]
    print(e, m, "  ".join(f"{k} {g.est[k]:+.2f}[{g.lo[k]:+.2f},{g.hi[k]:+.2f}]" for k in keys))
