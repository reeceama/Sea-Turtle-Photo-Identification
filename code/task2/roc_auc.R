# Task 2a — ROC curves and AUC
# Rough exploratory work
# Compare the two classifiers from task 1 using ROC curves and AUC. Which is better, and why could that be?
# Write pair_auc() in code/task2/pair_auc.R, so task 5 calculates AUC the same way.
# Keep everything; move good work into code/analysis.R.
# Save outputs to outputs/task2/.

source("code/setup.R")
source("code/task1/pairs.R")
source("code/task2/pair_auc.R")
print(pair_auc(pairs_left))
print(pair_auc(pairs_right))
nrow(pairs_left); sum(pairs_left$same)
nrow(pairs_right); sum(pairs_right$same)

roc_left <- roc(pairs_left$same, pairs_left$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
roc_right <- roc(pairs_right$same, pairs_right$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
png("outputs/task2/roc_curves.png", width = 1600, height = 1600, res = 300)

plot(roc_left, col = "purple", legacy.axes = TRUE, main = "ROC curves: left-left vs right-right")
plot(roc_right, col = "red", add = TRUE)
legend("bottomright",
       legend = c(paste("left-left, AUC =", round(pair_auc(pairs_left), 3)),
                  paste("right-right, AUC =", round(pair_auc(pairs_right), 3))),
       col = c("purple", "red"), lwd = 2)
dev.off()