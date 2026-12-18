# Combined results table
# One summary table of the key numbers from tasks 2, 4 and 5, for the report.
# Not part of any single task, so it lives here rather than in a task folder.
# Reads the saved results from outputs/task2/, outputs/task4/ and outputs/task5/ (it does not rerun the tasks).
# Save the table to outputs/results_table.csv.


# Combined results table

source("code/setup.R")

# Read the real threshold results
left_results <- read.csv("outputs/task2/threshold_metrics_left_real.csv")
right_results <- read.csv("outputs/task2/threshold_metrics_right_real.csv")

# Select the chosen threshold for each orientation
left <- left_results[left_results$threshold == 0.14, ]
right <- right_results[right_results$threshold == 0.13, ]

# Build the report table
results_table <- data.frame(
  Metric = c("Sensitivity", "Specificity", "Accuracy", "Precision"),
  Left_facing = c(left$sensitivity, left$specificity,
                  left$accuracy, left$precision),
  Right_facing = c(right$sensitivity, right$specificity,
                   right$accuracy, right$precision)
)

# Save the table
write.csv(results_table, "outputs/results_table.csv", row.names = FALSE)

