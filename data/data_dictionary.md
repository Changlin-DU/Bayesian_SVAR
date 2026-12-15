# Monthly U.S. data

Downloaded December 14, 2026 via the Federal Reserve Bank of St. Louis FRED graph CSV service. See [manifest](manifest.csv) for file hashes. Raw files preserve the full downloaded histories. These are revised observations, so the model cannot reconstruct the exact information available to policymakers at each meeting.

| FRED series | Origin and units | VAR column | Transformation |
|---|---|---|---|
| [INDPRO](https://fred.stlouisfed.org/series/INDPRO) | Federal Reserve Board, industrial production, index 2017 = 100, seasonally adjusted | IPgrowth | 100 times monthly log difference |
| [CPIAUCSL](https://fred.stlouisfed.org/series/CPIAUCSL) | BLS, all items CPI for all urban consumers, U.S. city average, index 1982–84 = 100, seasonally adjusted | Inflation | 1,200 times monthly log difference, annualized |
| [UNRATE](https://fred.stlouisfed.org/series/UNRATE) | BLS, civilian unemployment rate, percent, seasonally adjusted | Unemployment | Level |
| [FEDFUNDS](https://fred.stlouisfed.org/series/FEDFUNDS) | Federal Reserve Board, effective federal funds rate, percent, monthly average, unadjusted | Rate | Level |

The first day of each month labels the entire month. The aligned file starts in December 1983 to provide the base for January growth. The analysis file covers January 1984 through December 2007. No interpolation or trimming of outliers is applied. The 1984–2007 window focuses on conventional interest rate policy before the financial crisis intensified in 2008.

In the response tables, IPlevel sums IPgrowth responses within each draw in log percentage units. Rate, inflation and unemployment responses are percentage point deviations from a path without the shock. Inflation measures the annualized one-month rate, not year-over-year inflation. Each lo/hi pair gives equal-tailed marginal posterior bounds. Sign probabilities exclude exact zeros.

In price_puzzle.csv, inflation columns are annualized percentage point responses. CPI columns are cumulative log percent gaps, computed by summing monthly inflation responses divided by 12 within each draw before taking quantiles.
