# Figure 1 design references (2026-12-05)

Research note only. Images are in `research/figure_refs/` (SVGs rendered to PNG); every figure was viewed before being described.

## What strong figures share

1. **Text is the substrate.** Tokens are real typography; the model is reduced to a bar, a column or a few nodes.
2. **One accent per idea.** Everything else is light grey, with no per-layer shading.
3. **One or two long curved arcs carry the story.** There are few short arrows between neighbouring cells.
4. **The result is embedded** as a micro-plot or a number next to the schematic.

Our draft breaks rules 2 and 3. It has about 60 identical cells, layer gradients and many short grey arrows: the IOI or ROME grid without their reason for having one.

## References

**1. Meng et al. 2022, ROME — NeurIPS — arxiv.org/html/2202.05262, Fig. 1** (`meng2022_rome_fig1.png`)
- Two token × layer grids (clean and corrupted runs) sit above three heatmaps.
- States are purple circles, attention red squares and MLPs green diamonds. One wide translucent purple arc "patches" a state across the two grids.
- Dense; a full grid is justified only when every cell is measured.
- *Borrow:* one translucent transplant arc, with the result directly underneath.

**2. Wang et al. 2023, IOI — ICLR — arxiv.org/html/2211.00593, Fig. 1** (`wang2023_ioi_fig1.png`)
- A token × layer grid sits beside miniature path-patching and knock-out sketches.
- Role tags (IO, S1, END) are flat highlighter blocks. The circuit is orange and the rest grey; a prediction table (Mary 68.3 %) is the result.
- This is the archetype of our current look, so it is a warning.
- *Borrow:* flat tags on the critical words, and colour only on the cells that matter.

**3. Geva et al. 2023, Dissecting Recall — EMNLP — arxiv.org/html/2304.14767, Fig. 1** (`geva2023_dissecting_fig1.png`)
- Five columns of pale cells, with words in a large sans face below.
- Only three events are drawn, as smooth labelled ribbons: (A) MLP enrichment as green hexagons, (B) and (C) attention as purple trapezoids. One yellow cell marks the enriched subject, and whitespace dominates.
- *Borrow:* cells as context and curves as content; inline stage labels instead of circled numerals.

**4. McGrath et al. 2023, Hydra effect — arXiv (DeepMind) — arxiv.org/html/2307.15771, Fig. 1** (`mcgrath2023_hydra_fig1.png`)
- A black-ink residual schematic with gauge icons, then the same diagram after "ablate and measure change", with the downstream path in red-orange.
- On the right are two line plots, blue before ablation and red after, showing later layers compensating.
- It is the clearest published "opposing force cancels the intervention" Figure 1.
- *Borrow:* a recoloured before/after pair of one small diagram, with data as half the figure.

**5. Hanna & Mueller 2025, Incremental processing — NAACL — arxiv.org/html/2412.05353, Fig. 1** (`hanna_mueller2025_fig1.png`)
- Three numbered steps (purple discs) across the width. Each has a mini residual-stream sketch and a two-bar plot of p(,) versus p(was), red against blue, which flips between steps.
- The garden-path sentence is a plain baseline caption. Feature activations appear as highlighted monospaced text.
- *Borrow:* the flipping micro-bars are exactly the vocabulary for "masked versus revealed".

**6. Prakash et al. 2025, Lookbacks — arXiv — arxiv.org/html/2505.14685, Fig. 1** (`prakash2025_lookback_fig1.png`)
- A 4 × 5 grid of pale cells, but only three tokens are named, in italic.
- A thick teal arrow carries the payload, thin grey arcs carry the address and pointer, and a dashed arc shows the lookback. Two salmon cells mark where the flows meet.
- Only about 5 of 20 cells act, so it reads in seconds.
- *Borrow:* arrow weight ranks the flows; dashed lines mean retrieval.

**7. Wang et al. 2023, Label Words are Anchors — EMNLP best paper — arxiv.org/html/2305.14160**
- Fig. 1 (`wang2023_labelwords_fig1.png`): token columns per layer joined by hairlines whose opacity is the saliency. In the deep layer only two orange lines survive.
- Fig. 2 (`wang2023_labelwords_fig2.png`): demonstrations are flat pastel text strips, with blue "aggregation" arcs above them and orange "prediction" arcs.
- *Borrow:* line opacity as data (fading adaptation), and prompts as flat text strips.

**8. Todd et al. 2024, Function Vectors — ICLR — arxiv.org/html/2310.15213, Fig. 1** (`todd2024_fv_fig1.png`)
- Each prompt is one long, thin grey rounded bar standing for the whole network, with one small coloured square at the last position.
- One long red or blue arc carries that square into a second bar, a new prompt. Bold typewriter tokens sit underneath, and braces name the roles.
- *Borrow:* the closest structural match to "a later sentence reads the prime's cache"; layers disappear entirely.

**9. McDougall et al. 2024, Copy Suppression — BlackboxNLP — arxiv.org/html/2310.04625, Fig. 1** (`mcdougall2024_copysupp_fig1.png`)
- Token pills run along the top. A beige vertical band holds the residual stream as a ledger: "+ love", "+ war", "− love", "+ war".
- A dotted ⊕/⊜ rail labels the steps through "Correct prediction", and a large grey one-sentence takeaway completes it.
- *Borrow:* an additive ledger shows cancellation typographically.

**10. Jumelet, Zuidema & Sinclair 2024, Structural priming — Findings of ACL — arxiv.org/html/2406.04847, Fig. 1** (`jumelet2024_priming_fig1.png`)
- Priming-effect space is split into four pastel quadrants (balanced, skewed and inverse priming), with one-colour points, a regression line and a white star for the mean.
- Region names sit inside the plot, so there is no legend.
- *Borrow:* tinted, named regions ("masked", "revealed").

**11. Amouyal et al. 2025, Garden paths in humans and LMs — ACL 2025 — arxiv.org/html/2502.09307, Fig. 1** (`amouyal2025_gardenpath_fig1.png`)
- Our exact example sentence is coloured by condition, with speech-bubble P(Yes) values and large grouped bars.
- *Negative example:* the icons and printed values clutter it. Colouring a whole sentence by condition works, though.

**12. Li et al. 2024, Garden-path comprehension — arXiv — arxiv.org/html/2405.16042, Fig. 1** (`li2024_gardenpath_fig1.png`)
- A bracketed multicolour sentence, a clip-art head and two thought clouds.
- *Negative example:* reads as a slide; subscripted region brackets are compact.

## Three proposals (3.2 × 2.4 in)

All use 7–8 pt paper font, blue `#0072B2`, vermillion `#D55E00` and grey `black!35`, with no layer gradients and at most 4 drawn cells.

### A. "Cache bar and two threads" (FV + Lookback + Hydra)
- **Top band (0–0.9 in).**
  - One rounded bar, 3.0 × 0.16 in, filled `black!6`, labelled "prime (cache)".
  - Typewriter tokens below it: *the deer* in blue, *ran … woods* in vermillion.
  - Above the bar, a dashed blue arc hunted→deer, cut by a small vermillion tick at *ran*.
  - Two small squares in the bar: blue over *deer*, vermillion over *woods*.
- **Bottom band (1.0–2.4 in).**
  - Two later-sentence bars, labelled "next sentence" and "+8 sentences".
  - From each square, a long arc runs to the critical position of the later bar. In row 1 both arcs are 1.4 pt. In row 2 the blue arc stays at 1.4 pt and the vermillion arc drops to 0.5 pt at 40 % opacity.
  - Right of each bar, a 3-bar micro-plot: blue up, vermillion down, black net. Row 1 is tagged "masked" (net ≈ 0) and row 2 "revealed" (net > 0).
- **Why it isn't a grid:** one bar per context, and the story is two arcs.

### B. "Two curves over distance" (Hydra + Jumelet)
- **Top line:** the prime sentence in 8 pt serif, with *the deer* underlined in blue and *ran* boxed in vermillion. Two 0.06 in ribbons at 30 % opacity descend from these words into the plot.
- **Main panel (2.2 × 1.5 in).**
  - x-axis: sentences since the prime (0, 1, 2, 4, 8). y-axis: effect on a later garden path, with a zero line.
  - A blue residue curve above zero decays slowly. A vermillion adaptation curve below zero decays faster. A black net curve starts at about 0 and rises.
  - Pale regions are labelled "masked" and "revealed".
  - Use the real means, or label the curves as schematic.
- **Right gutter (0.8 in):** two one-line glosses, "abandoned analysis → object attachment ↑" and "error → adaptation → surprise ↓".
- **Why it isn't a grid:** no model is drawn; the finding is the picture.

### C. "Ledger" (Copy Suppression + Geva)
- **Left (1.3 in):** the prime as a vertical token list. Only *the deer* (blue) and *ran* (vermillion) carry a cell, and a Geva-style ribbon runs deer→ran to show the noun-phrase states being read into the adaptation.
- **Right (1.7 in):** a grey-ruled ledger with columns "next sentence" and "+8 sentences". Each column has three rows on a ⊕ rail:
  - "+ residue" in blue
  - "− adaptation" in vermillion
  - "= net" in bold black
- The net reads ≈ 0, then clearly > 0.
- **Why it isn't a grid:** cancellation becomes arithmetic, and the only internals drawn are one causal path.

**Recommendation:** use A if Figure 1 must show the cache mechanism, and B if the headline is the unmasking. Both reuse the current draft's masked/revealed micro-bars, which already follow the Hanna & Mueller pattern.
