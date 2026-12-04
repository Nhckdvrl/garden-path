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
