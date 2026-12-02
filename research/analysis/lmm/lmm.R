# Linear mixed-effects analyses of the priming experiments (2026-12-02 rewrite of the bootstrap contrasts).
#
# Every prime family comes in a 2 x 2 design. Factor 1 is the verb (optionally transitive, as in GP and CUE,
# coded +0.5, against strictly intransitive, as in NB and NC, coded -0.5). Factor 2 is the comma after the
# verb (absent, as in GP and NB, +0.5, against present, as in CUE and NC, -0.5). With this coding the
# verb:comma coefficient equals (GP - NB) - (CUE - NC), the contrast called A in the earlier analyses.
# Control analyses replace the cells (e.g. TB for GP, NOM/NBNOM for CUE/NC).
#
# Usage: Rscript lmm.R <analysis> <model> [<model> ...]
#   full_<set>_<measure>  maximal 2x2 model, (1 + verb*comma | prime) + (1 + verb*comma | target) + (1 | pair)
#   pair_<name>           LMM on the pair-level interaction score with crossed random intercepts for prime and
#                         target items; this gives the same estimate as the full model (checked in pair_check)
#   gen_<coding>          logistic mixed model on sampled continuations (transitive or not), uncorrelated by-item slopes
#   genraw_<coding>[_nogp] GP vs CUE on sampled continuations (raw statistic of the human study), optionally without
#                         completions that are themselves comma-less garden-path sentences
#   e006_<err|errcont>    E006 within-family manipulation: interaction score on S ~ within-family error of the variant
#   itemsnom_<measure>    the same for the case contrast of E009
#   items_<measure>       pair-level interaction score ~ commitment + error (standardized family predictors)
#   pooled_<name>         all models in one LMM with random effects for model, prime, target, model:prime, model:target
# Writes one CSV per call to results/gp/LMM/.
suppressMessages({library(lme4); library(lmerTest); library(data.table)})
args <- commandArgs(TRUE)
an <- args[1]; models <- args[-1]
ROOT <- Sys.getenv("GP_ROOT", normalizePath(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "../../..")))
R <- file.path(ROOT, "results/gp")
OUT <- file.path(R, "LMM"); dir.create(OUT, showWarnings = FALSE)
CTRL <- lmerControl(optimizer = "bobyqa", calc.derivs = FALSE)

# cells of each analysis: c(transitive & no comma, intransitive & no comma, transitive & comma, intransitive & comma)
CELLS <- list(gp = c("GP", "NB", "CUE", "NC"), tb = c("TB", "NB", "CUE", "NC"),
              nom = c("GP", "NB", "NOM", "NBNOM"), pass = c("PASS_B", "NB", "PASS_C", "NC"))

read_scores <- function(set, t) {
  if (set == "E003") {
    d <- fread(file.path(R, "E003", paste0(t, ".prime.csv.gz")))[verb_class == "OT"]
    d[, prime_family := paste(family, length, plaus, sep = "|")]
    setnames(d, "form", "cond")
  } else if (set == "E011") {   # passive primes; NB/NC from the discovery run on the same families
    d <- rbind(fread(file.path(R, "E011", paste0(t, ".scores.csv.gz"))),
               fread(file.path(R, "E002", paste0(t, ".scores.csv.gz")))[cond %in% c("NB", "NC", "GP", "CUE")], fill = TRUE)
    keep <- unique(d[cond == "PASS_B", prime_family]); d <- d[prime_family %in% keep]
  } else {
    d <- fread(file.path(R, if (set == "E007") "E007_cross" else set, paste0(t, ".scores.csv.gz")))   # E007: NP/S primes
  }
  d[, S := -lpD]; d[, Sc := -lpDc]
  d
}

code <- function(d, cells, y) {
  d <- d[cond %in% cells, .(prime_family, target_family, cond, y = get(y))]
  d[, verb := ifelse(cond %in% cells[c(1, 3)], 0.5, -0.5)]
  d[, comma := ifelse(cond %in% cells[c(1, 2)], 0.5, -0.5)]
  d[, pair := paste(prime_family, target_family)]
  d
}

pair_scores <- function(d, cells, y) {
  w <- dcast(d[cond %in% cells], prime_family + target_family ~ cond, value.var = y)
  w[, a := get(cells[1]) - get(cells[2]) - get(cells[3]) + get(cells[4])]
  w[!is.na(a), .(prime_family, target_family, a)]
}

row_of <- function(m, term, extra) {
  s <- coef(summary(m))[term, ]
  data.table(extra, term = term, est = s[["Estimate"]], se = s[["Std. Error"]], df = s[["df"]],
             lo = s[["Estimate"]] - qt(.975, s[["df"]]) * s[["Std. Error"]],
             hi = s[["Estimate"]] + qt(.975, s[["df"]]) * s[["Std. Error"]],
             p = s[["Pr(>|t|)"]], singular = isSingular(m), n = nobs(m),
             conv = paste(c(m@optinfo$conv$lme4$messages, ""), collapse = "; "),
             n_prime = length(unique(m@frame$prime_family)), n_target = length(unique(m@frame$target_family)))
}

family_predictors <- function(t) {   # E002 probes: object expectation at the verb, garden-path strength
  p <- dcast(fread(file.path(R, "E002", paste0(t, ".probes.csv"))), family ~ probe, value.var = "lp")
  x <- p[, .(prime_family = family, commit = V_the - V_comma, err = CUE_dis - GP_dis)]
  x[, commit := as.numeric(scale(commit))]; x[, err := as.numeric(scale(err))]
  x
}

parts <- strsplit(an, "_")[[1]]
res <- list()
if (parts[1] == "pooled") {
  # pooled_<set>_<cells>_<measure>: pair scores of all models in one model
  set <- parts[2]; cells <- CELLS[[parts[3]]]; y <- parts[4]
  w <- rbindlist(lapply(models, function(t) pair_scores(read_scores(set, t), cells, y)[, model := t]))
  m <- lmer(a ~ 1 + (1 | model) + (1 | prime_family) + (1 | target_family) + (1 | model:prime_family) +
              (1 | model:target_family), data = w, control = CTRL)
  vc <- as.data.table(VarCorr(m))
  res[[1]] <- row_of(m, "(Intercept)", data.table(analysis = an, model = "pooled", n_models = length(models),
                                                    sd_model = vc[grp == "model", sdcor]))
} else {
  for (t in models) {
    if (parts[1] == "full") {         # full_<set>_<cells>_<measure>
      set <- parts[2]; cells <- CELLS[[parts[3]]]; y <- parts[4]
      d <- code(read_scores(set, t), cells, y)
      m <- lmer(y ~ verb * comma + (1 + verb * comma | prime_family) + (1 + verb * comma | target_family) + (1 | pair),
                data = d, control = CTRL)
      cm <- d[, .(m = mean(y)), by = .(prime_family, cond)][, .(m = mean(m)), by = cond]; setkey(cm, cond)
      a_cells <- cm[cells[1]]$m - cm[cells[2]]$m - cm[cells[3]]$m + cm[cells[4]]$m
      res[[t]] <- row_of(m, "verb:comma", data.table(analysis = an, model = t, cell_contrast = a_cells))
    } else if (parts[1] == "pair") {  # pair_<set>_<cells>_<measure>
      set <- parts[2]; cells <- CELLS[[parts[3]]]; y <- parts[4]
      w <- pair_scores(read_scores(set, t), cells, y)
      m <- lmer(a ~ 1 + (1 | prime_family) + (1 | target_family), data = w, control = CTRL)
      res[[t]] <- row_of(m, "(Intercept)", data.table(analysis = an, model = t))
    } else if (parts[1] %in% c("items", "itemsnom")) { # items_<measure>[_ctrl]: family predictors of the interaction
      # (discovery set); itemsnom_<measure>: the same for the case contrast (NOM/NBNOM in place of CUE/NC)
      y <- parts[2]
      d <- read_scores("E002", t)
      w <- merge(pair_scores(d, CELLS$gp, y), family_predictors(t), by = "prime_family")
      if (parts[1] == "itemsnom") w <- merge(pair_scores(read_scores("E009", t), CELLS$nom, y), family_predictors(t), by = "prime_family")
      f <- a ~ commit + err + (1 | prime_family) + (1 | target_family)
      if (length(parts) > 2) {        # punctuation adaptation of the family (NB - NC on S) as covariate
        pa <- d[cond %in% c("NB", "NC"), .(v = mean(S)), by = .(prime_family, cond)]
        pa <- dcast(pa, prime_family ~ cond, value.var = "v")[, .(prime_family, punct = as.numeric(scale(NB - NC)))]
        w <- merge(w, pa, by = "prime_family"); f <- update(f, . ~ . + punct)
      }
      m <- lmer(f, data = w, control = CTRL)
      res[[t]] <- rbind(row_of(m, "commit", data.table(analysis = an, model = t)),
                        row_of(m, "err", data.table(analysis = an, model = t)))
    } else if (parts[1] == "gen") {   # gen_<coding>: v1 (pre-specified) or v2 (refined)
      k <- parts[2]
      g <- fread(file.path(R, "E012", paste0(t, ".coded.csv.gz")), sep = "\t", quote = "", na.strings = NULL)
      g <- g[get(paste0("cls_", k)) != "AMBIG"]
      g[, trans := as.integer(get(paste0("cls_", k)) == "TRANS")]
      d <- code(g, CELLS$gp, "trans")
      d[, vc := verb * comma]   # uncorrelated by-item slopes for both factors and the interaction
      m <- glmer(y ~ verb * comma + (1 + verb + comma + vc || prime_family) + (1 + verb + comma + vc || target_family),
                 data = d, family = binomial,
                 control = glmerControl(optimizer = "bobyqa", calc.derivs = FALSE), nAGQ = 0)
      s <- coef(summary(m))["verb:comma", ]
      cm <- d[, .(m = mean(y)), by = cond]; setkey(cm, cond)
      res[[t]] <- data.table(analysis = an, model = t, term = "verb:comma", est = s[["Estimate"]], se = s[["Std. Error"]],
                             lo = s[["Estimate"]] - 1.96 * s[["Std. Error"]], hi = s[["Estimate"]] + 1.96 * s[["Std. Error"]],
                             p = s[["Pr(>|z|)"]], singular = isSingular(m), n = nobs(m),
                             pp = 100 * (cm["GP"]$m - cm["NB"]$m - cm["CUE"]$m + cm["NC"]$m))
    } else if (parts[1] == "genraw") {  # genraw_<coding>[_nogp]: GP vs CUE, the raw statistic of the human study
      k <- parts[2]
      g <- fread(file.path(R, "E012", paste0(t, ".coded.csv.gz")), sep = "\t", quote = "", na.strings = NULL)
      g <- g[get(paste0("cls_", k)) != "AMBIG" & cond %in% c("GP", "CUE")]
      if (length(parts) > 2) g <- g[!(as.character(get(paste0("gp_", k))) %in% c("1", "True", "1.0"))]
      g[, trans := as.integer(get(paste0("cls_", k)) == "TRANS")]
      g[, gp := ifelse(cond == "GP", 0.5, -0.5)]
      m <- glmer(trans ~ gp + (1 + gp || prime_family) + (1 + gp || target_family), data = g, family = binomial,
                 control = glmerControl(optimizer = "bobyqa", calc.derivs = FALSE), nAGQ = 0)
      s <- coef(summary(m))["gp", ]
      res[[t]] <- data.table(analysis = an, model = t, term = "gp", est = s[["Estimate"]], se = s[["Std. Error"]],
                             lo = s[["Estimate"]] - 1.96 * s[["Std. Error"]], hi = s[["Estimate"]] + 1.96 * s[["Std. Error"]],
                             p = s[["Pr(>|z|)"]], singular = isSingular(m), n = nobs(m),
                             pp = 100 * (g[cond == "GP", mean(trans)] - g[cond == "CUE", mean(trans)]))
    } else if (parts[1] == "e006") {  # e006_<err|errcont>: within-family effect of the variant's disambiguation error on S
      x <- c(err = "err", errcont = "err_cont")[[parts[2]]]
      s6 <- fread(file.path(R, "E006", paste0(t, ".scores.csv.gz")))
      s6[, S := -lpD]; s6[, c("c", "k") := tstrsplit(cond, "#")]
      w <- dcast(s6, prime_family + k + target_family ~ c, value.var = "S")[, .(prime_family, k, target_family, a = GP - NB - CUE + NC)]
      p6 <- fread(file.path(R, "E006", paste0(t, ".probes.csv")))
      p6[, c("pn", "k") := tstrsplit(probe, "#")]
      p6 <- dcast(p6, family + k ~ pn, value.var = "lp")
      p6[, err := CUE_dis - GP_dis]; p6[, err_cont := CUE_cont - GP_cont]
      p6[, xw := get(x) - mean(get(x)), by = family]; p6[, xw := xw / sd(xw)]   # within-family, standardized
      w <- merge(w, p6[, .(prime_family = family, k, xw)], by = c("prime_family", "k"))
      w <- w[!is.na(a)]
      m <- lmer(a ~ xw + (1 + xw | prime_family) + (1 | target_family) + (1 | prime_family:k), data = w, control = CTRL)
      res[[t]] <- row_of(m, "xw", data.table(analysis = an, model = t))
    }
    cat(an, t, "done\n")
  }
}
fwrite(rbindlist(res, fill = TRUE), file.path(OUT, paste0(an, if (parts[1] == "pooled") "" else paste0("__", paste(models, collapse = "+")), ".csv")))
