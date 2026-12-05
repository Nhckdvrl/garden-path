# E021: Do the prime's commitment and error load on different positions? (analysis of existing E013/E020 data)

**Status:** predictions written 2026-12-05 before any of these regressions were fitted. No new model runs. Prompted by the 2026-12-05 GPT review (link the behavioural chain E018 with the mechanism chain E013/E020).

## Question
E018 shows that the commitment to the abandoned analysis raises the residue and the disambiguation error lowers it. E013/E020 show that the noun-phrase (NP) states raise the residue and the main-clause (MC) states lower it on S. If the two chains describe one process, the commitment should set how much the NP states contribute and the error how much the MC states contribute.

## Data
E013 removal and E020 implant scores (`results/gp/E013/<model>.scores.csv.gz`, `<model>__implant.scores.csv.gz`), 9 models, 93 discovery prime families × their targets; family predictors from each model's E002 probes, as in the paper's between-family analysis (commit = lp(" the") − lp(","), err = lp(w|CUE) − lp(w|GP), standardized per model).

## Measures (pair level, prime family × target family)
- Removal: A_cell = (GP|cell − NB|cell) − (CUE − NC). NP contribution c_NP = A_none − A_NP, MC contribution c_MC = A_none − A_MC.
- Implant: E_NP = (CUE|NP − CUE|none) − (NC|NP − NC|none), E_MC likewise.
- Model per contribution, measure (S, L) and model: `c ~ commit + err + (1 | prime) + (1 | target)` (lme4), as the paper's `items` analysis.

## Predictions
- **M1:** commitment raises the NP contribution on S (removal c_NP, coefficient > 0) in the majority of models.
- **M2:** error makes the MC contribution on S more negative (removal c_MC, coefficient < 0) in the majority of models.
- **M3:** the same two relations hold for the implant (E_NP with commit > 0, E_MC with err < 0) in the majority.
- Exploratory: the cross terms (commit on MC, err on NP), and L.
"Holds" = 95% interval excludes 0 in the predicted direction.

## Results
(added below after the fits)

### Results (9 models, 2026-12-05; `analyze.R`, `results/gp/E021_summary.csv`)

Coefficients per SD of the family predictor (nats); counts = 95% interval excludes 0 in that direction. Exploratory rows added after the first fit: `net` (A_none) and `rem_both` (A_none − A_both).

| measure | contribution | commitment: median, + / − | error: median, + / − |
|---|---|---|---|
| S | removal NP | 0.00, 1 / 0 | +0.08, 5 / 0 |
| S | removal MC | +0.09, 1 / 0 | **−0.50, 0 / 9** |
| S | implant NP | −0.03, 2 / 0 | **+0.18, 9 / 0** |
| S | implant MC | −0.05, 0 / 1 | **−0.16, 0 / 7** |
| S | net (A_none) | 5 / 0 | 0 / 8 |
| L | removal NP | +0.01, 0 / 0 | **+0.12, 8 / 0** |
| L | removal MC | +0.17, 5 / 0 | −0.07, 1 / 4 |
| L | implant NP | −0.05, 0 / 0 | +0.13, 6 / 0 |
| L | net (A_none) | 6 / 0 | 4 / 0 |

- **M1 (commitment raises the NP contribution on S): 1/9, not confirmed.**
- **M2 (error makes the MC contribution on S more negative): 9/9, confirmed** (median −0.50 nats per SD; the NP contribution rises by +0.08, so the net error effect on S is carried by the MC).
- **M3 (implant): E_MC with error 7/9 confirmed; E_NP with commitment 2/9 not confirmed.**
- Not predicted: the error raises the NP contribution (S 5/9 removal, 9/9 implant; L 8/9 removal). The error at the disambiguation (surprisal of the main-clause word after the comma-less vs comma prefix) also indexes how firmly the object analysis is held at the end of the noun phrase.
- Commitment at the verb predicts the net residue (S 5/9, L 6/9) but not the NP or MC contribution taken alone; where it acts is not localized by this between-family analysis. E022 tests it within families.
