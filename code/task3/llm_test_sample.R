source("code/task1/pairs.R")

stopifnot(
  nrow(split_left$test) == 638,
  sum(split_left$test$same == 1) == 20
)
test_pairs <- split_left$test

sample_path <- "outputs/task3/test_sample_70.csv"

if (file.exists(sample_path)) {
  test_sample <- read.csv(
    sample_path,
    stringsAsFactors = FALSE
  )
} else {
  set.seed(6101)
  
  matches <- which(test_pairs$same == 1)
  nonmatches <- which(test_pairs$same == 0)
  
  selected <- c(
    sample(matches, 20),
    sample(nonmatches, 50)
  )
  
  selected <- sample(selected)
  
  test_sample <- test_pairs[selected, ]
  rownames(test_sample) <- NULL
  
  test_sample <- cbind(
    pair_id = sprintf("T%03d", seq_len(nrow(test_sample))),
    test_sample
  )
  
  write.csv(
    test_sample,
    sample_path,
    row.names = FALSE
  )
}

print(table(test_sample$same))

answer_path <- "outputs/task3/test_llm_answers.csv"

if (!file.exists(answer_path)) {
  test_answers <- data.frame(
    pair_id = test_sample$pair_id,
    answer = "",
    model = "",
    date = ""
  )
  
  write.csv(
    test_answers,
    answer_path,
    row.names = FALSE
  )
}

print(file.exists(answer_path))

test_image_folder <- "outputs/task3/pair_images/test_sample_70"

dir.create(
  test_image_folder,
  recursive = TRUE,
  showWarnings = FALSE
)

for (i in seq_len(nrow(test_sample))) {
  originals <- c(
    test_sample$img1[i],
    test_sample$img2[i]
  )
  
  sources <- file.path("data/images", originals)
  
  if (!all(file.exists(sources))) {
    stop("Some original photographs are missing.")
  }
  
  new_names <- paste0(
    test_sample$pair_id[i],
    c("_A.", "_B."),
    tools::file_ext(originals)
  )
  
  destinations <- file.path(
    test_image_folder,
    new_names
  )
  
  missing <- !file.exists(destinations)
  
  if (any(missing)) {
    copied <- file.copy(
      sources[missing],
      destinations[missing]
    )
    
    if (!all(copied)) {
      stop("Some photographs could not be copied.")
    }
  }
}

print(length(list.files(test_image_folder)))
