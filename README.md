# Kenya Mpox Outbreak Pipeline

An end-to-end data pipeline and outbreak analysis of Kenya's mpox outbreak, which began in July 2024. It pulls WHO surveillance data, cleans it, stores it in a SQL database, analyses the outbreak and produces a short-term forecast, with a comparison against Uganda and Tanzania.

## Pipeline

1. **Extract:** downloads WHO mpox surveillance data (published by Our World in Data) with Python.
2. **Transform:** filters Kenya and neighbouring countries, checks for negative values and missing data, aggregates daily reports into weekly totals, and confirms the weekly totals match the reported cumulative count.
3. **Load:** stores the cleaned weekly table in SQLite and uses SQL queries for monthly totals and peak weeks.
4. **Analyse:** epidemic curve, 4-week rolling average, case fatality ratio and the recent weekly growth rate.
5. **Forecast:** a log-linear trend fitted to the latest 8 weeks and projected 4 weeks ahead, tested first on 4 weeks of held-back data.

## Key findings (data to 26 April 2026)

- Kenya reported **1,112 confirmed cases and 19 deaths**, a case fatality ratio of about **1.7%**.
- Cases rose steadily through mid-2025 and **peaked in the week ending 21 September 2025** with 60 cases, then declined.
- Uganda's outbreak peaked about **six months earlier** (March 2025) and was much larger relative to its population, while Kenya's wave came later and was smaller.
- By April 2026, Kenya's cases were **roughly stable at around 5 per week**.
- In the backtest, the forecast was off by an average of **2.2 cases per week**.

![Kenya mpox epidemic curve](kenya_mpox_epicurve.png)

![Mpox in East Africa](east_africa_mpox_comparison.png)

## Limitations

- The source dataset ends in April 2026. WHO AFRO situation reports show the outbreak continued, with 1,189 cumulative cases by mid-July 2026.
- A log-linear trend is a simple short-term projection, not a transmission model. It does not account for vaccination, contact tracing, reporting delays or changes in testing.
- Confirmed cases depend on testing capacity, so true infections are likely higher.

Next steps would be to add county-level data, estimate the reproduction number (Rt), and compare the forecast with a compartmental (SEIR) model.

## Tools

Python, pandas, NumPy, requests, SQLite, scikit-learn, matplotlib

## How to run

Open `mpox_pipeline.py` in Google Colab or Jupyter and run each section in order. No API key is needed.

## Data source

World Health Organization mpox surveillance data, via Our World in Data: https://github.com/owid/monkeypox

## Author

Mercy Jerobon Maraba | [LinkedIn](https://linkedin.com/in/mercy-maraba)
