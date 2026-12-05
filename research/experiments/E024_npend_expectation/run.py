"""E024: NP-end comma expectation for the 93 discovery families. Writes results/gp/E024/<tag>.csv with
family, lp_comma_gp, lp_comma_cue (log P(",") after the comma-less and the comma prefix ending in the NP).
Usage: python run.py tag=path [tag=path ...]  (LMSCORE_DEVICE_MAP=auto for models on several GPUs)"""
import json
import sys
from pathlib import Path

import torch
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "research/tools"))
import lmscore  # noqa: E402

FAMS = ROOT / "data/gp_behavior/derived/npz_prime_families_v1.jsonl"
OUT = ROOT / "results/gp/E024"


@torch.no_grad()
def next_lp(model, tok, prefix, word):
    ids = [lmscore._bos(tok)] + tok(prefix, add_special_tokens=False)["input_ids"]
    w = tok(word, add_special_tokens=False)["input_ids"]
    x = torch.tensor([ids + w], device=model.device)
    lp = F.log_softmax(model(input_ids=x).logits[0].float(), -1)
    return sum(lp[len(ids) - 1 + i, t].item() for i, t in enumerate(w))


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    fams = [json.loads(l) for l in open(FAMS)]
    for m in sys.argv[1:]:
        tag, path = m.split("=", 1)
        dst = OUT / f"{tag}.csv"
        if dst.exists():
            continue
        model, tok = lmscore.load(path, dtype=torch.bfloat16)
        rows = ["family,lp_comma_gp,lp_comma_cue"]
        for f in fams:
            head = f"{f['subord']} {f['subj_v']}"
            gp = next_lp(model, tok, f"{head} {f['np']}", ",")
            cue = next_lp(model, tok, f"{head}, {f['np']}", ",")
            rows.append(f"{f['family_id']},{gp:.5f},{cue:.5f}")
        dst.write_text("\n".join(rows) + "\n")
        print(tag, "done", flush=True)
        del model
        torch.cuda.empty_cache()


if __name__ == "__main__":
    main()
