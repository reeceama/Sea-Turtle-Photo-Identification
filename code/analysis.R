# Sea turtle photo-identification: final analysis
# The shared final code, combining the best work from each task.
# Self-contained: copy your clean, working code (including any functions, e.g. pair_sims(),
# pair_auc()) into your task's section. Don't source the task files from here.
# Sections run in order, so later tasks can use functions defined in earlier ones.

source("code/setup.R")


# ----- Task 1. Threshold classifiers -----

# Build pairs and calculate cosine similarities

pair_sims <- function(features) {
  
  years <- substr(features$date, 1, 4)
  
  index <- t(combn(nrow(features), 2))
  
  index <- index[years[index[, 1]] != years[index[, 2]], ]
  
  id1 <- features$identity[index[, 1]]
  id2 <- features$identity[index[, 2]]
  
  x <- as.matrix(features[, grep("^feature_", names(features))])
  x <- x / sqrt(rowSums(x^2))
  
  sim <- rowSums(
    x[index[, 1], , drop = FALSE] *
      x[index[, 2], , drop = FALSE]
  )
  
  data.frame(
    img1 = basename(as.character(features$path[index[, 1]])),
    img2 = basename(as.character(features$path[index[, 2]])),
    id1 = id1,
    id2 = id2,
    same = as.integer(id1 == id2),
    sim = sim
  )
}

# Separate left-facing and right-facing images

left <- features[features$orientation == "left", ]
right <- features[features$orientation == "right", ]

pairs_left <- pair_sims(left)
pairs_right <- pair_sims(right)

# Split into validation and test pairs

set.seed(6101)
val_turtles <- sample(
  sort(unique(as.character(features$identity))), 20
)

split_pairs <- function(pairs, val_turtles) {
  
  in1 <- pairs$id1 %in% val_turtles
  in2 <- pairs$id2 %in% val_turtles
  
  list(
    validation = pairs[in1 & in2, ],
    test = pairs[!in1 & !in2, ]
  )
}

split_left <- split_pairs(pairs_left, val_turtles)
split_right <- split_pairs(pairs_right, val_turtles)


# ----- Task 2a. ROC curves and AUC -----
# pair_auc() goes here (from code/task2/pair_auc.R)


# ----- Task 2b. Thresholds and metrics -----

# Candidate thresholds
thresholds <- seq(0.10, 0.70, by = 0.01)

# Calculate validation metrics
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

# Select thresholds using validation data only
left_validation_results <- calculate_validation_metrics(
  split_left$validation, thresholds
)

right_validation_results <- calculate_validation_metrics(
  split_right$validation, thresholds
)

best_left <- left_validation_results[
  which.min(left_validation_results$roc_distance), ]

best_right <- right_validation_results[
  which.min(right_validation_results$roc_distance), ]

T_left <- round(best_left$threshold, 2)
T_right <- round(best_right$threshold, 2)

print(best_left)
print(best_right)

# Evaluate the selected thresholds on test data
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
  
  list(confusion_matrix = cm, metrics = metrics)
}

left_test_result <- evaluate_test(split_left$test, T_left)
right_test_result <- evaluate_test(split_right$test, T_right)

left_test_metrics <- left_test_result$metrics
right_test_metrics <- right_test_result$metrics

print(left_test_result$confusion_matrix)
print(right_test_result$confusion_matrix)
print(left_test_metrics)
print(right_test_metrics)

# Save validation and test results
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

# Save validation threshold comparison graphs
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


# ----- Task 3. LLM classifier -----


# ----- Task 4. LLM vs threshold classifiers -----


# ----- Task 5. PCA -----
# PCA-reduced pairs code goes here (from code/task5/pca_pairs.R)


# ----- Combined results table -----

left_results <- read.csv(
  "outputs/task2/threshold_metrics_left_real.csv"
)

right_results <- read.csv(
  "outputs/task2/threshold_metrics_right_real.csv"
)

left <- left_results[1, ]
right <- right_results[1, ]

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

write.csv(
  results_table,
  "outputs/results_table.csv",
  row.names = FALSE
)
