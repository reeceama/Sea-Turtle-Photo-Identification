# Sea turtle photo-identification: final analysis
# The shared final code, combining the best work from each task.
# Self-contained: copy your clean, working code (including any functions, e.g. pair_sims(),
# pair_auc()) into your task's section. Don't source the task files from here.
# Sections run in order, so later tasks can use functions defined in earlier ones.

source("code/setup.R")


# ----- Task 1. Threshold classifiers -----
# pair_sims() and pairs_left / pairs_right go here (from code/task1/pairs.R)


# ----- Task 2a. ROC curves and AUC -----
# pair_auc() goes here (from code/task2/pair_auc.R)


# ----- Task 2b. Thresholds and metrics -----


# ---- Task 3. LLM classifier ----

sampled <- read.csv(
  "outputs/task3/test_sample_70.csv",
  stringsAsFactors = FALSE
)

answers <- read.csv(
  "outputs/task3/test_llm_answers.csv",
  stringsAsFactors = FALSE
)

answers$answer <- trimws(answers$answer)

stopifnot(
  nrow(sampled) == 70,
  nrow(answers) == 70,
  !anyNA(sampled$pair_id),
  !anyNA(answers$pair_id),
  !anyDuplicated(sampled$pair_id),
  !anyDuplicated(answers$pair_id),
  setequal(sampled$pair_id, answers$pair_id),
  !anyNA(sampled$same),
  all(sampled$same %in% c(0, 1)),
  !anyNA(answers$answer),
  all(answers$answer %in% c("same", "different")),
  sum(sampled$same == 1) == 20,
  sum(sampled$same == 0) == 50
)

ordered_answers <- answers[
  match(sampled$pair_id, answers$pair_id),
]

llm_predicted <- as.integer(
  ordered_answers$answer == "same"
)

# ---- Task 4. LLM vs threshold classifiers ----

classification_metrics <- function(truth, predicted) {
  stopifnot(
    length(truth) > 0,
    length(truth) == length(predicted),
    !anyNA(truth),
    !anyNA(predicted),
    all(truth %in% c(0, 1)),
    all(predicted %in% c(0, 1))
  )

  TP <- sum(truth == 1 & predicted == 1)
  TN <- sum(truth == 0 & predicted == 0)
  FP <- sum(truth == 0 & predicted == 1)
  FN <- sum(truth == 1 & predicted == 0)

  divide <- function(a, b) {
    if (b == 0) NA_real_ else a / b
  }

  sensitivity <- divide(TP, TP + FN)
  specificity <- divide(TN, TN + FP)

  data.frame(
    TP = TP,
    TN = TN,
    FP = FP,
    FN = FN,
    accuracy = divide(TP + TN, length(truth)),
    sensitivity = sensitivity,
    specificity = specificity,
    precision = divide(TP, TP + FP),
    F1 = divide(2 * TP, 2 * TP + FP + FN),
    balanced_accuracy = (sensitivity + specificity) / 2
  )
}

llm_results <- classification_metrics(
  sampled$same,
  llm_predicted
)

llm_pair_results <- data.frame(
  pair_id = sampled$pair_id,
  actual = sampled$same,
  answer = ordered_answers$answer,
  model = ordered_answers$model,
  date = ordered_answers$date,
  predicted = llm_predicted,
  correct = sampled$same == llm_predicted
)

threshold <- 0.18

stopifnot(
  "sim" %in% names(sampled),
  is.numeric(sampled$sim),
  all(is.finite(sampled$sim))
)

threshold_predicted <- as.integer(
  sampled$sim > threshold
)

threshold_results <- classification_metrics(
  sampled$same,
  threshold_predicted
)

comparison <- rbind(
  data.frame(classifier = "LLM", llm_results),
  data.frame(classifier = "Threshold", threshold_results)
)

pair_comparison <- data.frame(
  pair_id = sampled$pair_id,
  actual = sampled$same,
  similarity = sampled$sim,
  llm_predicted = llm_predicted,
  threshold_predicted = threshold_predicted
)

dir.create(
  "outputs/task4",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  llm_results,
  "outputs/task4/llm_test_metrics.csv",
  row.names = FALSE
)

write.csv(
  llm_pair_results,
  "outputs/task4/llm_test_pair_results.csv",
  row.names = FALSE
)

write.csv(
  comparison,
  "outputs/task4/llm_threshold_test_metrics.csv",
  row.names = FALSE
)

write.csv(
  pair_comparison,
  "outputs/task4/llm_threshold_test_pairs.csv",
  row.names = FALSE
)

print(comparison)



# ----- Task 4. LLM vs threshold classifiers -----


# ----- Task 5. PCA -----
# PCA-reduced pairs code goes here (from code/task5/pca_pairs.R)


# ----- Combined results table -----
# From code/results_table.R
