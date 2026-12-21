# Combined results table — Task 2b test results

source("code/setup.R")

# Read the test-set results
left_results <- read.csv("outputs/task2/threshold_metrics_left_real.csv")
right_results <- read.csv("outputs/task2/threshold_metrics_right_real.csv")

left <- left_results[1, ]
right <- right_results[1, ]

# Format the results table
results_table <- data.frame(
  Metric = c(
    "Threshold",
    "True positives (TP)",
    "False positives (FP)",
    "True negatives (TN)",
    "False negatives (FN)",
    "Sensitivity",
    "Specificity",
    "Accuracy",
    "Precision"
  ),
  Left_facing = c(
    sprintf("%.2f", left$threshold),
    as.character(left$TP),
    as.character(left$FP),
    as.character(left$TN),
    as.character(left$FN),
    sprintf("%.3f", left$sensitivity),
    sprintf("%.3f", left$specificity),
    sprintf("%.3f", left$accuracy),
    sprintf("%.3f", left$precision)
  ),
  Right_facing = c(
    sprintf("%.2f", right$threshold),
    as.character(right$TP),
    as.character(right$FP),
    as.character(right$TN),
    as.character(right$FN),
    sprintf("%.3f", right$sensitivity),
    sprintf("%.3f", right$specificity),
    sprintf("%.3f", right$accuracy),
    sprintf("%.3f", right$precision)
  )
)

# Save the table
write.csv(results_table, "outputs/results_table.csv", row.names = FALSE)