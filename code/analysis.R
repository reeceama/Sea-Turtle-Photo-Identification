# Sea turtle photo-identification: final analysis
# The shared final code, combining the best work from each task.
# Self-contained: copy your clean, working code (including any functions, e.g. pair_sims(),
# pair_auc()) into your task's section. Don't source the task files from here.
# Sections run in order, so later tasks can use functions defined in earlier ones.

source("code/setup.R")


# ----- Task 1. Threshold classifiers -----
# pair_sims(features): cosine similarities for every same-side, different-year pair.
pair_sims <- function(features) {
  # The year each photo was taken.
  years <- substr(features$date, 1, 4)

  # Every possible pair of photos, keeping only the pairs taken in different years.
  index <- t(combn(nrow(features), 2))
  index <- index[years[index[, 1]] != years[index[, 2]], ]

  # Whether both photos are the same turtle.
  id1 <- features$identity[index[, 1]]
  id2 <- features$identity[index[, 2]]

  # Cosine similarity between the two feature vectors.
  x <- as.matrix(features[, grep("^feature_", names(features))])
  x <- x / sqrt(rowSums(x^2))
  sim <- rowSums(x[index[, 1], , drop = FALSE] * x[index[, 2], , drop = FALSE])

  data.frame(
    img1 = basename(as.character(features$path[index[, 1]])),
    img2 = basename(as.character(features$path[index[, 2]])),
    id1 = id1,
    id2 = id2,
    same = as.integer(id1 == id2),
    sim = sim
  )
}

# Left-left and right-right pairs: 2,641 per side, 40 matches
pairs_left <- pair_sims(features[features$orientation == "left", ])
pairs_right <- pair_sims(features[features$orientation == "right", ])

# Validation and test pairs: 20 turtles picked at random for validation, the rest for testing
set.seed(6101)
val_turtles <- sample(sort(unique(as.character(features$identity))), 20)

# Keep pairs where both turtles are in the same group, and drop pairs that mix the two.
split_pairs <- function(pairs, val_turtles) {
  in1 <- pairs$id1 %in% val_turtles
  in2 <- pairs$id2 %in% val_turtles
  list(validation = pairs[in1 & in2, ], test = pairs[!in1 & !in2, ])
}
split_left <- split_pairs(pairs_left, val_turtles)
split_right <- split_pairs(pairs_right, val_turtles)

# The classifier: same turtle if the similarity is above T
classify <- function(pairs, T) {
  as.integer(pairs$sim > T)
}

# How many pairs are predicted correctly and incorrectly at threshold T
confusion <- function(pairs, T) {
  table(predicted = factor(classify(pairs, T), levels = 0:1),
        actual = factor(pairs$same, levels = 0:1))
}

# Both classifiers at the threshold chosen in task 2b, on all eligible pairs
print(confusion(pairs_left, 0.18))
print(confusion(pairs_right, 0.18))

# On the test pairs only, as in task 2b
print(confusion(split_left$test, 0.18))
print(confusion(split_right$test, 0.18))

# Similarities of matching and non-matching pairs, for each side
plot_sims <- function(pairs, side) {
  breaks <- seq(-0.2, 0.8, by = 0.05)
  hist(pairs$sim[pairs$same == 0], breaks = breaks, freq = FALSE,
       col = "grey80", border = "white", ylim = c(0, 7),
       main = paste(side, "pairs"), xlab = "Cosine similarity")
  hist(pairs$sim[pairs$same == 1], breaks = breaks, freq = FALSE,
       col = rgb(0.8, 0.2, 0.2, 0.5), border = "white", add = TRUE)
  legend("topright", legend = c("Different turtle", "Same turtle"),
         fill = c("grey80", rgb(0.8, 0.2, 0.2, 0.5)), bty = "n")
}

png("outputs/task1/similarities.png", width = 1000, height = 450)
par(mfrow = c(1, 2))
plot_sims(pairs_left, "Left")
plot_sims(pairs_right, "Right")
dev.off()


# ----- Task 2a. ROC curves and AUC -----
# pair_auc() goes here (from code/task2/pair_auc.R)


# ----- Task 2b. Thresholds and metrics -----


# ----- Task 3. LLM classifier -----


# ----- Task 4. LLM vs threshold classifiers -----


# ----- Task 5. PCA -----
# PCA-reduced pairs code goes here (from code/task5/pca_pairs.R)


# ----- Combined results table -----
# From code/results_table.R
