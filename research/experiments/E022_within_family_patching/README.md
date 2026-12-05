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
