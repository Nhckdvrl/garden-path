# E024: Does the expectation held at the end of the noun phrase explain what the noun phrase carries?

**Status:** card frozen 2026-12-05 before any E024 run. Prompted by the 2026-12-05 GPT review of E021/E022.

## Question
E021/E022: the verb-level commitment (object expectation right after the verb, before the noun phrase) hardly predicts the noun phrase's contribution, whereas across families the disambiguation error does (removal on L 8/9, implant on S 9/9). The noun-phrase states are computed while reading the noun phrase, so the relevant quantity may be the object analysis still held at the end of the noun phrase, which the verb-level measure misses and the cross-family error partly reflects.

## Measure
NP-end object expectation (per family and model): `npend = log P("," | While s v NP) − log P("," | While s v, NP)`. Under the object analysis the subordinate clause is complete after the noun phrase and a comma is expected; with the comma after the verb the noun phrase begins the main clause and a comma right after it is not expected. Same words in both prefixes. Computed with exact next-token log-probabilities (`run.py`), bf16, for the nine E013 models.

## Analysis (`analyze.R`, extends E021)
Per model, contribution (E013 removal c_NP, c_MC; E020 implant E_NP, E_MC) and measure (S, L): `c ~ commit + npend + err + (1 | prime) + (1 | target)`, predictors standardized per model.

## Predictions (frozen)
- **N1:** npend raises the noun phrase's removal contribution (interval above 0) on L in the majority of the nine models, and on S in the majority.
- **N2:** with npend in the model, the error still lowers the main clause's removal contribution on S (interval below 0) in the majority.
- **N3 (descriptive):** across families, npend correlates more with the error than the verb-level commitment does (median Pearson r over models).

## Decision
- N1 confirmed: the noun phrase carries the analysis as held at its end; the verb-level bias is an early proxy. Reported in §6 as the measure of what the noun phrase retains.
- N1 not confirmed: the noun phrase's contribution is not set by either expectation measure; reported in the appendix.

## After run
(added below)
