# E018 (X1): Commitment and error, manipulated within families

**Status:** card frozen 2026-12-04 after the manipulation checks and before any priming outcome. Part of `research/STORY_PLAN_2026-12-04.md` (X1).

## Question
Between families, the residue rises with the model's object expectation at the ambiguous verb (commitment) and, on S, falls with the prime's garden-path strength (error). E006 manipulated the error within families (fixed prefix, varied continuation) and confirmed its effect. Commitment has only between-family evidence; the context manipulation of E014 failed its check. E018 manipulates both within the same families.

## Materials (all steps before any priming data)
1. `gen_verbs.py`: Qwen3-32B proposes 10 past-tense verbs per discovery family that can take the family's noun phrase as object and can be used without one (greedy, no thinking). `candidates_v1.jsonl`.
2. `judge_verbs.py`: Qwen3-32B answers two yes/no questions per candidate (transitive use with this noun phrase; intransitive use with this subject); kept if P(Yes) > 0.5 for both. This removes strictly intransitive proposals such as *arrived*, which would turn the prime into an intransitive control. `judged_v1.jsonl`.
3. `select_verbs.py`: commitment (first word of the NP vs "," after "While <subj> <v>") and error (first word of each continuation after the comma-less vs comma prefix) measured in two pilot models (Mistral-7B, Llama-3.1-8B-Instruct). Per family: the original verb plus the kept candidates with the highest and lowest mean commitment, among candidates that are garden paths with the original continuation (error > 0.5 nats in both pilot models), and only if high and low differ by ≥ 1 nat. **61 of 79 families selected.** `selected_v1.jsonl`, `pilot_probes.csv`.
4. Continuations: the E006 variants (original or naturalness ≥ 3, ≥ 3 per family), unchanged.

**Manipulation checks (pilot models, computed before this card):**

| check | Mistral-7B | Llama-3.1-8B-Instruct |
|---|---|---|
| commitment, high minus low verb (median) | 3.45 nats; ≥ 1 nat in 97% of families | 3.61 nats; 98% |
| error SD across continuations within a verb (median) | 1.42 nats | 1.58 nats |
| common support: high-verb errors inside the low verb's range (median) | 50% | 62% |
| within-family r(commitment, error) (median) | +0.17 | +0.19 |

## Design
Per family: 3 verbs × K continuations (K = 3–9). Cells GP#v#k and CUE#v#k for every verb and continuation; NB#k and NC#k (E006's intransitive verb, fixed per family) for every continuation. Probes give each model's own commitment per verb and error per verb × continuation. Spec: `spec.jsonl`, 2,984 lines (sha256 6e733db2…; `make_spec.py` 314e06e0…, `selected_v1.jsonl` 755b81eb…). Targets: E006's 45-family subset. Scoring: `research/tools/prime_run.py` (bf16, as E002/E006).

Models: Pythia-1.4B, Pythia-2.8B, Llama-3.2-3B, Mistral-7B, Qwen2.5-7B, Llama-3.1-8B-Instruct, Qwen3-8B-Base, Qwen2.5-32B; Llama-3.1-70B if available. The two pilot models were used only for material selection on probe values, never on priming outcomes.

## Analysis (frozen)
- Pair-level interaction score per (family, verb, continuation, target): `a = GP#v#k − CUE#v#k − NB#k + NC#k`, on L and on S (= −lpD).
- Predictors, per model: commitment c(v) and error e(v, k) from the model's own probes, centred within family (so that only the manipulated variation enters) and divided by their pooled within-family SD.
- Mixed model (lme4): `a ~ c + e + (1 + c + e | family) + (1 | target) + (1 | family:k:target)`. The last term absorbs the NB/NC term shared by the three verbs of a continuation (raised in the GPT review: the derived residues of one continuation are not independent).
- Per model and measure: coefficients of c and e with Satterthwaite intervals.

## Predictions (frozen)
- **P1 (commitment, residual activation):** coefficient of c on L > 0 with interval above 0 in the majority of models.
- **P2 (error, error-driven learning):** coefficient of e on S < 0 with interval below 0 in the majority of models (replicating E006 with new verbs).
- **P3 (both at once):** P1 and P2 hold in the same model in the majority of models.
- Exploratory, reported whatever they are: c on S, e on L.

## Decision table
- P1 confirmed: commitment has within-family causal support; the two effects are both manipulated, which goes into the main text.
- P1 not confirmed with P2 confirmed: commitment remains correlational; reported as such.
- Both not confirmed: the materials are not informative; reported, no further rescue analyses.

## After run
Coverage, failures and all numbers are added below, whatever they are.
