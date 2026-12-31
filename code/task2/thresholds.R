# Task 2b — Thresholds and metrics
# Select thresholds using validation data only.
# Evaluate final performance using test data only.

source("code/setup.R")
source("code/task1/pairs.R")

# Candidate thresholds
thresholds <- seq(0.10, 0.70, by = 0.01)


# ----- Select thresholds using validation data -----

calculate_validation_metrics <- function(data, thresholds) {
  
  results <- data.frame(
    threshold = thresholds,
    sensitivity = NA,
    specificity = NA
  )
  
  for (i in seq_along(thresholds)) {
    
    t <- thresholds[i]
    
    predicted <- ifelse(data$sim > t, 1, 0)
    
    cm <- table(
      Actual = factor(data$same, levels = c(0, 1)),
      Predicted = factor(predicted, levels = c(0, 1))
    )
    
    TN <- cm["0", "0"]
    FP <- cm["0", "1"]
    FN <- cm["1", "0"]
    TP <- cm["1", "1"]
    
    results$sensitivity[i] <- TP / (TP + FN)
    results$specificity[i] <- TN / (TN + FP)
  }
  
  results$balanced_accuracy <-
    (results$sensitivity + results$specificity) / 2
  
  results$roc_distance <- sqrt(
    (1 - results$sensitivity)^2 +
      (1 - results$specificity)^2
  )
  
  results
}

# Calculate validation results separately for each orientation

left_validation_results <- calculate_validation_metrics(
  split_left$validation, thresholds
)

right_validation_results <- calculate_validation_metrics(
  split_right$validation, thresholds
)

# Select the thresholds closest to the top-left ROC corner

best_left <- left_validation_results[
  which.min(left_validation_results$roc_distance), ]

best_right <- right_validation_results[
  which.min(right_validation_results$roc_distance), ]

T_left <- round(best_left$threshold, 2)
T_right <- round(best_right$threshold, 2)

print(best_left)
print(best_right)

cat("Selected left threshold:", T_left, "\n")
cat("Selected right threshold:", T_right, "\n")


# ----- Evaluate using test data only -----

evaluate_test <- function(data, threshold) {
  
  predicted <- ifelse(data$sim > threshold, 1, 0)
  
  cm <- table(
    Actual = factor(data$same, levels = c(0, 1)),
    Predicted = factor(predicted, levels = c(0, 1))
  )
  
  TN <- cm["0", "0"]
  FP <- cm["0", "1"]
  FN <- cm["1", "0"]
  TP <- cm["1", "1"]
  
  metrics <- data.frame(
    threshold = threshold,
    TP = TP,
    FP = FP,
    TN = TN,
    FN = FN,
    sensitivity = TP / (TP + FN),
    specificity = TN / (TN + FP),
    accuracy = (TP + TN) / sum(cm),
    precision = ifelse(TP + FP == 0, NA, TP / (TP + FP))
  )
  
  list(
    confusion_matrix = cm,
    metrics = metrics
  )
}

# Evaluate the fixed validation-selected thresholds on test data

left_test_result <- evaluate_test(split_left$test, T_left)
right_test_result <- evaluate_test(split_right$test, T_right)

cat("\nLeft-facing test confusion matrix:\n")
print(left_test_result$confusion_matrix)

cat("\nRight-facing test confusion matrix:\n")
print(right_test_result$confusion_matrix)

left_test_metrics <- left_test_result$metrics
right_test_metrics <- right_test_result$metrics

cat("\nLeft-facing test metrics:\n")
print(left_test_metrics)

cat("\nRight-facing test metrics:\n")
print(right_test_metrics)


# ----- Save results -----

write.csv(
  left_validation_results,
  "outputs/task2/threshold_metrics_left_validation.csv",
  row.names = FALSE
)

write.csv(
  right_validation_results,
  "outputs/task2/threshold_metrics_right_validation.csv",
  row.names = FALSE
)

write.csv(
  left_test_metrics,
  "outputs/task2/threshold_metrics_left_real.csv",
  row.names = FALSE
)

write.csv(
  right_test_metrics,
  "outputs/task2/threshold_metrics_right_real.csv",
  row.names = FALSE
)


# ----- Validation threshold comparison graphs -----

png("outputs/task2/threshold_tradeoff_left_real.png",
    width = 900, height = 650)

plot(left_validation_results$threshold,
     left_validation_results$sensitivity,
     type = "b", pch = 16, ylim = c(0, 1),
     xlab = "Similarity threshold",
     ylab = "Metric value",
     main = "Left-facing validation threshold comparison")

lines(left_validation_results$threshold,
      left_validation_results$specificity,
      type = "b", pch = 17, lty = 2)

lines(left_validation_results$threshold,
      left_validation_results$balanced_accuracy,
      type = "b", pch = 15, lty = 3)

legend("center",
       legend = c("Sensitivity", "Specificity", "Balanced accuracy"),
       pch = c(16, 17, 15),
       lty = c(1, 2, 3))

dev.off()


png("outputs/task2/threshold_tradeoff_right_real.png",
    width = 900, height = 650)

plot(right_validation_results$threshold,
     right_validation_results$sensitivity,
     type = "b", pch = 16, ylim = c(0, 1),
     xlab = "Similarity threshold",
     ylab = "Metric value",
     main = "Right-facing validation threshold comparison")

lines(right_validation_results$threshold,
      right_validation_results$specificity,
      type = "b", pch = 17, lty = 2)

lines(right_validation_results$threshold,
      right_validation_results$balanced_accuracy,
      type = "b", pch = 15, lty = 3)

legend("center",
       legend = c("Sensitivity", "Specificity", "Balanced accuracy"),
       pch = c(16, 17, 15),
       lty = c(1, 2, 3))

dev.off()