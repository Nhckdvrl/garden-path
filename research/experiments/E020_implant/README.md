# E020 (X3): Is the noun phrase's object-analysis state sufficient for the residue? Implant patching

**Status:** card frozen 2026-12-04, before any E020 run. Part of `research/STORY_PLAN_2026-12-04.md` (X3).

## Question and why E013 is not enough
E013 replaced the garden-path prime's noun-phrase states with subject-analysis states (from CUE) and the residue disappeared, and replacing the main-clause states did the opposite on S (2 x 2 analysis, `research/analysis/patching_2x2.py`). That shows the NP states are **necessary**. It does not show they are **sufficient**: a sentence that never went through the object analysis might not acquire a residue from those states alone.

## Design
Reverse the direction of E013. The recipient is the comma prime CUE (*While the man hunted, the deer ran into the woods.*), whose noun phrase was read as a subject from the start. Its noun-phrase states are replaced, at every layer, with the states of the same tokens in GP, which were computed under the object analysis. The rest of the prime is recomputed (run A) as in E013.

Cells, using E013's key-value mixing (target reads patched keys and values at the span, original elsewhere):
- `CUE|none`;
- `CUE|NP`: implanted noun-phrase states, CUE's own main-clause states (primary cell);
- `CUE|MC`: main-clause states recomputed after the implant;
- `CUE|both`.

The same procedure with NB states implanted into NC (comma-less subject-analysis states into the comma control) estimates what implanting comma-less states does by itself; the design subtracts it, as E013's NB/NC pair did. Unpatched GP and NB are scored too, so that each model's garden-path residue is available on the same run.

Measures: L and S (= −lpD), as in E013. Same 93 discovery families and targets as E013.

**Implant effect** on measure X: `E_X = (CUE|NP − CUE|none) − (NC|NP − NC|none)`, the change in the comma prime's priming when it reads object-analysis noun-phrase states, beyond implanting comma-less states. `E_X` enters the residue with a minus sign (CUE is subtracted in the verb × comma contrast), so the residue after implanting is `A_impl = A_none − E_X`. Reported as the absolute effect in nats and as the fraction of the garden-path residue it reproduces, `E_X / A_none` with A_none = (GP − NB) − (CUE − NC) from the same run.

Models: the nine E013 models (Pythia-1.4B, Pythia-2.8B, Llama-3.2-3B, Mistral-7B, Qwen2.5-7B, Llama-3.1-8B-Instruct, Qwen3-8B-Base, Qwen2.5-32B, Llama-3.1-70B), same dtypes as E013 (fp32 up to 8B, bf16 for 32B and 70B). Two-way bootstrap over prime and target families (1,000 draws, seed 0).

## Competing predictions (frozen)
- **Sufficiency (NP states carry the object analysis):** E_L > 0 with interval above 0 in the majority of models, and E_L reproduces at least half of the garden-path residue (E_L / A_none ≥ 0.5) in the majority. On S, implanting the NP states raises S (E_S > 0) in the majority, the direction of the residue component found in E013.
- **Insufficiency (the residue needs the garden-path episode as a whole):** E_L ≤ 0 or its interval includes 0 in the majority.
- Intermediate outcomes (E_L > 0 but < 0.5 of A_none) are reported as partial sufficiency.

## Controls and failure conditions
- NB→NC implant (subtracted in the design).
- NP token-count mismatch between donor and recipient: family skipped and counted, as in E013 (expected 0, the NP tokens are identical).
- The secondary cell `CUE|both` shows whether the main-clause states recomputed after the implant add to the effect.

## Decision table
- Sufficiency confirmed → the paper can state that the noun phrase's object-analysis states are necessary and sufficient for the residue (§5 of the story plan).
- Insufficiency → the residue requires states built over the whole garden-path episode; reported as such, and the necessity result stands alone.

## After run
Coverage, mismatches, failed cells and all numbers are added below, whatever they are.

## Results (9 models, 2026-12-05; `analyze.py`, `results/gp/E020_summary.csv`)

| model | A_none (L) | E_NP (L) | E_NP / A_none | E_NP (S) | E_MC (S) |
|---|---|---|---|---|---|
| pythia-1.4b | +0.46 [+0.33, +0.59] | +0.12 [+0.06, +0.18] | +0.26 [+0.16, +0.33] | +0.20 [+0.17, +0.24] | -0.35 [-0.44, -0.25] |
| pythia-2.8b | +0.49 [+0.34, +0.65] | +0.11 [+0.05, +0.18] | +0.22 [+0.12, +0.32] | +0.33 [+0.27, +0.40] | -0.40 [-0.52, -0.28] |
| llama3.2-3b | +0.82 [+0.62, +1.03] | +0.24 [+0.14, +0.34] | +0.29 [+0.19, +0.38] | +0.69 [+0.57, +0.84] | -0.77 [-0.94, -0.61] |
| mistral-7b | +0.86 [+0.64, +1.09] | +0.33 [+0.24, +0.43] | +0.39 [+0.30, +0.50] | +0.83 [+0.67, +1.00] | -0.65 [-0.80, -0.50] |
| qwen2.5-7b | +0.90 [+0.66, +1.16] | +0.61 [+0.49, +0.75] | +0.68 [+0.54, +0.88] | +1.12 [+0.93, +1.32] | -0.64 [-0.77, -0.53] |
| llama3.1-8b-instruct | +1.09 [+0.87, +1.36] | +0.47 [+0.34, +0.60] | +0.43 [+0.34, +0.53] | +1.39 [+1.14, +1.67] | -0.71 [-0.87, -0.57] |
| qwen3-8b-base | +0.95 [+0.68, +1.22] | +0.14 [-0.08, +0.36] | +0.15 [-0.10, +0.33] | +1.66 [+1.38, +1.97] | -0.82 [-1.01, -0.67] |
| qwen2.5-32b | +0.61 [+0.40, +0.83] | +0.67 [+0.51, +0.84] | +1.10 [+0.82, +1.52] | +1.27 [+1.08, +1.47] | -0.76 [-0.90, -0.62] |
| llama3.1-70b | +0.52 [+0.34, +0.71] | +0.56 [+0.44, +0.69] | +1.08 [+0.82, +1.53] | +1.32 [+1.10, +1.56] | -0.68 [-0.83, -0.54] |

**Frozen predictions:**
- Sufficiency on L (E_L > 0 with interval above 0 in the majority): **8/9, confirmed.**
- E_L / A_none ≥ 0.5 in the majority: **3/9 (Qwen2.5-7B 0.68, Qwen2.5-32B 1.10, Llama-3.1-70B 1.08), not confirmed**; the remaining models reproduce 0.15–0.43 of the residue. Classified as **partial sufficiency**, full in the two largest models.
- E_S > 0 in the majority: **9/9, confirmed.**

**Reading:** implanting the object-analysis noun-phrase states into a sentence that never took the object analysis produces a residue in production in 8/9 models, and all of it in the 32B and 70B models, the models in which E013 found the residue read entirely from the noun phrase (ρ_NP ≈ 0.01). On S the implant reproduces both traces: the implanted noun phrase raises S (9/9) and the main-clause states recomputed after the implant lower it (9/9), the mirror image of E013. The noun-phrase states are necessary for the residue (E013) and sufficient for it in proportion to how completely a model reads the residue from them.
