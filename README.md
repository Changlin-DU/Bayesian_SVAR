# How Does an Unexpected Rate Hike Affect the U.S. Economy?

For Blog Post 11, I wanted to see what happens to industrial production, inflation, and unemployment when the federal funds rate unexpectedly rises by one percentage point. I used monthly U.S. data from 1984 to 2007 to estimate a Bayesian SVAR with MCMC.

## Where to find things

| If you're looking for... | Start here |
| --- | --- |
| The main results | [Impulse response plots](results/figures/05_posterior_irf.png) show how each variable responds over 36 months. The [table](results/tables/irf_key_horizons.csv) gives the estimates and credible intervals for selected months. |
| The data | [Original FRED files](data/raw/) and [the data I used in the model](data/processed/var_data.csv). The [data dictionary](data/data_dictionary.md) explains how I calculated growth and inflation. |
| The R scripts | The files in [`code/`](code/) are numbered in the order they run. |
| How I checked MCMC convergence | [Trace plots](results/figures/02_trace_plots.png) and [diagnostic summary](results/tables/diagnostics_summary.csv). |
| How the results change with different assumptions | [Comparison plots](results/figures/06_robustness_irf.png) and a [closer look at inflation and the price level](results/tables/price_puzzle.csv). |

## How to run it

Open [the RStudio project](blogpost11_Bayesian_SVAR.Rproj). I used R 4.6.1.
The first time you run the project, install the package versions listed
in [`renv.lock`](renv.lock).

```r
options(repos = c(CRAN = "https://cloud.r-project.org"))
if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv")
dir.create(".lib", showWarnings = FALSE)
renv::restore(library = normalizePath(".lib"), prompt = FALSE)
```

Then run the following in the RStudio console.

```r
source("run_all.R")
```

The FRED files are already in the repository, so you don't need an API key.
The script saves the [figures](results/figures/), [tables](results/tables/),
and [model estimates](results/models/) in `results/`.
