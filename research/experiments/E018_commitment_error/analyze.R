# E018 analysis, as frozen in README.md.
# a = GP#v#k - CUE#v#k - NB#k + NC#k per (family, verb, continuation k, target), on L and S (= -lpD).
# c = commitment of verb v (V_np#v - V_comma#v), e = error of v with k (CUE_dis#v#k - GP_dis#v#k), both from the
# model's own probes, centred within family and divided by the pooled within-family SD.
# a ~ c + e + (1 + c + e | family) + (1 | target) + (1 | family:k:target)
# Usage: Rscript analyze.R   (writes results/gp/E018_summary.csv)
suppressMessages({library(lme4); library(lmerTest); library(data.table)})
R <- "results/gp/E018"
rows <- list()
for (f in sort(Sys.glob(file.path(R, "*.scores.csv.gz")))) {
  t <- sub(".scores.csv.gz", "", basename(f))
  d <- fread(f); d[, S := -lpD]
  d[, c("cell", "v", "k") := tstrsplit(cond, "#", fill = NA)]
  ctl <- d[cell %in% c("NB", "NC")]; ctl[, k := v]; ctl[, v := NULL]
  ctl <- dcast(ctl, prime_family + k + target_family ~ cell, value.var = c("L", "S"))
  pr <- d[cell %in% c("GP", "CUE")]
  pr <- dcast(pr, prime_family + v + k + target_family ~ cell, value.var = c("L", "S"))
  w <- merge(pr, ctl, by = c("prime_family", "k", "target_family"))
  w[, aL := L_GP - L_CUE - L_NB + L_NC]; w[, aS := S_GP - S_CUE - S_NB + S_NC]
  p <- fread(file.path(R, paste0(t, ".probes.csv")))
  p[, c("name", "v", "k") := tstrsplit(probe, "#", fill = NA)]
  cm <- dcast(p[name %in% c("V_np", "V_comma")], family + v ~ name, value.var = "lp")[, .(prime_family = family, v, c = V_np - V_comma)]
  er <- dcast(p[name %in% c("GP_dis", "CUE_dis")], family + v + k ~ name, value.var = "lp")[, .(prime_family = family, v, k, e = CUE_dis - GP_dis)]
  x <- merge(merge(w, cm, by = c("prime_family", "v")), er, by = c("prime_family", "v", "k"))
  # within-family centring and pooled within-family SD (computed on the distinct verb / verb x k values)
  cv <- unique(x[, .(prime_family, v, c)])[, c_w := c - mean(c), by = prime_family]
  ev <- unique(x[, .(prime_family, v, k, e)])[, e_w := e - mean(e), by = prime_family]
  x <- merge(merge(x, cv[, .(prime_family, v, c_w)], by = c("prime_family", "v")), ev[, .(prime_family, v, k, e_w)],
             by = c("prime_family", "v", "k"))
  x[, cz := c_w / sd(cv$c_w)]; x[, ez := e_w / sd(ev$e_w)]
  for (y in c("aL", "aS")) {
    x[, yy := get(y)]
    m <- lmer(yy ~ cz + ez + (1 + cz + ez | prime_family) + (1 | target_family) + (1 | prime_family:k:target_family),
              data = x, control = lmerControl(optimizer = "bobyqa", calc.derivs = FALSE))
    s <- coef(summary(m)); ci <- confint(m, parm = c("cz", "ez"), method = "Wald")
    for (term in c("cz", "ez")) rows[[length(rows) + 1]] <- data.table(model = t, measure = sub("a", "", y),
      term = c(cz = "commitment", ez = "error")[[term]], est = s[term, "Estimate"], se = s[term, "Std. Error"],
      lo = ci[term, 1], hi = ci[term, 2], p = s[term, "Pr(>|t|)"], singular = isSingular(m), n = nobs(m),
      n_fam = length(unique(x$prime_family)), sd_c = sd(cv$c_w), sd_e = sd(ev$e_w), r_ce = cor(cv$c_w[match(paste(ev$prime_family, ev$v), paste(cv$prime_family, cv$v))], ev$e_w))
  }
  cat(t, "done\n")
}
out <- rbindlist(rows); fwrite(out, "results/gp/E018_summary.csv")
print(out[, .(model, measure, term, est = round(est, 3), lo = round(lo, 3), hi = round(hi, 3), p = signif(p, 2), singular)])
for (ms in c("L", "S")) for (tm in c("commitment", "error")) {
  z <- out[measure == ms & term == tm]
  cat(sprintf("%s %-10s >0 %d, CI>0 %d, CI<0 %d of %d\n", ms, tm, sum(z$est > 0), sum(z$lo > 0), sum(z$hi < 0), nrow(z)))
}
