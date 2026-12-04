# E019 (X2): How long do the two after-effects of a reanalysis last?

**Status:** card frozen 2026-12-04, before any E019 run. Part of `research/STORY_PLAN_2026-12-04.md` (X2).

## Question
A garden-path prime leaves a residue of the abandoned analysis (raised object attachment, read from the noun-phrase states) and an adaptation toward the resolved analysis (scaling with the disambiguation error, read from the main-clause states; on S the two oppose each other, `research/analysis/patching_2x2.py`). All earlier measurements put the target right after the prime. Theories of priming make different claims about duration: abstract structural priming in humans persists over several intervening sentences, whereas transient activation decays quickly (Bock & Griffin 2000; Hartsuiker et al. 2008). In a transformer the earlier states stay readable through attention, so any decay has to come from how later positions are read, not from the states fading. Both a decay and its absence are informative.

## Design
- Materials: the 93 discovery families, primes GP, CUE, NB, NC (texts from E002), targets as in E002.
- Between prime and target, k intervening copular sentences, k ∈ {0, 1, 2, 4, 8} (`make_spec.py`, pool of 32 sentences without a transitive verb, a subordinate clause or a comma). Three filler sets per family (different random orders, nested over k). All four primes of a family receive the same sentences.
- Spec: `spec.jsonl`, 4,836 lines, sha256 a7d98176…; generator sha256 c09a25ec….
- Scoring: `research/tools/prime_run.py` as in E002 (L = log-odds of object attachment, S = −lpD), environment gp-score (transformers 4.57.1).
- Models: Pythia-1.4B, Pythia-2.8B, Llama-3.2-3B, Mistral-7B, Qwen2.5-7B, Llama-3.1-8B-Instruct, Qwen3-8B-Base, Gemma-2-9B, Qwen2.5-32B (bf16). Llama-3.1-70B if time allows.

## Measures
- **Residue at distance k**, R(k): verb × comma interaction on L, from the pair-level mixed model of `research/analysis/lmm` (crossed random intercepts for prime and target families, plus filler set), per model and k.
- **Adaptation at distance k**, D(k): the effect of the prime's garden-path strength on the residue on S (family-level predictor model `items_S`, standardized), per model and k.
- Persistence of each: retained fraction at k = 8 relative to k = 0, R(8)/R(0) and D(8)/D(0), with two-way bootstrap intervals over prime and target families (1,000 draws, seed 0), and a decay slope over log2(k + 1) in a mixed model across k.

## Competing outcomes (frozen; each is reported if it occurs)
1. **Residue decays faster than adaptation**: R(8)/R(0) < D(8)/D(0), interval of the difference below 0, in the majority of models. (Activation-like residue, learning-like adaptation, as in the human literature.)
2. **Both decay alike**: difference interval includes 0 and both retained fractions < 0.8 in the majority.
3. **Adaptation decays faster**: difference interval above 0 in the majority.
4. **Both persist**: both retained fractions ≥ 0.8 in the majority (states remain readable over the distance tested).
Mixed patterns across models are reported model by model.

## Checks and failure conditions
- Filler sets: the three sets give the same classification in the majority of models; otherwise the result is reported as filler-dependent.
- Filler self-priming: the change of L and S after NC (the unambiguous control) with k is reported; it cancels in the contrast but is shown.
- Measurement asymmetry: R and D are different readouts. A follow-up (P2 in the story plan) measures both contributions on the same readout with E013-style patching at k ∈ {0, 2, 8} in two models, after the behavioural result is in.

## Decision table
- Outcome 1 or 3: the two after-effects differ in persistence; the paper gains a dynamics section.
- Outcome 2 or 4: they share their persistence; reported as such, which bears on whether the human activation/learning distinction maps onto these models.
- Failed filler-consistency check: the result is not interpreted beyond description.

## After run
Coverage, failures and all numbers are added below, whatever they are.

### E019 results (9 models, 2026-12-05; `analyze.py`, `results/gp/E019_summary.csv`, `results/gp/E019_sets.csv`)

**Coverage.** All nine planned models scored all 4,836 spec lines (1,701,648 target items each); Qwen2.5-32B in bf16 on two GPUs (28,464 s). Llama-3.1-70B was not run. No failures.

**Deviations from the card, stated before reading the classification.**
- R(k) is computed as the mean over prime and target families of the family-level interaction (filler sets averaged within a pair), and D(k) as the least-squares slope across prime families, as in `analyze.py` (written before the run), not from the pair-level mixed model the card names. In this fully crossed, balanced design the two give the same point estimate of the contrast; the intervals come from the frozen two-way bootstrap.
- The decay slope over log2(k + 1) in a mixed model was not fitted. The frozen outcomes are defined on the retained fractions, which are reported in full.
- `analyze.py` globbed every `*.scores.csv.gz` in `results/gp/E019/`, which after E019b also matched the `__patch` files; it now skips them (no other change).

**Residue and adaptation at k = 0 and k = 8** (95% intervals):

| model | R(0) | R(8) | R(8)/R(0) | D(0) | D(8) | D(8)/D(0) | difference R_ret − D_ret |
|---|---|---|---|---|---|---|---|
| Pythia-1.4B | 0.46 [0.32, 0.59] | 0.38 [0.29, 0.48] | 0.83 [0.71, 1.00] | −0.13 [−0.25, −0.01] | −0.06 [−0.16, 0.04] | 0.45 [−0.97, 0.93] | +0.38 [−0.16, +1.88] |
| Pythia-2.8B | 0.47 [0.32, 0.63] | 0.37 [0.28, 0.46] | 0.77 [0.63, 0.97] | −0.19 [−0.32, −0.07] | −0.10 [−0.20, −0.00] | 0.50 [0.01, 0.83] | +0.27 [−0.09, +0.82] |
| Llama-3.2-3B | 0.82 [0.63, 1.03] | 0.66 [0.50, 0.83] | 0.80 [0.68, 0.94] | −0.32 [−0.46, −0.20] | −0.21 [−0.37, −0.07] | 0.65 [0.29, 1.01] | +0.15 [−0.22, +0.53] |
| Mistral-7B | 0.86 [0.64, 1.09] | 0.57 [0.37, 0.77] | 0.66 [0.53, 0.78] | −0.16 [−0.31, −0.03] | −0.08 [−0.23, 0.04] | 0.49 [−0.73, 1.10] | +0.16 [−0.48, +1.38] |
| Qwen2.5-7B | 0.91 [0.67, 1.17] | 1.04 [0.78, 1.32] | 1.14 [0.99, 1.32] | −0.17 [−0.31, −0.03] | −0.12 [−0.28, 0.04] | 0.69 [−0.52, 1.49] | +0.46 [−0.37, +1.58] |
| Llama-3.1-8B-Instruct | 1.09 [0.87, 1.36] | 0.79 [0.56, 1.05] | 0.72 [0.61, 0.84] | −0.23 [−0.37, −0.08] | −0.23 [−0.40, −0.09] | 1.02 [0.61, 1.79] | −0.30 [−1.12, +0.14] |
| Qwen3-8B-Base | 0.97 [0.69, 1.25] | 0.41 [0.31, 0.51] | 0.43 [0.32, 0.57] | −0.23 [−0.52, 0.00] | +0.01 [−0.09, 0.10] | −0.04 [−1.08, 0.70] | +0.46 [−0.25, +1.55] |
| Gemma-2-9B | 0.55 [0.37, 0.76] | 0.53 [0.37, 0.70] | 0.97 [0.77, 1.20] | −0.22 [−0.42, −0.03] | −0.21 [−0.39, −0.04] | 0.93 [0.20, 2.32] | +0.04 [−1.32, +0.81] |
| Qwen2.5-32B | 0.61 [0.40, 0.83] | 0.69 [0.49, 0.90] | 1.14 [0.95, 1.44] | −0.19 [−0.32, −0.08] | −0.25 [−0.42, −0.11] | 1.33 [0.75, 2.28] | −0.19 [−1.15, +0.41] |

R(k) for k = 0, 1, 2, 4, 8 and D(k) at all distances are in the summary file. The residue is reliably positive at k = 8 in 9/9 models; the adaptation slope is reliably negative at k = 0 in 8/9 (Qwen3-8B-Base's upper bound is 0.001) and at k = 8 in 5/9 (Gemma-2-9B, Llama-3.1-8B-Instruct, Llama-3.2-3B, Pythia-2.8B, Qwen2.5-32B). Median retained fraction: 0.80 for the residue, 0.65 for the adaptation.

**Classification against the frozen outcomes.**
- Outcome 1 (residue decays faster, difference interval below 0): 0/9.
- Outcome 3 (adaptation decays faster, difference interval above 0): 0/9.
- Outcome 2 (difference interval includes 0, both retained fractions < 0.8): 3/9 (Mistral-7B, Pythia-2.8B, Qwen3-8B-Base).
- Outcome 4 (both retained fractions ≥ 0.8): 2/9 (Gemma-2-9B, Qwen2.5-32B).
- Neither 2 nor 4: residue ≥ 0.8 with adaptation < 0.8 in 3/9 (Llama-3.2-3B at 0.802, Pythia-1.4B, Qwen2.5-7B), the reverse in 1/9 (Llama-3.1-8B-Instruct).

**Frozen outcome: none holds in the majority, so the result is mixed and reported model by model.** The difference interval includes 0 in all nine models, so no model shows the two after-effects decaying at different rates, and the adaptation intervals are wide (several span 0 to above 1). How much of each after-effect survives eight sentences varies by model, from under half (Qwen3-8B-Base) to all of it (Gemma-2-9B, Qwen2.5-7B, Qwen2.5-32B for the residue).

**Filler-set check:** the three filler sets give the same threshold category (both ≥ 0.8, both < 0.8, residue only, adaptation only; point estimates) in 7/9 models. The two exceptions sit at the 0.8 threshold (Llama-3.2-3B residue 0.80–0.81; Qwen2.5-7B adaptation 0.60–0.81). The check passes.

**Filler self-priming (NC, change from k = 0 to k = 8):** L falls by 0.5–1.6 in seven models and is unchanged in Pythia-1.4B and Qwen3-8B-Base; S changes between −2.84 (Gemma-2-9B) and +0.15. These shifts cancel in the verb × comma contrast.

**Reading.** No model shows a reliable difference in how long the two after-effects last, though the adaptation intervals are wide; E019b finds no difference on a common readout in two models (outcome 3). The paper reports E019 as mixed with no difference in decay rate in any model, and states retention model by model rather than as a single fraction.

---

## E019b: both contributions on the same readout at distance k (frozen 2026-12-04, before any E019b run)

**Why:** in E019, the residue (R, on L) and the adaptation (D, an error slope on S) are different readouts, and D is noisy (wide intervals in the first five models). E013 showed that on S the noun-phrase states raise the residue and the main-clause states lower it (9/9 each). E019b measures both contributions on S at each distance with E013's patching, so their persistence is compared on one readout.

**Design:** `run_patch.py`. Models: Llama-3.1-8B-Instruct and Mistral-7B (fp32), all 93 discovery families, k ∈ {0, 2, 8} intervening sentences (filler set 1 of `make_spec.py`). E013's recipient/donor pairs (GP←CUE, NB←NC) and cells none / NP / MC / both, where the target reads counterfactual keys and values at the span and original ones elsewhere (including the fillers), plus a cell `all` (run A everywhere: the total effect of replacing the NP states, including what later positions relay). For k = 0 the cells reproduce E013 (checked on one family before the run).

**Measures:** on S and L, d_NP(k) = A_NP(k) − A_none(k), d_MC(k) = A_MC(k) − A_none(k), d_all(k) = A_all(k) − A_none(k), with A_cell(k) = (GP|cell − NB|cell) − (CUE − NC) at distance k. Persistence: ret_NP = d_NP(8)/d_NP(0), ret_MC = d_MC(8)/d_MC(0) on S, and their difference; two-way bootstrap over prime and target families (1,000 draws, seed 0).

**Competing outcomes (frozen):**
1. The adaptation contribution (MC) persists longer than the residue contribution (NP) on S: ret_MC − ret_NP > 0 with interval above 0 in both models.
2. The residue contribution persists longer: interval below 0 in both models.
3. No difference: interval includes 0 in at least one model; reported with both retained fractions.
Secondary: if d_NP shrinks with k while d_all does not, the noun phrase's influence is increasingly relayed by later positions rather than read directly.

### E019b results (2 models, 2026-12-05; `analyze_patch.py`, `results/gp/E019b_summary.csv`)

Effects on S of replacing each span (nats, 95% intervals), at k intervening sentences:

| model | contribution | k = 0 | k = 2 | k = 8 | retained at k = 8 |
|---|---|---|---|---|---|
| Llama-3.1-8B-Instruct | noun phrase (residue) | −0.83 [−0.96, −0.71] | −0.77 | −0.64 [−0.77, −0.52] | 0.77 [0.65, 0.89] |
| | main clause (adaptation) | +1.33 [+1.11, +1.55] | +1.13 | +0.88 [+0.64, +1.11] | 0.66 [0.55, 0.77] |
| Mistral-7B | noun phrase (residue) | −0.55 [−0.66, −0.46] | −0.37 | −0.35 [−0.43, −0.27] | 0.63 [0.53, 0.73] |
| | main clause (adaptation) | +0.93 [+0.74, +1.11] | +0.64 | +0.55 [+0.37, +0.72] | 0.59 [0.47, 0.70] |

Difference ret_MC − ret_NP: Llama −0.10 [−0.25, +0.04]; Mistral −0.04 [−0.18, +0.08].

**Frozen outcome: 3 (no difference) in both models.** On the same readout, both contributions decline over the first sentences and keep 59–77% of their size after eight intervening sentences, where both are still reliable. The net effect of replacing the noun phrase and recomputing everything after it (`all`) stays near zero on S at every distance, the two contributions cancelling as at k = 0.
Secondary: on L, `all` shrinks with k in step with the direct noun-phrase effect, so there is no sign that the noun phrase's influence is increasingly relayed by later positions.
