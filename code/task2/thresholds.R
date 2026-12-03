# Task 2b — Thresholds and metrics
# Rough exploratory work
# Suggest values for T and report suitable metrics. How should sensitivity and specificity be balanced,
# and which matters more here? Why might accuracy alone be misleading for this dataset?
# Keep everything; move good work into code/analysis.R.
# Save outputs to outputs/task2/.

# Task 2b — Thresholds and metrics
# Rough exploratory work

source("code/setup.R")

# =====================================
# MOCK DATA ANALYSIS
# =====================================

# Previous exploratory work, retained for reference.
# The original mock-pair generator is no longer available.

if (FALSE) {
set.seed(123)
mock_data <- mock_pairs()

# Set a similarity threshold
T <- 0.5

# Predict whether each pair shows the same turtle
mock_data$predicted <- ifelse(mock_data$sim > T, 1, 0)

# Create confusion matrix 
confusion_matrix <- table(
  Actual = mock_data$same,
  Predicted = mock_data$predicted
)

print(confusion_matrix)

# Extract confusion matrix values
TN <- confusion_matrix["0", "0"]
FP <- confusion_matrix["0", "1"]
FN <- confusion_matrix["1", "0"]
TP <- confusion_matrix["1", "1"]

# Calculate performance metrics
sensitivity <- TP / (TP + FN)
specificity <- TN / (TN + FP)
accuracy <- (TP + TN) / sum(confusion_matrix)

#Additional Metrics
precision <- TP / (TP + FP)
balanced_accuracy <- (sensitivity + specificity) / 2

# Display results
sensitivity
specificity
accuracy

# Compare different thresholds
thresholds <- seq(0.3, 0.7, by = 0.01)

threshold_results <- data.frame()

for (t in thresholds) {
  
  mock_data$predicted <- ifelse(mock_data$sim > t, 1, 0)
  
  cm <- table(
    Actual = factor(mock_data$same, levels = c(0, 1)),
    Predicted = factor(mock_data$predicted, levels = c(0, 1))
  )
  
  TN <- cm["0", "0"]
  FP <- cm["0", "1"]
  FN <- cm["1", "0"]
  TP <- cm["1", "1"]
  
  sensitivity <- TP / (TP + FN)
  specificity <- TN / (TN + FP)
  accuracy <- (TP + TN) / sum(cm)
  precision <- TP / (TP + FP)
  balanced_accuracy <- (sensitivity + specificity) / 2
  youden_J <- sensitivity + specificity - 1
  F1 <- 2 * (precision * sensitivity) / (precision + sensitivity)
  
  threshold_results <- rbind(
    threshold_results,
    data.frame(
      threshold = t,
      sensitivity = sensitivity,
      specificity = specificity,
      accuracy = accuracy,
      precision = precision,
      balanced_accuracy = balanced_accuracy,
      youden_J = youden_J,
      F1 = F1
    )
  )
}

print(threshold_results)

# Find threshold with highest Youden's J
best_youden <- threshold_results[
  which.max(threshold_results$youden_J), ]

print(best_youden)

# Find threshold achieving at least 99% specificity
target_specificity <- 0.99

fixed_specificity <- threshold_results[
  which(threshold_results$specificity >= target_specificity)[1], ]

print(fixed_specificity)

# Find threshold with highest F1 score
best_f1 <- threshold_results[
  which.max(threshold_results$F1), ]

print(best_f1)

# Plot sensitivity, specificity and balanced accuracy
plot(
  threshold_results$threshold,
  threshold_results$sensitivity,
  type = "b",
  pch = 16,
  ylim = c(0, 1),
  xlab = "Similarity threshold (T)",
  ylab = "Metric value",
  main = "Threshold comparison"
)

lines(
  threshold_results$threshold,
  threshold_results$specificity,
  type = "b",
  pch = 17,
  lty = 2
)

lines(
  threshold_results$threshold,
  threshold_results$balanced_accuracy,
  type = "b",
  pch = 15,
  lty = 3
)

legend(
  "center",
  legend = c("Sensitivity", "Specificity", "Balanced accuracy"),
  pch = c(16, 17, 15),
  lty = c(1, 2, 3)
)

# Save threshold comparison results
dir.create("outputs/task2", recursive = TRUE, showWarnings = FALSE)

write.csv(
  threshold_results,
  "outputs/task2/threshold_metrics_mock.csv",
  row.names = FALSE
)

# Save threshold comparison graph
png("outputs/task2/threshold_tradeoff_mock.png",
    width = 900,
    height = 650)

plot(
  threshold_results$threshold,
  threshold_results$sensitivity,
  type = "b",
  pch = 16,
  ylim = c(0, 1),
  xlab = "Similarity threshold (T)",
  ylab = "Metric value",
  main = "Threshold comparison"
)

lines(threshold_results$threshold,
      threshold_results$specificity,
      type = "b", pch = 17, lty = 2)

lines(threshold_results$threshold,
      threshold_results$balanced_accuracy,
      type = "b", pch = 15, lty = 3)

legend("center",
       legend = c("Sensitivity", "Specificity", "Balanced accuracy"),
       pch = c(16, 17, 15),
       lty = c(1, 2, 3))

dev.off()
}

# =====================================
# REAL DATA ANALYSIS
# =====================================

# Load the real image pairs
source("code/task1/pairs.R")

left_data <- pairs_left
right_data <- pairs_right

# Set a similarity threshold
T <- 0.31

# Predict whether each pair shows the same turtle
left_data$predicted <- ifelse(left_data$sim > T, 1, 0)
right_data$predicted <- ifelse(right_data$sim > T, 1, 0)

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

# =====================================
# REAL DATA THRESHOLD COMPARISON
# =====================================

# Test different thresholds
thresholds <- seq(0.30, 0.70, by = 0.01)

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
