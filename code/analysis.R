# Sea turtle photo-identification: final analysis
# The shared final code, combining the best work from each task.
# Self-contained: copy your clean, working code (including any functions, e.g. pair_sims(),
# pair_auc()) into your task's section. Don't source the task files from here.
# Sections run in order, so later tasks can use functions defined in earlier ones.

source("code/setup.R")


# ----- Task 1. Threshold classifiers -----
# pair_sims() and pairs_left / pairs_right go here (from code/task1/pairs.R)


# ----- Task 2a. ROC curves and AUC -----
# Task 2a section by Ozair

library(pROC)

# pair_auc(pairs): AUC for a pairs data frame (columns same, sim).
# Direction fixed so non-matches (0) are expected to have lower similarity than matches (1).
pair_auc <- function(pairs) {
  r <- roc(pairs$same, pairs$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
  as.numeric(auc(r))
}

# Check the task 1 pairs: 2,641 pairs and 40 matches per side
print(c(nrow(pairs_left), sum(pairs_left$same), nrow(pairs_right), sum(pairs_right$same)))

# ROC curves and AUCs (all pairs)
roc_left <- roc(pairs_left$same, pairs_left$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
roc_right <- roc(pairs_right$same, pairs_right$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
print(pair_auc(pairs_left))
print(pair_auc(pairs_right))

png("outputs/task2/roc_curves.png", width = 1600, height = 1600, res = 300)
plot(roc_left, col = "purple", legacy.axes = TRUE, main = "ROC curves: left-left vs right-right")
plot(roc_right, col = "red", add = TRUE)
legend("bottomright",
       legend = c(paste("left-left, AUC =", round(pair_auc(pairs_left), 3)),
                  paste("right-right, AUC =", round(pair_auc(pairs_right), 3))),
       col = c("purple", "red"), lwd = 2)
dev.off()

# 95% confidence intervals for each AUC (DeLong)
print(ci.auc(roc_left))
print(ci.auc(roc_right))

# Left and right pairs match row by row (same turtles, same sessions), so the test is paired
print(all(pairs_left$id1 == pairs_right$id1 & pairs_left$id2 == pairs_right$id2))
date_of <- setNames(as.character(features$date), basename(as.character(features$path)))
print(all(date_of[pairs_left$img1] == date_of[pairs_right$img1] & date_of[pairs_left$img2] == date_of[pairs_right$img2]))
print(roc.test(roc_left, roc_right, paired = TRUE))

# Hardest pairs: matches with the lowest similarity, non-matches with the highest
matches_left <- pairs_left[pairs_left$same == 1, ]
print(head(matches_left[order(matches_left$sim), ], 5))
matches_right <- pairs_right[pairs_right$same == 1, ]
print(head(matches_right[order(matches_right$sim), ], 5))
nonmatches_left <- pairs_left[pairs_left$same == 0, ]
print(head(nonmatches_left[order(-nonmatches_left$sim), ], 5))
nonmatches_right <- pairs_right[pairs_right$same == 0, ]
print(head(nonmatches_right[order(-nonmatches_right$sim), ], 5))

# Test-set AUCs and CIs (task 1 split by turtle), as a check on the all-pairs results
print(pair_auc(split_left$test))
print(pair_auc(split_right$test))
roc_left_test <- roc(split_left$test$same, split_left$test$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
roc_right_test <- roc(split_right$test$same, split_right$test$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
print(ci.auc(roc_left_test))
print(ci.auc(roc_right_test))


# ----- Task 2b. Thresholds and metrics -----


# ----- Task 3. LLM classifier -----


# ----- Task 4. LLM vs threshold classifiers -----


# ----- Task 5. PCA -----
# Task 5 section by Ozair, except pca_pairs() (by Reece, from code/task5/pca_pairs.R).

pca_pairs <- function(pca, k) {
  scores <- pca$x[, 1:k, drop = FALSE]
  colnames(scores) <- paste0("feature_", 1:k)
  reduced <- cbind(features[, c("identity", "path", "date", "orientation")], scores)
  list(
    left = pair_sims(reduced[reduced$orientation == "left", ]),
    right = pair_sims(reduced[reduced$orientation == "right", ])
  )
}

# PCA on the 1,536 feature columns, centred but not scaled
feat_cols <- grep("^feature_", names(features))
pca <- prcomp(features[, feat_cols], center = TRUE, scale. = FALSE)
print(dim(pca$x))

# Cumulative proportion of variance, and components needed for 90%
var_prop <- pca$sdev^2 / sum(pca$sdev^2)
cum_var <- cumsum(var_prop)
k90 <- which(cum_var >= 0.90)[1]
print(k90)
print(round(cum_var[c(1, 2, 5, 10, 20, 50, 100)], 3))

png("outputs/task5/cumulative_variance.png", width = 1800, height = 1200, res = 300)
plot(cum_var, type = "l", lwd = 2,
     xlab = "Number of principal components", ylab = "Cumulative variance",
     main = "PCA of MegaDescriptor features", ylim = c(0, 1))
abline(h = 0.9, lty = 2, col = "red")
abline(v = k90, lty = 2, col = "red")
dev.off()

# AUC against number of components kept
ks <- sort(unique(c(1:20, seq(25, 150, by = 5), k90, 159)))
auc_k <- data.frame(k = ks, left = NA, right = NA)
for (i in seq_along(ks)) {
  p <- pca_pairs(pca, ks[i])
  auc_k$left[i]  <- pair_auc(p$left)
  auc_k$right[i] <- pair_auc(p$right)
}
print(auc_k)

# Check: with all 159 components, same pairs and labels as task 1
p_full <- pca_pairs(pca, 159)
print(all(p_full$left$img1 == pairs_left$img1 & p_full$left$same == pairs_left$same))
print(all(p_full$right$img1 == pairs_right$img1 & p_full$right$same == pairs_right$same))

png("outputs/task5/auc_vs_k.png", width = 2000, height = 1200, res = 300)
plot(auc_k$k, auc_k$left, type = "b", pch = 20, col = "purple", log = "x",
     ylim = range(auc_k[, c("left", "right")]),
     xlab = "Number of components kept (log scale)", ylab = "AUC",
     main = "AUC against number of principal components")
lines(auc_k$k, auc_k$right, type = "b", pch = 20, col = "red")
abline(v = k90, lty = 2, col = "grey")
legend("bottomright", legend = c("left-left", "right-right", "90% variance"),
       col = c("purple", "red", "grey"), lty = c(1, 1, 2), pch = c(20, 20, NA))
dev.off()


# ----- Combined results table -----
# From code/results_table.R
