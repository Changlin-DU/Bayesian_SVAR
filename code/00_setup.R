if (dir.exists(".lib")) .libPaths(c(".lib", .libPaths()))
for (pkg in c("posterior", "urca", "ragg")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Restore dependencies first: ", pkg)
}
for (d in c("data/raw", "data/processed", "results/figures", "results/tables", "results/models"))
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
ids <- c("INDPRO", "CPIAUCSL", "UNRATE", "FEDFUNDS")
series <- c("IPgrowth", "Inflation", "Unemployment", "Rate")
labels <- c("Industrial production", "Inflation", "Unemployment", "Federal funds rate")
export <- function(x, name) write.csv(x, paste0("results/tables/", name, ".csv"), row.names = FALSE)
