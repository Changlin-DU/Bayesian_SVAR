describe <- function(x) c(N = length(x), mean = mean(x), sd = sd(x), min = min(x),
                          median = median(x), max = max(x), extreme_z = max(abs(scale(x))))
export(data.frame(variable = series, t(apply(Y, 2, describe))), "descriptive_statistics")
adf <- function(x) {
  fit <- urca::ur.df(x, type = "drift", lags = 12, selectlags = "BIC")
  c(tau = fit@teststat[1], critical_05 = fit@cval[1, "5pct"],
    reject_unit_root_05 = fit@teststat[1] < fit@cval[1, "5pct"])
}
export(data.frame(variable = series, t(apply(Y, 2, adf))), "stationarity_tests")
