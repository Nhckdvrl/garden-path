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
