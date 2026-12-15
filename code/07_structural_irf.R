# A recursive shock is column j of the lower factor in the chosen order.
# Return to original variable order before propagating the shock.
responses <- function(fit, order = 1:4, H = 36) {
  a <- fit$draws
  dim(a) <- c(prod(dim(a)[1:2]), dim(a)[3])
  n <- nrow(a)
  k <- fit$k
  out <- array(0, c(n, H+1, 4))
  radius <- numeric(n)
  companion <- diag(k-1)[seq_len(k-5), , drop = FALSE]
  S <- matrix(0, 4, 4)
  for (i in seq_len(n)) {
    B <- matrix(a[i, seq_len(k*4)], k)
    A <- rbind(t(B[-1, ]), companion)
    radius[i] <- max(Mod(eigen(A, only.values = TRUE)$values))
    S[fit$pairs] <- a[i, -seq_len(k*4)]
    S[upper.tri(S)] <- t(S)[upper.tri(S)]
    impact <- t(chol(S[order, order]))[match(1:4, order), match(4, order)]
    state <- c(impact / impact[4], numeric(k-5))
    for (h in seq_len(H+1)) {
      out[i,h, ] <- state[1:4]
      state <- A %*% state
    }
  }
  stopifnot(all(is.finite(out)), all(out[,1,4] == 1))
  if (all(order == 1:4)) stopifnot(all(out[,1,1:3] == 0))
  # Sum each draw before computing pointwise quantiles.
  level <- t(apply(out[,,1], 1, cumsum))
  list(irf = out, level = level, radius = radius, order = order)
}
summarize_irf <- function(res, name) {
  do.call(rbind, lapply(1:5, function(j) {
    z <- if (j == 5) res$level else res$irf[,,j]
    q <- t(apply(z, 2, quantile, c(.025,.16,.5,.84,.975)))
    colnames(q) <- c("lo95","lo68","median","hi68","hi95")
    data.frame(model = name, variable = c(series,"IPlevel")[j], month = seq_len(ncol(z))-1,
               q, prob_positive = colMeans(z > 0), prob_negative = colMeans(z < 0))
  }))
}
baseline <- responses(base_fit)
saveRDS(baseline, "results/models/posterior_irf.rds")
irf <- summarize_irf(baseline, "Baseline")
export(irf, "irf_summary")
export(subset(irf, month %in% c(0,3,6,12,18,24,36)), "irf_key_horizons")
