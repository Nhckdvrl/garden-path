"""Collect the mixed-effects results (lmm.R) into paper tables and print the numbers quoted in the paper.

Writes paper/tables/lmm_models.csv (one row per analysis x model, with convergence warnings read from the job
logs) and paper/tables/lmm_pooled.csv (all-model fits), and checks that the pair-level fits reproduce the full
2 x 2 fits with maximal random effects.
"""
import glob
import re
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[3]
RES = ROOT / "results/gp/LMM"
LOG = ROOT / "logs/gp/lmm"
T = ROOT / "paper/tables"


def warnings(an, model):
    f = LOG / (f"{an}.log" if model == "pooled" else f"{an}__{model}.log")
    txt = f.read_text() if f.exists() else ""
    w = re.findall(r"(failed to converge[^\n]*|singular[^\n]*)", txt)
    return "; ".join(sorted(set(w)))


rows = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(str(RES / "*.csv")))], ignore_index=True)
rows["warning"] = [warnings(a, m) for a, m in zip(rows.analysis, rows.model)]
rows["t"] = rows.est / rows.se
per = rows[rows.model != "pooled"].drop(columns=["n_models", "sd_model"], errors="ignore")
pooled = rows[rows.model == "pooled"]
per.to_csv(T / "lmm_models.csv", index=False)
pooled.to_csv(T / "lmm_pooled.csv", index=False)


def count(an, term=None):
    d = per[per.analysis == an]
    if term:
        d = d[d.term == term]
    return (f"{an}{'/' + term if term else ''}: k={len(d)} >0 {(d.est > 0).sum()}, CI>0 {(d.lo > 0).sum()}, "
            f"CI<0 {(d.hi < 0).sum()}, median {d.est.median():+.3f}, median t {d.t.median():+.2f}")


# full model vs pair-level model
for full, pair in (("full_E002_gp_L", "pair_E002_gp_L"), ("full_E002_gp_S", "pair_E002_gp_S"),
                   ("full_E005_gp_L", "pair_E005_gp_L"), ("full_E003_gp_L", "pair_E003_gp_L")):
    a = per[per.analysis == full].set_index("model")
    b = per[per.analysis == pair].set_index("model")
    c = a.index.intersection(b.index)
    if len(c):
        print(f"{full} vs {pair}: {len(c)} models, max |d est| {(a.est[c] - b.est[c]).abs().max():.4f}, "
              f"se ratio {(a.se[c] / b.se[c]).min():.2f}-{(a.se[c] / b.se[c]).max():.2f}, "
              f"same significance {int(((a.lo[c] > 0) == (b.lo[c] > 0)).sum())}/{len(c)}, "
              f"warnings {int((a.warning[c] != '').sum())}")
for an in sorted(per.analysis.unique()):
    for term in sorted(per[per.analysis == an].term.unique()):
        print(count(an, term))
print(pooled[["analysis", "n_models", "est", "lo", "hi", "p", "sd_model"]].round(4).to_string(index=False))
for s in ("E002", "E005"):
    a = per[per.analysis == f"pair_{s}_gp_L"].set_index("model").est
    b = per[per.analysis == f"pair_{s}_tb_L"].set_index("model").est
    r = (a / b).dropna()
    print(f"{s}: residue / object-prime effect, median over models {r.median():.2f} "
          f"(IQR {r.quantile(.25):.2f}-{r.quantile(.75):.2f}); pooled ratio "
          f"{float(pooled[pooled.analysis == f'pooled_{s}_gp_L'].est.iloc[0]) / float(pooled[pooled.analysis == f'pooled_{s}_tb_L'].est.iloc[0]):.2f}")
p = per[per.analysis == "pair_E011_pass_L"].set_index("model").est / per[per.analysis == "pair_E011_gp_L"].set_index("model").est
print(f"passive / GP residue: median {p.median():.2f}; " + ", ".join(f"{m} {v:.2f}" for m, v in p.sort_values().items()))

# Table of the residue on L per model and item set (appendix), from the full models
NAMES = {"gpt2": "GPT-2", "pythia-160m": "Pythia-160M", "pythia-410m-s1": "Pythia-410M", "pythia-1.4b": "Pythia-1.4B",
         "pythia-2.8b": "Pythia-2.8B", "qwen2.5-0.5b": "Qwen2.5-0.5B", "qwen3-1.7b-base": "Qwen3-1.7B-Base",
         "gemma2-2b": "Gemma-2-2B", "qwen2.5-3b": "Qwen2.5-3B", "llama3.2-3b": "Llama-3.2-3B", "llama2-7b": "Llama-2-7B",
         "mistral-7b": "Mistral-7B", "qwen2.5-7b": "Qwen2.5-7B", "qwen2.5-7b-instruct": "Qwen2.5-7B-Instruct",
         "llama3.1-8b-instruct": "Llama-3.1-8B-Instruct", "qwen3-8b-base": "Qwen3-8B-Base", "qwen3-8b": "Qwen3-8B",
         "gemma2-9b": "Gemma-2-9B", "gemma3-12b-it": "Gemma-3-12B-it", "qwen2.5-14b-instruct": "Qwen2.5-14B-Instruct",
         "qwen3-30b-a3b": "Qwen3-30B-A3B", "qwen2.5-32b": "Qwen2.5-32B", "qwen3-32b": "Qwen3-32B", "llama3.1-70b": "Llama-3.1-70B"}


def num(x):
    return f"{x:.2f}".replace("-", "$-$")


cols = ["full_E002_gp_L", "full_E005_gp_L", "full_E003_gp_L"]
lines = []
for m in NAMES:
    cells = []
    for c in cols:
        r = per[(per.analysis == c) & (per.model == m)]
        cells.append("--" if r.empty else f"{num(r.est.iloc[0])} \\ci{{{num(r.lo.iloc[0])}}}{{{num(r.hi.iloc[0])}}}")
    if any(x != "--" for x in cells):
        lines.append(f"{NAMES[m]} & " + " & ".join(cells) + "\\\\")
(T / "residue_sets.tex").write_text("\n".join(lines) + "\n")
print(f"wrote residue_sets.tex ({len(lines)} models)")

# Results at a glance (main text): estimate across models and counts of models
GLANCE = [  # (label, prime-family set note, pooled analysis, per-model analysis)
    ("Residue, discovery", "93", "pooled_E002_gp_L", "full_E002_gp_L"),
    ("Residue, held-out", "48", "pooled_E005_gp_L", "full_E005_gp_L"),
    ("Residue, \\citet{christianson2001}", "42", "pooled_E003_gp_L", "full_E003_gp_L"),
    ("Real object (\\cond{tb} for \\cond{gp})", "93", "pooled_E002_tb_L", "pair_E002_tb_L"),
    ("Case (\\cond{nom} for \\cond{cue})", "93", "pooled_E009_nom_L", "pair_E009_nom_L"),
    ("Passive (\\cond{pass} for \\cond{gp})", "81", "pooled_E011_pass_L", "pair_E011_pass_L"),
    ("NP/S primes", "64", "pooled_E007_gp_L", "pair_E007_gp_L"),
    ("Residue on $S$", "93", "pooled_E002_gp_S", "full_E002_gp_S"),
]


def ci(e, lo, hi):
    return f"{num(e)} \\ci{{{num(lo)}}}{{{num(hi)}}}"


lines = []
for lab, nf, pa, an in GLANCE:
    q = pooled[pooled.analysis == pa].iloc[0]
    d = per[per.analysis == an]
    lines.append(f"{lab} & {ci(q.est, q.lo, q.hi)} & {len(d)} & {(d.est > 0).sum()} & {(d.lo > 0).sum()} & {(d.hi < 0).sum()}\\\\")
g = per[per.analysis == "gen_v1"]
lines.append(f"Sampled text (points) & {g.pp.mean():.1f} & {len(g)} & {(g.est > 0).sum()} & {(g.lo > 0).sum()} & {(g.hi < 0).sum()}\\\\")
(T / "glance.tex").write_text("\n".join(lines) + "\n")
print("wrote glance.tex")
