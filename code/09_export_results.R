# Consistent two-by-two panels. Keep labels readable at website width.
ink <- "#152F46"
blue <- "#116583"
cols <- c(blue, "#BC5029", "#298359", "#7554AB", "#9A6520")
panels <- function(file, title, note, draw) {
  ragg::agg_png(paste0("results/figures/", file, ".png"), 2100, 1480, res = 180)
  on.exit(dev.off())
  par(mfrow = c(2,2), mar = c(4,4.8,2.5,1.4), oma = c(2.5,1,3.6,1),
      col.main = ink, col.axis = ink, col.lab = ink, las = 1, bty = "n", cex = .94)
  for (j in 1:4) draw(j)
  mtext(title, side = 3, outer = TRUE, adj = .035, line = 1, font = 2, cex = 1.32, col = ink)
  mtext(note, side = 1, outer = TRUE, adj = .04, line = .7, cex = .86, col = ink)
}
frame <- function(x, y, title, unit, horizontal) {
  plot(range(x), range(y), type = "n", xlab = horizontal, ylab = unit, main = title, xaxt = "n")
  if (horizontal == "Months after shock") axis(1, at = seq(0,36,6)) else axis(1)
  abline(h = axTicks(2), col = "#E0E7EB")
}
units <- c("Monthly log growth (%)", "Annualized monthly rate (%)", "Percent", "Percent")
panels("01_macro_timeseries", "U.S. economy  /  January 1984 to December 2007",
       "Source: Federal Reserve Board and BLS via FRED. Monthly observations. Inflation uses CPI-U.", function(j) {
  x <- 1984 + (0:287)/12
  frame(x, Y[,j], labels[j], units[j], "Year")
  lines(x, Y[,j], col = blue, lwd = 1.4)
})
pars <- c("IPgrowth_L1_to_IPgrowth","Inflation_L1_to_Inflation",
          "Unemployment_L1_to_Unemployment","Rate_L1_to_Rate")
chain_note <- "Each color represents one chain. Four chains, 8,000 retained draws each. Panels show first own-lag coefficients."
for (type in 1:3) {
  panels(c("02_trace_plots","03_posterior_density","04_autocorrelation")[type],
         c("MCMC paths  /  First 500 retained draws","Posterior densities  /  All retained draws",
           "MCMC autocorrelation  /  All retained draws")[type], chain_note, function(j) {
    m <- base_fit$draws[,,pars[j]]
    if (type == 1) {
      frame(1:500, m[1:500,], labels[j], "Coefficient", "Draw")
      matlines(1:500, m[1:500,], col = adjustcolor(cols[1:4], .68), lty = 1, lwd = .7)
    } else if (type == 2) {
      den <- lapply(1:4, function(i) density(m[,i]))
      frame(unlist(lapply(den, "[[", "x")), unlist(lapply(den, "[[", "y")),
            labels[j], "Density", "Coefficient")
      for (i in 1:4) lines(den[[i]], col = cols[i], lwd = 1.8)
    } else {
      ac <- sapply(1:4, function(i) as.numeric(acf(m[,i], lag.max = 30, plot = FALSE)$acf)[-1])
      frame(1:30, ac, labels[j], "Correlation", "Lag")
      matlines(1:30, ac, lty = 1, col = cols)
    }
  })
}
shown <- c("IPlevel", series[-1])
units <- c("Cumulative log change (%)", "Annualized pp", "Percentage points", "Percentage points")
panels("05_posterior_irf", "Responses to a 1 percentage point U.S. policy rate surprise",
       "Posterior median with 68% (dark) and 95% (light) pointwise credible intervals. Recursive VAR(2), 1984–2007.  pp = percentage points.",
       function(j) {
  d <- irf[irf$variable == shown[j],]
  h <- d$month
  frame(h, c(0,d$lo95,d$hi95), labels[j], units[j], "Months after shock")
  polygon(c(h,rev(h)), c(d$lo95,rev(d$hi95)), col = "#DBEAF3", border = NA)
  polygon(c(h,rev(h)), c(d$lo68,rev(d$hi68)), col = "#8AC6D6", border = NA)
  abline(h = 0, col = "#6B625B", lty = 2)
  lines(h, d$median, col = blue, lwd = 2.6)
})
panels("06_robustness_irf", "Sensitivity of median responses to a 1 percentage point shock",
       "Blue: baseline     Orange: stable only     Green: rate before unemployment     Purple: six lags     Brown: tighter prior",
       function(j) {
  d <- comparison[comparison$variable == shown[j],]
  frame(d$month, c(0,d$median), labels[j], units[j], "Months after shock")
  abline(h = 0, lty = 2)
  matlines(0:36, matrix(d$median, 37), col = cols, lty = c(1,2,3,4,5), lwd = 2)
})
writeLines(capture.output(sessionInfo()), "session_info.txt")
# Machine-readable audit of the full run.
audit <- do.call(rbind, lapply(split(diagnostics, diagnostics$model), function(x) {
  data.frame(model = x$model[1], parameters = nrow(x), max_rhat = max(x$rhat),
             min_bulk = min(x$bulk), min_tail = min(x$tail), max_error_sd = max(x$error_in_sd))
}))
export(audit, "diagnostics_summary")
stopifnot(nrow(comparison) == 5*5*37, all(with(comparison,
  lo95 <= lo68 & lo68 <= median & median <= hi68 & hi68 <= hi95)))
