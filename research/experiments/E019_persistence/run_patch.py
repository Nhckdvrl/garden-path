"""E019b: E013's patching with k intervening sentences between prime and target (k in --distances), so that the
noun-phrase and main-clause contributions are measured on the same readout at each distance (see README, E019b).

Intervening sentences: filler set 1 of make_spec.py (same order per family, nested over k).
Per family, distance k and recipient/donor pair (GP<-CUE, NB<-NC), as in E013:
  run B: the recipient prime + fillers; run A: the same with the noun-phrase states replaced at every layer by the
  donor's and everything after recomputed (main clause and fillers).
Cells read by the target (key-value mixing as in E013):
  none; NP (counterfactual NP keys/values, original elsewhere); MC (counterfactual main-clause keys/values, original
  NP and fillers); both (NP and MC counterfactual, original fillers); all (run A everywhere: the total effect of the
  replacement, including what later positions relay).
For k = 0 the prime's last token belongs to MC, so its prediction comes from run A in MC/both/all (as in E013); for
k > 0 the last token is a filler token, read from run B except in `all`.
Output: results/gp/E019/<tag>__patch.scores.csv.gz with cond = "<cell-or-baseline>@k<k>".
Usage: python run_patch.py --distances 0,2,8 --models tag=path [--dtype float32]
"""
import argparse
import gzip
import json
import sys
import time
from collections import defaultdict
from pathlib import Path

import torch

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "research/tools"))
sys.path.insert(0, str(ROOT / "research/experiments/E013_stale_states"))
sys.path.insert(0, str(HERE))
import lmscore  # noqa: E402
from run import FAMS, INTR, mix, run_prefix, score_tails, targets_for  # noqa: E402
from make_spec import order  # noqa: E402

OUT = ROOT / "results/gp/E019"


def enc(tok, prime, fillers, np_str):
    """ids with BOS; positions of the NP, of the prime's main clause (up to the end of the prime) and of the fillers."""
    text = prime + (" " + " ".join(fillers) if fillers else "")
    e = tok(text, add_special_tokens=False, return_offsets_mapping=True)
    ids = [lmscore._bos(tok)] + e["input_ids"]
    offs = [(-1, -1)] + [tuple(o) for o in e["offset_mapping"]]
    a = prime.index(" " + np_str + " ") if (" " + np_str + " ") in prime else prime.index(" " + np_str)
    b = a + 1 + len(np_str)
    np_pos = [k for k, (s, t) in enumerate(offs) if s >= 0 and s < b and t > a]
    mc_pos = [k for k, (s, t) in enumerate(offs) if b <= s < len(prime)]
    return ids, np_pos, mc_pos


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--models", nargs="+", required=True)
    ap.add_argument("--distances", default="0,2,8")
    ap.add_argument("--dtype", default="float32")
    ap.add_argument("--bs", type=int, default=256)
    ap.add_argument("--limit", type=int, default=0)
    a = ap.parse_args()
    ks = [int(x) for x in a.distances.split(",")]
    fams = {json.loads(l)["family_id"]: json.loads(l) for l in open(FAMS)}
    intr = {json.loads(l)["family_id"]: json.loads(l) for l in open(INTR)}
    ids_order = list(fams)[: a.limit] if a.limit else list(fams)
    for m in a.models:
        tag, path = m.split("=", 1)
        dst = OUT / f"{tag}__patch.scores.csv.gz"
        if dst.exists():
            print(f"[{tag}] exists, skip", flush=True)
            continue
        t0 = time.time()
        model, tok = lmscore.load(path, dtype=getattr(torch, a.dtype))
        rows, nfail = [], 0
        for fid in ids_order:
            f, n = fams[fid], intr[fid]
            P = dict(f["primes"]); P["NB"], P["NC"] = n["primes"]["NB"], n["primes"]["NC"]
            tg = targets_for(f, [n["intr_verb"][:5]], fams)
            tails = [(pre, cont) for _, _, pre, cont in tg]
            fill_all = order(fid, 1)
            for k in ks:
                fl = fill_all[:k]
                jobs = {}
                E = {c: enc(tok, P[c], fl, f["np"]) for c in ["GP", "CUE", "NB", "NC"]}
                for c in ["CUE", "NC"]:
                    kv, _, last = run_prefix(model, E[c][0])
                    jobs[f"{c}@k{k}"] = (kv, len(E[c][0]), last)
                for rec, don in [("GP", "CUE"), ("NB", "NC")]:
                    ids, npp, mcp = E[rec]
                    dids, dnp, _ = E[don]
                    if len(npp) != len(dnp):
                        nfail += 1
                        continue
                    _, dhs, _ = run_prefix(model, dids)
                    kvB, _, lastB = run_prefix(model, ids)
                    kvA, _, lastA = run_prefix(model, ids, patch=(npp, [h[dnp] for h in dhs]))
                    lastMC = lastA if k == 0 else lastB
                    allpos = list(range(len(ids)))
                    for cell, pos, last in [("none", [], lastB), ("NP", npp, lastB), ("MC", mcp, lastMC),
                                            ("both", npp + mcp, lastMC), ("all", allpos, lastA)]:
                        jobs[f"{rec}|{cell}@k{k}"] = (mix(kvB, kvA, pos), len(ids), last)
                for cond, (kv, plen, last) in jobs.items():
                    sc = score_tails(model, tok, kv, plen, last, tails, a.bs)
                    acc = defaultdict(dict)
                    for (tf, kind, _, _), s in zip(tg, sc):
                        acc[tf][kind] = s
                    for tf, d in acc.items():
                        rows.append(f"{fid},{cond},{tf},{d['T']:.5f},{d['I']:.5f},{d['T']-d['I']:.5f},{d['D']:.5f},{d['Dc']:.5f}")
            print(f"[{tag}] {fid} done ({time.time()-t0:.0f}s)", flush=True)
        with gzip.open(dst, "wt") as fo:
            fo.write("prime_family,cond,target_family,lpT,lpI,L,lpD,lpDc\n" + "\n".join(rows) + "\n")
        json.dump({"tag": tag, "model": path, "dtype": a.dtype, "distances": ks, "filler_set": 1,
                   "seconds": time.time() - t0, "np_len_mismatch": nfail},
                  open(OUT / f"{tag}__patch.meta.json", "w"))
        print(f"[{tag}] wrote {dst.name}; np mismatches {nfail}", flush=True)
        del model
        torch.cuda.empty_cache()


if __name__ == "__main__":
    main()
