# --- 0. Load Required Libraries ---
library(readxl)
library(tidyverse)
library(forecast)
library(tseries)
library(lubridate)

# --- 1. Data Import, Cleaning, and Time Sorting ---

# ⚠️ WARNING: Please confirm the file path is correct.
file_path <- "/Users/zhanglele/Downloads/KPI monthly.xlsx"

# Read the Excel file, assuming data is in the first worksheet
df_raw <- read_excel(file_path)

# Data cleaning and preparation
df_processed <- df_raw %>%
  # 1. Rename columns for easy handling
  rename(Date = Date, NIM = `Net interest Margin`) %>%
  
  # 2. Convert the Date column to standard datetime format
  mutate(Date = ymd_hms(Date)) %>%
  
  # 3. CRITICAL STEP: Sort data in ascending order by time
  # This fixes any out-of-order data entries in the source file.
  arrange(Date) %>%
  
  # 4. Ensure the NIM column is numeric
  mutate(NIM = as.numeric(NIM))

# Check the structure of the processed data to confirm correct sorting
cat("--- Processed and Sorted Data Preview ---\n")
print(head(df_processed))
print(tail(df_processed))

# --- 2. Convert to Time Series Object (ts) ---

# Get the starting year and month from the first sorted observation
start_year <- year(first(df_processed$Date))
start_month <- month(first(df_processed$Date))

# Create the time series object (frequency = 12 indicates monthly data)
nim_ts <- ts(df_processed$NIM, 
             start = c(start_year, start_month), 
             frequency = 12)

# Plot the time series
plot(nim_ts, main = "Sorted Monthly NIM Time Series", ylab = "NIM (%)")

# --- 3. Stationarity Testing (ADF) and Differencing ---

cat("\n### Raw Series NIM_TS Stationarity Test (ADF Test) ###\n")
# Null Hypothesis (H0): Series is non-stationary (has a unit root)
# Alternative Hypothesis (Ha): Series is stationary

adf_result <- adf.test(nim_ts, alternative = "stationary")
print(adf_result)

if (adf_result$p.value > 0.05) {
  cat("\nResult: P-value > 0.05, H0 not rejected. Series is NON-STATIONARY.\n")
  cat("Differencing is required (d >= 1).\n")
  
  # --- 3.1 First Differencing and Retest ---
  
  # Attempt first-order differencing
  nim_diff1 <- diff(nim_ts, differences = 1)
  
  cat("\n### First-Differenced Series Stationarity Test (ADF Test) ###\n")
  adf_diff_result <- adf.test(nim_diff1, alternative = "stationary")
  print(adf_diff_result)
  
  if (adf_diff_result$p.value <= 0.05) {
    cat("\nResult: P-value <= 0.05. Series is stationary. Difference order d=1 is suitable.\n")
  } else {
    cat("\nWarning: Still non-stationary after one difference. A higher difference order may be needed.\n")
  }
  
  # Plot ACF and PACF for order determination (based on stationary series)
  par(mfrow = c(1, 2))
  acf(nim_diff1, main = "First Differenced Series ACF", lag.max = 24)
  pacf(nim_diff1, main = "First Differenced Series PACF", lag.max = 24)
  par(mfrow = c(1, 1))
  
} else {
  cat("\nResult: P-value <= 0.05. Series is stationary. Difference order d=0 is suitable.\n")
  
  # Plot ACF and PACF for order determination (based on stationary series)
  par(mfrow = c(1, 2))
  acf(nim_ts, main = "Raw Series ACF", lag.max = 24)
  pacf(nim_ts, main = "Raw Series PACF", lag.max = 24)
  par(mfrow = c(1, 1))
}

# --- 4. Automatic ARIMA Model Fitting ---

# Use auto.arima to automatically select the best SARIMA model
# seasonal=TRUE accounts for potential monthly (s=12) seasonality
# stepwise=FALSE and approximation=FALSE ensure a comprehensive search
model_fit <- auto.arima(nim_ts, 
                        seasonal = TRUE, 
                        stepwise = FALSE, 
                        approximation = FALSE,
                        ic = "aic") 

cat("\n--- Best ARIMA/SARIMA Model Summary ---\n")
print(summary(model_fit))

# --- 5. Model Diagnostics: Residual Tests ---

# 5.1 Ljung-Box Test (White Noise Check)
# H0: Residuals are white noise (Model is adequate)
# Ideal outcome: P-value > 0.05
cat("\n--- Residual White Noise Test (Ljung-Box) ---\n")
checkresiduals(model_fit)

# 5.2 Normality Visualization
cat("\n### Residual Normality Visualization ###\n")
par(mfrow = c(1, 2))
hist(residuals(model_fit), main = "Residual Histogram", xlab = "Residuals")
qqnorm(residuals(model_fit), main = "Residual Q-Q Plot")
qqline(residuals(model_fit))
par(mfrow = c(1, 1))


# --- 6. Forecasting Future Values and Output ---

# Set the forecast horizon (e.g., next 6 months)
forecast_horizon <- 6
nim_forecast <- forecast(model_fit, h = forecast_horizon)

# Print the numerical forecast results
cat("\n--- NIM Forecast Values (Next", forecast_horizon, "Months) ---\n")
print(nim_forecast)
# Output columns:
# Point Forecast: The model's point estimate for future NIM.
# Lo 80 / Hi 80: The 80% confidence interval (Lower/Upper bound).
# Lo 95 / Hi 95: The 95% confidence interval (Lower/Upper bound).

# Plot the forecast
plot(nim_forecast, 
     main = paste("NIM ARIMA Forecast (Next", forecast_horizon, "Months)"), 
     ylab = "Net Interest Margin (%)",
     xlab = "Time")