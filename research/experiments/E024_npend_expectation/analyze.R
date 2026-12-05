# E021: family predictors (commitment, error) of the NP and MC contributions in E013 removal and E020 implant.
# Usage: Rscript analyze.R   (env gp-lmm). Writes results/gp/E024_summary.csv
suppressPackageStartupMessages({library(data.table); library(lme4); library(lmerTest)})
ROOT <- normalizePath(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "../../.."))
CTRL <- lmerControl(calc.derivs = FALSE)
models <- sub(".scores.csv.gz", "", basename(Sys.glob(file.path(ROOT, "results/gp/E013/*__implant.scores.csv.gz"))))
models <- sub("__implant", "", models)

preds <- function(t) {
  p <- fread(file.path(ROOT, sprintf("results/gp/E002/%s.probes.csv", t)))
  p <- dcast(p[cond == "NONE"], family ~ probe, value.var = "lp", fun.aggregate = mean)
  x <- p[, .(prime_family = family, commit = V_the - V_comma, err = CUE_dis - GP_dis)]
  x <- merge(x, fread(file.path(ROOT, sprintf("results/gp/E024/%s.csv", t)))[, .(prime_family = family, npend = lp_comma_gp - lp_comma_cue)], by = "prime_family"); x[, commit := as.numeric(scale(commit))][, err := as.numeric(scale(err))][, npend := as.numeric(scale(npend))]
  x
}
wide <- function(f, v) {
  d <- fread(cmd = paste("zcat", f))
  d[, S := -lpD]
  dcast(d, prime_family + target_family ~ cond, value.var = v)
}
fit <- function(w, y, lab, t, v) {
  w <- copy(w); w[, a := get(y)]
  m <- lmer(a ~ commit + npend + err + (1 | prime_family) + (1 | target_family), data = w, control = CTRL)
  s <- summary(m)$coefficients; ci <- confint(m, parm = c("commit", "npend", "err"), method = "Wald")
  data.table(model = t, measure = v, contribution = lab, term = c("commit", "npend", "err"),
             est = s[c("commit", "npend", "err"), 1], se = s[c("commit", "npend", "err"), 2], t = s[c("commit", "npend", "err"), 4],
             lo = ci[, 1], hi = ci[, 2], mean_c = mean(w$a, na.rm = TRUE))
}
res <- list()
for (t in models) {
  x <- preds(t)
  for (v in c("S", "L")) {
    r <- wide(file.path(ROOT, sprintf("results/gp/E013/%s.scores.csv.gz", t)), v)
    A <- function(c) (r[[paste0("GP|", c)]] - r[[paste0("NB|", c)]]) - (r$CUE - r$NC)
    r[, `:=`(rem_NP = A("none") - A("NP"), rem_MC = A("none") - A("MC"), rem_both = A("none") - A("both"), net = A("none"))]
    i <- wide(file.path(ROOT, sprintf("results/gp/E013/%s__implant.scores.csv.gz", t)), v)
    E <- function(c) (i[[paste0("CUE|", c)]] - i[["CUE|none"]]) - (i[[paste0("NC|", c)]] - i[["NC|none"]])
    i[, `:=`(imp_NP = E("NP"), imp_MC = E("MC"))]
    w <- merge(merge(r[, .(prime_family, target_family, rem_NP, rem_MC, rem_both, net)],
                     i[, .(prime_family, target_family, imp_NP, imp_MC)], by = c("prime_family", "target_family")),
               x, by = "prime_family")
    for (y in c("net", "rem_NP", "rem_MC", "rem_both", "imp_NP", "imp_MC")) res[[length(res) + 1]] <- fit(w, y, y, t, v)
  }
  cat(t, "done\n")
}
out <- rbindlist(res)
fwrite(out, file.path(ROOT, "results/gp/E024_summary.csv"))
out[, sig := fifelse(lo > 0, "+", fifelse(hi < 0, "-", "0"))]
print(dcast(out, measure + contribution + term ~ model, value.var = "t", fun.aggregate = function(z) round(z, 1)))
print(out[, .(pos = sum(sig == "+"), neg = sum(sig == "-"), n = .N, mean_c = round(median(mean_c), 2)), by = .(measure, contribution, term)])
