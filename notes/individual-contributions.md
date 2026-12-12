# Individual Contributions Statement

Running record of each member's contributions, including which analysis and report sections they worked on. Add the date after each entry.

| Student    | Primary responsibility | Additional contribution |
|------------|------------------------|-------------------------|
| Ahsan | Tasks (iii) and (iv): LLM experiment and comparison with the original models. | Prepared eligible pairs, a proposed sample of 70 pairs, a fixed prompt, a blank answer sheet and neutral image filenames. Added scoring functions and checked the metrics using a small artificial example, with ChatGPT assistance. The LLM experiment and model comparison have not yet been run (13 November 2026). |
| Anjanpreet | | |
| Ozair |Task (ii), ROC/AUC: ROC curves, AUCs with confidence intervals, left vs right comparison; shared pair_auc() function.|Set up the project in Posit Cloud. Wrote pair_auc() with Claude's assistance, and tested it on the mock pairs (AUC 0.985 left, 0.989 right); opened pull request #2 for review, as pair_auc.R is a shared file (29 November 2026). Switched to the real pairs and checked the counts for task (i) (2,641 pairs and 40 matches per side). Built the ROC figure for both sides with AUCs (4 December 2026). |
| Reece      | Task (i): building the pairs and the threshold classifiers. Meeting record and decision notes. | Wrote the project plan and set up the GitHub repository and pull request rules. Built the left-left and right-right pairs from different years (2,641 per side, 40 matches), with help from Claude. Reviewed and merged multiple commits from group members (30 November 2026). Built the validation/test split by turtle (9 December 2026). Wrote the threshold classifier, confusion tables and similarity plot (12 December 2026). |
