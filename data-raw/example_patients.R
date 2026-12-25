# Made-up data: random active postcodes and random outcomes.
load("data/london_postcodes.rda")
set.seed(2026)
n <- 5000
example_patients <- data.frame(
  id = seq_len(n),
  postcode = sample(london_postcodes$postcode[london_postcodes$active], n),
  age = round(pmin(pmax(rnorm(n, 72, 9), 40), 99)),
  pcr = runif(n) < 0.03
)
save(example_patients, file = "data/example_patients.rda", compress = "xz", version = 3)
