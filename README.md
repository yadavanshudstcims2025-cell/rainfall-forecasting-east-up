# Monthly Rainfall Forecasting: East Uttar Pradesh

Forecasts monthly rainfall for the East Uttar Pradesh meteorological sub-division in R and compares four methods on a held-out period.

## Data
Sub-divisional monthly rainfall, India, 1901-2017 (Government of India, data.gov.in):
https://data.gov.in/resource/sub-divisional-monthly-rainfall-1901-2017

Download it and save it as `data/rainfall.csv` (not included in this repo). This project uses 1980-2017.

## Method
1. Convert the wide table (one column per month) into a monthly time series; mark invalid values as missing and fill training gaps with that month's median.
2. Explore: series plot, monthly boxplots, STL decomposition.
3. Split by time: train 1980-2015, test 2016-2017.
4. Models: seasonal naive, monthly mean, Holt-Winters (additive), SARIMA(1,0,0)(0,1,1)[12] on log(1 + rainfall).
5. Evaluate with RMSE and MAE; check SARIMA residuals with ACF and the Ljung-Box test.

## Results (2016-2017 hold-out)
| Model | RMSE (mm) | MAE (mm) |
|---|---|---|
| Seasonal naive | 57.79 | 36.75 |
| Holt-Winters | 45.90 | 24.73 |
| **SARIMA** | **33.97** | **19.16** |

Ljung-Box test on SARIMA residuals: p = 0.51 (no significant autocorrelation left).
The monthly-mean baseline is computed by the script and saved in `results.csv`.

## Limitations
- Only 24 test months, so the ranking could change with another hold-out period.
- All models underpredict the July peaks.

## Run
```r
source("forecast_rainfall.R")
```
