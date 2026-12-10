# Shared data preparation, model, and figures for the scrollytelling story and
# the Word companion. All numbers in the narrative are computed here.
# Mirrors the IDS 702 final report: survey-weighted proportional-odds model of
# happiness with an income-by-sex interaction (2024 GSS, Release 3a).

library(haven)
library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)
library(survey)

# Locate the GSS data file (this folder or repo root)
data_path <- if (file.exists("GSS2024.dta")) {
  "GSS2024.dta"
} else if (file.exists("../GSS2024.dta")) {
  "../GSS2024.dta"
} else {
  stop("GSS2024.dta not found. Place it in this folder or the repo root.")
}

gss_raw <- read_dta(data_path)

gss <- gss_raw |>
  select(happy, income16, sex, age, degree, marital, wrkstat, race,
         vstrat, vpsu, wtssnrps_as) |>
  mutate(across(everything(), ~ as.numeric(zap_missing(.x)))) |>
  mutate(
    happiness = factor(happy, levels = c(3, 2, 1),
                       labels = c("Not too happy", "Pretty happy", "Very happy"),
                       ordered = TRUE),
    very_happy = case_when(happy == 1 ~ 1, happy %in% 2:3 ~ 0, TRUE ~ NA_real_),
    income_group = factor(
      case_when(
        income16 %in% 1:14 ~ "Under $25k",
        income16 %in% 15:18 ~ "$25k\u2013$49.9k",
        income16 %in% 19:20 ~ "$50k\u2013$74.9k",
        income16 %in% 21:22 ~ "$75k\u2013$109.9k",
        income16 %in% 23:26 ~ "$110k+"
      ),
      levels = c("Under $25k", "$25k\u2013$49.9k", "$50k\u2013$74.9k",
                 "$75k\u2013$109.9k", "$110k+")
    ),
    inc_c = as.numeric(income_group) - 3,
    sex_group = factor(sex, levels = 1:2, labels = c("Men", "Women")),
    female = as.numeric(sex == 2),
    age10 = (age - 45) / 10,
    age10sq = age10^2,
    degree_f = factor(degree, levels = 0:4,
                      labels = c("Less than HS", "High school", "Associate",
                                 "Bachelor's", "Graduate")),
    marital_f = factor(
      case_when(
        marital == 1 ~ "Married",
        marital == 2 ~ "Widowed",
        marital %in% 3:4 ~ "Divorced/separated",
        marital == 5 ~ "Never married"
      ),
      levels = c("Married", "Widowed", "Divorced/separated", "Never married")
    ),
    work_f = factor(
      case_when(
        wrkstat %in% c(1, 3) ~ "Full time",
        wrkstat == 2 ~ "Part time",
        wrkstat == 4 ~ "Unemployed",
        wrkstat == 5 ~ "Retired",
        wrkstat %in% 6:8 ~ "Other not working"
      ),
      levels = c("Full time", "Part time", "Unemployed", "Retired",
                 "Other not working")
    ),
    race_f = factor(race, levels = 1:3, labels = c("White", "Black", "Other")),
    w = wtssnrps_as
  )

# Complete-case model sample (matches the final report: n = 3,404)
gss_cc <- gss |>
  filter(complete.cases(happiness, income_group, sex_group, age10, degree_f,
                        marital_f, work_f, race_f, w, vstrat, vpsu), w > 0)

n_cc <- nrow(gss_cc)
fmt_n <- function(x) format(round(x), big.mark = ",", trim = TRUE)
pctf <- function(x) paste0(round(100 * x), "%")

wmean <- function(x, w) weighted.mean(x, w, na.rm = TRUE)

# Descriptive (unadjusted) weighted shares ------------------------------------
mood_tbl <- gss |>
  filter(!is.na(happiness), !is.na(w), w > 0) |>
  group_by(happiness) |>
  summarise(wt = sum(w), .groups = "drop") |>
  mutate(share = wt / sum(wt))

share_pretty <- mood_tbl$share[mood_tbl$happiness == "Pretty happy"]

raw_inc <- gss_cc |>
  group_by(income_group) |>
  summarise(share = wmean(very_happy, w), n = n(), .groups = "drop")

raw_low <- raw_inc$share[raw_inc$income_group == "Under $25k"]
raw_high <- raw_inc$share[raw_inc$income_group == "$110k+"]

married_inc <- gss_cc |>
  group_by(income_group) |>
  summarise(share = wmean(marital_f == "Married", w), .groups = "drop")

mar_low <- married_inc$share[married_inc$income_group == "Under $25k"]
mar_high <- married_inc$share[married_inc$income_group == "$110k+"]

# Survey-weighted proportional-odds model (as in the final report) ------------
options(survey.lonely.psu = "adjust")
des <- svydesign(ids = ~vpsu, strata = ~vstrat, weights = ~w,
                 data = gss_cc, nest = TRUE)

fit <- svyolr(
  happiness ~ inc_c * female + age10 + age10sq + degree_f + marital_f +
    work_f + race_f,
  design = des, method = "logistic"
)

or_income <- exp(coef(fit)["inc_c"])
or_interact <- exp(coef(fit)["inc_c:female"])

# G-computation: adjusted share "very happy", averaging predictions over the
# observed covariate distribution with survey weights.
p_very <- function(data) {
  mm <- model.matrix(
    ~ inc_c * female + age10 + age10sq + degree_f + marital_f + work_f + race_f,
    data = data
  )[, -1, drop = FALSE]
  eta <- as.vector(mm %*% coef(fit)[colnames(mm)])
  1 - plogis(fit$zeta["Pretty happy|Very happy"] - eta)
}

adj_inc_sex <- expand.grid(
  income_group = levels(gss_cc$income_group),
  sex_group = c("Men", "Women"), stringsAsFactors = FALSE
) |>
  rowwise() |>
  mutate(share = {
    d <- gss_cc
    d$inc_c <- match(income_group, levels(gss_cc$income_group)) - 3
    d$female <- as.numeric(sex_group == "Women")
    wmean(p_very(d), gss_cc$w)
  }) |>
  ungroup() |>
  mutate(income_group = factor(income_group, levels = levels(gss_cc$income_group)))

adj_low_m <- adj_inc_sex$share[adj_inc_sex$income_group == "Under $25k" &
                                 adj_inc_sex$sex_group == "Men"]
adj_high_m <- adj_inc_sex$share[adj_inc_sex$income_group == "$110k+" &
                                  adj_inc_sex$sex_group == "Men"]

adj_marital <- tibble(marital_f = levels(gss_cc$marital_f)) |>
  rowwise() |>
  mutate(share = {
    d <- gss_cc
    d$marital_f <- factor(marital_f, levels = levels(gss_cc$marital_f))
    wmean(p_very(d), gss_cc$w)
  }) |>
  ungroup() |>
  mutate(marital_f = factor(marital_f, levels = rev(levels(gss_cc$marital_f))))

adj_married <- adj_marital$share[adj_marital$marital_f == "Married"]
adj_never <- adj_marital$share[adj_marital$marital_f == "Never married"]

# Shared styling ---------------------------------------------------------------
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

cap_src <- "Source: General Social Survey 2024 (NORC), Release 3a. Survey-weighted."
cap_adj <- "Adjusted for age, race, education, marital status, and employment (survey-weighted ordinal model)."

# Figure 1: overall happiness distribution -------------------------------------
p_mood <- ggplot(mood_tbl, aes(happiness, share)) +
  geom_col(fill = col_accent, width = 0.65) +
  geom_text(aes(label = pctf(share)), vjust = -0.5, size = 4.5, color = "grey20") +
  scale_y_continuous(labels = percent, expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "How happy is America?",
    subtitle = "Self-reported happiness among U.S. adults, 2024",
    x = NULL, y = "Share of adults", caption = cap_src
  ) +
  theme_story

# Figure 2: unadjusted share very happy by income -------------------------------
p_raw <- ggplot(raw_inc, aes(income_group, share, group = 1)) +
  geom_line(color = col_accent, linewidth = 1.2) +
  geom_point(color = col_accent, size = 4) +
  geom_text(aes(label = pctf(share)), vjust = -1.1, size = 4.3, color = "grey20") +
  scale_y_continuous(labels = percent, limits = c(0, 0.45)) +
  labs(
    title = "At first glance, money seems to buy happiness",
    subtitle = "Share who say they are \u201cvery happy\u201d, by annual family income, 2024",
    x = "Annual family income", y = "Share \u201cvery happy\u201d", caption = cap_src
  ) +
  theme_story

# Figure 3: marriage rate by income ---------------------------------------------
p_married <- ggplot(married_inc, aes(income_group, share, group = 1)) +
  geom_line(color = "grey40", linewidth = 1.2) +
  geom_point(color = "grey25", size = 4) +
  geom_text(aes(label = pctf(share)), vjust = -1.1, size = 4.3, color = "grey20") +
  scale_y_continuous(labels = percent, limits = c(0, 0.85)) +
  labs(
    title = "But higher-income households look different",
    subtitle = "Share who are married, by annual family income, 2024",
    x = "Annual family income", y = "Share married", caption = cap_src
  ) +
  theme_story

# Figure 4: adjusted share very happy by income and sex ---------------------------
p_adj <- ggplot(adj_inc_sex, aes(income_group, share, color = sex_group,
                                 group = sex_group)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 4) +
  scale_color_manual(values = c(Men = col_men, Women = col_women), name = NULL) +
  scale_y_continuous(labels = percent, limits = c(0, 0.45)) +
  labs(
    title = "Hold everything else fixed, and the climb disappears",
    subtitle = "Estimated share \u201cvery happy\u201d by income and recorded sex, 2024",
    x = "Annual family income", y = "Estimated share \u201cvery happy\u201d",
    caption = cap_adj
  ) +
  theme_story

# Figure 5: adjusted share very happy by marital status ---------------------------
p_marital <- ggplot(adj_marital, aes(share, marital_f)) +
  geom_segment(aes(x = 0, xend = share, yend = marital_f),
               color = "grey75", linewidth = 1) +
  geom_point(color = col_accent, size = 5) +
  geom_text(aes(label = pctf(share)), hjust = -0.7, size = 4.5, color = "grey20") +
  scale_x_continuous(labels = percent, limits = c(0, 0.45)) +
  labs(
    title = "The real divide runs through marriage",
    subtitle = "Estimated share \u201cvery happy\u201d by marital status, 2024",
    x = "Estimated share \u201cvery happy\u201d", y = NULL,
    caption = "Adjusted for income, sex, age, race, education, and employment (survey-weighted ordinal model)."
  ) +
  theme_story
