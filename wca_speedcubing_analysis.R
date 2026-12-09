library(tidyverse)

# ---------------------------------------------------------
# 1. LOAD WCA RELATIONAL TABLES
# ---------------------------------------------------------

competitions <- read_tsv("WCA_export_Competitions.tsv.bz2", show_col_types = FALSE)
persons      <- read_tsv("WCA_export_Persons.tsv.bz2", show_col_types = FALSE)
rankssingle  <- read_tsv("WCA_export_RanksSingle_333.tsv.bz2", show_col_types = FALSE)
results      <- read_tsv("WCA_export_Results_333.tsv.bz2", show_col_types = FALSE)
roundtypes   <- read_tsv("WCA_export_RoundTypes.tsv.bz2", show_col_types = FALSE)

comp_results <- results %>%
  left_join(select(competitions, id, year, month, day),
            by = c("competitionId" = "id"))

# ---------------------------------------------------------
# 2. ACTIVE CUBERS & SOLVES BEFORE SUB-5 BENCHMARK
# ---------------------------------------------------------

active_sc <- comp_results %>%
  filter(year >= 2022, year <= 2024) %>%
  distinct(competitionId, personId) %>%
  count(personId, name = "comps_count") %>%
  filter(comps_count >= 2)

top_10_ids <- rankssingle %>%
  filter(worldRank <= 10) %>%
  pull(personId)

solves_before_sub5 <- comp_results %>%
  filter(personId %in% top_10_ids) %>%
  left_join(select(roundtypes, id, rank), by = c("roundTypeId" = "id")) %>%
  mutate(start_date = make_date(year, month, day)) %>%
  arrange(personId, start_date, rank) %>%
  pivot_longer(cols = value1:value5, names_to = "attempt", values_to = "time_cs") %>%
  filter(time_cs != 0) %>%
  group_by(personId) %>%
  mutate(solve_number = row_number()) %>%
  filter(time_cs > 0 & time_cs < 500) %>%
  slice(1) %>%
  mutate(attempts_before = solve_number - 1) %>%
  ungroup()

# ---------------------------------------------------------
# 3. CHART 1: Max Park's 12-Year Solve Trajectory
# ---------------------------------------------------------

max_park_solves <- comp_results %>%
  filter(personId == "2012PARK03") %>%
  mutate(solve_date = make_date(year, month, day)) %>%
  pivot_longer(cols = value1:value5, names_to = "attempt", values_to = "time_cs") %>%
  filter(time_cs > 0) %>%
  mutate(time_sec = time_cs / 100)

ggplot(max_park_solves, aes(x = solve_date, y = time_sec)) +
  geom_point(alpha = 0.25, color = "#2b5c8f", size = 1.3) +
  geom_hline(yintercept = 5, linetype = "dashed", color = "#e06d53", linewidth = 0.7) +
  annotate("text", x = as.Date("2013-06-01"), y = 6.3, label = "5-Second Elite Threshold",
           color = "#e06d53", fontface = "bold", size = 3.5) +
  annotate("text", x = as.Date("2021-01-01"), y = 22, label = "2020–21\nPandemic Pause",
           color = "#555555", size = 3.2) +
  annotate("point", x = as.Date("2023-06-11"), y = 3.13, color = "#d95f02", size = 3) +
  annotate("text", x = as.Date("2022-03-01"), y = 2.1, label = "World Record: 3.13s (June 2023)",
           color = "#d95f02", fontface = "bold", size = 3.5) +
  scale_y_continuous(limits = c(0, 40)) +
  labs(
    title = "How a World Champion Drops 15 Seconds Over a Decade",
    subtitle = "Every official 3x3x3 tournament solve by Max Park (2012–2024)",
    x = NULL,
    y = "Solve Time (Seconds)",
    caption = "Source: World Cube Association (WCA) | Analysis by Aimee Dastin"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 15),
    plot.subtitle = element_text(color = "#444444", size = 11, margin = margin(b = 12)),
    plot.caption = element_text(color = "#666666", size = 9, margin = margin(t = 12)),
    panel.grid.minor = element_blank()
  )

ggsave("chart1_max_park_trajectory.png", width = 8, height = 5, dpi = 300)

# ---------------------------------------------------------
# 4. CHART 2: Top 5 Up-and-Coming Speedcubers
# ---------------------------------------------------------

eligible_ids <- rankssingle %>%
  filter(worldRank > 10000, best <= 950) %>%
  select(personId, worldRank, pr_single = best)

up_and_comers <- results %>%
  inner_join(eligible_ids, by = "personId") %>%
  left_join(select(competitions, id, year, month, day), by = c("competitionId" = "id")) %>%
  mutate(start_date = make_date(year, month, day)) %>%
  pivot_longer(cols = value1:value5, names_to = "attempt", values_to = "time_cs") %>%
  filter(time_cs > 0) %>%
  group_by(personId, competitionId, roundTypeId, start_date, pr_single, worldRank) %>%
  summarise(
    round_best = min(time_cs),
    sub_10_in_round = sum(time_cs < 1000),
    .groups = "drop"
  ) %>%
  arrange(personId, start_date) %>%
  group_by(personId, pr_single, worldRank) %>%
  summarise(
    first_score_sec  = first(round_best) / 100,
    latest_score_sec = last(round_best) / 100,
    time_dropped_sec = first_score_sec - latest_score_sec,
    total_sub10      = sum(sub_10_in_round),
    .groups = "drop"
  ) %>%
  filter(total_sub10 >= 3, time_dropped_sec > 0) %>%
  left_join(select(persons, id, name), by = c("personId" = "id")) %>%
  arrange(desc(total_sub10), desc(time_dropped_sec)) %>%
  slice(1:5) %>%
  mutate(
    clean_name = str_trim(str_remove(name, "\\s*\\(.*\\)")),
    pr_sec = pr_single / 100
  )

ggplot(up_and_comers, aes(x = reorder(clean_name, total_sub10), y = total_sub10)) +
  geom_col(fill = "#2b5c8f", width = 0.55) +
  geom_text(
    aes(label = sprintf("%d solves (PR: %.2fs)", total_sub10, pr_sec)),
    hjust = -0.1,
    fontface = "bold",
    size = 3.8,
    color = "#222222"
  ) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 16), breaks = seq(0, 14, 2)) +
  labs(
    title = "Five Rising Speedcubers on the Doorstep of the Global Top 10,000",
    subtitle = "Official sub-10 second solves among competitors ranked >10,000 worldwide with a <9.5s personal record",
    x = NULL,
    y = "Official Sub-10 Second Solves",
    caption = "Source: World Cube Association (WCA) | Analysis by Aimee Dastin"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(color = "#444444", size = 10.5, margin = margin(b = 12)),
    plot.caption = element_text(color = "#666666", size = 9, margin = margin(t = 12)),
    panel.grid.minor = element_blank()
  )

ggsave("chart2_up_and_comers.png", width = 8.5, height = 4.8, dpi = 300)
