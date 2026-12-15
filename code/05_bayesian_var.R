# Matrix-normal / inverse-Wishart regression. Rows of B are regressors.
# Prior innovation scales use univariate AR(1) residual standard deviations.
s <- apply(Y, 2, function(x) sigma(lm(x[-1] ~ x[-length(x)])))
fit_var <- function(p, lambda, seed, keep = 8000L, warm = 2000L) {
  d <- design(p)
  X <- d$X
  Z <- d$Z
  k <- ncol(X)
  M0 <- matrix(0, k, 4)
  M0[2:5, ] <- diag(c(0, 0, 1, 1))
  P0 <- diag(c(1e-6, as.vector(outer(s, seq_len(p)) / lambda)^2))
  nu0 <- 6
  S0 <- diag(s^2)
  P <- P0 + crossprod(X)
  V <- chol2inv(chol(P))
  M <- V %*% (P0 %*% M0 + crossprod(X, Z))
  S <- S0 + crossprod(Z - X %*% M) + crossprod(M - M0, P0 %*% (M - M0))
  nu <- nu0 + nrow(X)
  L <- t(chol(V))
  U <- chol(P)
  pairs <- which(lower.tri(S, diag = TRUE), arr.ind = TRUE)
  nm <- c(as.vector(outer(colnames(X), series, paste, sep = "_to_")),
          paste("Sigma", series[pairs[,1]], series[pairs[,2]], sep = "_"))
  draws <- array(NA_real_, c(keep, 4, length(nm)), list(NULL, NULL, nm))
  for (chain in 1:4) {
    set.seed(seed + chain)
    Sigma <- diag(s^2) * c(.25, .75, 2, 4)[chain]
    for (i in seq_len(warm + keep)) {
      B <- M + L %*% matrix(rnorm(k*4), k) %*% chol(Sigma)
      scale <- S + crossprod(U %*% (B - M))
      W <- rWishart(1, nu + k, chol2inv(chol(scale)))[,,1]
      Sigma <- chol2inv(chol(W))
      if (i > warm) draws[i - warm, chain, ] <- c(B, Sigma[pairs])
    }
  }
  # Independent check against exact marginal posterior means.
  exact <- c(M, (S / (nu - 5))[pairs])
  err <- abs(apply(draws, 3, mean) - exact) / apply(draws, 3, sd)
  stopifnot(max(err) < .1)
  list(draws = draws, p = p, lambda = lambda, k = k, pairs = pairs, warm = warm,
       seed = seed, exact = exact, mean_error_sd = err)
}
base_fit <- fit_var(p0, .2, 6400)
saveRDS(base_fit, "results/models/posterior_draws.rds")
