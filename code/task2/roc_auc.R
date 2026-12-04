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
