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
kenya_inc <- mpox_ea %>%
  filter(location == "Kenya") %>%
  group_by(date) %>%
  summarise(I = sum(new_cases, na.rm = TRUE), .groups = "drop") %>%
  complete(
    date = seq(min(date), max(date), by = "day"),
    fill = list(I = 0)
  ) %>%
  arrange(date) %>%
  filter(cumsum(I) > 0) %>%
  rename(dates = date)

rt_fit <- estimate_R(
  incid = kenya_inc,
  method = "parametric_si",
  config = make_config(list(mean_si = 8.5, std_si = 5.0))
)

rt_plot <- plot(rt_fit, what = "R") +
  labs(
    title = "Kenya Mpox Time-Varying Reproduction Number (Rt), July 2024 - April 2026",
    subtitle = "Parametric Serial Interval (Mean = 8.5 days, SD = 5.0 days) | Threshold Rt = 1.0",
    x = "Date",
    y = "Estimated Rt (95% Credible Interval)"
  ) +
  coord_cartesian(ylim = c(0, 5)) +
  theme_minimal()

ggsave("kenya_mpox_rt_estimate.png", plot = rt_plot, width = 10, height = 6, dpi = 150)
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
    caption = "Source: WHO / OWID | Analysis: Mercy Jerobon Maraba"
  ) +
  theme_void() +
  theme(plot.title = element_text(face = "bold", size = 13), legend.position = "right")

ggsave("east_africa_mpox_map.png", plot = map_plot, width = 8, height = 7, dpi = 300)
print(map_plot)
