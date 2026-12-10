# Shared data preparation and figures for the scrollytelling story and the
# Word companion. All numbers in the narrative are computed here.

library(haven)
library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)

# Locate the CPS MORG data file (repo root or this folder)
data_path <- if (file.exists("morg24.dta")) {
  "morg24.dta"
} else if (file.exists("../morg24.dta")) {
  "../morg24.dta"
} else {
  stop("morg24.dta not found. Place it in the repo root or the scrollytelling folder.")
}

cps_raw <- read_dta(data_path)

# Analysis sample: employed wage and salary workers aged 25-64 with valid
# earnings, hours, education, sex, and weights (same filters as the proposal).
cps <- cps_raw |>
  mutate(across(everything(), ~ if (inherits(.x, "haven_labelled")) {
    as.numeric(zap_missing(.x))
  } else {
    .x
  })) |>
  filter(
    age >= 25, age <= 64,
    lfsr94 %in% c(1, 2),
    class94 %in% 1:5,
    earnwke > 0,
    uhourse > 0, uhourse <= 99,
    earnwt > 0,
    grade92 %in% 31:46,
    sex %in% 1:2
  ) |>
  mutate(
    education = factor(
      case_when(
        grade92 <= 38 ~ "Less than\nhigh school",
        grade92 == 39 ~ "High school",
        grade92 <= 42 ~ "Some college\nor associate",
        grade92 == 43 ~ "Bachelor's",
        TRUE ~ "Graduate"
      ),
      levels = c(
        "Less than\nhigh school", "High school",
        "Some college\nor associate", "Bachelor's", "Graduate"
      )
    ),
    sex_group = factor(sex, levels = 1:2, labels = c("Men", "Women")),
    w = earnwt
  )

# Weighted median helper
wmedian <- function(x, w) {
  o <- order(x)
  x <- x[o]
  w <- w[o]
  cw <- cumsum(w) / sum(w)
  x[which(cw >= 0.5)[1]]
}

fmt_n <- function(x) format(round(x), big.mark = ",", trim = TRUE)

# Headline numbers -----------------------------------------------------------
n_workers <- nrow(cps)
med_all <- wmedian(cps$earnwke, cps$w)

by_educ <- cps |>
  group_by(education) |>
  summarise(median_pay = wmedian(earnwke, w), n = n(), .groups = "drop")

med_hs <- by_educ$median_pay[by_educ$education == "High school"]
med_ba <- by_educ$median_pay[by_educ$education == "Bachelor's"]
med_grad <- by_educ$median_pay[by_educ$education == "Graduate"]
prem_ba_pct <- round(100 * (med_ba - med_hs) / med_hs)

by_educ_sex <- cps |>
  group_by(education, sex_group) |>
  summarise(
    median_pay = wmedian(earnwke, w),
    median_hours = wmedian(uhourse, w),
    n = n(),
    .groups = "drop"
  )

gap_tbl <- by_educ_sex |>
  select(education, sex_group, median_pay) |>
  pivot_wider(names_from = sex_group, values_from = median_pay) |>
  mutate(gap_pct = 100 * (Men - Women) / Men)

gap_min <- round(min(gap_tbl$gap_pct))
gap_max <- round(max(gap_tbl$gap_pct))
gap_grad <- round(gap_tbl$gap_pct[gap_tbl$education == "Graduate"])
gap_hs <- round(gap_tbl$gap_pct[gap_tbl$education == "High school"])
women_ba <- by_educ_sex$median_pay[
  by_educ_sex$education == "Bachelor's" & by_educ_sex$sex_group == "Women"
]
men_ba <- by_educ_sex$median_pay[
  by_educ_sex$education == "Bachelor's" & by_educ_sex$sex_group == "Men"
]
men_somecol <- by_educ_sex$median_pay[
  by_educ_sex$education == "Some college\nor associate" &
    by_educ_sex$sex_group == "Men"
]

# Shared styling --------------------------------------------------------------
col_men <- "#0072B2"
col_women <- "#D55E00"
col_accent <- "#267A70"

theme_story <- theme_minimal(base_size = 15) +
  theme(
    plot.title = element_text(face = "bold", size = 16),
    plot.subtitle = element_text(color = "grey35", size = 12),
    plot.caption = element_text(color = "grey50", size = 9),
    panel.grid.minor = element_blank(),
    legend.position = "top"
  )

cap_src <- "Source: Current Population Survey, Merged Outgoing Rotation Groups, 2024 (NBER extract). Survey-weighted."

# Figure 1: distribution of weekly earnings -----------------------------------
p_dist <- ggplot(cps, aes(earnwke, weight = w)) +
  geom_histogram(binwidth = 100, boundary = 0, fill = col_accent, color = "white", linewidth = 0.2) +
  geom_vline(xintercept = med_all, linetype = "dashed", color = "grey20") +
  annotate("text",
    x = med_all + 60, y = Inf, vjust = 2, hjust = 0,
    label = paste0("Median: ", dollar(med_all)), size = 4.5, color = "grey20"
  ) +
  scale_x_continuous(labels = dollar, limits = c(0, 3100)) +
  scale_y_continuous(labels = NULL) +
  labs(
    title = "What a week of work pays in America",
    subtitle = "Usual weekly earnings (USD), workers aged 25\u201364, 2024",
    x = "Usual weekly earnings (USD)", y = NULL, caption = cap_src
  ) +
  theme_story

# Figure 2: median weekly earnings by education -------------------------------
p_educ <- ggplot(by_educ, aes(education, median_pay)) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = dollar(median_pay)), vjust = -0.5, size = 4.2, color = "grey20") +
  scale_y_continuous(labels = dollar, expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "Each credential raises the median paycheck",
    subtitle = "Median usual weekly earnings (USD) by education, 2024",
    x = NULL, y = "Median weekly earnings (USD)", caption = cap_src
  ) +
  theme_story

# Figure 3: dumbbell, education by sex ----------------------------------------
p_dumbbell <- ggplot(by_educ_sex, aes(median_pay, education)) +
  geom_line(aes(group = education), color = "grey70", linewidth = 1.2) +
  geom_point(aes(color = sex_group), size = 4.5) +
  scale_color_manual(values = c(Men = col_men, Women = col_women), name = NULL) +
  scale_x_continuous(labels = dollar) +
  labs(
    title = "The same diploma, a different paycheck",
    subtitle = "Median usual weekly earnings (USD) by education and recorded sex, 2024",
    x = "Median weekly earnings (USD)", y = NULL, caption = cap_src
  ) +
  theme_story

# Figure 4: percent gap by education ------------------------------------------
p_gap <- ggplot(gap_tbl, aes(education, gap_pct)) +
  geom_col(fill = col_women, width = 0.65) +
  geom_text(aes(label = paste0(round(gap_pct), "%")), vjust = -0.5, size = 4.2, color = "grey20") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "The gap persists at every rung of the ladder",
    subtitle = "How much lower the median weekly paycheck is for women than men (%), 2024",
    x = NULL, y = "Gap in median weekly earnings (%)", caption = cap_src
  ) +
  theme_story

# Figure 5: weekly hours by education and sex ---------------------------------
p_hours <- ggplot(by_educ_sex, aes(education, median_hours, fill = sex_group)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.65) +
  geom_text(aes(label = median_hours),
    position = position_dodge(width = 0.7),
    vjust = -0.5, size = 4, color = "grey20"
  ) +
  scale_fill_manual(values = c(Men = col_men, Women = col_women), name = NULL) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "Hours differ \u2014 but not by nearly enough",
    subtitle = "Median usual weekly work hours by education and recorded sex, 2024",
    x = NULL, y = "Median weekly hours", caption = cap_src
  ) +
  theme_story
