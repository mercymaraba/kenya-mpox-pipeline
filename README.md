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
![Kenya Mpox Estimated Rt (July 2024 – April 2026)](./kenya_mpox_rt_estimate-2.png?raw=true)

### East Africa Cumulative Incidence per 100,000
![Cumulative Mpox Incidence per 100,000 Population in East Africa](./east_africa_mpox_map-2.png?raw=true)

## Policy Brief
⁠(- [Translating East Africa Mpox Surveillance into Health Technology Assessment (HTA) Priorities](./HTA_POLICY_BRIEF.md)) - connects the Rt model and cross-border incidence map to an upstream HTA evaluation framework for Kenya (comparators, local cost inputs, DALYs averted, and sensitivity analysis).


## Methods
- **Data source:** WHO / Our World in Data (`owid-monkeypox-data.csv`), filtered to `2024-07-01` through `2026-04-26` with continuous daily calendar padding for `EpiEstim`.
- **$R_t$ estimation:** Parametric serial interval (`mean_si = 8.5` days, `std_si = 5.0` days) via `EpiEstim::estimate_R()`.
- **Spatial mapping:** Country boundaries from `rnaturalearth` (`scale = "medium"`) plotted with `sf` and `ggplot2`.

## Reproducing in Google Colab
1. Switch the notebook runtime to **R** (**Runtime > Change runtime type > R**).
2. Install prebuilt spatial and modeling binaries (`r-cran-sf`, `r-cran-rnaturalearth`, `r-cran-rnaturalearthdata`, `r-cran-scales`, `r-cran-epiestim`).
3. Run `mpox_analysis.R` to regenerate the summary table and both PNG figures.
