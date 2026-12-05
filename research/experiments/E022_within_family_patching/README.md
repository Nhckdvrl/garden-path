# E022: Does the manipulated commitment load on the noun phrase and the manipulated error on the main clause?

**Status:** card frozen 2026-12-05 before any E022 run. Follows E021 (between-family analysis of E013/E020), where the error loaded on the main-clause (MC) contribution on S in 9/9 models but the verb-level commitment did not load on the noun-phrase (NP) contribution (1/9). Between families, commitment varies with many properties of the family; E018's verb manipulation changes it within a family by about 3.5 nats.

## Design
- Materials: E018 (`research/experiments/E018_commitment_error/spec.jsonl`): 61 families × 3 verbs (original, high- and low-commitment candidate) × 3–9 continuations k; intransitive controls NB#k / NC#k per continuation. Targets: E006's 45-family subset, content-disjoint as in E018.
- Patching as E013 (`run.py` functions): recipient GP#v#k with donor CUE#v#k, and NB#k with donor NC#k; the NP states are replaced at every layer and the rest is recomputed (run A). Cells read by the target: none, NP (counterfactual NP keys/values, original MC), MC (counterfactual MC, original NP). CUE#v#k and NC#k are scored unpatched.
- Models (fp32): Llama-3.1-8B-Instruct, Mistral-7B, Qwen2.5-7B, Llama-3.2-3B. Commitment and error from each model's E018 probes.

## Measures
Per (family, verb v, continuation k, target): A_cell = (GP#v#k|cell − NB#k|cell) − (CUE#v#k − NC#k); NP contribution c_NP = A_none − A_NP; MC contribution c_MC = A_none − A_MC. Model, as E018: `y ~ cz + ez + (1 + cz + ez | family) + (1 | target) + (1 | family:k:target)` with cz, ez centred within family and scaled by the pooled within-family SD.

## Predictions (frozen)
- **W1 (commitment → NP):** cz raises c_NP on S, interval above 0, in the majority of models (≥ 3/4).
- **W2 (error → MC):** ez lowers c_MC on S, interval below 0, in the majority of models.
- **W3:** cz raises c_NP on L in the majority of models.
- Check: A_none reproduces E018's behavioural coefficients (commitment on L and S positive, error on S negative) in these models.
Exploratory: cross terms (cz on c_MC, ez on c_NP).

## Decision table
- W1 and W2 confirmed: the two manipulated properties of the prime load on the two positions; the behavioural and mechanistic chains are linked causally.
- W2 only: the error is converted into adaptation at the MC; the commitment acts on the residue through other positions or through the NP × MC interaction. Reported as such.
- Neither: reported; no rescue analyses.

## After run
(added below)

### Run notes
- 2026-12-05 09:56: first launch failed before any scoring (zsh did not split the launch arguments); relaunched 10:03.
- 10:35: the three 8B runs were stopped (no output written) and restarted in two shards each (`--shard/--nshards`, families interleaved by index), shard 0 on fvcrc10 GPUs 0–2 and shard 1 on fvcrc13 GPUs 0–2; Llama-3.2-3B ran unsharded on fvcrc10 GPU 3. All runs completed by 12:25 with no NP-length mismatches. `analyze.R` merges the shards.

### Results (4 models, 2026-12-05; `analyze.R`, `results/gp/E022_summary.csv`)

t values of the within-family coefficients (cz, ez per pooled within-family SD):

| outcome | term | Llama-3.1-8B-I | Llama-3.2-3B | Mistral-7B | Qwen2.5-7B | median est | reliable |
|---|---|---|---|---|---|---|---|
| net S | commitment | 5.9 | 3.8 | 3.8 | 4.3 | +0.19 | 4/4 + |
| net S | error | −4.8 | −5.2 | −4.2 | −4.1 | −0.15 | 4/4 − |
| net L | commitment | 7.9 | 2.7 | 6.4 | 5.4 | +0.34 | 4/4 + |
| c_NP S | commitment | 2.5 | 0.8 | −0.2 | 2.0 | +0.01 | 2/4 + |
| c_NP L | commitment | 4.0 | −0.2 | 3.1 | 1.7 | +0.06 | 2/4 + |
| c_MC S | error | −7.1 | −6.8 | −5.3 | −5.5 | −0.17 | 4/4 − |
| c_MC S | commitment | 2.0 | 1.4 | 2.6 | 2.4 | +0.08 | 3/4 + |
| c_MC L | commitment | 6.4 | 4.2 | 6.8 | 5.9 | +0.24 | 4/4 + |
| c_MC L | error | −3.0 | −1.2 | −2.3 | −3.4 | −0.08 | 3/4 − |
| c_NP S | error | 1.5 | −0.5 | 1.7 | 1.4 | +0.01 | 0/4 |

- Check: the net residue reproduces E018 in these models (commitment + on L and S, error − on S, 4/4 each).
- **W1 (commitment → NP on S): 2/4, not confirmed.**
- **W2 (error → MC on S): 4/4, confirmed.** The main clause's contribution changes with the error by −0.17 per SD, as much as the net residue (−0.15): within families the error effect on S is carried by the main clause.
- **W3 (commitment → NP on L): 2/4, not confirmed.**
- **Frozen outcome: "W2 only".** Exploratory: the commitment raises the main clause's contribution on L in 4/4 (median +0.24 of the +0.34 net effect), so most of the commitment's effect on L also runs through the positions after the disambiguation. The noun phrase carries the abandoned analysis itself (mean contribution 0.72 on L, 0.61 on S), but not, in most models, the extra residue that a more strongly committing verb produces.
