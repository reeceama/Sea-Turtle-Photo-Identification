# Task 1 — Threshold classifiers
# Rough exploratory work
# Build two classifiers using the rule s(x, y) > T, where s is the cosine similarity of the feature vectors:
# one for right-right pairs and one for left-left pairs, both taken in different years.
# There is no training stage; evaluate each classifier on all eligible pairs.
# Keep everything; move good work into code/analysis.R.
# Save outputs to outputs/task1/.

source("code/setup.R")
source("code/task1/pairs.R")

# ----- The classifier -----

classify <- function(pairs, T) {
  as.integer(pairs$sim > T)
}

# ----- Evaluating the classifier -----

# How many pairs are predicted correctly and incorrectly at threshold T.
confusion <- function(pairs, T) {
  table(predicted = factor(classify(pairs, T), levels = 0:1),
        actual = factor(pairs$same, levels = 0:1))
}

confusion(pairs_left, 0.3)
confusion(pairs_right, 0.3)


# ----- Plotting the similarities -----

# Similarities of matching and non-matching pairs, for each side.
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
