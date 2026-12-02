# Statistical figures of the paper (ggplot2; replaces paper_figures.py, 2026-12-02). Run from the repository root:
#   ~/miniconda3/envs/gp-lmm/bin/Rscript research/analysis/figures.R
#
# Conventions, fixed across figures:
# - colour has one meaning: blue (#0072B2) = residue of the abandoned analysis (noun phrase, object expectation),
#   vermillion (#D55E00) = adaptation to the resolved analysis (main clause, garden-path strength); grey = controls.
#   Okabe & Ito (2008) colours, checked for colour-vision deficiency with the dataviz validator.
# - estimates per model are plotted against parameter count on a log axis; model family is the point shape,
#   filled for base models and open for instruction-tuned or post-trained models.
# - theme_bw with grey facet strips, as in the psycholinguistic LM literature; Source Sans 3 drawn through showtext.
suppressMessages({library(ggplot2); library(patchwork); library(data.table); library(ggrepel)})
ROOT <- getwd()
R <- file.path(ROOT, "results/gp"); TAB <- file.path(ROOT, "paper/tables")
OUT <- Sys.getenv("GP_FIG_OUT", file.path(ROOT, "paper/figures"))   # override to draw font or layout variants elsewhere
BLUE <- "#0072B2"; VERM <- "#D55E00"; GREY <- "grey45"; GREEN <- "#009E73"; PURPLE <- "#CC79A7"; LIGHTBLUE <- "#D6E6F4"; FONT <- Sys.getenv("GP_FONT", "Source Sans 3")
# Source Sans 3 (Adobe, SIL Open Font License): https://github.com/adobe-fonts/source-sans (TTF/SourceSans3-{Regular,
# Semibold,Bold}.ttf in ~/.local/share/fonts, then fc-cache). Chosen over Nimbus Sans, Times, Fira Sans, Lato, Inter and
# IBM Plex Sans after rendering all figures in each: clean at small sizes and narrow enough that no label is clipped.
# Text is drawn with showtext, which places glyphs with the font's own FreeType metrics and kerning. The default
# cairo_pdf device lays text out with Pango, which rounds glyph positions to whole points, so letters at 7-9 pt were
# spaced unevenly. showtext writes the glyphs as outlines, so no font needs to be embedded.
font_file <- function(style) {
  f <- system(paste0("fc-match -f '%{file}' '", FONT, ":style=", style, "'"), intern = TRUE)
  if (!length(f) || !grepl(gsub(" ", "", FONT), gsub(" ", "", basename(f)), ignore.case = TRUE)) stop("font not installed: ", FONT, " ", style)
  f
}
sysfonts::font_add(FONT, regular = font_file("Regular"), bold = font_file("Bold"))
showtext::showtext_auto(); showtext::showtext_opts(dpi = 72)   # 72 units per inch on the PDF device

META <- fread(text = "model,label,family,params,type
gpt2,GPT-2,GPT-2,0.124,base
pythia-160m,Pythia-160M,Pythia,0.16,base
pythia-410m-s1,Pythia-410M,Pythia,0.41,base
pythia-1.4b,Pythia-1.4B,Pythia,1.4,base
pythia-2.8b,Pythia-2.8B,Pythia,2.8,base
qwen2.5-0.5b,Qwen2.5-0.5B,Qwen,0.5,base
qwen3-1.7b-base,Qwen3-1.7B-Base,Qwen,1.7,base
gemma2-2b,Gemma-2-2B,Gemma,2.6,base
qwen2.5-3b,Qwen2.5-3B,Qwen,3.1,base
llama3.2-3b,Llama-3.2-3B,Llama,3.2,base
llama2-7b,Llama-2-7B,Llama,7,base
mistral-7b,Mistral-7B,Mistral,7.2,base
qwen2.5-7b,Qwen2.5-7B,Qwen,7.6,base
qwen2.5-7b-instruct,Qwen2.5-7B-Inst.,Qwen,7.6,tuned
llama3.1-8b-instruct,Llama-3.1-8B-Inst.,Llama,8,tuned
qwen3-8b-base,Qwen3-8B-Base,Qwen,8.2,base
qwen3-8b,Qwen3-8B,Qwen,8.2,tuned
gemma2-9b,Gemma-2-9B,Gemma,9.2,base
gemma3-12b-it,Gemma-3-12B-it,Gemma,12,tuned
qwen2.5-14b-instruct,Qwen2.5-14B-Inst.,Qwen,14.7,tuned
qwen3-30b-a3b,Qwen3-30B-A3B,Qwen,30,tuned
qwen2.5-32b,Qwen2.5-32B,Qwen,32,base
qwen3-32b,Qwen3-32B,Qwen,32,tuned
llama3.1-70b,Llama-3.1-70B,Llama,70,base")
FAMILIES <- c("GPT-2", "Pythia", "Llama", "Mistral", "Gemma", "Qwen")
SHAPES_FILLED <- c("GPT-2" = 4, Pythia = 22, Llama = 24, Mistral = 25, Gemma = 23, Qwen = 21)
META[, family := factor(family, FAMILIES)]

theme_paper <- function(base = 9) {
  theme_bw(base_size = base, base_family = FONT) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = "grey82", linewidth = 0.3, linetype = "22"),
          panel.border = element_rect(colour = "grey15", linewidth = 0.55),
          strip.background = element_blank(),
          strip.text = element_text(size = base, face = "bold", margin = margin(1, 1, 3, 1)),
          plot.title = element_text(size = base, face = "bold", hjust = 0.5, margin = margin(0, 0, 3, 0)),
          axis.ticks = element_line(colour = "grey15", linewidth = 0.35), axis.title = element_text(size = base),
          axis.text = element_text(size = base - 1, colour = "black"),
          legend.key.size = unit(8, "pt"), legend.text = element_text(size = base - 0.5),
          legend.title = element_text(size = base - 0.5), legend.margin = margin(0, 0, 0, 0),
          legend.box.margin = margin(-4, 0, 0, 0), plot.margin = margin(3, 4, 3, 3),
          plot.tag = element_text(size = base + 1, face = "bold"))
}
x_params <- scale_x_log10(breaks = c(0.1, 0.3, 1, 3, 10, 30, 70), labels = c("0.1", "0.3", "1", "3", "10", "30", "70"))
save <- function(p, name, w, h) ggsave(file.path(OUT, paste0(name, ".pdf")), p, width = w, height = h, device = cairo_pdf)

lmm <- merge(fread(file.path(TAB, "lmm_models.csv")), META, by = "model")
pooled <- fread(file.path(TAB, "lmm_pooled.csv"))

model_points <- function(d, colour) {
  list(geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35),
       geom_linerange(aes(ymin = lo, ymax = hi), colour = colour, linewidth = 0.45, alpha = 0.75),
       geom_point(aes(shape = family, fill = ifelse(type == "base", colour, "white")), colour = colour, size = 1.6, stroke = 0.6),
       scale_shape_manual(values = SHAPES_FILLED, limits = FAMILIES, name = NULL), scale_fill_identity(), x_params)
}

# ---- Figure: residue per model and item set, and in sampled text --------------------------------------------
fig_residue <- function() {
  sets <- c(full_E002_gp_L = "(a) Discovery", full_E005_gp_L = "(b) Held-out", full_E003_gp_L = "(c) Christianson")
  d <- lmm[analysis %in% names(sets)][, set := factor(sets[analysis], sets)]
  band <- pooled[analysis %in% sub("full", "pooled", names(sets))][, set := factor(sets[sub("pooled", "full", analysis)], sets)]
  a <- ggplot(d, aes(params, est)) +
    geom_rect(data = band, aes(xmin = 0.03, xmax = 300, ymin = lo, ymax = hi), inherit.aes = FALSE, fill = LIGHTBLUE) +
    geom_hline(data = band, aes(yintercept = est), colour = BLUE, linewidth = 0.4, linetype = "22") +
    geom_text(data = band, aes(x = 0.115, y = hi, label = sprintf("%.2f", est)), inherit.aes = FALSE, hjust = 0, vjust = -0.4,
              colour = BLUE, fontface = "bold", size = 2.9, family = FONT) +
    model_points(d, BLUE) + facet_wrap(~set, nrow = 1) + coord_cartesian(xlim = c(0.11, 75)) +
    labs(x = "Parameters (billions)", y = "Interaction on L (nats)")
  g <- lmm[analysis == "gen_v1"][, set := "(d) Sampled text"]
  b <- ggplot(g, aes(params, est)) + model_points(g, BLUE) + facet_wrap(~set) +
    labs(x = "Parameters (billions)", y = "Interaction (log-odds)") + guides(shape = "none")
  p <- (a | b) + plot_layout(widths = c(3, 1.05), guides = "collect") &
    theme_paper() & theme(legend.position = "bottom", panel.spacing = unit(5, "pt"))
  p[[1]] <- p[[1]] + guides(shape = guide_legend(nrow = 1, override.aes = list(fill = "grey30", colour = "grey30")))
  save(p, "fig_residue", 6.3, 2.2)
}

# ---- Figure: the two effects ------------------------------------------------------------------------------------
family_scores <- function(t) {
  d <- fread(file.path(R, "E002", paste0(t, ".scores.csv.gz")))[cond %in% c("GP", "NB", "CUE", "NC")]
  d[, S := -lpD]
  w <- dcast(d, prime_family + target_family ~ cond, value.var = "S")[, a := GP - NB - CUE + NC]
  f <- w[, .(a = mean(a, na.rm = TRUE)), by = prime_family]
  p <- dcast(fread(file.path(R, "E002", paste0(t, ".probes.csv"))), family ~ probe, value.var = "lp")
  x <- p[, .(prime_family = family, commit = as.numeric(scale(V_the - V_comma)), err = as.numeric(scale(CUE_dis - GP_dis)))]
  merge(f, x, by = "prime_family")
}
fig_twoeffects <- function() {
  it <- lmm[analysis %in% c("items_L", "items_S")][, measure := ifelse(analysis == "items_L", "Production-like L", "Comprehension-like S")]
  it[, measure := factor(measure, c("Production-like L", "Comprehension-like S"))]
  it[, predictor := factor(ifelse(term == "commit", "Object expectation", "Garden-path strength"),
                           c("Object expectation", "Garden-path strength"))]
  # example model: the one whose two t values on S are closest to the medians over models
  s <- dcast(it[measure == "Comprehension-like S"], model ~ term, value.var = "t")
  ex <- s[order(abs(commit - median(commit)) + abs(err - median(err)))]$model[1]
  fs <- family_scores(ex)
  lab <- META[model == ex]$label
  sc <- function(x, col, xl, title) {
    slope <- coef(lm(fs$a ~ fs[[x]]))[2]
    ggplot(fs, aes(.data[[x]], a)) +
      geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
      geom_point(colour = col, size = 0.9, alpha = 0.7) +
      geom_smooth(method = "lm", formula = y ~ x, colour = col, fill = col, alpha = 0.18, linewidth = 0.8) +
      annotate("text", x = -Inf, y = Inf, hjust = -0.12, vjust = 1.5, label = sprintf("slope %+.2f", slope),
               colour = col, fontface = "bold", size = 2.9, family = FONT) +
      labs(x = xl, y = paste0("Residue on S per family"), title = title, subtitle = NULL) + theme_paper()
  }
  a <- sc("commit", BLUE, "Object expectation (z)", "(a) Commitment")
  b <- sc("err", VERM, "Garden-path strength (z)", "(b) Error") + theme(axis.title.y = element_blank())
  pd <- position_dodge(width = 0.09)
  c <- ggplot(it, aes(params, est, colour = predictor, group = predictor)) +
    geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_linerange(aes(ymin = lo, ymax = hi), linewidth = 0.4, alpha = 0.7, position = pd) +
    geom_point(size = 1.2, position = pd) + facet_wrap(~measure) + x_params +
    scale_colour_manual(values = c(BLUE, VERM), name = NULL) +
    labs(x = "Parameters (billions)", y = "Effect on the residue (nats/SD)", title = "(c) Both effects in every model") +
    theme_paper() + theme(legend.position = c(0.01, 0.01), legend.justification = c(0, 0),
                          legend.background = element_rect(fill = "white", colour = "grey60", linewidth = 0.3),
                          legend.margin = margin(1, 3, 1, 2))
  p <- (a | b | c) + plot_layout(widths = c(1, 1, 2.3))
  save(p, "fig_twoeffects", 6.3, 2.1)
  cat("two-effects example model:", ex, "\n")
}

# ---- Figure: patching -------------------------------------------------------------------------------------------
fig_patching <- function() {
  e <- merge(fread(file.path(R, "E013/summary.csv"))[measure == "L" & stat %in% c("rho_NP", "rho_MC")], META, by = "model")
  e[, site := factor(ifelse(stat == "rho_NP", "Noun-phrase states", "Main-clause states"), c("Noun-phrase states", "Main-clause states"))]
  pd <- position_dodge(width = 0.1)
  a <- ggplot(e, aes(params, est, colour = site)) +
    geom_hline(yintercept = c(0, 1), colour = "grey30", linewidth = c(0.35, 0.3), linetype = c("solid", "22")) +
    geom_linerange(aes(ymin = lo, ymax = hi), linewidth = 0.4, alpha = 0.7, position = pd) +
    geom_point(aes(shape = family), fill = "white", size = 1.5, stroke = 0.6, position = pd) +
    annotate("text", x = 1.3, y = 1.5, hjust = 0, label = "main-clause states\nreplaced", colour = VERM, size = 2.9, family = FONT,
             lineheight = 0.85) +
    annotate("text", x = 1.3, y = -0.22, hjust = 0, label = "noun-phrase states\nreplaced", colour = BLUE, size = 2.9, family = FONT,
             lineheight = 0.85) +
    scale_colour_manual(values = c(BLUE, VERM), guide = "none") + scale_shape_manual(values = SHAPES_FILLED, guide = "none") +
    x_params + coord_cartesian(ylim = c(-0.4, 1.95)) +
    labs(x = "Parameters (billions)", y = "Residue retained", title = "(a) Which states are replaced") +
    theme_paper()
  b0 <- fread(file.path(R, "E013/summary_b.csv"))[measure == "L" & grepl("__layers$", run)]
  b0[, model := sub("__layers", "", run)]
  first <- c(rho_NP = 0, rho_NPfrom0.25 = 0.25, rho_NPfrom0.5 = 0.5, rho_NPfrom0.75 = 0.75)
  b0 <- merge(b0[stat %in% names(first)][, depth := first[stat]], META, by = "model")
  b <- ggplot(b0, aes(depth, est, group = label)) +
    geom_hline(yintercept = 1, colour = "grey30", linewidth = 0.3, linetype = "22") +
    geom_line(colour = BLUE, linewidth = 0.5) + geom_point(aes(shape = family), colour = BLUE, fill = "white", size = 1.5, stroke = 0.6) +
    geom_text(data = b0[depth == 0], aes(label = c("Mistral-7B" = "Mistral-7B", "Llama-3.1-8B-Inst." = "Llama-8B-I", "Qwen2.5-7B" = "Qwen-7B")[label]), size = 2.6, family = FONT,
              colour = "grey20", hjust = 1, nudge_x = -0.07) +
    scale_shape_manual(values = SHAPES_FILLED, guide = "none") +
    scale_x_continuous(breaks = first, labels = c("0", "1/4", "1/2", "3/4"), limits = c(-0.75, 0.8)) +
    labs(x = "First layer replaced (fraction of depth)", y = "Residue retained", title = "(b) From which layer") + theme_paper()
  # controls (E016): which replacement removes the residue
  s16 <- fread(file.path(R, "E016/summary_models.csv"))
  c0 <- rbind(s16[, .(model, cond = "Comma\ndonor", rho = rho_CUE_E013)],
              s16[, .(model, cond = "Same\nanalysis", rho = rho_SAME)],
              s16[, .(model, cond = "Intrans.\ndonor", rho = rho_NBD)],
              s16[, .(model, cond = "Role\ndirection", rho = rho_ROLE)],
              s16[, .(model, cond = "Random\ndir.", rho = rho_RAND)])
  c0[, cond := factor(cond, unique(cond))]
  c0 <- merge(c0, META, by = "model")
  c0[, col := ifelse(cond == "Comma\ndonor", BLUE, GREY)]
  med <- c0[, .(m = median(rho), top = max(rho), col = col[1]), by = cond]
  c <- ggplot(c0, aes(cond, rho)) +
    geom_hline(yintercept = c(0, 1), colour = "grey30", linewidth = c(0.35, 0.3), linetype = c("solid", "22")) +
    stat_summary(fun = median, geom = "crossbar", width = 0.55, linewidth = 0.3, colour = "grey20") +
    geom_text(data = med, aes(cond, pmax(top, m) + 0.12, label = sprintf("%.2f", m), colour = col), fontface = "bold",
              size = 2.8, family = FONT) +
    geom_point(aes(shape = family, colour = col), fill = "white", size = 1.4, stroke = 0.6,
               position = position_jitter(width = 0.13, height = 0, seed = 1)) +
    scale_colour_identity() + scale_shape_manual(values = SHAPES_FILLED, guide = "none") +
    coord_cartesian(ylim = c(0, 1.22)) +
    labs(x = NULL, y = "Residue retained", title = "(c) Other replacements") + theme_paper() +
    theme(axis.text.x = element_text(size = 6.8, lineheight = 0.85))
  p <- (a | b | c) + plot_layout(widths = c(1.25, 1, 1.45))
  save(p, "fig_patching", 6.3, 2.05)
}

# ---- Figure: overridden statements ---------------------------------------------------------------------------------
fig_facts <- function() {
  # Two square panels. (a) pull against model size, as in the other figures. (b) a route map: retained pull when
  # only the answer is blocked (x) against when all later tokens are blocked (y); models are labelled in the plot,
  # so no axis is taken up by model names.
  s <- merge(fread(file.path(R, "E015/summary.csv")), META, by = "model")
  k <- merge(fread(file.path(R, "E015/summary_knockout.csv")), META, by = "model")[R_none > 0]
  sq <- theme(aspect.ratio = 1)
  a <- ggplot(s, aes(params, R)) + geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_linerange(aes(ymin = R_lo, ymax = R_hi), colour = BLUE, linewidth = 0.55) +
    geom_point(aes(shape = family, fill = ifelse(type == "base", BLUE, "white")), colour = BLUE, size = 1.8, stroke = 0.6) +
    annotate("text", x = 7.6, y = -2.23, label = "Qwen-7B-I", hjust = -0.15, size = 2.3, family = FONT, colour = BLUE) +
    scale_shape_manual(values = SHAPES_FILLED, guide = "none") + scale_fill_identity() +
    scale_x_log10(breaks = c(3, 10, 30, 70), labels = c("3", "10", "30", "70")) +
    coord_cartesian(xlim = c(2.5, 90), ylim = c(-2.6, 2.6)) +
    labs(x = "Parameters (billions)", y = "Pull toward the old value (nats)", title = "(a) Pull") + theme_paper(8.5) + sq
  lim <- c(-0.45, 2.3); ylo <- -0.75
  k[, direct := rho_KO_ANS_CLAIM <= 0.5]
  k[, `:=`(x = pmin(pmax(rho_KO_ANS_CLAIM, lim[1]), lim[2]), y = pmin(pmax(rho_KO_ALL_CLAIM, ylo), lim[2]))]
  k[, short := c("Llama-3.1-70B" = "Llama-70B", "Qwen2.5-32B" = "Qwen-32B", "Gemma-2-9B" = "Gemma-9B",
                 "Qwen3-8B-Base" = "Qwen3-8B", "Llama-3.1-8B-Inst." = "Llama-8B-I", "Qwen2.5-7B" = "Qwen-7B",
                 "Mistral-7B" = "Mistral-7B", "Llama-3.2-3B" = "Llama-3B")[as.character(label)]]
  k[, lab := short]
  k[x != rho_KO_ANS_CLAIM | y != rho_KO_ALL_CLAIM, lab := sprintf("%s (\u2212%.1f, %.1f)", short, -rho_KO_ANS_CLAIM, rho_KO_ALL_CLAIM)]
  pos <- fread(text = "short,lx,ly,lh
Llama-70B,0.14,-0.42,0.5
Qwen-32B,-0.33,2.13,0
Qwen-7B,0.27,1.13,0
Gemma-9B,0.95,0.78,0.5
Llama-3B,0.95,0.5,0.5
Llama-8B-I,1.85,0.62,0.5
Mistral-7B,1.3,-0.4,0.5
Qwen3-8B,2.27,0.3,1")
  k <- merge(k, pos, by = "short")
  k[, need_seg := !(short %in% c("Qwen-32B", "Qwen-7B"))]
  b <- ggplot(k, aes(x, y)) +
    annotate("rect", xmin = -Inf, xmax = 0.5, ymin = -Inf, ymax = Inf, fill = LIGHTBLUE) +
    annotate("rect", xmin = 0.75, xmax = Inf, ymin = -Inf, ymax = 0.4, fill = "grey90") +
    geom_hline(yintercept = c(0, 1), colour = "grey30", linewidth = c(0.35, 0.3), linetype = c("solid", "22")) +
    geom_vline(xintercept = c(0, 1), colour = "grey30", linewidth = c(0.35, 0.3), linetype = c("solid", "22")) +
    annotate("text", x = 0.03, y = 0.55, label = "read\ndirectly", hjust = 0, colour = BLUE, fontface = "bold",
             size = 2.4, family = FONT, lineheight = 0.85) +
    annotate("text", x = 2.27, y = ylo + 0.06, label = "relayed by later tokens", hjust = 1, vjust = 0, colour = "grey35",
             fontface = "bold", size = 2.4, family = FONT) +
    geom_point(aes(shape = family, colour = direct), fill = "white", size = 1.8, stroke = 0.7) +
    geom_segment(data = k[need_seg == TRUE], aes(x = x, y = y, xend = lx, yend = ly), colour = "grey60", linewidth = 0.2) +
    geom_text(aes(lx, ly, label = lab, colour = direct, fontface = ifelse(direct, "bold", "plain"), hjust = lh),
              size = 2.3, family = FONT) +
    scale_colour_manual(values = c(`TRUE` = BLUE, `FALSE` = "grey30"), guide = "none") +
    scale_shape_manual(values = SHAPES_FILLED, guide = "none") +
    scale_x_continuous(breaks = c(0, 1, 2)) + scale_y_continuous(breaks = c(0, 1, 2)) +
    coord_cartesian(xlim = lim, ylim = c(ylo, lim[2] + (lim[1] - ylo) * 0), expand = FALSE) +
    labs(x = "Retained, answer blocked", y = "Retained, all later blocked", title = "(b) Route") + theme_paper(8.5) + sq
  p <- (a | b) + plot_layout(widths = c(1, 1.75))
  save(p, "fig_facts", 3.15, 2.2)
}

# ---- Figure: the raw statistic of the human study in sampled text -----------------------------------------------
fig_generation <- function() {
  g <- dcast(lmm[analysis %in% c("genraw_v1", "genraw_v1_nogp", "gen_v1"), .(label, family, type, analysis, pp)],
             label + family + type ~ analysis, value.var = "pp")
  g[, label := factor(label, g[order(genraw_v1)]$label)]
  p <- ggplot(g, aes(y = label)) + geom_vline(xintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_segment(aes(x = genraw_v1, xend = genraw_v1_nogp, yend = label), colour = "grey60", linewidth = 0.45,
                 arrow = arrow(length = unit(3, "pt"), type = "closed")) +
    geom_point(aes(x = genraw_v1, colour = "Garden-path minus comma prime"), size = 1.6) +
    geom_point(aes(x = genraw_v1_nogp, colour = "Same, without self-written\ngarden-path completions"), size = 1.3, shape = 15) +
    geom_point(aes(x = gen_v1, colour = "Verb × comma interaction"), size = 1.6, shape = 18) +
    scale_colour_manual(values = c("Garden-path minus comma prime" = VERM, "Same, without self-written\ngarden-path completions" = "grey35",
                                   "Verb × comma interaction" = BLUE), name = NULL,
                        breaks = c("Garden-path minus comma prime", "Same, without self-written\ngarden-path completions", "Verb × comma interaction")) +
    guides(colour = guide_legend(ncol = 1, override.aes = list(shape = c(16, 15, 18)))) +
    labs(x = "Difference in transitive continuations", y = NULL) +
    theme_paper(9.5) + theme(legend.position = "top", legend.justification = "left", legend.text = element_text(size = 8.5),
                           legend.box.margin = margin(0, 0, -4, 0))
  save(p, "fig_generation_col", 3.15, 2.25)
}

fig_residue(); fig_twoeffects(); fig_patching(); fig_facts(); fig_generation()
cat("figures written to", OUT, "\n")
