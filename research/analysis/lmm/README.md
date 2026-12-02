# Mixed-effects analyses (2026-12-02)

The behavioural results of the paper are analysed as a verb × comma factorial design with linear mixed-effects
models (lme4), replacing the earlier difference contrast A = (GP − NB) − (CUE − NC) with two-way bootstrap intervals
and DerSimonian–Laird pooling. With ±0.5 coding the verb:comma coefficient equals A, so no estimate changes in
substance. The paper before this change is kept in `archive/paper_2026-12-02_before_lmm/` and under the git tag
`paper-v1-bootstrap`.

- `lmm.R <analysis> <model>...` fits one analysis (see the header for the analysis names) and writes
  `results/gp/LMM/<analysis>__<model>.csv` (or `<analysis>.csv` for fits across models).
- `run_queue.sh <jobfile> <n>` / `run_pooled.sh <jobfile> <n>` run job lists ("analysis model" per line, or
  "analysis model1 model2 ..." for fits across models) with single-threaded R from a snapshot of `lmm.R`
  (Rscript reads its script lazily, so editing `lmm.R` during a run breaks running jobs).
- `../figures.R` draws the statistical figures from these tables.
- `summarize.py` writes `paper/tables/lmm_models.csv`, `paper/tables/lmm_pooled.csv` and
  `paper/tables/residue_sets.tex` and `paper/tables/glance.tex` (Table 2), and prints the numbers quoted in the paper.

Environment: conda env `gp-lmm` (R 4.4.3, lme4 2.0.6, lmerTest, data.table; Python with pandas for the summary).

Checks:
- The full 2 × 2 model with maximal random effects and the pair-level model on interaction scores agree in all 90
  fits (|Δ estimate| ≤ 0.002 nats, standard errors within 6%, identical significance).
- Per-model significance agrees with the earlier bootstrap in all 68 model × item-set cells of the residue on L.

Pre-registered outcomes (paper Table 4) remain evaluated with the analysis registered at the time.
