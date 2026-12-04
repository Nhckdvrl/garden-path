"""E018 (X1) materials, step 2: measure commitment and error for every candidate verb and continuation in pilot
models, select verbs, and run the three manipulation checks. No priming outcome is computed here.

commitment(v)  = lp(first word of NP | "While <subj> <v>") - lp("," | "While <subj> <v>")     (as E002 V_the - V_comma)
error(v, k)    = lp(w1 | "While <subj> <v>, <np>") - lp(w1 | "While <subj> <v> <np>")        (as E002/E006 CUE_dis - GP_dis)
where w1 is the first word of continuation k (E006 variants, kept as in E006: original or naturalness >= 3, >= 3 per family).

Candidates come from judged_v1.jsonl (optionally transitive with this subject and noun phrase, judge_verbs.py).
Selection (fixed before any priming data): per family, the original verb plus the candidates with the highest and the
lowest mean commitment over the pilot models, among candidates that are garden paths with the original continuation
(error > 0.5 nats in every pilot model). Families without two such candidates whose commitment differs by >= 1 nat are
dropped.
Writes pilot_probes.csv, selected_v1.jsonl and prints the manipulation checks.
Usage (gp-score env): python select_verbs.py tag=path [tag=path ...]
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np
import pandas as pd
import torch

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "research/tools"))
import lmscore  # noqa: E402

HERE = Path(__file__).resolve().parent


def continuations():
    V = defaultdict(list)
    for l in open(ROOT / "data/gp_behavior/derived/e006_variants_v1.jsonl"):
        r = json.loads(l)
        if r["is_original"] or r["naturalness_llama31_8b"] >= 3.0:
            V[r["family_id"]].append(r)
    return {k: v for k, v in V.items() if len(v) >= 3}


def main():
    cands = {}
    for l in open(HERE / "judged_v1.jsonl"):   # only candidates judged optionally transitive (judge_verbs.py)
        r = json.loads(l)
        r["candidates"] = [j["verb"] for j in r["judged"] if j["keep"]]
        cands[r["family_id"]] = r
    conts = continuations()
    fams = [f for f in cands if f in conts]
    rows = []
    for m in sys.argv[1:]:
        tag, path = m.split("=", 1)
        model, tok = lmscore.load(path, dtype=torch.float32)
        items, keys = [], []
        for fid in fams:
            c = cands[fid]
            w_np = " " + c["np"].split()[0]
            for v in [c["verb"]] + c["candidates"]:
                head = f"While {c['subj']} {v}"
                items += [(head, w_np), (head, ",")]
                keys += [(fid, v, -1, "np"), (fid, v, -1, "comma")]
                for r in conts[fid]:
                    w1 = " " + r["rest"].split()[0]
                    items += [(f"{head}, {c['np']}", w1), (f"{head} {c['np']}", w1)]
                    keys += [(fid, v, r["variant"], "cue"), (fid, v, r["variant"], "gp")]
        out = lmscore.score(model, tok, items, batch_size=128)
        lp = {k: o["lp"] for k, o in zip(keys, out)}
        for fid in fams:
            c = cands[fid]
            for v in [c["verb"]] + c["candidates"]:
                commit = lp[(fid, v, -1, "np")] - lp[(fid, v, -1, "comma")]
                for r in conts[fid]:
                    k = r["variant"]
                    rows.append({"model": tag, "family_id": fid, "verb": v, "original": v == c["verb"], "variant": k,
                                 "is_original_cont": r["is_original"], "commit": commit,
                                 "error": lp[(fid, v, k, "cue")] - lp[(fid, v, k, "gp")]})
        del model
        torch.cuda.empty_cache()
        print(tag, "scored", flush=True)
    d = pd.DataFrame(rows)
    d.to_csv(HERE / "pilot_probes.csv", index=False)

    # selection
    sel = []
    for fid, g in d.groupby("family_id"):
        orig_cont = g[g.is_original_cont]
        ok = orig_cont.groupby("verb").error.min() > 0.5           # garden path in every pilot model
        cm = g.groupby("verb").commit.mean()
        orig = g[g.original].verb.iloc[0]
        pool = [v for v in cm.index if v != orig and ok.get(v, False)]
        if len(pool) < 2:
            continue
        hi, lo = cm[pool].idxmax(), cm[pool].idxmin()
        if cm[hi] - cm[lo] < 1.0:
            continue
        c = cands[fid]
        sel.append({"family_id": fid, "subj": c["subj"], "np": c["np"], "original": orig, "high": hi, "low": lo,
                    "commit_mean": {orig: cm[orig], hi: cm[hi], lo: cm[lo]},
                    "variants": [r["variant"] for r in conts[fid]]})
    with open(HERE / "selected_v1.jsonl", "w") as f:
        for s in sel:
            f.write(json.dumps(s) + "\n")

    # manipulation checks on the selected verbs
    keep = {(s["family_id"], v) for s in sel for v in (s["original"], s["high"], s["low"])}
    level = {}
    for s in sel:
        level[(s["family_id"], s["original"])] = "original"
        level[(s["family_id"], s["high"])] = "high"
        level[(s["family_id"], s["low"])] = "low"
    x = d[[(f, v) in keep for f, v in zip(d.family_id, d.verb)]].copy()
    x["level"] = [level[(f, v)] for f, v in zip(x.family_id, x.verb)]
    print(f"\nselected families: {len(sel)} of {len(fams)}")
    for tag, g in x.groupby("model"):
        cm = g.groupby(["family_id", "level"]).commit.first().unstack()
        diff = cm["high"] - cm["low"]
        within_sd = g.groupby(["family_id", "verb"]).error.std()
        # common support: share of high-verb variants whose error lies inside the low verb's error range (same family)
        sup = []
        for fid, gf in g.groupby("family_id"):
            l = gf[gf.level == "low"].error
            h = gf[gf.level == "high"].error
            sup.append(((h >= l.min()) & (h <= l.max())).mean())
        r_within = []
        for fid, gf in g.groupby("family_id"):
            if gf.commit.nunique() > 1:
                r_within.append(np.corrcoef(gf.commit, gf.error)[0, 1])
        print(f"[{tag}] check 1 commitment high - low: median {diff.median():.2f} nats, >= 1 nat in {(diff >= 1).mean():.0%}")
        print(f"[{tag}] check 2 within-verb SD of error: median {within_sd.median():.2f} nats")
        print(f"[{tag}] check 3 common support (high-verb errors inside low-verb range): median {np.median(sup):.0%}; "
              f"within-family r(commit, error) median {np.median(r_within):+.2f}")


if __name__ == "__main__":
    main()
