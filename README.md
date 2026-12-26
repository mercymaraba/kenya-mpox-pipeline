# East Africa Mpox Epidemiological Modeling & Spatial Visualization

Time-varying reproduction number ($R_t$) estimation for Kenya and cumulative incidence mapping across Kenya, Uganda, and Tanzania using WHO surveillance data via Our World in Data (`owid/monkeypox`, July 1, 2024 – April 26, 2026).

## Key Cumulative Burden (July 2024 – April 2026)

| Country | Cumulative Cases | Population (Millions) | Incidence per 100k |
| :--- | ---: | ---: | ---: |
| Uganda | 8,512 | 50.0 | 17.02 |
| Kenya | 1,112 | 56.4 | 1.97 |
| Tanzania | 304 | 68.6 | 0.44 |

## Outputs

### Kenya Time-Varying Reproduction Number ($R_t$)
![Kenya Mpox Estimated Rt](./kenya_mpox_rt_estimate-2.png?raw=true)

Rt moved around 1 for most of the period. There was clear evidence of growth around the September 2025 peak: 1.51 (95% credible interval 1.24 to 1.80) for the 14 days ending 21 September 2025.

**Limitation:** sharing weekly totals across days smooths short-term changes, and Rt is based on reported cases by reporting date, not date of infection.

### East Africa Cumulative Incidence per 100,000
![Cumulative Mpox Incidence per 100,000 Population in East Africa](./east_africa_mpox_map-2.png?raw=true)

## Policy Brief
[Translating East Africa Mpox Surveillance into Health Technology Assessment (HTA) Priorities](./HTA_POLICY_BRIEF.md) connects the Rt estimates and the incidence map to an upstream HTA evaluation framework for Kenya (comparators, local cost inputs, DALYs averted, and sensitivity analysis).

## Python Forecast
[Kenya_mpox_pipeline (1).ipynb](./Kenya_mpox_pipeline%20%281%29.ipynb) contains the Kenya epidemic curve and a four-week case forecast.

## Methods
- **Data source:** WHO / Our World in Data (`owid-monkeypox-data.csv`), filtered to `2024-07-01` through `2026-04-26`. Kenya reports weekly, so each weekly total is shared equally across its seven days before `EpiEstim`.
- **$R_t$ estimation:** Parametric serial interval (`mean_si = 8.5` days, `std_si = 5.0` days) via `EpiEstim::estimate_R()`, over a 14-day sliding window. Windows with fewer than 12 cases are not shown.
- **Spatial mapping:** Country boundaries from `rnaturalearth` (`scale = "medium"`) plotted with `sf` and `ggplot2`.

## Reproducing in Google Colab
1. Switch the notebook runtime to **R** (**Runtime > Change runtime type > R**).
2. Install prebuilt spatial and modeling binaries (`r-cran-sf`, `r-cran-rnaturalearth`, `r-cran-rnaturalearthdata`, `r-cran-scales`, `r-cran-epiestim`).
3. Run `mpox_analysis.R` to regenerate the summary table and both PNG figures.
