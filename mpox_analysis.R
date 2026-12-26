# mpox_analysis.R
# Epidemiological Modeling (Rt Estimation) & Spatial Visualization for East Africa Mpox

library(tidyverse)
library(EpiEstim)
library(sf)
library(rnaturalearth)
library(scales)

# 1. Load & Clean WHO / Our World in Data Mpox Dataset
url <- paste0(
  "https://",
  paste(c("raw", "githubusercontent", "com"), collapse = "."),
  "/owid/monkeypox/main/owid-monkeypox-data.csv"
)
mpox_raw <- read_csv(url, show_col_types = FALSE)

ea_countries <- c("Kenya", "Uganda", "Tanzania")

mpox_ea <- mpox_raw %>%
  mutate(date = as.Date(date)) %>%
  filter(
    location %in% ea_countries,
    date >= as.Date("2024-07-01"),
    date <= as.Date("2026-04-26")
  ) %>%
  mutate(
    new_cases = pmax(replace_na(new_cases, 0), 0),
    new_deaths = pmax(replace_na(new_deaths, 0), 0)
  )

# 2. Estimate Time-Varying Reproduction Number (Rt) for Kenya
# Kenya's cases are reported once a week (almost always on a Sunday), so the
# other six days are not true zeros. Each weekly total is shared equally across
# its seven days, and Rt is estimated over a sliding 14-day window.
# Windows with fewer than 12 cases are not shown, because Rt is unreliable there.
window_days <- 14
min_cases <- 12

kenya_weekly <- mpox_ea %>%
  filter(location == "Kenya") %>%
  mutate(week_end = date + (7 - as.integer(format(date, "%u")))) %>%
  group_by(week_end) %>%
  summarise(cases = sum(new_cases), .groups = "drop") %>%
  complete(
    week_end = seq(min(week_end), max(week_end), by = "week"),
    fill = list(cases = 0)
  ) %>%
  filter(cumsum(cases) > 0)

kenya_daily <- kenya_weekly %>%
  uncount(7, .id = "day") %>%
  transmute(dates = week_end - 7 + day, I = cases / 7) %>%
  as.data.frame()

stopifnot(abs(sum(kenya_daily$I) - sum(kenya_weekly$cases)) < 1e-6)

t_start <- seq(2, nrow(kenya_daily) - window_days + 1)
t_end <- t_start + window_days - 1

rt_fit <- estimate_R(
  incid = kenya_daily,
  method = "parametric_si",
  config = make_config(list(
    mean_si = 8.5, std_si = 5.0,
    t_start = t_start, t_end = t_end
  ))
)

rt_df <- tibble(
  date = kenya_daily$dates[rt_fit$R$t_end],
  rt = rt_fit$R$`Mean(R)`,
  lower = rt_fit$R$`Quantile.0.025(R)`,
  upper = rt_fit$R$`Quantile.0.975(R)`,
  window_cases = map2_dbl(t_start, t_end, ~ sum(kenya_daily$I[.x:.y]))
) %>%
  # Blank out windows with too few cases, so the line breaks instead of guessing
  mutate(across(c(rt, lower, upper), ~ if_else(window_cases >= min_cases - 1e-6, .x, NA_real_))) %>%
  filter(cumsum(!is.na(rt)) > 0)

rt_plot <- ggplot(rt_df, aes(date)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "#9ecae1", alpha = 0.6) +
  geom_line(aes(y = rt), color = "#08519c", linewidth = 0.9) +
  geom_hline(yintercept = 1, linetype = "dashed") +
  scale_x_date(date_breaks = "2 months", date_labels = "%b %Y") +
  coord_cartesian(ylim = c(0, NA)) +
  labs(
    title = "Kenya Mpox Time-Varying Reproduction Number (Rt)",
    subtitle = "14-day sliding window | Serial interval: mean 8.5 days, SD 5.0 days | Dashed line: Rt = 1",
    x = "Last day of 14-day window",
    y = "Estimated Rt (95% credible interval)",
    caption = "Weekly totals shared equally across days. Windows with fewer than 12 cases are not shown.\nSource: WHO via Our World in Data | Analysis: Mercy Maraba"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    plot.background = element_rect(fill = "white", color = NA)
  )

ggsave("kenya_mpox_rt_estimate-2.png", plot = rt_plot, width = 10, height = 6, dpi = 150)
print(rt_plot)

# 3. Regional Burden Summary & East Africa Choropleth Map
pop_df <- tibble(
  location = c("Kenya", "Uganda", "Tanzania"),
  pop_millions = c(56.4, 50.0, 68.6)
)

summary_ea <- mpox_ea %>%
  group_by(location) %>%
  summarise(
    total_cases = sum(new_cases, na.rm = TRUE),
    total_deaths = sum(new_deaths, na.rm = TRUE),
    cfr_pct = round((total_deaths / pmax(total_cases, 1)) * 100, 2),
    .groups = "drop"
  ) %>%
  right_join(pop_df, by = "location") %>%
  mutate(
    total_cases = replace_na(total_cases, 0),
    total_deaths = replace_na(total_deaths, 0),
    cfr_pct = replace_na(cfr_pct, 0),
    cases_per_100k = round((total_cases / (pop_millions * 1e6)) * 100000, 2)
  )

print(summary_ea)

# Fetch East Africa Map Boundaries
africa_map <- ne_countries(scale = "medium", continent = "Africa", returnclass = "sf") %>%
  mutate(location = ifelse(name == "United Republic of Tanzania", "Tanzania", name)) %>%
  filter(location %in% ea_countries) %>%
  left_join(summary_ea, by = "location")

# Plot & Save Choropleth Map
map_plot <- ggplot(africa_map) +
  geom_sf(aes(fill = cases_per_100k), color = "white", linewidth = 0.6) +
  geom_sf_text(
    aes(
      label = paste0(location, "\nCases: ", comma(total_cases), "\n(", cases_per_100k, "/100k)"),
      color = ifelse(location == "Uganda", "white", "black")
    ),
    size = 3.5, fontface = "bold", show.legend = FALSE
  ) +
  scale_color_identity() +
  scale_fill_distiller(palette = "YlOrRd", direction = 1, name = "Cases per 100k") +
  labs(
    title = "Cumulative Mpox Incidence per 100,000 Population in East Africa",
    subtitle = "WHO Surveillance Data via Our World in Data (July 2024 - April 2026)",
    caption = "Source: WHO / OWID | Analysis: Mercy Maraba"
  ) +
  theme_void() +
  theme(plot.title = element_text(face = "bold", size = 13), legend.position = "right")

ggsave("east_africa_mpox_map-2.png", plot = map_plot, width = 8, height = 7, dpi = 300)
print(map_plot)
