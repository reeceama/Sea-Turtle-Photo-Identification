# Task 5 — PCA
# Rough exploratory work
# Apply PCA to the 1536-dimensional feature vectors. Plot the cumulative proportion of variance explained
# and find how many components explain 90% of the variance. Repeat task 1 with the PCA-reduced features,
# and see how the AUC changes with the number of components kept. Can the dimension be reduced a lot
# without losing much classification performance?
# Keep everything; move good work into code/analysis.R.
# Save outputs to outputs/task5/.

source("code/setup.R")
source("code/task1/pairs.R")
source("code/task2/pair_auc.R")
source("code/task5/pca_pairs.R")

# Feature columns: the 1,536 MegaDescriptor features
feat_cols <- grep("^feature_", names(features))

# PCA on the features, centred but not scaled
pca <- prcomp(features[, feat_cols], center = TRUE, scale. = FALSE)

# Check: 160 photos x 160 components
print(dim(pca$x))

# Proportion of variance explained by each component, and the running total
var_prop <- pca$sdev^2 / sum(pca$sdev^2)
cum_var <- cumsum(var_prop)

# Number of components needed for 90% of the variance
k90 <- which(cum_var >= 0.90)[1]
print(k90)
print(round(cum_var[c(1, 2, 5, 10, 20, 50, 100)], 3))

# Cumulative variance plot, saved to outputs/task5/
png("outputs/task5/cumulative_variance.png", width = 1800, height = 1200, res = 300)
plot(cum_var, type = "l", lwd = 2,
     xlab = "Number of principal components", ylab = "Cumulative variance",
     main = "PCA of MegaDescriptor features", ylim = c(0, 1))
abline(h = 0.9, lty = 2, col = "red")
abline(v = k90, lty = 2, col = "red")
dev.off()

# AUC against number of components kept
ks <- c(1:20, seq(25, 150, by = 5), k90, 159)
ks <- sort(unique(ks))
auc_k <- data.frame(k = ks, left = NA, right = NA)

for (i in seq_along(ks)) {
  p <- pca_pairs(pca, ks[i])
  auc_k$left[i]  <- pair_auc(p$left)
  auc_k$right[i] <- pair_auc(p$right)
}
print(auc_k)

# Check: pca_pairs gives the same pairs and labels as task (i)
p_full <- pca_pairs(pca, 159)
print(all(p_full$left$img1 == pairs_left$img1 & p_full$left$same == pairs_left$same))
print(all(p_full$right$img1 == pairs_right$img1 & p_full$right$same == pairs_right$same))

# AUC against number of components, both sides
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