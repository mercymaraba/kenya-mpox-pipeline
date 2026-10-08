# Kenya Mpox Outbreak Pipeline
# Extract mpox case data, clean it, load it into a SQLite database,
# analyse the outbreak and make a short-term forecast.
#
# Data: WHO mpox surveillance data, as published by Our World in Data on GitHub.
#
# How to run: open Google Colab (colab.research.google.com), create a new
# notebook, and paste each section below into its own cell. Run them in order.

# %% 1. Setup
import io
import sqlite3

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import requests
from sklearn.linear_model import LinearRegression

DATA_URL = "https://raw.githubusercontent.com/owid/monkeypox/main/owid-monkeypox-data.csv"
COUNTRY = "Kenya"
NEIGHBOURS = ["Kenya", "Uganda", "Tanzania"]

# Chart colours (blue, orange, green) that stay readable for colour-blind viewers
COLORS = {"Kenya": "#2a78d6", "Uganda": "#eb6834", "Tanzania": "#1baf7a"}

# %% 2. Extract
response = requests.get(DATA_URL, timeout=120)
response.raise_for_status()
raw = pd.read_csv(io.StringIO(response.text))

print("Rows downloaded:", len(raw))
print("Columns:", raw.columns.tolist())
raw.head()

# %% 3. Transform
def clean_country(df, country):
    """Keep one country, the columns we need, and aggregate to weekly totals."""
    d = df.loc[df["location"] == country, ["location", "date", "new_cases", "new_deaths", "total_cases"]].copy()
    d["date"] = pd.to_datetime(d["date"])
    d[["new_cases", "new_deaths"]] = d[["new_cases", "new_deaths"]].fillna(0)

    # Data quality checks
    negatives = (d[["new_cases", "new_deaths"]] < 0).sum().sum()
    if negatives:
        print(f"{country}: {negatives} negative values found (data corrections), set to 0")
    d[["new_cases", "new_deaths"]] = d[["new_cases", "new_deaths"]].clip(lower=0)

    # Most countries report weekly, so we sum daily rows into weeks ending on Sunday
    weekly = (
        d.set_index("date")[["new_cases", "new_deaths"]]
        .resample("W-SUN")
        .sum()
        .reset_index()
        .rename(columns={"date": "week_ending", "new_cases": "cases", "new_deaths": "deaths"})
    )
    weekly.insert(0, "country", country)
    return weekly

weekly = pd.concat([clean_country(raw, c) for c in NEIGHBOURS], ignore_index=True)

kenya = weekly[weekly["country"] == COUNTRY]
print("Kenya data runs from", kenya["week_ending"].min().date(), "to", kenya["week_ending"].max().date())
print("Total Kenya cases:", int(kenya["cases"].sum()), "| deaths:", int(kenya["deaths"].sum()))

# Check: the weekly sum should match the last cumulative total reported
last_total = raw.loc[raw["location"] == COUNTRY, "total_cases"].dropna().iloc[-1]
print("Cumulative total reported by source:", int(last_total))
weekly.tail()

# %% 4. Load into SQLite
conn = sqlite3.connect("mpox.db")
weekly.assign(week_ending=weekly["week_ending"].dt.strftime("%Y-%m-%d")).to_sql(
    "weekly_mpox", conn, if_exists="replace", index=False
)

# SQL query 1: monthly cases in Kenya
monthly = pd.read_sql(
    """
    SELECT substr(week_ending, 1, 7) AS month, SUM(cases) AS cases, SUM(deaths) AS deaths
    FROM weekly_mpox
    WHERE country = 'Kenya'
    GROUP BY month
    ORDER BY month
    """,
    conn,
)
print(monthly.to_string(index=False))

# SQL query 2: the peak week in each country
peaks = pd.read_sql(
    """
    SELECT country, week_ending AS peak_week, MAX(cases) AS peak_cases
    FROM weekly_mpox
    GROUP BY country
    """,
    conn,
)
peaks

# %% 5. Outbreak analysis
ke = kenya.copy().reset_index(drop=True)

# 4-week rolling average smooths out reporting delays
ke["avg_4wk"] = ke["cases"].rolling(4).mean()

# Case fatality ratio (deaths divided by cases)
cfr = ke["deaths"].sum() / ke["cases"].sum() * 100
print(f"Case fatality ratio: {cfr:.1f}%")

# Recent trend: fit a straight line to log(cases) over the last 8 weeks.
# The slope is the weekly growth rate; it also gives a doubling or halving time.
recent = ke.tail(8)
weeks_index = np.arange(len(recent)).reshape(-1, 1)
trend = LinearRegression().fit(weeks_index, np.log1p(recent["cases"]))
weekly_growth = np.expm1(trend.coef_[0]) * 100
print(f"Average weekly change over the last 8 weeks: {weekly_growth:+.1f}%")

if abs(weekly_growth) < 2:
    print("Cases are roughly stable (less than 2% change per week)")
else:
    days = np.log(2) / abs(trend.coef_[0]) * 7
    direction = "doubling" if trend.coef_[0] > 0 else "halving"
    print(f"Equivalent {direction} time: about {days:.0f} days")

# %% 6. Short-term forecast
# Model: log-linear trend fitted to the most recent 8 weeks, projected 4 weeks ahead.
def fit_and_forecast(series, horizon):
    x = np.arange(len(series)).reshape(-1, 1)
    model = LinearRegression().fit(x, np.log1p(series))
    future_x = np.arange(len(series), len(series) + horizon).reshape(-1, 1)
    return np.expm1(model.predict(future_x)).clip(min=0)

# Backtest: hide the last 4 weeks, forecast them, and compare with what happened
history = ke["cases"].values
train, test = history[-12:-4], history[-4:]
backtest = fit_and_forecast(train, 4)
mae = np.mean(np.abs(test - backtest))
print("Actual last 4 weeks:   ", test.astype(int))
print("Forecast for those weeks:", backtest.round(1))
print(f"Mean absolute error: {mae:.1f} cases per week")

# Real forecast: use the latest 8 weeks
forecast_values = fit_and_forecast(history[-8:], 4)
last_week = ke["week_ending"].max()
forecast = pd.DataFrame(
    {
        "week_ending": pd.date_range(last_week + pd.Timedelta(weeks=1), periods=4, freq="W-SUN"),
        "forecast_cases": forecast_values.round(1),
    }
)
forecast

# %% 7. Charts
plt.rcParams.update({"axes.spines.top": False, "axes.spines.right": False, "font.size": 10})

# Chart A: Kenya epidemic curve with forecast
fig, ax = plt.subplots(figsize=(10, 5))
ax.bar(ke["week_ending"], ke["cases"], width=5, color="#86b6ef", label="Weekly cases")
ax.plot(ke["week_ending"], ke["avg_4wk"], color="#1c5cab", linewidth=2, label="4-week average")
ax.plot(forecast["week_ending"], forecast["forecast_cases"], color="#eb6834",
        linewidth=2, linestyle="--", marker="o", markersize=5, label="4-week forecast")
ax.set_title("Kenya mpox: weekly confirmed cases", loc="left", fontweight="bold")
ax.set_ylabel("Cases per week")
ax.grid(axis="y", color="#e5e4e0", linewidth=0.8)
ax.set_axisbelow(True)
ax.legend(frameon=False)
fig.tight_layout()
fig.savefig("kenya_mpox_epicurve.png", dpi=150)
plt.show()

# Chart B: Kenya compared with neighbours (cases per million, 4-week average)
# Population in millions = total cases / total cases per million
subset = raw[raw["location"].isin(NEIGHBOURS)]
population_millions = (
    (subset["total_cases"] / subset["total_cases_per_million"])
    .replace([np.inf, -np.inf], np.nan)
    .groupby(subset["location"])
    .median()
)
fig, ax = plt.subplots(figsize=(10, 5))
for country in NEIGHBOURS:
    c = weekly[weekly["country"] == country].copy()
    rate = c["cases"].rolling(4).mean() / population_millions[country]
    ax.plot(c["week_ending"], rate, color=COLORS[country], linewidth=2, label=country)
ax.set_title("Mpox in East Africa: weekly cases per million (4-week average)", loc="left", fontweight="bold")
ax.set_ylabel("Cases per million per week")
ax.grid(axis="y", color="#e5e4e0", linewidth=0.8)
ax.set_axisbelow(True)
ax.legend(frameon=False)
fig.tight_layout()
fig.savefig("east_africa_mpox_comparison.png", dpi=150)
plt.show()
