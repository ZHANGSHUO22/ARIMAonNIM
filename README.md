```markdown
# Bank NIM Forecasting Analysis 📈

This repository contains an end-to-end R pipeline for analyzing and forecasting the **Net Interest Margin (NIM)** of a financial institution. NIM is a key performance indicator (KPI) representing the difference between interest income and interest expenses.

## 📖 Project Overview

The objective of this project is to transform raw monthly financial data into a robust statistical forecast. The pipeline handles data cleaning, stationarity testing, model selection, and residual diagnostics to ensure the highest predictive accuracy.



## 🛠️ Methodology

The analysis follows a rigorous frequentist statistical approach:

1.  **Time Series Transformation**: Converts raw Excel data into a `ts` object with a frequency of 12 (monthly).
2.  **Stationarity Testing**: Utilizes the **Augmented Dickey-Fuller (ADF) Test**.
    * *Result*: Initial data was non-stationary ($p > 0.05$).
    * *Action*: Applied first-order differencing ($d=1$) to stabilize the mean.
3.  **Model Identification**: Automated selection using `auto.arima` based on the **Akaike Information Criterion (AIC)**.
    * **Selected Model**: $ARIMA(1, 1, 1)$
4.  **Diagnostic Checking**:
    * **Ljung-Box Test**: Verified that residuals are "White Noise" ($p = 0.8851$), meaning no signal is left in the errors.
    * **Normality**: Checked via Q-Q plots and Histograms.



## 📊 Forecast Results

The model predicts a stable outlook for NIM over the next 6 months.

| Month | Point Forecast | 80% Confidence Interval | 95% Confidence Interval |
| :--- | :--- | :--- | :--- |

*Note: As the forecast horizon increases, the confidence interval widens, reflecting higher uncertainty in long-term predictions.*

## 💻 Technical Implementation

### Prerequisites
Install the following R libraries:
```R
install.packages(c("readxl", "tidyverse", "forecast", "tseries", "lubridate"))

```

### File Structure

* `analysis_script.R`: The main processing script.
* `KPI monthly.xlsx`: Input data file (ensure column names match `Date` and `Net interest Margin`).

## ⚖️ License

This project is open-source and available under the MIT License.

---

**Author:** [Zhang Shuo]

**Date:** December 2025

```