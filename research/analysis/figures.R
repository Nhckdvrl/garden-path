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

# ---- Figure: the phenomenon (2 x 2 interaction, controls, replication, sampled text) -------------------------
fig_phenomenon <- function() {
  # (a) interaction plot: cell means per model centred on the model's mean of the four cells, then averaged
  cm <- fread(file.path(TAB, "cell_means.csv"))
  cm[, Lc := L - mean(L[cond %in% c("GP", "CUE", "NB", "NC")]), by = model]
  agg <- cm[, .(m = mean(Lc), se = sd(Lc) / sqrt(.N)), by = cond]
  agg[, verb := ifelse(cond %in% c("GP", "CUE", "TB"), "can take an object", "intransitive")]
  agg[, comma := factor(ifelse(cond %in% c("GP", "NB", "TB"), "no comma", "comma"), c("no comma", "comma"))]
  two <- agg[cond != "TB"]
  tb <- agg[cond == "TB"]
  a <- ggplot(two, aes(comma, m, colour = verb, group = verb)) +
    geom_line(linewidth = 0.8) +
    geom_linerange(aes(ymin = m - 1.96 * se, ymax = m + 1.96 * se), linewidth = 0.5) +
    geom_point(aes(shape = verb), size = 2.2, fill = "white", stroke = 0.8) +
    geom_point(data = tb, aes(x = 1, y = m), inherit.aes = FALSE, shape = 23, size = 2.2, colour = "grey20", fill = "grey20") +
    annotate("text", x = 1.09, y = tb$m, label = "real object", hjust = 0, size = 2.4, family = FONT, colour = "grey20") +
    annotate("text", x = 2.08, y = two[cond == "CUE"]$m, label = "hunted", hjust = 0, size = 2.6, family = FONT, colour = BLUE, fontface = "bold") +
    annotate("text", x = 2.08, y = two[cond == "NC"]$m, label = "slept", hjust = 0, size = 2.6, family = FONT, colour = GREY, fontface = "bold") +
    annotate("text", x = 0.9, y = two[cond == "GP"]$m, label = "GP", hjust = 1, size = 2.4, family = FONT, colour = BLUE, fontface = "bold") +
    scale_y_continuous(expand = expansion(mult = c(0.06, 0.1))) +
    scale_colour_manual(values = c("can take an object" = BLUE, intransitive = GREY), guide = "none") +
    scale_shape_manual(values = c("can take an object" = 21, intransitive = 22), guide = "none") +
    scale_x_discrete(expand = expansion(add = c(0.45, 0.85))) +
    labs(x = "Prime", y = "Object attachment L (centred)", title = "(a) Verb × comma") + theme_paper(8.5) + theme(aspect.ratio = 1)
  # (b) the interaction for the garden path and its controls, estimate across models
  # real object prime (reference), garden-path residue with the comma baseline, with the case baseline (pronoun "they",
  # which cannot be an object), and the passive prime with the same local string (should be null)
  pk <- c(pooled_E002_tb_L = "real\nobject", pooled_E002_gp_L = "garden\npath", pooled_E009_nom_L = "vs.\npronoun",
          pooled_E011_pass_L = "passive\nstring")
  b0 <- pooled[analysis %in% names(pk)][, lab := factor(pk[analysis], pk)]
  b0[, col := fcase(analysis %in% c("pooled_E002_gp_L", "pooled_E009_nom_L"), BLUE, analysis == "pooled_E002_tb_L", "grey20", default = GREY)]
  b <- ggplot(b0, aes(lab, est)) + geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_linerange(aes(ymin = lo, ymax = hi, colour = col), linewidth = 0.7) +
    geom_point(aes(colour = col), size = 2.2) +
    geom_text(aes(y = hi, label = sprintf("%.2f", est), colour = col), vjust = -0.6, size = 2.5, family = FONT, fontface = "bold") +
    scale_colour_identity() + scale_y_continuous(expand = expansion(mult = c(0.05, 0.15))) +
    labs(x = NULL, y = "Verb × comma interaction (nats)", title = "(b) Against controls") +
    theme_paper(8.5) + theme(aspect.ratio = 1, axis.text.x = element_text(size = 6.8, lineheight = 0.85))
  # (c) replication: one point per model and item set
  sets <- c(full_E002_gp_L = "discovery", full_E005_gp_L = "held-out", full_E003_gp_L = "Christianson\n(2001)")
  c0 <- lmm[analysis %in% names(sets)][, set := factor(sets[analysis], sets)]
  cnt <- c0[, .(n = .N, pos = sum(lo > 0), top = max(hi)), by = set]
  c <- ggplot(c0, aes(set, est)) + geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_point(colour = BLUE, alpha = 0.75, size = 1.3, position = position_jitter(width = 0.18, height = 0, seed = 2)) +
    stat_summary(fun = median, geom = "crossbar", width = 0.5, linewidth = 0.3, colour = "grey15") +
    geom_text(data = cnt, aes(set, top + 0.12, label = sprintf("%d/%d", pos, n)), size = 2.5, family = FONT,
              colour = BLUE, fontface = "bold") +
    labs(x = NULL, y = "Interaction per model (nats)", title = "(c) Across models") +
    theme_paper(8.5) + theme(aspect.ratio = 1, axis.text.x = element_text(size = 6.6, lineheight = 0.85))
  # (d) sampled continuations: where the probability mass moves
  g <- fread(file.path(TAB, "gen_distribution_interaction.csv"))
  cats <- c("transitive" = "obj.", "other intransitive" = "no\nobj.", "new clause, comma" = "new\ncl. ,",
            "new clause, no comma" = "new\ncl.", "ambiguous" = "?")
  g[, lab := factor(cats[category], cats)]
  g[, col := fcase(category %in% c("transitive", "other intransitive"), BLUE,
                   category %in% c("new clause, comma", "new clause, no comma"), GREY, default = "grey65")]
  gm <- g[, .(m = mean(pp), col = col[1], ty = if (mean(pp) > 0) max(pp) + 1.2 else min(pp) - 1.2), by = lab]
  d <- ggplot(g, aes(lab, pp)) + geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_point(aes(colour = col), alpha = 0.6, size = 1.2, position = position_jitter(width = 0.15, height = 0, seed = 3)) +
    geom_crossbar(data = gm, aes(lab, m, ymin = m, ymax = m, colour = col), width = 0.55, linewidth = 0.4, inherit.aes = FALSE) +
    geom_text(data = gm, aes(lab, ty, label = sprintf("%+.1f", m), colour = col), size = 2.4, family = FONT, fontface = "bold") +
    scale_colour_identity() +
    labs(x = NULL, y = "Verb × comma interaction (pp)", title = "(d) Sampled continuations") +
    theme_paper(8.5) + theme(aspect.ratio = 1, axis.text.x = element_text(size = 6.5, lineheight = 0.85))
  p <- (a | b | c | d)
  save(p, "fig_phenomenon", 6.9, 2.1)
}

# ---- Figure: two opposing influences (quadrant: commitment effect x error effect, one point per model) ----------
fig_quadrant <- function() {
  quad <- function(d, title, xl, yl, lims = NULL) {
    n <- nrow(d); kc <- d[lo_c > 0, .N]; ke <- d[hi_e < 0, .N]   # intervals excluding zero in the predicted direction
    xr <- if (is.null(lims)) range(c(0, d$lo_c, d$hi_c)) else lims$x
    yr <- if (is.null(lims)) range(c(0, d$lo_e, d$hi_e)) else lims$y
    ggplot(d, aes(est_c, est_e)) +
      annotate("rect", xmin = 0, xmax = Inf, ymin = -Inf, ymax = 0, fill = "grey93") +
      geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) + geom_vline(xintercept = 0, colour = "grey30", linewidth = 0.35) +
      geom_errorbar(aes(ymin = lo_e, ymax = hi_e), width = 0, colour = VERM, linewidth = 0.4, alpha = 0.8) +
      geom_errorbar(aes(xmin = lo_c, xmax = hi_c), width = 0, orientation = "y", colour = BLUE, linewidth = 0.4, alpha = 0.8) +
      geom_point(aes(fill = ifelse(type == "base", "grey15", "white")), shape = 21, colour = "grey15", size = 1.6, stroke = 0.55) +
      annotate("text", x = Inf, y = -Inf, hjust = 1.08, vjust = -1.9, label = sprintf("commitment %d/%d", kc, n), size = 2.7,
               family = FONT, fontface = "bold", colour = BLUE) +
      annotate("text", x = Inf, y = -Inf, hjust = 1.08, vjust = -0.6, label = sprintf("error %d/%d", ke, n), size = 2.7,
               family = FONT, fontface = "bold", colour = VERM) +
      scale_fill_identity() +
      coord_cartesian(xlim = xr, ylim = yr) +
      labs(x = xl, y = yl, title = title) + theme_paper(8.5) +
      theme(aspect.ratio = 1, axis.title.x = element_text(colour = BLUE, face = "bold"),
            axis.title.y = element_text(colour = VERM, face = "bold"))
  }
  it <- dcast(lmm[analysis == "items_S"], model + family + type ~ term, value.var = c("est", "lo", "hi"))
  setnames(it, c("est_commit", "lo_commit", "hi_commit", "est_err", "lo_err", "hi_err"), c("est_c", "lo_c", "hi_c", "est_e", "lo_e", "hi_e"))
  a <- quad(it, "(b) Between families, S", "Commitment (per SD)", "Error (per SD)")
  e <- merge(fread(file.path(R, "E018_summary.csv")), META, by = "model")
  w <- dcast(e, model + family + type + measure ~ term, value.var = c("est", "lo", "hi"))
  setnames(w, c("est_commitment", "lo_commitment", "hi_commitment", "est_error", "lo_error", "hi_error"), c("est_c", "lo_c", "hi_c", "est_e", "lo_e", "hi_e"))
  lims <- list(x = range(c(0, w$lo_c, w$hi_c)), y = range(c(0, w$lo_e, w$hi_e)))
  b <- quad(w[measure == "S"], "(c) Within families, S", "Commitment (per SD)", "Error (per SD)", lims)
  c <- quad(w[measure == "L"], "(d) Within families, L", "Commitment (per SD)", "Error (per SD)", lims)
  # (a) the within-family manipulation in one family (Mistral-7B's probes): three verbs x seven continuations
  pr <- fread(file.path(R, "E018/mistral-7b.probes.csv"))[family == "amouyal:set_1"]
  pr[, c("name", "v", "k") := tstrsplit(probe, "#", fill = NA)]
  cm <- dcast(pr[name %in% c("V_np", "V_comma")], v ~ name, value.var = "lp")[, .(v, cc = V_np - V_comma)]
  er <- dcast(pr[name %in% c("GP_dis", "CUE_dis")], v + k ~ name, value.var = "lp")[, .(v, k, ee = CUE_dis - GP_dis)]
  x <- merge(er, cm, by = "v")
  lab <- x[, .(ee = max(ee)), by = .(v, cc)]
  ex <- ggplot(x, aes(cc, ee)) +
    geom_line(aes(group = v), colour = "grey75", linewidth = 0.4) +
    geom_point(colour = "grey20", size = 1.3) +
    geom_text(data = lab, aes(label = v, y = ee + 0.9), size = 2.6, family = FONT, fontface = "italic", colour = "grey15") +
    coord_cartesian(xlim = range(x$cc) + c(-1.3, 1.3), ylim = c(-2, 9.5)) +
    labs(x = "Commitment (nats)", y = "Error (nats)", title = "(a) One family") +
    theme_paper(8.5) + theme(aspect.ratio = 1, axis.title.x = element_text(colour = BLUE, face = "bold"),
                             axis.title.y = element_text(colour = VERM, face = "bold"))
  p <- (ex | a | b | c)
  save(p, "fig_quadrant", 7.0, 2.15)
}

# ---- Figure: where the two influences are carried (removal vs implant) -----------------------------------------
fig_mechanism <- function() {
  # (a) S: the residue under the four combinations of original and replaced states (E013 2x2): natural, noun phrase
  # replaced, main clause replaced, both replaced.
  pt <- merge(fread(file.path(TAB, "patching_2x2.csv"))[measure == "S"], META, by = "model")
  w <- dcast(pt, model + label ~ stat, value.var = "est")
  cells <- rbind(w[, .(model, cell = "none", y = A_none)], w[, .(model, cell = "NP", y = A_none + d_NP)],
                 w[, .(model, cell = "MC", y = A_none + d_MC)], w[, .(model, cell = "both", y = A_none + d_both)])
  cells[, cell := factor(cell, c("none", "NP", "MC", "both"))]
  med <- cells[, .(y = median(y)), by = cell]
  med[, col := c("grey15", VERM, BLUE, "grey15")[as.integer(cell)]]
  a <- ggplot(cells, aes(cell, y)) +
    geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_line(aes(group = model), colour = "grey70", linewidth = 0.3) +
    geom_point(colour = "grey60", size = 0.8) +
    geom_line(data = med, aes(group = 1), colour = "grey15", linewidth = 0.8) +
    geom_point(data = med, aes(colour = col), size = 2.2) +
    annotate("text", x = 2, y = med[cell == "NP", y] - 0.42, label = "adaptation\nalone", size = 2.4,
             family = FONT, fontface = "bold", colour = VERM, lineheight = 0.85) +
    annotate("text", x = 3, y = med[cell == "MC", y] + 0.45, label = "residue\nalone", size = 2.4,
             family = FONT, fontface = "bold", colour = BLUE, lineheight = 0.85) +
    scale_colour_identity() + coord_cartesian(ylim = c(-1.6, 2.4)) +
    labs(x = "States replaced", y = "Residue on S (nats)", title = "(a) Replacing states, S") +
    theme_paper(8.5) + theme(aspect.ratio = 1)
  # (b) S: contribution of each site, measured by removal (E013, open) and by implant (E020, filled), per model
  rm0 <- fread(file.path(TAB, "patching_2x2.csv"))[measure == "S" & stat %in% c("d_NP", "d_MC")]
  rm0[, `:=`(site = sub("d_", "", stat), kind = "removal", est = -est, lo2 = -hi, hi2 = -lo)][, `:=`(lo = lo2, hi = hi2)]
  im0 <- fread(file.path(R, "E020_summary.csv"))[measure == "S" & stat %in% c("E_NP", "E_MC")]
  im0[, `:=`(site = sub("E_", "", stat), kind = "implant")]
  m <- merge(rbind(rm0[, .(model, site, kind, est, lo, hi)], im0[, .(model, site, kind, est, lo, hi)]), META, by = "model")
  m[, label := factor(label, META[order(params)]$label)]
  m[, col := ifelse(site == "NP", BLUE, VERM)]
  b <- ggplot(m, aes(est, label)) +
    geom_vline(xintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_line(aes(group = interaction(model, site), colour = col), linewidth = 0.35, alpha = 0.5) +
    geom_point(aes(colour = col, fill = ifelse(kind == "implant", col, "white")), shape = 21, size = 1.5, stroke = 0.55) +
    annotate("text", x = 1.55, y = 0.6, label = "noun\nphrase", hjust = 1, vjust = 0, size = 2.4, family = FONT,
             fontface = "bold", colour = BLUE, lineheight = 0.85) +
    annotate("text", x = -1.55, y = 0.6, label = "main\nclause", hjust = 0, vjust = 0, size = 2.4, family = FONT,
             fontface = "bold", colour = VERM, lineheight = 0.85) +
    scale_colour_identity() + scale_fill_identity() + coord_cartesian(xlim = c(-1.6, 1.7)) +
    labs(x = "Contribution on S (nats)", y = NULL, title = "(b) Removal and implant, S") +
    theme_paper(8.5) + theme(aspect.ratio = 1, axis.text.y = element_text(size = 6), panel.grid.major.y = element_blank())
  # (c) L: residue the noun-phrase states take away when removed against the residue they produce when implanted (nats)
  r <- fread(file.path(TAB, "patching_2x2.csv"))[measure == "L" & stat == "d_NP", .(model, x = -est, xlo = -hi, xhi = -lo)]
  i <- fread(file.path(R, "E020_summary.csv"))[measure == "L" & stat == "E_NP", .(model, y = est, ylo = lo, yhi = hi)]
  ri <- merge(merge(r, i, by = "model"), META, by = "model")
  lim <- c(-0.05, max(c(ri$xhi, ri$yhi)) * 1.05)
  c <- ggplot(ri, aes(x, y)) +
    geom_abline(slope = 1, intercept = 0, colour = "grey60", linewidth = 0.3, linetype = "22") +
    geom_errorbar(aes(ymin = ylo, ymax = yhi), width = 0, colour = BLUE, linewidth = 0.35, alpha = 0.6) +
    geom_errorbar(aes(xmin = xlo, xmax = xhi), width = 0, orientation = "y", colour = BLUE, linewidth = 0.35, alpha = 0.6) +
    geom_point(colour = BLUE, size = 1.6) +
    geom_text_repel(data = ri[params >= 30], aes(label = label), size = 2.2, family = FONT, colour = "grey25", min.segment.length = 0.1,
                    segment.colour = "grey70", segment.size = 0.25, nudge_x = -0.25, nudge_y = 0.12, seed = 4) +
    coord_cartesian(xlim = lim, ylim = lim) +
    labs(x = "Removed (nats)", y = "Implanted (nats)", title = "(c) Noun phrase, L") +
    theme_paper(8.5) + theme(aspect.ratio = 1)
  # (d) S: what sets each contribution. Between families (E021, 9 models): error and commitment of the prime family
  # as predictors of the noun-phrase and main-clause contributions measured by removal.
  e <- fread(file.path(R, "E021_summary.csv"))[measure == "S" & contribution %in% c("rem_NP", "rem_MC")]
  e[, key := paste(term, contribution)][, src := "between"]
  w22 <- fread(file.path(R, "E022_summary.csv"))[outcome %in% c("S_cNP", "S_cMC")]
  w22[, key := paste(c(commitment = "commit", error = "err")[term], c(S_cNP = "rem_NP", S_cMC = "rem_MC")[outcome])]
  w22[, `:=`(contribution = c(S_cNP = "rem_NP", S_cMC = "rem_MC")[outcome], src = "within")]
  e <- rbind(e[, .(model, key, contribution, est, lo, hi, src)], w22[, .(model, key, contribution, est, lo, hi, src)])
  e <- e[key %in% c("commit rem_NP", "err rem_NP", "err rem_MC")]
  e[, key := factor(key, c("commit rem_NP", "err rem_NP", "err rem_MC"), c("commit.\n→ NP", "error\n→ NP", "error\n→ MC"))]
  e[, col := ifelse(contribution == "rem_NP", BLUE, VERM)]
  e[, rel := (lo > 0 & est > 0) | (hi < 0 & est < 0)]
  e[, x := as.integer(key) + ifelse(src == "between", -0.17, 0.22) + (rank(est) - (.N + 1) / 2) * ifelse(src == "between", 0.03, 0.04), by = .(key, src)]
  cnt <- e[, .(n = sum(rel), N = .N, top = max(hi), bot = min(lo), col = col[1]), by = .(key, src)]
  cnt <- cnt[, .(lab = paste0(n[src == "between"], "/", N[src == "between"], "  ", n[src == "within"], "/", N[src == "within"]),
                 top = max(top), bot = min(bot), col = col[1]), by = key]
  d <- ggplot(e, aes(x, est)) +
    geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_linerange(aes(ymin = lo, ymax = hi, colour = col), linewidth = 0.3, alpha = 0.5) +
    geom_point(aes(colour = col, fill = ifelse(rel, col, "white"), shape = src), size = 1.25, stroke = 0.5) +
    geom_text(data = cnt, aes(as.integer(key), ifelse(key == "error\n→ MC", bot - 0.09, top + 0.09), label = lab, colour = col),
              size = 2.3, family = FONT, fontface = "bold") +
    scale_shape_manual(values = c(between = 21, within = 23), guide = "none") +
    scale_x_continuous(breaks = 1:3, labels = levels(e$key), limits = c(0.5, 3.5)) +
    scale_colour_identity() + scale_fill_identity() +
    labs(x = NULL, y = "Effect per SD (nats)", title = "(d) What sets each, S") +
    theme_paper(8.5) + theme(aspect.ratio = 1, axis.text.x = element_text(size = 7, lineheight = 0.85), panel.grid.major.x = element_blank())
  p <- (a | b | c | d)
  save(p, "fig_mechanism", 7.0, 2.15)
}

# ---- Figure: persistence over intervening sentences ------------------------------------------------------------------
fig_persistence <- function() {
  # (a) residue on L (nats) at each distance, E019, 9 models
  e <- merge(fread(file.path(R, "E019_summary.csv"))[grepl("^R[0-9]$", stat)], META, by = "model")
  e[, kx := factor(as.integer(substr(stat, 2, 2)), c(0, 1, 2, 4, 8))]
  md <- e[, .(est = median(est)), by = kx]
  a <- ggplot(e, aes(kx, est)) +
    geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_line(aes(group = model), colour = BLUE, alpha = 0.3, linewidth = 0.35) +
    geom_line(data = md, aes(group = 1), colour = BLUE, linewidth = 1) + geom_point(data = md, colour = BLUE, size = 1.9) +
    annotate("text", x = 5, y = max(e$est) * 1.02, label = "9/9 > 0 at 8", hjust = 1, vjust = 1, size = 2.5, family = FONT,
             fontface = "bold", colour = BLUE) +
    coord_cartesian(ylim = c(-0.4, 1.2)) +
    labs(x = "Intervening sentences", y = "Residue on L (nats)", title = "(a) Production, L") +
    theme_paper(8.5) + theme(aspect.ratio = 1)
  # (b) net residue on S at each distance (E019): the abandoned analysis surfaces as the adaptation fades
  n <- fread(file.path(R, "E019_net.csv"))[exp == "E019" & grepl("^S_k[0-9]$", stat)]
  n[, kx := factor(as.integer(sub("S_k", "", stat)), c(0, 1, 2, 4, 8))]
  nm <- n[, .(est = median(est)), by = kx]
  n8 <- n[kx == "8"]
  b <- ggplot(n, aes(kx, est)) +
    geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_line(aes(group = model), colour = "grey55", alpha = 0.5, linewidth = 0.35) +
    geom_line(data = nm, aes(group = 1), colour = "grey15", linewidth = 1) + geom_point(data = nm, colour = "grey15", size = 1.9) +
    annotate("text", x = 5, y = 1.15, label = sprintf("%d/9 > 0 at 8", sum(n8$lo > 0)), hjust = 1, vjust = 1, size = 2.5,
             family = FONT, fontface = "bold", colour = BLUE) +
    annotate("text", x = 1, y = 1.15, label = "net", hjust = 0, vjust = 1, size = 2.5, family = FONT, fontface = "bold",
             colour = "grey15") +
    coord_cartesian(ylim = c(-0.4, 1.2)) +
    labs(x = "Intervening sentences", y = "Net residue on S (nats)", title = "(b) Comprehension, S") +
    theme_paper(8.5) + theme(aspect.ratio = 1)
  # (c) E019b: the two contributions and the net residue on S, two models
  q <- fread(file.path(R, "E019b_summary.csv"))[measure == "S" & grepl("^(d_NP|d_MC|A_none)_k", stat)]
  q[, k := factor(sub(".*_k", "", stat), c(0, 2, 8))]
  q[, part := ifelse(grepl("NP", stat), "noun phrase", ifelse(grepl("MC", stat), "main clause", "net"))]
  q[part != "net", `:=`(est = -est, lo2 = -hi, hi2 = -lo)][part != "net", `:=`(lo = lo2, hi = hi2)]
  q <- merge(q, META, by = "model")
  pd <- position_dodge(width = 0.3)
  cols <- c("noun phrase" = BLUE, "main clause" = VERM, net = "grey15")
  c <- ggplot(q, aes(k, est, colour = part, group = interaction(part, model))) +
    geom_hline(yintercept = 0, colour = "grey30", linewidth = 0.35) +
    geom_line(aes(linetype = label), linewidth = 0.5, position = pd) +
    geom_linerange(aes(ymin = lo, ymax = hi), linewidth = 0.4, position = pd) +
    geom_point(fill = "white", shape = 21, size = 1.4, stroke = 0.55, position = pd) +
    annotate("text", x = 3.35, y = q[part == "noun phrase" & k == "8", max(est)] + 0.12, label = "noun\nphrase", hjust = 0, size = 2.3,
             family = FONT, fontface = "bold", colour = BLUE, lineheight = 0.85) +
    annotate("text", x = 3.35, y = q[part == "main clause" & k == "8", mean(est)], label = "main\nclause", hjust = 0, size = 2.3,
             family = FONT, fontface = "bold", colour = VERM, lineheight = 0.85) +
    annotate("text", x = 3.35, y = q[part == "net" & k == "8", min(est)] - 0.12, label = "net", hjust = 0, size = 2.3,
             family = FONT, fontface = "bold", colour = "grey15") +
    scale_colour_manual(values = cols, guide = "none") + scale_linetype_manual(values = c("solid", "22"), name = NULL) +
    scale_x_discrete(expand = expansion(add = c(0.4, 1.0))) +
    labs(x = "Intervening sentences", y = "Contribution on S (nats)", title = "(c) Two contributions, S") +
    theme_paper(8.5) + theme(aspect.ratio = 1, legend.position = c(0.03, 0.47), legend.justification = c(0, 0.5),
                             legend.background = element_blank(), legend.key.width = unit(12, "pt"), legend.text = element_text(size = 6.2))
  p <- (a | b | c)
  save(p, "fig_persistence", 6.3, 2.2)
}

only <- Sys.getenv("GP_ONLY", "")
if (nzchar(only)) { for (fn in strsplit(only, ",")[[1]]) get(fn)(); quit(save = "no") }
fig_residue(); fig_twoeffects(); fig_patching(); fig_facts(); fig_generation()
cat("figures written to", OUT, "\n")
