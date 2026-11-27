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
