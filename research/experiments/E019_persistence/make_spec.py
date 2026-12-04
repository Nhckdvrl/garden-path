"""E019 (X2): spec for the persistence experiment. The four primes of each discovery family (GP, CUE, NB, NC; texts
from E002) are followed by k intervening sentences before the target, k in {0, 1, 2, 4, 8}.

Intervening sentences are copular sentences without a transitive verb, a subordinate clause or a comma, so that
they contain neither an NP/Z ambiguity nor an object for a verb. For each family and filler set s (1-3) a fixed
random order of the pool is drawn (seed from family id and s); k sentences are its first k, so the sequences are
nested over k. All four primes of a family get the same sentences, so the sentences' own effect on the target
cancels in the verb x comma contrast.
Writes spec.jsonl (cond = "<prime>@k<k>s<s>"; k = 0 has one cell per prime, "<prime>@k0").
"""
import hashlib
import json
import random
from pathlib import Path

HERE = Path(__file__).resolve().parent
E002 = HERE.parent / "E002_surface_vs_analysis/spec.jsonl"
POOL = [
    "The sky was grey all morning.", "The station was quiet at noon.", "The old bridge was made of stone.",
    "The garden was green in spring.", "The museum was closed on Mondays.", "The soup was too hot.",
    "The road was long and narrow.", "The lamp was on the table.", "The town was small and calm.",
    "The lake was cold in winter.", "The shop was busy on Fridays.", "The train was late again.",
    "The room was warm and bright.", "The hill was steep near the top.", "The river was wide at the mouth.",
    "The window was open all night.", "The street was empty after dark.", "The bread was still fresh.",
    "The forest was dark and deep.", "The concert was very loud.", "The beach was crowded in July.",
    "The office was on the third floor.", "The weather was mild for March.", "The library was full of students.",
    "The coffee was strong and bitter.", "The path was muddy after the rain.", "The village was far from the city.",
    "The meeting was short and dull.", "The park was green and quiet.", "The house was old but solid.",
    "The field was flat and wide.", "The tower was tall and thin.",
]
KS = [1, 2, 4, 8]
SETS = [1, 2, 3]
PRIMES = ["GP", "CUE", "NB", "NC"]


def order(fid, s):
    seed = int(hashlib.sha256(f"{fid}|{s}".encode()).hexdigest()[:8], 16)
    p = list(POOL)
    random.Random(seed).shuffle(p)
    return p


def main():
    base = {}
    for l in open(E002):
        d = json.loads(l)
        if d["cond"] in PRIMES:
            base[(d["family_id"], d["cond"])] = d
    out = []
    fams = sorted({f for f, _ in base})
    for fid in fams:
        for c in PRIMES:
            d = base[(fid, c)]
            keep = {k: v for k, v in d.items() if k not in ("cond", "prime", "probes")}
            out.append({**keep, "cond": f"{c}@k0", "prime": d["prime"], "probes": []})
            for s in SETS:
                o = order(fid, s)
                for k in KS:
                    out.append({**keep, "cond": f"{c}@k{k}s{s}", "prime": d["prime"] + " " + " ".join(o[:k]), "probes": []})
    with open(HERE / "spec.jsonl", "w") as f:
        for d in out:
            f.write(json.dumps(d) + "\n")
    print(len(fams), "families,", len(out), "spec lines")


if __name__ == "__main__":
    main()
