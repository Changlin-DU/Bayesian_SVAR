# One extra month supplies the December base for January growth.
dates <- seq(as.Date("1983-12-01"), as.Date("2007-12-01"), by = "month")
raw <- data.frame(date = dates)
for (j in seq_along(files)) {
  x <- read.csv(files[j])
  stopifnot(names(x)[2] == ids[j], !anyDuplicated(x[[1]]))
  raw[[ids[j]]] <- x[[2]][match(as.character(dates), x[[1]])]
}
stopifnot(all(is.finite(as.matrix(raw[-1]))), all(raw[2:3] > 0))
Y <- with(raw, cbind(IPgrowth = 100 * diff(log(INDPRO)), Inflation = 1200 * diff(log(CPIAUCSL)),
                     Unemployment = UNRATE[-1], Rate = FEDFUNDS[-1]))
stopifnot(nrow(Y) == 288, identical(colnames(Y), series))
write.csv(raw, "data/processed/macro_data.csv", row.names = FALSE)
write.csv(data.frame(date = dates[-1], Y), "data/processed/var_data.csv", row.names = FALSE)
