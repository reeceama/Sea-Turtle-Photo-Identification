# Decision notes

Record each analytical decision: what we decided, when, why, and what alternatives we considered.

## Task 1 — Threshold classifiers
Decided by Reece, 7 December 2026.

Split the pairs by turtle: 20 turtles picked at random for validation (seed 6101), and the other 20 for testing, the same for both sides. Pairs that mix the two are dropped. Each side has 669 validation pairs and 638 test pairs, with 20 matches in each.

The alternative was splitting the pairs at random, but that would put the same turtle in both sets, so the test results would be flattered by turtles the threshold was chosen on. An even split gives both sets 20 matches.

## Task 2 — ROC curves, AUC and thresholds
Decided by Anjanpreet, 18 December 2026 (discussed with Reece; updated 23 December 2026).

Initially selected a common threshold of T = 0.37, prioritising specificity. Following lecturer feedback on selecting thresholds using the ROC top-left criterion, extended the threshold comparison and calculated the distance from the top-left corner. Initially selected separate thresholds of T = 0.14 for left-facing pairs and T = 0.13 for right-facing pairs using the full dataset.

Following feedback, revised the threshold selection to use validation data only, keeping the test data separate for final evaluation. Candidate thresholds from 0.10 to 0.70, in increments of 0.01, were evaluated using the distance from the top-left ROC corner. The selected threshold was T = 0.18 for both orientations, using the rule sim > T. Validation sensitivity was 95% for both orientations, with specificity of approximately 95.22% for left-facing pairs and 96.30% for right-facing pairs.

The selected thresholds were then applied unchanged to the test data. Left-facing pairs achieved 80% sensitivity, 95.15% specificity and 94.67% accuracy. Right-facing pairs achieved 85% sensitivity, 96.28% specificity and 95.92% accuracy. The original full-dataset threshold selection was not retained because it allowed test data to influence threshold selection.

Decided by Ozair, 14 December 2026 (use of all pairs rather than the test set proposed, awaiting group agreement).

Compared the left and right AUCs with the paired DeLong test. The unpaired test was run first, but pROC warned that the curves looked paired. Checked that every left pair has a right twin with the same two turtles and the same two sessions (both checks TRUE in roc_auc.R), so the two classifiers are scored on the same 2,641 turtle-pairs and the paired test is appropriate. Results: unpaired p = 0.36, paired p = 0.33; no significant difference either way.

The ROC curves and AUCs use all pairs rather than only the test set, because AUC does not depend on a threshold, so nothing is tuned on the data it is measured on. Using all pairs keeps 40 matches per side instead of 20.

## Task 3 — LLM classifier
Proposed by Ahsan, 13 November 2026; awaiting group agreement.

Prepare a random sample of 70 pairs using seed 6101, containing one matching pair and 69 nonmatching pairs. This approximates the full dataset's match proportion of 40/2641 (1.51%).

A sample of 20 would contain approximately zero matches. However, one match still gives very uncertain sensitivity. An alternative is 200 pairs with approximately three matches, requiring more LLM queries.

The sample is saved and reused. No LLM responses have been collected.

## Task 4 — LLM vs threshold classifiers

## Task 5 — PCA

Decided by Ozair, 18 December 2026.

Fitted one PCA on all 160 images (left and right together), centred but not scaled, so both sides are reduced in the same way and stay comparable; the features are all on the same kind of scale, so scaling was not needed, and pca_pairs() expects centred scores. With 160 images there are at most 159 components with variance, so k runs from 1 to 159, with every value from 1 to 20 (where the AUC changes fastest) and every 5 after that, plus k = 91.

91 components explain 90% of the variance, but about 20 components already give AUC within about 0.01 of the original features. The alternative of choosing k by the 90% variance rule would keep far more components than matching needs.
