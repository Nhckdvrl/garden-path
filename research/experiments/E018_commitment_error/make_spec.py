"""E018 (X1) spec. For each selected family (selected_v1.jsonl, 61 families) and each of its three verbs
(original, high- and low-commitment candidate) x each E006 continuation k:
  GP#v#k  "While <subj> <v> <np> <rest_k>."      CUE#v#k  "While <subj> <v>, <np> <rest_k>."
and per continuation the intransitive controls of E006 (verb fixed per family):
  NB#k    "While <subj'> <intr> <np> <rest_k>."  NC#k     "While <subj'> <intr>, <np> <rest_k>."
Probes, measured in every scored model: commitment of verb v (V_np#v, V_comma#v: first word of the NP vs ',' after
"While <subj> <v>") and the error of v with continuation k (GP_dis#v#k, CUE_dis#v#k: first word of rest_k after the
comma-less and the comma prefix). Targets: the 45-family subset of E006 (targets.json there).
"""
import json
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
fams = {json.loads(l)["family_id"]: json.loads(l) for l in open(ROOT / "data/gp_behavior/derived/npz_prime_families_v1.jsonl")}
intr = {json.loads(l)["family_id"]: json.loads(l) for l in open(ROOT / "data/gp_behavior/derived/npz_intransitive_controls_v1.jsonl")}
V = defaultdict(dict)
for l in open(ROOT / "data/gp_behavior/derived/e006_variants_v1.jsonl"):
    r = json.loads(l)
    V[r["family_id"]][r["variant"]] = r["rest"]
n = 0
with open(HERE / "spec.jsonl", "w") as fo:
    for l in open(HERE / "selected_v1.jsonl"):
        s = json.loads(l)
        fid = s["family_id"]
        f, nb = fams[fid], intr[fid]
        subj, np_ = s["subj"], s["np"]
        w_np = " " + np_.split()[0]
        nhead = f"{f['subord']} {nb['subj']} {nb['intr_verb']}"
        verbs = [s["original"], s["high"], s["low"]]
        stems = [nb["intr_verb"][:5]] + [v[:5] for v in verbs]
        for k in s["variants"]:
            rest = V[fid][k]
            w1 = " " + rest.split()[0]
            for c, text in (("NB", f"{nhead} {np_} {rest}."), ("NC", f"{nhead}, {np_} {rest}.")):
                fo.write(json.dumps({"family_id": fid, "cond": f"{c}#{k}", "prime": text, "extra_stems": stems}) + "\n"); n += 1
            for v in verbs:
                head = f"While {subj} {v}"
                gp = {"family_id": fid, "cond": f"GP#{v}#{k}", "prime": f"{head} {np_} {rest}.", "extra_stems": stems,
                      "probes": [[f"{head} {np_}", w1, f"GP_dis#{v}#{k}"], [f"{head}, {np_}", w1, f"CUE_dis#{v}#{k}"]]}
                if k == s["variants"][0]:
                    gp["probes"] += [[head, w_np, f"V_np#{v}"], [head, ",", f"V_comma#{v}"]]
                fo.write(json.dumps(gp) + "\n"); n += 1
                fo.write(json.dumps({"family_id": fid, "cond": f"CUE#{v}#{k}", "prime": f"{head}, {np_} {rest}.",
                                     "extra_stems": stems}) + "\n"); n += 1
print(n, "spec lines")
