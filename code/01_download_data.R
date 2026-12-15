# A refresh is opt-in. Keep the original vintage for replication.
files <- file.path("data/raw", paste0(ids, ".csv"))
if (identical(Sys.getenv("REFRESH_FRED"), "yes")) {
  tmp <- tempfile(pattern = ids)
  for (j in seq_along(ids)) {
    download.file(paste0("https://fred.stlouisfed.org/graph/fredgraph.csv?id=", ids[j]),
                  tmp[j], mode = "wb", method = "libcurl")
    stopifnot(names(read.csv(tmp[j]))[2] == ids[j])
  }
  stopifnot(all(file.copy(tmp, files, overwrite = TRUE)))
  write.csv(data.frame(id = ids, retrieved = Sys.Date(), md5 = unname(tools::md5sum(files))),
            "data/manifest.csv", row.names = FALSE)
}
manifest <- read.csv("data/manifest.csv")
stopifnot(identical(manifest$id, ids), identical(manifest$md5, unname(tools::md5sum(files))))
