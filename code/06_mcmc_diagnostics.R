diagnose <- function(fit, name) {
  a <- fit$draws
  stats <- function(x) c(mean = mean(x), sd = sd(x), setNames(quantile(x, c(.025,.5,.975)), c("lo95","median","hi95")),
                         rhat = posterior::rhat(x), bulk = posterior::ess_bulk(x),
                         tail = posterior::ess_tail(x))
  tab <- data.frame(model = name, parameter = dimnames(a)[[3]], t(apply(a, 3, stats)),
                    exact_mean = fit$exact, error_in_sd = fit$mean_error_sd, row.names = NULL)
  stopifnot(all(tab$rhat < 1.01), min(tab$bulk, tab$tail) > 400)
  tab
}
diag0 <- diagnose(base_fit, "Baseline")
export(diag0[,c(2:7,11:12)], "posterior_summary")
export(diag0[,c(2,8:10)], "mcmc_diagnostics")
