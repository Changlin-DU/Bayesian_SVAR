design <- function(p, start = p + 1) {
  rows <- start:nrow(Y)
  X <- cbind(const = 1, do.call(cbind, lapply(seq_len(p), function(l) {
    z <- Y[rows - l, ]
    colnames(z) <- paste0(series, "_L", l)
    z
  })))
  list(X = X, Z = Y[rows, ])
}
criteria <- function(p) {
  d <- design(p, 13)
  n <- nrow(d$X)
  k <- ncol(d$X) * 4
  e <- lm.fit(d$X, d$Z)$residuals
  ld <- as.numeric(determinant(crossprod(e) / n)$modulus)
  c(p = p, AIC = ld + 2*k/n, BIC = ld + log(n)*k/n, HQ = ld + 2*log(log(n))*k/n)
}
ic <- as.data.frame(t(sapply(1:12, criteria)))
export(ic, "lag_selection")
p0 <- ic$p[which.min(ic$BIC)]
