# Decision notes

Record each analytical decision: what we decided, when, why, and what alternatives we considered.

## Task 1 — Threshold classifiers
Decided by Reece, 7 December 2026.

Split the pairs by turtle: 20 turtles picked at random for validation (seed 6101), and the other 20 for testing, the same for both sides. Pairs that mix the two are dropped. Each side has 669 validation pairs and 638 test pairs, with 20 matches in each.

The alternative was splitting the pairs at random, but that would put the same turtle in both sets, so the test results would be flattered by turtles the threshold was chosen on. An even split gives both sets 20 matches.

## Task 2 — ROC curves, AUC and thresholds

## Task 3 — LLM classifier
Proposed by Ahsan, 13 November 2026; awaiting group agreement.

Prepare a random sample of 70 pairs using seed 6101, containing one matching pair and 69 nonmatching pairs. This approximates the full dataset's match proportion of 40/2641 (1.51%).

A sample of 20 would contain approximately zero matches. However, one match still gives very uncertain sensitivity. An alternative is 200 pairs with approximately three matches, requiring more LLM queries.

The sample is saved and reused. No LLM responses have been collected.

## Task 4 — LLM vs threshold classifiers

## Task 5 — PCA
