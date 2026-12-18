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

# 95% confidence intervals for each AUC (DeLong)
print(ci.auc(roc_left))
print(ci.auc(roc_right))

# First attempt: unpaired DeLong test (pROC warned the curves look paired)
print(roc.test(roc_left, roc_right, paired = FALSE))

# Check that left and right pairs match (same turtles, same sessions)
print(all(pairs_left$id1 == pairs_right$id1 & pairs_left$id2 == pairs_right$id2))
date_of <- setNames(as.character(features$date), basename(as.character(features$path)))
print(all(date_of[pairs_left$img1] == date_of[pairs_right$img1] & date_of[pairs_left$img2] == date_of[pairs_right$img2]))

# Both match, so the paired DeLong test is the final choice
print(roc.test(roc_left, roc_right, paired = TRUE))

# Hardest pairs: matches with the lowest similarity
matches_left <- pairs_left[pairs_left$same == 1, ]
print(head(matches_left[order(matches_left$sim), ], 5))
matches_right <- pairs_right[pairs_right$same == 1, ]
print(head(matches_right[order(matches_right$sim), ], 5))

# Hardest pairs: non-matches with the highest similarity
nonmatches_left <- pairs_left[pairs_left$same == 0, ]
print(head(nonmatches_left[order(-nonmatches_left$sim), ], 5))
nonmatches_right <- pairs_right[pairs_right$same == 0, ]
print(head(nonmatches_right[order(-nonmatches_right$sim), ], 5))

# Test-set AUCs (Reece's split by turtle), as a check alongside the all-pairs results
print(sum(split_left$test$same)); print(sum(split_right$test$same))
print(pair_auc(split_left$test))
print(pair_auc(split_right$test))

roc_left_test <- roc(split_left$test$same, split_left$test$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
roc_right_test <- roc(split_right$test$same, split_right$test$sim, levels = c(0, 1), direction = "<", quiet = TRUE)
print(ci.auc(roc_left_test))
print(ci.auc(roc_right_test))