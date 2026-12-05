# E023: Does the abandoned analysis surface with distance on new items and new intervening sentences?

**Status:** card frozen 2026-12-05 before any E023 run. Prospective replication of a post-hoc finding.

## Background
In E019 (93 discovery families, copular filler sentences), the net verb × comma interaction on S (surprisal of the main-clause word in the target) is near zero next to the prime and grows with the number of intervening sentences: change from k = 0 to k = 8 positive in 9/9 models (interval above 0 in 7/9), net effect at k = 8 reliably positive in 8/9 (`research/analysis/persistence_net.py`, added after E019's frozen outcomes). E019b (patching) shows the main-clause (adaptation) contribution shrinking more in absolute terms than the noun-phrase (residue) contribution. This was found post hoc; E023 tests it prospectively.

## Design
- Primes: GP, CUE, NB, NC of the 48 held-out families (texts from E005; `--prime_fams data/gp_behavior/derived/npz_heldout_v1.jsonl`). Targets: the 93 discovery families, content-disjoint, as in E005.
- Intervening sentences: a new pool of 32 short natural sentences (intransitive or copular; no object after a verb, no subordinate clause, no comma), none from E019's pool (`make_spec.py`). k ∈ {0, 2, 8}, two random orders per family (nested over k), identical across the four primes of a family.
- Spec: `spec.jsonl`, 960 lines (sha256 22b73efd…; `make_spec.py` ca04aa40…). Scoring: `research/tools/prime_run.py`, environment gp-score, bfloat16 as E002/E005/E019.
- Models: Gemma-2-9B, Llama-3.1-8B-Instruct, Llama-3.2-3B, Mistral-7B, Qwen2.5-7B, Qwen3-8B-Base.

## Analysis (frozen; `analyze.py`)
Per model: net interaction on S and L at k ∈ {0, 2, 8}, A(k) = mean over prime and target families of (GP − NB) − (CUE − NC) (filler orders averaged within a pair), and the change A_S(8) − A_S(0). Two-way bootstrap over prime and target families, 1,000 draws, seed 0.

## Predictions (frozen)
- **H1:** A_S(8) − A_S(0) > 0 with the 95% interval above 0 in the majority of models (≥ 4/6).
- **H2:** A_S(8) > 0 with the interval above 0 in the majority of models.
- **H3:** A_L(8) > 0 with the interval above 0 in the majority of models (the residue on L persists on new items and new fillers).

## Decision table
- H1 and H2 confirmed: the delayed emergence replicates on held-out items with different intervening sentences; the paper reports it as a confirmed finding.
- H1 confirmed, H2 not: the net effect rises but stays near zero on these items; reported as such.
- H1 not confirmed: the emergence is specific to the discovery items or to copular fillers; the paper reports E019's analysis as exploratory and this failure next to it.

## After run
(added below)
