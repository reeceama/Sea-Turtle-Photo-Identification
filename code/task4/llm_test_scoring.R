source("code/task4/llm_comparison.R")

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
  !anyNA(answers$answer),
  all(answers$answer %in% c("same", "different")),
  sum(sampled$same == 1) == 20,
  sum(sampled$same == 0) == 50
)

ordered_answers <- answers[
  match(sampled$pair_id, answers$pair_id),
]

predicted <- as.integer(
  ordered_answers$answer == "same"
)

llm_results <- classification_metrics(
  truth = sampled$same,
  predicted = predicted
)

llm_pair_results <- data.frame(
  pair_id = sampled$pair_id,
  actual = sampled$same,
  answer = ordered_answers$answer,
  model = ordered_answers$model,
  date = ordered_answers$date,
  predicted = predicted,
  correct = sampled$same == predicted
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

print(llm_results)
