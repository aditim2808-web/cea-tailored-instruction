# ============================================
# Cost-Effectiveness Analysis
# Tailored Instruction Programmes
# India and Kenya: J-PAL Evaluated Programmes
# ============================================
# Run from the repository root. Results are saved in outputs/.

library(tidyverse)
dir.create("outputs", showWarnings = FALSE)

# ============================================
# 1. INPUTS
# ============================================

# Average 2017 exchange rate (rupees per US dollar). The Andhra Pradesh costs
# are in 2017 values.
inr_per_usd <- 65.12

# Round half up, so $0.435 is reported as $0.44
round2 <- function(x) floor(x * 100 + 0.5 + 1e-9) / 100

# Two kinds of input:
#   ratio_published: J-PAL publishes cost per 0.1 SD directly. Cost per child
#                    is implied by that ratio and the effect size.
#   cost_usd:        a cost per child is given. Cost per 0.1 SD is calculated.
programmes <- tribble(
  ~programme,               ~scenario,                           ~country, ~effect_sd, ~cost_usd,          ~ratio_published,
  "Kenya Tracking",         "J-PAL published ratio",             "Kenya",  0.18,       NA,                 0.29,
  "Balsakhi (Pratham)",     "J-PAL published ratio",             "India",  0.28,       NA,                 3.26,
  "TaRL, government-led",   "J-PAL general figure ($10)",        "India",  0.15,       10,                 NA,
  "TaRL, government-led",   "Andhra Pradesh, no extra hour",     "India",  0.15,       1108 / inr_per_usd, NA,
  "TaRL, government-led",   "Andhra Pradesh, extra hour",        "India",  0.15,       2296 / inr_per_usd, NA
)

# Sources
# Kenya effect and ratio, Balsakhi effect and ratio:
#   J-PAL, "Tailoring instruction to students' learning levels to increase learning"
# TaRL effect (Haryana, Hindi only): Banerjee et al. (2016), NBER WP 22746
# TaRL $10: J-PAL, "Teaching at the Right Level to accelerate learning"
#   (J-PAL says "often less than $10", so this is close to an upper value)
# TaRL rupee costs: Copenhagen Consensus, "Andhra Pradesh Priorities: Education"

# ============================================
# 2. COST PER 0.1 SD (lower = more cost-effective)
# ============================================

results <- programmes %>%
  mutate(
    cost_basis = if_else(is.na(ratio_published), "Scenario", "Implied by published ratio"),
    ratio = coalesce(ratio_published, cost_usd / (effect_sd / 0.1)),
    cost_per_child_usd = coalesce(cost_usd, ratio_published * effect_sd / 0.1)
  )

results_out <- results %>%
  transmute(programme, scenario, country, effect_sd, cost_basis,
            cost_usd_per_child = round2(cost_per_child_usd),
            cost_per_0.1sd = round2(ratio))
print(results_out, width = Inf)
write_csv(results_out, "outputs/cea_results.csv")

# ============================================
# 3. SENSITIVITY ANALYSIS
# ============================================

# Costs 20% higher and effects 20% lower, for every programme
sensitivity <- results %>%
  mutate(Baseline = ratio, Pessimistic = ratio * 1.20 / 0.80)

sensitivity %>%
  pivot_longer(c(Baseline, Pessimistic), names_to = "case", values_to = "value") %>%
  transmute(programme, scenario, case, cost_per_0.1sd_adjusted = round2(value)) %>%
  write_csv("outputs/cea_sensitivity.csv")

# Check: Balsakhi with the original study's cost ($2.25 per child per year)
balsakhi_alt <- 2.25 / (0.28 / 0.1)
kenya_ratio  <- 0.29
cat(sprintf("\nBalsakhi at $2.25 per child: $%.2f per 0.1 SD\n", balsakhi_alt))
cat(sprintf("Balsakhi / Kenya, J-PAL ratios: %.1f times\n", 3.26 / kenya_ratio))
cat(sprintf("Balsakhi / Kenya, $2.25 cost:   %.1f times\n", balsakhi_alt / kenya_ratio))

# Cost per child at which TaRL would equal Balsakhi
cat(sprintf("TaRL break-even with Balsakhi:  $%.2f per child\n", 3.26 * 0.15 / 0.1))

# ============================================
# 4. CHARTS (log scale, because values run from $0.29 to $35)
# ============================================

ink <- "#0b0b0b"; muted <- "#52514e"; blue <- "#2a78d6"
usd <- function(x) sprintf("$%.2f", round2(x))
chart_data <- sensitivity %>%
  mutate(label = fct_reorder(paste0(programme, "\n", scenario), ratio, .desc = TRUE))

base_theme <- theme_minimal(base_size = 13) +
  theme(plot.background = element_rect(fill = "white", colour = NA),
        panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold", colour = ink),
        plot.subtitle = element_text(colour = muted, margin = margin(b = 12)),
        plot.caption = element_text(colour = muted, hjust = 0, size = 9),
        axis.text = element_text(colour = ink), axis.title.x = element_text(colour = muted),
        legend.position = "top", legend.justification = "left")
x_axis <- scale_x_log10(breaks = c(0.3, 1, 3, 10, 30), labels = c("$0.30", "$1", "$3", "$10", "$30"),
                        limits = c(0.2, 60))
src <- "Sources: J-PAL; Banerjee et al. (2016); Copenhagen Consensus (Andhra Pradesh). TaRL costs are scenarios, not measured in Haryana.\nDecember 27, 2026"

p1 <- ggplot(chart_data, aes(ratio, label)) +
  geom_point(size = 4.5, colour = blue) +
  geom_text(aes(label = usd(ratio)), hjust = -0.35, colour = ink, size = 4.2) +
  x_axis +
  labs(title = "Tracking in Kenya cost the least per unit of learning",
       subtitle = "Cost per 0.1 SD of learning gain (US dollars, log scale). Lower is better.",
       x = "Cost per 0.1 SD", y = NULL, caption = src) + base_theme
ggsave("outputs/cea_plot.png", p1, width = 10, height = 5.6, dpi = 200)

long <- chart_data %>%
  pivot_longer(c(Baseline, Pessimistic), names_to = "case", values_to = "value")
p2 <- ggplot(chart_data, aes(y = label)) +
  geom_segment(aes(x = Baseline, xend = Pessimistic, yend = label), colour = "#b5b3ac", linewidth = 1) +
  geom_point(data = long, aes(value, label, shape = case), size = 4.2, colour = blue, fill = "white", stroke = 1.4) +
  geom_text(aes(Baseline, label = usd(Baseline)), hjust = 1.35, colour = ink, size = 4) +
  geom_text(aes(Pessimistic, label = usd(Pessimistic)), hjust = -0.35, colour = ink, size = 4) +
  scale_shape_manual(values = c(Baseline = 16, Pessimistic = 21), name = NULL) + x_axis +
  labs(title = "The order of the three programmes holds under pessimistic assumptions",
       subtitle = "Cost per 0.1 SD (US dollars, log scale). Pessimistic: costs 20% higher, effects 20% lower.",
       x = "Cost per 0.1 SD", y = NULL, caption = src) + base_theme
ggsave("outputs/sensitivity_plot.png", p2, width = 10, height = 6, dpi = 200)
