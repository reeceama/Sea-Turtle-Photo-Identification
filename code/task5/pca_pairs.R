# Task 5 — Repeat task 1 with PCA-reduced features
# Function only: no analysis or plots here, so it is safe to source.
# Takes the PCA fitted in code/task5/pca.R and a number of components k,
# projects the features onto the first k components, and calls pair_sims() from code/task1/pairs.R
# to return the left and right pairs (same pairs and labels as task 1), as a list with $left and $right.
# Used in code/task5/pca.R to calculate AUC against k.

source("code/task1/pairs.R")


# -----  Pairs from the PCA-reduced features -----

# pca: prcomp() fitted on the feature columns of features, centred, in the same row order.
pca_pairs <- function(pca, k) {
  
  # The first k principal component scores for every photo.
  scores <- pca$x[, 1:k, drop = FALSE]
  
  # Name them like the original features so pair_sims() picks them up.
  colnames(scores) <- paste0("feature_", 1:k)
  reduced <- cbind(features[, c("identity", "path", "date", "orientation")], scores)
  
  list(
    left = pair_sims(reduced[reduced$orientation == "left", ]),
    right = pair_sims(reduced[reduced$orientation == "right", ])
  )
}
