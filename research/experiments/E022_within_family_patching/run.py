"""E022: E013-style NP patching on the E018 materials (see README).

Per family, continuation k:
  NB#k <- NC#k (cells none / NP / MC), NC#k unpatched;
  per verb v: GP#v#k <- CUE#v#k (cells none / NP / MC), CUE#v#k unpatched.
Targets: E006's 45-family subset, content-disjoint from the prime family and its extra stems (as in E018).
Output: results/gp/E022/<tag>.scores.csv.gz, columns prime_family,cond,target_family,lpT,lpI,L,lpD,lpDc
with cond = "GP#v#k|cell", "NB#k|cell", "CUE#v#k", "NC#k".
Usage: python run.py --models tag=path [--dtype float32] [--limit N]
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
import lmscore  # noqa: E402
from run import FAMS, enc_prime, mix, run_prefix, score_tails, targets_for  # noqa: E402

SPEC = ROOT / "research/experiments/E018_commitment_error/spec.jsonl"
SEL = ROOT / "research/experiments/E018_commitment_error/selected_v1.jsonl"
TGT = ROOT / "research/experiments/E006_error_manipulation/targets.json"
OUT = ROOT / "results/gp/E022"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--models", nargs="+", required=True)
    ap.add_argument("--dtype", default="float32")
    ap.add_argument("--bs", type=int, default=256)
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--shard", type=int, default=0, help="this shard (families with index %% nshards == shard)")
    ap.add_argument("--nshards", type=int, default=1)
    a = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    fams = {json.loads(l)["family_id"]: json.loads(l) for l in open(FAMS)}
    keep = set(json.load(open(TGT)))
    tfams = {k: v for k, v in fams.items() if k in keep}
    sel = {json.loads(l)["family_id"]: json.loads(l) for l in open(SEL)}
    spec = defaultdict(dict)
    stems = {}
    for l in open(SPEC):
        r = json.loads(l)
        spec[r["family_id"]][r["cond"]] = r["prime"]
        stems[r["family_id"]] = r["extra_stems"]
    order = list(sel)[: a.limit] if a.limit else list(sel)
    order = [f for i, f in enumerate(order) if i % a.nshards == a.shard]
    suf = f"__s{a.shard}of{a.nshards}" if a.nshards > 1 else ""
    for m in a.models:
        tag, path = m.split("=", 1)
        dst = OUT / f"{tag}{suf}.scores.csv.gz"
        if dst.exists():
            print(f"[{tag}] exists, skip", flush=True)
            continue
        t0 = time.time()
        model, tok = lmscore.load(path, dtype=getattr(torch, a.dtype))
        rows, nfail = [], 0
        for fid in order:
            s, P = sel[fid], spec[fid]
            np_ = s["np"]
            tg = targets_for(fams[fid], stems[fid], tfams)
            tails = [(pre, cont) for _, _, pre, cont in tg]
            verbs = [s["original"], s["high"], s["low"]]
            for k in s["variants"]:
                jobs = {}
                pairs = [(f"NB#{k}", f"NC#{k}")] + [(f"GP#{v}#{k}", f"CUE#{v}#{k}") for v in verbs]
                for _, don in pairs:
                    ids, _, _ = enc_prime(tok, P[don], np_)
                    kv, _, last = run_prefix(model, ids)
                    jobs[don] = (kv, len(ids), last)
                for rec, don in pairs:
                    ids, npp, mcp = enc_prime(tok, P[rec], np_)
                    dids, dnp, _ = enc_prime(tok, P[don], np_)
                    if len(npp) != len(dnp):
                        nfail += 1
                        continue
                    _, dhs, _ = run_prefix(model, dids)
                    kvB, _, lastB = run_prefix(model, ids)
                    kvA, _, lastA = run_prefix(model, ids, patch=(npp, [h[dnp] for h in dhs]))
                    for cell, pos, last in [("none", [], lastB), ("NP", npp, lastB), ("MC", mcp, lastA)]:
                        jobs[f"{rec}|{cell}"] = (mix(kvB, kvA, pos), len(ids), last)
                for cond, (kv, plen, last) in jobs.items():
                    sc = score_tails(model, tok, kv, plen, last, tails, a.bs)
                    acc = defaultdict(dict)
                    for (tf, kind, _, _), x in zip(tg, sc):
                        acc[tf][kind] = x
                    for tf, d in acc.items():
                        rows.append(f"{fid},{cond},{tf},{d['T']:.5f},{d['I']:.5f},{d['T']-d['I']:.5f},{d['D']:.5f},{d['Dc']:.5f}")
            print(f"[{tag}] {fid} done ({time.time()-t0:.0f}s)", flush=True)
        with gzip.open(dst, "wt") as fo:
            fo.write("prime_family,cond,target_family,lpT,lpI,L,lpD,lpDc\n" + "\n".join(rows) + "\n")
        json.dump({"tag": tag, "model": path, "dtype": a.dtype, "seconds": time.time() - t0, "np_len_mismatch": nfail},
                  open(OUT / f"{tag}{suf}.meta.json", "w"))
        print(f"[{tag}] wrote {dst.name}; np mismatches {nfail}", flush=True)
        del model
        torch.cuda.empty_cache()


if __name__ == "__main__":
    main()
