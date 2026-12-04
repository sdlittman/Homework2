#!/usr/bin/env Rscript
library(tidyverse)

#read in dataset
df <- read_tsv("../data/Stickle_RNAseq.tsv") |> rename(geno_micro = 'Geno&Micro')

#inspecting the df
summary_df <- df |>
  pivot_longer( #making the table nice and readable (horizontal is ugly)
    cols = where(is.numeric),
    names_to = "gene",
    values_to = "expression"
  ) |>
  group_by(gene) |>
  summarise(
    mean = mean(expression, na.rm = TRUE),
    sd = sd(expression, na.rm = TRUE),
    median = median(expression, na.rm = TRUE),
    min = min(expression, na.rm = TRUE),
    max = max(expression, na.rm = TRUE)
  ) |>
    arrange(readr::parse_number(gene))

summary_df
#determining the 4 genes that vary the most
four_highest_sd <- summary_df |>
  slice_max(order_by = sd, n = 4)

four_highest_sd
#from this, we will be going for gene 280, 212, 174, and 483

#per group summary table output
per_group_summary_table <- df |>
  group_by(geno_micro) |> 
  summarise(across(c(Gene280, Gene212, Gene174, Gene483),
    list(
    mean = ~mean(.x, na.rm = TRUE),
    sd = ~sd(.x, na.rm = TRUE),
    median = ~median(.x, na.rm = TRUE)
    ))
  )

per_group_summary_table

#saving table
write.csv(per_group_summary_table, "../results/per_group_summary_table.csv", row.names = TRUE)

#writing table with mean and variance if all genes (modified inspecting df table)
mean_var_all_genes <- df |>
  pivot_longer(
    cols = where(is.numeric),
    names_to = "gene",
    values_to = "expression"
  ) |>
  group_by(gene) |>
  summarise(
    mean = round(mean(expression, na.rm = TRUE), 2),
    variance = round(var(expression, na.rm = TRUE), 2)
  ) |>
    arrange(readr::parse_number(gene))

write.csv(mean_var_all_genes, "../results/mean_var_all_genes_summary_table.csv", row.names = TRUE)

#violin plus points panel of my four genes
violin_plot <- df |> pivot_longer( 
    cols = where(is.numeric),
    names_to = "gene",
    values_to = "count"
  ) |>
  filter(str_detect(gene, "(280|212|174|483)$")) |>
  ggplot(aes(Genotype, count, fill = Microbiota)) +
  geom_violin(alpha = 0.4, color = NA, position = position_dodge(0.8)) +
  geom_point(aes(color = Microbiota), alpha = 0.6, size = 1.2,
             position = position_jitterdodge(jitter.width = 0.08, dodge.width = 0.8)) +
  scale_fill_viridis_d(end = 0.7) + scale_color_viridis_d(end = 0.7) +
  facet_wrap(~ gene, scales = "free_y", axes = "all_x") +
  labs(x = "Host genotype", y = "Read count",
       title = "Stickleback gut RNA-seq",
       subtitle = "Each point is one fish; violins show the full distribution") +
  theme_minimal(base_size = 14) + theme(legend.position = "top")

ggsave("../results/violin_plot.svg", plot = violin_plot, width = 8, height = 6)

#creating mean variance plot of panel of all genes
mean_var_plot <- mean_var_all_genes |> 
  ggplot(aes(x = mean, y = variance)) +
  scale_y_log10(breaks = 10^(0:9), labels = scales::label_log()) + 
  scale_x_log10(breaks = 10^(0:9), labels = scales::label_log()) +
  geom_point(alpha = 0.6, size = 1.2) +
  geom_abline(slope = 1, intercept = 0, color = "red", linetype = "dashed") +
  scale_fill_viridis_d(end = 0.7) + scale_color_viridis_d(end = 0.7) +
  labs(x = "Mean read count (log scale)", y = "Variance of read counts (log scale)",
       title = "Mean vs Variance of Stickleback gut RNA-seq",
       subtitle = "Each point represents one gene",
       caption = "Red dashed line indicates mean = variance (Poisson expectation)") +
   theme_classic(base_size = 14) + 
   annotation_logticks(sides = "bl",
     outside = TRUE,
     short = unit(0.08, "cm"),
     mid = unit(0.15, "cm"),
     long = unit(0.25, "cm")) +
   coord_cartesian(clip = "off") +
   theme(legend.position = "top")

ggsave("../results/mean_var_plot.svg", plot = mean_var_plot, width = 8, height = 6)
