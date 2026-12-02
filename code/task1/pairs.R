# Task 1 — Pairs
# Function and pairs only: no analysis or plots here, so it is safe to source.
# pair_sims(features): cosine similarities for every same-side, different-year pair.
# Builds pairs_left and pairs_right (columns img1, img2, id1, id2, same, sim) from the full features.
# Expected: 2,641 pairs per side, 40 matches.
# Any script that needs the pairs: source("code/setup.R") then source("code/task1/pairs.R").

source("code/setup.R")


# -----  Building the pairs -----

pair_sims <- function(features) {
  
  # The year each photo was taken.
  years <- substr(features$date, 1, 4)
  
  # Every possible pair of photos, as two row numbers.
  index <- t(combn(nrow(features), 2))
  
  # Keep only the pairs taken in different years.
  index <- index[years[index[, 1]] != years[index[, 2]], ]
  
  # Whether both photos are the same turtle.
  id1 <- features$identity[index[, 1]]
  id2 <- features$identity[index[, 2]]

  # Cosine similarity between the two feature vectors.
  x <- as.matrix(features[, grep("^feature_", names(features))])
  x <- x / sqrt(rowSums(x^2))
  sim <- rowSums(x[index[, 1],] * x[index[, 2], ])
  
  data.frame(
    img1 = basename(as.character(features$path[index[, 1]])),
    img2 = basename(as.character(features$path[index[, 2]])),
    id1 = id1,
    id2 = id2,
    same = as.integer(id1 == id2),
    sim = sim
  )
}


# -----  Splitting the dataset -----

# This separates the data into left and right sets.
left <- features[features$orientation == "left", ]
right <- features[features$orientation == "right", ]

pairs_left <- pair_sims(left)
pairs_right <- pair_sims(right)