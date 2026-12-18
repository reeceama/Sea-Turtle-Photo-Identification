# Task 2b — Thresholds and metrics
# Rough exploratory work
# Suggest values for T and report suitable metrics. How should sensitivity and specificity be balanced,
# and which matters more here? Why might accuracy alone be misleading for this dataset?
# Keep everything; move good work into code/analysis.R.
# Save outputs to outputs/task2/.

# Task 2b — Thresholds and metrics
# Rough exploratory work

source("code/setup.R")

# Load the real image pairs
source("code/task1/pairs.R")

left_data <- pairs_left
right_data <- pairs_right

# Set orientation-specific similarity thresholds
T_left <- 0.14
T_right <- 0.13

# Predict whether each pair shows the same turtle
left_data$predicted <- ifelse(left_data$sim > T_left, 1, 0)
right_data$predicted <- ifelse(right_data$sim > T_right, 1, 0)

# Create confusion matrices
left_cm <- table(
  Actual = factor(left_data$same, levels = c(0, 1)),
  Predicted = factor(left_data$predicted, levels = c(0, 1))
)

right_cm <- table(
  Actual = factor(right_data$same, levels = c(0, 1)),
  Predicted = factor(right_data$predicted, levels = c(0, 1))
)

# Display confusion matrices
print(left_cm)
print(right_cm)

# Calculate metrics for left-side pairs

left_TN <- left_cm["0", "0"]
left_FP <- left_cm["0", "1"]
left_FN <- left_cm["1", "0"]
left_TP <- left_cm["1", "1"]

left_sensitivity <- left_TP / (left_TP + left_FN)
left_specificity <- left_TN / (left_TN + left_FP)
left_accuracy <- (left_TP + left_TN) / sum(left_cm)
left_precision <- left_TP / (left_TP + left_FP)

# Calculate metrics for right-side pairs

right_TN <- right_cm["0", "0"]
right_FP <- right_cm["0", "1"]
right_FN <- right_cm["1", "0"]
right_TP <- right_cm["1", "1"]

right_sensitivity <- right_TP / (right_TP + right_FN)
right_specificity <- right_TN / (right_TN + right_FP)
right_accuracy <- (right_TP + right_TN) / sum(right_cm)
right_precision <- right_TP / (right_TP + right_FP)

# Display results

left_sensitivity
left_specificity
left_accuracy
left_precision

right_sensitivity
right_specificity
right_accuracy
right_precision

# Test different thresholds
thresholds <- seq(0.10, 0.70, by = 0.01)

# Create empty data frames to store results
left_results <- data.frame()
right_results <- data.frame()

# Compare thresholds for left-side pairs
for (t in thresholds) {
  
  predicted <- ifelse(left_data$sim > t, 1, 0)
  
  cm <- table(
    Actual = factor(left_data$same, levels = c(0, 1)),
    Predicted = factor(predicted, levels = c(0, 1))
  )
  
  TN <- cm["0", "0"]
  FP <- cm["0", "1"]
  FN <- cm["1", "0"]
  TP <- cm["1", "1"]
  
  sensitivity <- TP / (TP + FN)
  specificity <- TN / (TN + FP)
  accuracy <- (TP + TN) / sum(cm)
  precision <- ifelse(TP + FP == 0, NA, TP / (TP + FP))
  
  left_results <- rbind(left_results, data.frame(
    threshold = t,
    sensitivity = sensitivity,
    specificity = specificity,
    accuracy = accuracy,
    precision = precision
  ))
}

# Compare thresholds for right-side pairs
for (t in thresholds) {
  
  predicted <- ifelse(right_data$sim > t, 1, 0)
  
  cm <- table(
    Actual = factor(right_data$same, levels = c(0, 1)),
    Predicted = factor(predicted, levels = c(0, 1))
  )
  
  TN <- cm["0", "0"]
  FP <- cm["0", "1"]
  FN <- cm["1", "0"]
  TP <- cm["1", "1"]
  
  sensitivity <- TP / (TP + FN)
  specificity <- TN / (TN + FP)
  accuracy <- (TP + TN) / sum(cm)
  precision <- ifelse(TP + FP == 0, NA, TP / (TP + FP))
  
  right_results <- rbind(right_results, data.frame(
    threshold = t,
    sensitivity = sensitivity,
    specificity = specificity,
    accuracy = accuracy,
    precision = precision
  ))
}

# Display results
print(left_results)
print(right_results)

# Additional threshold comparison metrics

left_results$balanced_accuracy <-
  (left_results$sensitivity + left_results$specificity) / 2

left_results$youden_J <-
  left_results$sensitivity + left_results$specificity - 1

left_results$F1 <-
  2 * left_results$sensitivity * left_results$precision /
  (left_results$sensitivity + left_results$precision)

right_results$balanced_accuracy <-
  (right_results$sensitivity + right_results$specificity) / 2

right_results$youden_J <-
  right_results$sensitivity + right_results$specificity - 1

right_results$F1 <-
  2 * right_results$sensitivity * right_results$precision /
  (right_results$sensitivity + right_results$precision)

# Calculate distance from the top-left ROC corner

left_results$roc_distance <- sqrt(
  (1 - left_results$sensitivity)^2 +
    (1 - left_results$specificity)^2
)

right_results$roc_distance <- sqrt(
  (1 - right_results$sensitivity)^2 +
    (1 - right_results$specificity)^2
)

# Identify the closest thresholds to the top-left corner

best_left <- left_results[
  which.min(left_results$roc_distance), ]

best_right <- right_results[
  which.min(right_results$roc_distance), ]

print(best_left)
print(best_right)

# Display updated results
print(left_results)
print(right_results)

# Save real-data threshold results

write.csv(
  left_results,
  "outputs/task2/threshold_metrics_left_real.csv",
  row.names = FALSE
)

write.csv(
  right_results,
  "outputs/task2/threshold_metrics_right_real.csv",
  row.names = FALSE
)


# Save left-side threshold comparison graph
png("outputs/task2/threshold_tradeoff_left_real.png",
    width = 900, height = 650)

plot(left_results$threshold, left_results$sensitivity,
     type = "b", pch = 16, ylim = c(0, 1),
     xlab = "Similarity threshold",
     ylab = "Metric value",
     main = "Left-side threshold comparison")

lines(left_results$threshold, left_results$specificity,
      type = "b", pch = 17, lty = 2)

lines(left_results$threshold, left_results$balanced_accuracy,
      type = "b", pch = 15, lty = 3)

legend("center",
       legend = c("Sensitivity", "Specificity", "Balanced accuracy"),
       pch = c(16, 17, 15),
       lty = c(1, 2, 3))

dev.off()


# Save right-side threshold comparison graph
png("outputs/task2/threshold_tradeoff_right_real.png",
    width = 900, height = 650)

plot(right_results$threshold, right_results$sensitivity,
     type = "b", pch = 16, ylim = c(0, 1),
     xlab = "Similarity threshold",
     ylab = "Metric value",
     main = "Right-side threshold comparison")

lines(right_results$threshold, right_results$specificity,
      type = "b", pch = 17, lty = 2)

lines(right_results$threshold, right_results$balanced_accuracy,
      type = "b", pch = 15, lty = 3)

legend("center",
       legend = c("Sensitivity", "Specificity", "Balanced accuracy"),
       pch = c(16, 17, 15),
       lty = c(1, 2, 3))

dev.off()
