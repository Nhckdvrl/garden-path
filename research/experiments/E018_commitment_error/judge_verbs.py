"""E018 (X1) materials, step 1b: keep only candidate verbs that are optionally transitive with this subject and noun
phrase. Qwen3-32B (no thinking) answers two yes/no questions per candidate; a candidate is kept if P(Yes) > 0.5 for both:
  Q1 transitive use: '"<Subj> <v> <np>." is a natural English sentence in which <np> is the direct object of <v>.'
  Q2 intransitive use: '"<Subj> <v>." is a natural, complete English sentence.'
Strictly intransitive verbs (e.g. "arrived") fail Q1 and would make the prime an intransitive control, not a weak
garden path. Writes judged_v1.jsonl (candidates with p_trans, p_intr and keep).
Usage (gp-score env): python judge_verbs.py [model]
"""
import json
import sys
from pathlib import Path

import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

HERE = Path(__file__).resolve().parent
Q1 = 'Is "{S} {v} {np}." a natural English sentence in which "{np}" is the direct object of "{v}"? Answer Yes or No.'
Q2 = 'Is "{S} {v}." a natural, complete English sentence? Answer Yes or No.'


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else "Qwen/Qwen3-32B"
    tok = AutoTokenizer.from_pretrained(name)
    tok.padding_side = "left"
    model = AutoModelForCausalLM.from_pretrained(name, dtype=torch.bfloat16, device_map="cuda")
    yes = tok.encode("Yes", add_special_tokens=False)[0]
    no = tok.encode("No", add_special_tokens=False)[0]
    rows = [json.loads(l) for l in open(HERE / "candidates_v1.jsonl")]
    jobs = []
    for r in rows:
        S = r["subj"][0].upper() + r["subj"][1:]
        for v in r["candidates"]:
            for q, tmpl in (("trans", Q1), ("intr", Q2)):
                msg = tmpl.format(S=S, v=v, np=r["np"])
                p = tok.apply_chat_template([{"role": "user", "content": msg}], tokenize=False,
                                            add_generation_prompt=True, enable_thinking=False)
                jobs.append((r["family_id"], v, q, p))
    probs = {}
    for b in range(0, len(jobs), 64):
        batch = jobs[b:b + 64]
        enc = tok([p for *_, p in batch], return_tensors="pt", padding=True).to("cuda")
        with torch.no_grad():
            logits = model(**enc).logits[:, -1, :].float()
        pr = torch.softmax(logits[:, [yes, no]], dim=-1)[:, 0].tolist()
        for (fid, v, q, _), x in zip(batch, pr):
            probs[(fid, v, q)] = x
    with open(HERE / "judged_v1.jsonl", "w") as fo:
        for r in rows:
            js = [{"verb": v, "p_trans": probs[(r["family_id"], v, "trans")], "p_intr": probs[(r["family_id"], v, "intr")]}
                  for v in r["candidates"]]
            for j in js:
                j["keep"] = j["p_trans"] > 0.5 and j["p_intr"] > 0.5
            fo.write(json.dumps({**{k: r[k] for k in ("family_id", "subj", "verb", "np", "rest")}, "judged": js}) + "\n")
    kept = sum(j["keep"] for r in open(HERE / "judged_v1.jsonl") for j in json.loads(r)["judged"])
    print("kept", kept, "of", len(jobs) // 2)


if __name__ == "__main__":
    main()
