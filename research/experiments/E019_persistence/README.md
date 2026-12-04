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
