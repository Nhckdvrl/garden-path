"""E018 (X1) materials, step 1: candidate verbs. For each discovery family, Qwen3-32B (greedy, no thinking) proposes
past-tense verbs that can take the family's noun phrase as a direct object and can also be used without an object
by the family's subject, so that "While <subject> <verb> <np> <rest>." is an NP/Z garden path like the original.
Output: candidates_v1.jsonl (family_id, original verb, candidate list). Selection by measured object expectation is
done in select_verbs.py; nothing here looks at priming outcomes.
Usage (gp-score env): python gen_verbs.py [model]
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
FAMS = ROOT / "data/gp_behavior/derived/npz_prime_families_v1.jsonl"
OUT = Path(__file__).with_name("candidates_v1.jsonl")

PROMPT = """You are helping build English sentence materials.

Sentence: "While {subj} {verb} {np} {rest}."
In this sentence "{verb}" is used without an object, and "{np}" is the subject of the main clause.

List 10 other past-tense English verbs X that satisfy all of these:
1. "{subj_cap} X {np}." is natural, with {np} as the direct object of X.
2. "{subj_cap} X." is also natural, with no object.
3. X is a single word, a simple past-tense form, and is not "{verb}".
Include both verbs that very often take an object and verbs that are often used without one.
Answer with a JSON list of 10 strings and nothing else."""


def main():
    # transformers generate (greedy); vLLM's JIT sampling kernels do not build with the cluster's nvcc
    import torch
    from transformers import AutoModelForCausalLM, AutoTokenizer
    name = sys.argv[1] if len(sys.argv) > 1 else "Qwen/Qwen3-32B"
    fams = [json.loads(l) for l in open(FAMS)]
    tok = AutoTokenizer.from_pretrained(name)
    tok.padding_side = "left"
    model = AutoModelForCausalLM.from_pretrained(name, dtype=torch.bfloat16, device_map="cuda")
    jobs = []
    for f in fams:
        subj, verb = f["subj_v"].rsplit(" ", 1)
        msg = PROMPT.format(subj=subj, verb=verb, np=f["np"], rest=f["rest"], subj_cap=subj[0].upper() + subj[1:])
        p = tok.apply_chat_template([{"role": "user", "content": msg}], tokenize=False, add_generation_prompt=True,
                                    enable_thinking=False)
        jobs.append((f, subj, verb, p))
    texts = []
    for b in range(0, len(jobs), 16):
        enc = tok([p for *_, p in jobs[b:b + 16]], return_tensors="pt", padding=True).to("cuda")
        with torch.no_grad():
            out = model.generate(**enc, max_new_tokens=160, do_sample=False)
        texts += tok.batch_decode(out[:, enc["input_ids"].shape[1]:], skip_special_tokens=True)
        print(b, flush=True)
    with open(OUT, "w") as fo:
        for (f, subj, verb, _), txt in zip(jobs, texts):
            m = re.search(r"\[.*?\]", txt, re.S)
            try:
                cands = [w.strip().lower() for w in json.loads(m.group(0))] if m else []
            except Exception:
                cands = []
            cands = [w for w in dict.fromkeys(cands) if re.fullmatch(r"[a-z]+", w) and w != verb]
            fo.write(json.dumps({"family_id": f["family_id"], "subj": subj, "verb": verb, "np": f["np"],
                                 "rest": f["rest"], "candidates": cands, "raw": txt}) + "\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
