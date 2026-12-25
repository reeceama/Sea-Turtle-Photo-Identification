# Decision notes

Record each analytical decision: what we decided, when, why, and what alternatives we considered.

## Task 1 — Threshold classifiers
Decided by Reece, 7 December 2026.

Split the pairs by turtle: 20 turtles picked at random for validation (seed 6101), and the other 20 for testing, the same for both sides. Pairs that mix the two are dropped. Each side has 669 validation pairs and 638 test pairs, with 20 matches in each.

The alternative was splitting the pairs at random, but that would put the same turtle in both sets, so the test results would be flattered by turtles the threshold was chosen on. An even split gives both sets 20 matches.

## Task 2 — ROC curves, AUC and thresholds
Decided by Ozair, 14 December 2026 (use of all pairs rather than the test set proposed, awaiting group agreement).

Compared the left and right AUCs with the paired DeLong test. The unpaired test was run first, but pROC warned that the curves looked paired. Checked that every left pair has a right twin with the same two turtles and the same two sessions (both checks TRUE in roc_auc.R), so the two classifiers are scored on the same 2,641 turtle-pairs and the paired test is appropriate. Results: unpaired p = 0.36, paired p = 0.33; no significant difference either way.

The ROC curves and AUCs use all pairs rather than only the test set, because AUC does not depend on a threshold, so nothing is tuned on the data it is measured on. Using all pairs keeps 40 matches per side instead of 20.

## Task 3 — LLM classifier
Updated by Ahsan, 25 December 2026; supersedes the initial November sampling proposal.

Use a fixed sample of 70 left-side pairs from different years from the shared test set: 20 matching and 50 nonmatching pairs, sampled using seed 6101. Matches were deliberately oversampled because proportional sampling would give only about one match, making sensitivity difficult to assess. Accuracy and precision therefore do not represent performance at the population match rate.

All 70 pairs were classified using ChatGPT 6.2 Instant, with a fresh conversation for each pair, neutral filenames and identity labels withheld. The fixed prompt requested comparison of visible facial scale patterns and exactly one word: "same" or "different". The saved sample and completed answers are reused.

## Task 4 — LLM vs threshold classifiers
Updated by Ahsan, 25 December 2026.

Compare both classifiers on the same 70 sampled test pairs. Use the left threshold of 0.18 selected using validation data only, with the rule sim > 0.18. Do not tune the threshold on these test pairs.

The LLM produced 14 TP, 46 TN, 4 FP and 6 FN, giving 70% sensitivity, 92% specificity and 81% balanced accuracy. The threshold classifier produced 16 TP, 48 TN, 2 FP and 4 FN, giving 80% sensitivity, 96% specificity and 88% balanced accuracy.

The threshold classifier correctly classified two more matches and two more nonmatches. This small sample, with some shared turtles, is insufficient to establish that it is reliably better more generally. Final scoring and comparison code is included in the Task 3 and Task 4 sections of code/analysis.R.

## Task 5 — PCA

Decided by Ozair, 18 December 2026.

Fitted one PCA on all 160 images (left and right together), centred but not scaled, so both sides are reduced in the same way and stay comparable; the features are all on the same kind of scale, so scaling was not needed, and pca_pairs() expects centred scores. With 160 images there are at most 159 components with variance, so k runs from 1 to 159, with every value from 1 to 20 (where the AUC changes fastest) and every 5 after that, plus k = 91.

91 components explain 90% of the variance, but about 20 components already give AUC within about 0.01 of the original features. The alternative of choosing k by the 90% variance rule would keep far more components than matching needs.
