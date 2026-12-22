source("code/task4/llm_test_scoring.R")

threshold <- 0.18

stopifnot(
  "sim" %in% names(sampled),
  !anyNA(sampled$sim)
)

threshold_predicted <- as.integer(sampled$sim > threshold)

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
  llm_predicted = predicted,
  threshold_predicted = threshold_predicted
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