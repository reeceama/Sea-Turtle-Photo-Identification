# Task 2a — pair_auc()
# Function only: no analysis or plots here, so it is safe to source.
# pair_auc(pairs): AUC for a pairs data frame (columns same, sim),
# so tasks 2 and 5 calculate AUC the same way.
library(pROC)

pair_auc <- function(pairs) {
  r <- roc(pairs$same, pairs$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
  as.numeric(auc(r))
}