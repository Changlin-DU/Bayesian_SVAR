# Compare the annualized monthly inflation rate with the cumulative CPI gap.
# Undo annualization and sum within each draw before computing intervals.
price_check <- function(res, name) {
  months <- c(1, 6, 12, 24, 36)
  inflation <- res$irf[,,2]
  cpi <- t(apply(inflation / 12, 1, cumsum))
  bounds <- function(x) t(apply(x[, months + 1], 2, quantile, c(.025, .5, .975)))
  data.frame(model = name, month = months,
             inflation_pp = bounds(inflation), cpi_log_pct = bounds(cpi)) |>
    setNames(c("model", "month", "inflation_lo95", "inflation_median", "inflation_hi95",
               "cpi_lo95", "cpi_median", "cpi_hi95"))
}
prices <- price_check(baseline, "Baseline")
stability <- function(res, name) {
  data.frame(model = name, draws = length(res$radius), stable = sum(res$radius < 1),
             share = mean(res$radius < 1), median_radius = median(res$radius))
}
stable <- baseline$radius < 1
restricted <- list(irf = baseline$irf[stable,,,drop = FALSE], level = baseline$level[stable,])
alt <- responses(base_fit, c(1,2,4,3))
comparison <- rbind(irf, summarize_irf(restricted, "Stable only"),
                    summarize_irf(alt, "Rate before unemployment"))
stabs <- stability(baseline, "Baseline")
diagnostics <- diag0
for (j in 1:2) {
  name <- c("Six lags", "Tighter prior")[j]
  fit <- fit_var(c(6,p0)[j], c(.2,.1)[j], 6400 + 100*j)
  diagnostics <- rbind(diagnostics, diagnose(fit, name))
  res <- responses(fit)
  if (name == "Six lags") prices <- rbind(prices, price_check(res, name))
  comparison <- rbind(comparison, summarize_irf(res, name))
  stabs <- rbind(stabs, stability(res, name))
}
export(prices, "price_puzzle")
export(stabs, "stability_summary")
export(diagnostics, "all_model_diagnostics")
export(comparison, "robustness_summary")
