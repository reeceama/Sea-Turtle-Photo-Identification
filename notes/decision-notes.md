# Decision notes

Record each analytical decision: what we decided, when, why, and what alternatives we considered.

## Task 1 — Threshold classifiers

## Task 2 — ROC curves, AUC and thresholds
Decision by Anjanpreet, 3 December 2026.

Initially selected T = 0.37, prioritising specificity.

Following lecturer feedback on selecting thresholds using the ROC top-left criterion, reconsidered the choice and selected a shared threshold of T = 0.31. 

This improved sensitivity for both orientations while maintaining specificity above 99%. 

Although T = 0.30 was marginally closer to the top-left for right-facing pairs, T = 0.31 was chosen as a common threshold for both orientations.

## Task 3 — LLM classifier
Proposed by Ahsan, 13 November 2026; awaiting group agreement.

Prepare a random sample of 70 pairs using seed 6101, containing one matching pair and 69 nonmatching pairs. This approximates the full dataset's match proportion of 40/2641 (1.51%).

A sample of 20 would contain approximately zero matches. However, one match still gives very uncertain sensitivity. An alternative is 200 pairs with approximately three matches, requiring more LLM queries.

The sample is saved and reused. No LLM responses have been collected.

## Task 4 — LLM vs threshold classifiers

## Task 5 — PCA
