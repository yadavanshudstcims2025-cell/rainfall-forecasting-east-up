# Monthly rainfall forecasting: East Uttar Pradesh (1980-2017)
# Compares seasonal naive, climatology, Holt-Winters and SARIMA on a 2016-2017 hold-out.
# Data: data/rainfall.csv (sub-divisional monthly rainfall, 1901-2017; see README)

d <- read.csv("data/rainfall.csv")
names(d) <- toupper(names(d))
d <- d[toupper(d$SUBDIVISION) == "EAST UTTAR PRADESH" & d$YEAR >= 1980, ]
d <- d[order(d$YEAR), ]
stopifnot(nrow(d) > 0, !anyDuplicated(d$YEAR), all(diff(d$YEAR) == 1))

# Cleaning: wide (one column per month) -> monthly time series
mon <- toupper(month.abb)
x <- suppressWarnings(as.numeric(t(as.matrix(d[, mon]))))
x[which(x < 0)] <- NA
y <- ts(x, start = c(min(d$YEAR), 1), frequency = 12)
cat("Missing months:", sum(is.na(y)), "\n")

# Time-based split: train to 2015, test 2016-2017
train <- window(y, end = c(2015, 12))
test  <- window(y, start = c(2016, 1))
h <- length(test)

# Fill training gaps with that calendar month's median
med <- tapply(train, cycle(train), median, na.rm = TRUE)
gap <- is.na(train)
train[gap] <- med[cycle(train)[gap]]

# Exploration
dir.create("figures", showWarnings = FALSE)
png("figures/01_series.png"); plot(y, ylab = "Rainfall (mm)"); dev.off()
png("figures/02_monthly_boxplot.png"); boxplot(train ~ cycle(train), xlab = "Month", ylab = "Rainfall (mm)"); dev.off()
png("figures/03_stl.png"); plot(stl(train, s.window = "periodic")); dev.off()

# Models
f1 <- ts(rep(tail(train, 12), length.out = h), start = c(2016, 1), frequency = 12)  # seasonal naive
clim <- tapply(train, cycle(train), mean)
f0 <- ts(rep(clim, length.out = h), start = c(2016, 1), frequency = 12)             # monthly mean
f2 <- pmax(predict(HoltWinters(train, seasonal = "additive"), n.ahead = h), 0)
fit <- arima(log1p(train), order = c(1,0,0), seasonal = list(order = c(0,1,1), period = 12))
f3 <- pmax(expm1(predict(fit, n.ahead = h)$pred), 0)

# Evaluation
score <- function(f) c(RMSE = sqrt(mean((test - f)^2, na.rm = TRUE)),
                       MAE  = mean(abs(test - f), na.rm = TRUE))
res <- rbind(SeasonalNaive = score(f1), MonthlyMean = score(f0),
             HoltWinters = score(f2), SARIMA = score(f3))
print(res)
write.csv(round(res, 2), "results.csv")

png("figures/04_forecasts.png")
ts.plot(test, f1, f2, f3, col = 1:4, ylab = "Rainfall (mm)")
legend("topleft", c("Actual", "Seasonal naive", "Holt-Winters", "SARIMA"), col = 1:4, lty = 1)
dev.off()

# Residual diagnostics
png("figures/05_residual_acf.png"); acf(residuals(fit)); dev.off()
print(Box.test(residuals(fit), lag = 24, type = "Ljung-Box", fitdf = 2))
