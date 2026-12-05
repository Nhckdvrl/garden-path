"""E023: held-out replication of the delayed emergence of the net garden-path priming effect on S (see README).
Primes GP, CUE, NB, NC of the 48 held-out families (texts from E005), followed by k in {0, 2, 8} intervening
sentences from a NEW pool of 32 short natural sentences (intransitive or copular, no object after a verb, no
subordinate clause, no comma), different from E019's copular pool. Two filler orders per family (seed from family
id and set), nested over k; all four primes of a family get the same sentences.
Writes spec.jsonl (cond = "<prime>@k<k>s<s>", "<prime>@k0").
"""
import hashlib
import json
import random
from pathlib import Path

HERE = Path(__file__).resolve().parent
E005 = HERE.parent / "E005_heldout_confirmation/spec.jsonl"
POOL = [
    "The rain stopped before noon.", "A cold wind blew across the valley.", "The children laughed in the yard.",
    "Most of the guests arrived late.", "The old dog slept by the fire.", "The train left on time.",
    "Prices rose again after the storm.", "The lights went out at midnight.", "The bus stopped near the bank.",
    "The kettle boiled on the stove.", "Snow fell all through the night.", "The audience cheered loudly.",
    "The leaves turned red in October.", "Her brother lives in Boston.", "The phone rang twice.",
    "The tourists waited outside the gate.", "The shop opens at nine.", "Two cats slept on the porch.",
    "The plane landed safely.", "The crowd grew quiet.", "The music faded slowly.",
    "The door creaked in the wind.", "The boat drifted toward the shore.", "The candle burned for hours.",
    "The students talked during lunch.", "The engine failed on the highway.", "The soldiers marched past the church.",
    "The workers rested under a tree.", "The fog lifted by midday.", "Nobody spoke at dinner.",
    "The ice melted in the sun.", "The bells rang across town.",
]
KS = [2, 8]
SETS = [1, 2]
PRIMES = ["GP", "CUE", "NB", "NC"]


def order(fid, s):
    seed = int(hashlib.sha256(f"E023|{fid}|{s}".encode()).hexdigest()[:8], 16)
    p = list(POOL)
    random.Random(seed).shuffle(p)
    return p


def main():
    assert len(POOL) == 32 and len(set(POOL)) == 32 and not any("," in s for s in POOL)
    base = {}
    for l in open(E005):
        d = json.loads(l)
        if d["cond"] in PRIMES:
            base[(d["family_id"], d["cond"])] = d
    out = []
    for fid in sorted({f for f, _ in base}):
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
    print(len(out), "spec lines")


if __name__ == "__main__":
    main()
