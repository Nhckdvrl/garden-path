"""Full distribution of sampled continuations by prime condition (E012, 12 models, frozen coding v1).

Categories: transitive; new clause after a comma; new clause without a comma (the continuation is itself a
comma-less garden-path sentence); other intransitive; ambiguous (relative clause or coordination after the NP).
For each category the verb x comma interaction in percentage points, (GP - NB) - (CUE - NC), with a two-way
bootstrap over prime and target families (1,000 draws, seed 0).
Writes paper/tables/gen_distribution.csv (shares) and paper/tables/gen_distribution_interaction.csv.
"""
import glob
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
CATS = ["transitive", "new clause, comma", "new clause, no comma", "other intransitive", "ambiguous"]


def categorise(c):
    cat = np.full(len(c), "other intransitive", dtype=object)
    cat[c.cls_v1.values == "TRANS"] = "transitive"
    cat[c.cls_v1.values == "AMBIG"] = "ambiguous"
    intr = c.cls_v1.values == "INTR"
    cat[intr & (c.comma.astype(str).values == "1")] = "new clause, comma"
    cat[intr & c.gp_v1.astype(str).isin(["1", "True", "1.0"]).values] = "new clause, no comma"
    return cat


share_rows, inter_rows = [], []
rng = np.random.default_rng(0)
for f in sorted(glob.glob(str(ROOT / "results/gp/E012/*.coded.csv.gz"))):
    m = Path(f).name.split(".coded")[0]
    c = pd.read_csv(f, sep="\t", quoting=3, keep_default_na=False,
                    usecols=["prime_family", "cond", "target_family", "comma", "cls_v1", "gp_v1"])
    c = c[c.cond.isin(["GP", "CUE", "NB", "NC", "TB"])].copy()
    c["cat"] = categorise(c)
    for cond, g in c.groupby("cond"):
        p = g.cat.value_counts(normalize=True)
        share_rows += [{"model": m, "cond": cond, "category": k, "share": p.get(k, 0.0)} for k in CATS]
    # family-level cell shares: prime family x target family x cond
    x = pd.crosstab([c.prime_family, c.target_family, c.cond], c.cat, normalize="index").reindex(columns=CATS, fill_value=0)
    P = sorted(c.prime_family.unique()); T = sorted(c.target_family.unique())
    arr = {cond: x.xs(cond, level="cond").reindex(pd.MultiIndex.from_product([P, T])).to_numpy().reshape(len(P), len(T), len(CATS))
           for cond in ["GP", "NB", "CUE", "NC"]}

    def contrast(pi, ti):
        m_ = {k: np.nanmean(np.nanmean(v[np.ix_(pi, ti)], axis=1), axis=0) for k, v in arr.items()}
        return 100 * ((m_["GP"] - m_["NB"]) - (m_["CUE"] - m_["NC"]))
    est = contrast(np.arange(len(P)), np.arange(len(T)))
    bs = np.array([contrast(rng.integers(0, len(P), len(P)), rng.integers(0, len(T), len(T))) for _ in range(1000)])
    lo, hi = np.nanpercentile(bs, [2.5, 97.5], axis=0)
    inter_rows += [{"model": m, "category": k, "pp": est[i], "lo": lo[i], "hi": hi[i]} for i, k in enumerate(CATS)]
    print(m, "done", flush=True)
pd.DataFrame(share_rows).to_csv(ROOT / "paper/tables/gen_distribution.csv", index=False)
d = pd.DataFrame(inter_rows)
d.to_csv(ROOT / "paper/tables/gen_distribution_interaction.csv", index=False)
s = pd.DataFrame(share_rows).pivot_table(index="cond", columns="category", values="share").loc[["GP", "CUE", "NB", "NC", "TB"], CATS]
print((100 * s).round(1).to_string())
for k, g in d.groupby("category"):
    print(f"{k:22s} interaction median {g.pp.median():+.1f} pp; CI>0 {(g.lo > 0).sum()}, CI<0 {(g.hi < 0).sum()} of {len(g)}")
