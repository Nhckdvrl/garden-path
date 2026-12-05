# E022 analysis, as frozen in README.md. Rscript analyze.R (env gp-lmm). Writes results/gp/E022_summary.csv
# A_cell = (GP#v#k|cell - NB#k|cell) - (CUE#v#k - NC#k); c_NP = A_none - A_NP; c_MC = A_none - A_MC
# y ~ cz + ez + (1 + cz + ez | family) + (1 | target) + (1 | family:k:target), predictors from the E018 probes.
suppressMessages({library(lme4); library(lmerTest); library(data.table)})
rows <- list()
files <- sort(Sys.glob("results/gp/E022/*.scores.csv.gz"))
tags <- unique(sub("__s[0-9]+of[0-9]+$", "", sub(".scores.csv.gz", "", basename(files))))
for (t in tags) {
  fs <- files[sub("__s[0-9]+of[0-9]+$", "", sub(".scores.csv.gz", "", basename(files))) == t]
  d <- rbindlist(lapply(fs, function(f) fread(cmd = paste("zcat", f)))); d[, S := -lpD]
  d[, c("pr", "cell") := tstrsplit(cond, "|", fixed = TRUE, fill = "unp")]
  d[, c("kind", "v", "k") := tstrsplit(pr, "#", fill = NA)]
  d[kind %in% c("NB", "NC"), `:=`(k = v, v = NA)]
  ctl <- dcast(d[kind %in% c("NB", "NC")], prime_family + k + target_family ~ kind + cell, value.var = c("L", "S"))
  pr <- dcast(d[kind %in% c("GP", "CUE")], prime_family + v + k + target_family ~ kind + cell, value.var = c("L", "S"))
  w <- merge(pr, ctl, by = c("prime_family", "k", "target_family"))
  for (m in c("L", "S")) {
    base <- w[[paste0(m, "_CUE_unp")]] - w[[paste0(m, "_NC_unp")]]
    A <- function(cl) w[[paste0(m, "_GP_", cl)]] - w[[paste0(m, "_NB_", cl)]] - base
    w[, paste0(m, "_net") := A("none")]
    w[, paste0(m, "_cNP") := A("none") - A("NP")]
    w[, paste0(m, "_cMC") := A("none") - A("MC")]
  }
  p <- fread(sprintf("results/gp/E018/%s.probes.csv", t))
  p[, c("name", "v", "k") := tstrsplit(probe, "#", fill = NA)]
  cm <- dcast(p[name %in% c("V_np", "V_comma")], family + v ~ name, value.var = "lp")[, .(prime_family = family, v, c = V_np - V_comma)]
  er <- dcast(p[name %in% c("GP_dis", "CUE_dis")], family + v + k ~ name, value.var = "lp")[, .(prime_family = family, v, k, e = CUE_dis - GP_dis)]
  x <- merge(merge(w, cm, by = c("prime_family", "v")), er, by = c("prime_family", "v", "k"))
  cv <- unique(x[, .(prime_family, v, c)])[, c_w := c - mean(c), by = prime_family]
  ev <- unique(x[, .(prime_family, v, k, e)])[, e_w := e - mean(e), by = prime_family]
  x <- merge(merge(x, cv[, .(prime_family, v, c_w)], by = c("prime_family", "v")), ev[, .(prime_family, v, k, e_w)],
             by = c("prime_family", "v", "k"))
  x[, cz := c_w / sd(cv$c_w)]; x[, ez := e_w / sd(ev$e_w)]
  for (y in c("L_net", "S_net", "L_cNP", "S_cNP", "L_cMC", "S_cMC")) {
    x[, yy := get(y)]
    mm <- lmer(yy ~ cz + ez + (1 + cz + ez | prime_family) + (1 | target_family) + (1 | prime_family:k:target_family),
               data = x, control = lmerControl(optimizer = "bobyqa", calc.derivs = FALSE))
    s <- coef(summary(mm)); ci <- confint(mm, parm = c("cz", "ez"), method = "Wald")
    for (term in c("cz", "ez")) rows[[length(rows) + 1]] <- data.table(model = t, outcome = y,
      term = c(cz = "commitment", ez = "error")[[term]], est = s[term, "Estimate"], se = s[term, "Std. Error"],
      lo = ci[term, 1], hi = ci[term, 2], t = s[term, "t value"], mean_y = mean(x$yy, na.rm = TRUE), singular = isSingular(mm))
  }
  cat(t, "done\n")
}
out <- rbindlist(rows); fwrite(out, "results/gp/E022_summary.csv")
print(out[, .(model, outcome, term, est = round(est, 3), lo = round(lo, 3), hi = round(hi, 3), t = round(t, 1))])
out[, sig := fifelse(lo > 0, "+", fifelse(hi < 0, "-", "0"))]
print(out[, .(pos = sum(sig == "+"), neg = sum(sig == "-"), n = .N, med = round(median(est), 3)), by = .(outcome, term)])
