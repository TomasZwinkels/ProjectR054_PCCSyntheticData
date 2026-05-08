library(testthat)
source("R054_functions.R")

# =============================================================================
# clean_name
# =============================================================================

test_that("clean_name transliterates accents", {
  expect_equal(clean_name("José"), "Jose")
  expect_equal(clean_name("Müller"), "Muller")
  expect_equal(clean_name("Ölçek"), "Olcek")
})

test_that("clean_name removes apostrophes and backticks", {
  expect_equal(clean_name("O'Brien"), "OBrien")
  expect_equal(clean_name("D`Arcy"), "DArcy")
})

test_that("clean_name replaces spaces with hyphens", {
  expect_equal(clean_name("Jean Luc"), "Jean-Luc")
  expect_equal(clean_name("  leading spaces  "), "leading-spaces")
})

test_that("clean_name removes non-alphanumeric non-hyphen chars", {
  expect_equal(clean_name("Name!@#$%"), "Name")
})

# =============================================================================
# format_pcc_date
# =============================================================================

test_that("format_pcc_date produces DDmonYYYY format", {
  expect_equal(format_pcc_date(as.Date("2010-01-15")), "15jan2010")
  expect_equal(format_pcc_date(as.Date("1994-06-25")), "25jun1994")
  expect_equal(format_pcc_date(as.Date("2000-12-01")), "01dec2000")
})

test_that("format_pcc_date works on vectors", {
  dates <- as.Date(c("2010-01-15", "2014-06-25"))
  result <- format_pcc_date(dates)
  expect_equal(result, c("15jan2010", "25jun2014"))
})

# =============================================================================
# generate_people
# =============================================================================

test_that("generate_people returns correct number of rows", {
  set.seed(1)
  p <- generate_people(10)
  expect_equal(nrow(p), 10)
})

test_that("generate_people returns zero rows when n=0", {
  p <- generate_people(0)
  expect_equal(nrow(p), 0)
  expect_true(all(c("first_name", "last_name", "gender", "birth_year",
    "birth_date") %in% names(p)))
})

test_that("generate_people respects pct_female", {
  set.seed(1)
  p <- generate_people(100, pct_female = 0.3)
  expect_equal(sum(p$gender == "f"), 30)
  expect_equal(sum(p$gender == "m"), 70)
})

test_that("generate_people produces exact 50/50 by default", {
  set.seed(1)
  p <- generate_people(100)
  expect_equal(sum(p$gender == "f"), 50)
  expect_equal(sum(p$gender == "m"), 50)
})

test_that("generate_people has all expected columns", {
  set.seed(1)
  p <- generate_people(5)
  expected_cols <- c("first_name", "last_name", "gender", "birth_year",
    "birth_month", "birth_day", "birth_date", "birth_date_raw",
    "birth_month_abb", "birth_day_pad")
  expect_true(all(expected_cols %in% names(p)))
})

test_that("generate_people accepts custom name pools", {
  set.seed(1)
  p <- generate_people(5, first_names = c("Alice", "Bob"),
                          last_names = c("Smith", "Jones"))
  expect_true(all(p$first_name %in% c("Alice", "Bob")))
  expect_true(all(p$last_name %in% c("Smith", "Jones")))
})

# =============================================================================
# build_pers_ids / assign_pers_ids
# =============================================================================

test_that("build_pers_ids creates basic IDs", {
  ids <- build_pers_ids(
    first_name = c("Karim", "Nadia"),
    last_name = c("Nouri", "Darzi"),
    birth_year = c(1980L, 1990L),
    birth_month_abb = c("jan", "feb"),
    birth_day_pad = c("15", "20")
  )
  expect_equal(ids, c("SJ_Nouri_Karim_1980", "SJ_Darzi_Nadia_1990"))
})

test_that("build_pers_ids disambiguates with month when year collides", {
  ids <- build_pers_ids(
    first_name = c("Karim", "Karim"),
    last_name = c("Nouri", "Nouri"),
    birth_year = c(1980L, 1980L),
    birth_month_abb = c("jan", "feb"),
    birth_day_pad = c("15", "20")
  )
  expect_equal(ids, c("SJ_Nouri_Karim_1980jan", "SJ_Nouri_Karim_1980feb"))
})

test_that("build_pers_ids disambiguates with day when month also collides", {
  ids <- build_pers_ids(
    first_name = c("Karim", "Karim"),
    last_name = c("Nouri", "Nouri"),
    birth_year = c(1980L, 1980L),
    birth_month_abb = c("jan", "jan"),
    birth_day_pad = c("15", "20")
  )
  expect_equal(ids, c("SJ_Nouri_Karim_1980jan15", "SJ_Nouri_Karim_1980jan20"))
})

test_that("build_pers_ids leaves unique IDs at base level", {
  ids <- build_pers_ids(
    first_name = c("Karim", "Karim", "Nadia"),
    last_name = c("Nouri", "Nouri", "Darzi"),
    birth_year = c(1980L, 1980L, 1990L),
    birth_month_abb = c("jan", "feb", "mar"),
    birth_day_pad = c("15", "20", "10")
  )
  expect_equal(ids[3], "SJ_Darzi_Nadia_1990")
  expect_true(grepl("jan", ids[1]))
  expect_true(grepl("feb", ids[2]))
})

test_that("assign_pers_ids works on generate_people output", {
  set.seed(42)
  p <- generate_people(50)
  ids <- assign_pers_ids(p)
  expect_equal(length(ids), 50)
  expect_equal(length(unique(ids)), length(ids))
})

# =============================================================================
# compute_dropouts
# =============================================================================

test_that("compute_dropouts returns 0 for rate 0", {
  expect_equal(compute_dropouts(50, 0), 0L)
})

test_that("compute_dropouts returns 0 for NULL rate", {
  expect_equal(compute_dropouts(50, NULL), 0L)
})

test_that("compute_dropouts returns full count for rate 1", {
  expect_equal(compute_dropouts(50, 1.0), 50L)
})

test_that("compute_dropouts rounds correctly", {
  expect_equal(compute_dropouts(50, 0.6), 30L)
  expect_equal(compute_dropouts(53, 0.6), 32L)  # 53 * 0.6 = 31.8 -> 32
  expect_equal(compute_dropouts(10, 0.25), 2L)   # 10 * 0.25 = 2.5 -> 2
})

test_that("compute_dropouts returns integer", {
  result <- compute_dropouts(50, 0.33)
  expect_true(is.integer(result))
})

# =============================================================================
# compute_replacements
# =============================================================================

test_that("compute_replacements returns zeros for rate 0", {
  result <- compute_replacements(60, 0, 0.5)
  expect_equal(result$n_total, 0L)
  expect_equal(result$n_female, 0L)
  expect_equal(result$n_male, 0L)
})

test_that("compute_replacements returns zeros for 0 dropouts", {
  result <- compute_replacements(0, 1.0, 0.5)
  expect_equal(result$n_total, 0L)
})

test_that("compute_replacements computes gender split correctly", {
  result <- compute_replacements(60, 1.0, 0.75)
  expect_equal(result$n_total, 60L)
  expect_equal(result$n_female, 45L)
  expect_equal(result$n_male, 15L)
})

test_that("compute_replacements handles partial replacement", {
  result <- compute_replacements(60, 0.5, 0.5)
  expect_equal(result$n_total, 30L)
  expect_equal(result$n_female, 15L)
  expect_equal(result$n_male, 15L)
})

test_that("compute_replacements gender split sums to total", {
  result <- compute_replacements(47, 0.8, 0.6)
  expect_equal(result$n_female + result$n_male, result$n_total)
})

# =============================================================================
# select_survivors
# =============================================================================

test_that("select_survivors returns all FALSE for rate 0", {
  result <- select_survivors(
    pers_ids = c("A", "B", "C"),
    genders = c("f", "m", "f"),
    membership_types = c("core", "core", "replacement"),
    survival_rates = list(
      core_female = 0, core_male = 0,
      repl_female = 0, repl_male = 0)
  )
  expect_equal(result, c(FALSE, FALSE, FALSE))
})

test_that("select_survivors returns all TRUE for rate 1", {
  result <- select_survivors(
    pers_ids = c("A", "B", "C"),
    genders = c("f", "m", "f"),
    membership_types = c("core", "core", "replacement"),
    survival_rates = list(
      core_female = 1, core_male = 1,
      repl_female = 1, repl_male = 1)
  )
  expect_equal(result, c(TRUE, TRUE, TRUE))
})

test_that("select_survivors uses correct rate per type+gender", {
  set.seed(1)
  n <- 1000
  pids <- paste0("MP_", seq_len(n))
  genders <- rep(c("f", "m"), each = n / 2)
  types <- rep(c("core", "replacement"), times = n / 2)
  result <- select_survivors(
    pids, genders, types,
    survival_rates = list(
      core_female = 1.0, core_male = 0.0,
      repl_female = 0.0, repl_male = 1.0)
  )
  # core females should all survive
  core_f <- which(genders == "f" & types == "core")
  expect_true(all(result[core_f]))
  # core males should all not survive
  core_m <- which(genders == "m" & types == "core")
  expect_true(all(!result[core_m]))
})

test_that("select_survivors produces expected proportions", {
  set.seed(42)
  n <- 10000
  pids <- paste0("MP_", seq_len(n))
  genders <- rep("f", n)
  types <- rep("core", n)
  result <- select_survivors(
    pids, genders, types,
    survival_rates = list(
      core_female = 0.6, core_male = 0.5,
      repl_female = 0.3, repl_male = 0.2)
  )
  observed_rate <- mean(result)
  expect_true(abs(observed_rate - 0.6) < 0.02)
})

# =============================================================================
# compute_new_entrants
# =============================================================================

test_that("compute_new_entrants fills remaining seats", {
  result <- compute_new_entrants(100, 60, 0.5)
  expect_equal(result$n_total, 40L)
  expect_equal(result$n_female, 20L)
  expect_equal(result$n_male, 20L)
})

test_that("compute_new_entrants respects pct_female", {
  result <- compute_new_entrants(100, 50, 0.6)
  expect_equal(result$n_total, 50L)
  expect_equal(result$n_female, 30L)
  expect_equal(result$n_male, 20L)
})

test_that("compute_new_entrants returns zeros when parliament full", {
  result <- compute_new_entrants(100, 100, 0.5)
  expect_equal(result$n_total, 0L)
})

test_that("compute_new_entrants gender sums to total", {
  result <- compute_new_entrants(100, 37, 0.45)
  expect_equal(result$n_female + result$n_male, result$n_total)
})

# =============================================================================
# apply_dropouts_to_df
# =============================================================================

test_that("apply_dropouts_to_df truncates end dates for dropouts", {
  df <- data.frame(
    pers_id = c("A", "B", "C", "D"),
    res_entry_start = c("15jan2010", "15jan2010", "15jan2010", "15jan2010"),
    res_entry_end = c("14jan2014", "14jan2014", "14jan2014", "14jan2014"),
    stringsAsFactors = FALSE
  )
  gender_vec <- c("f", "f", "m", "m")
  set.seed(1)
  result <- apply_dropouts_to_df(df, 1:4, gender_vec, "f", 1L, format_pcc_date)

  expect_equal(length(result$dropout_indices), 1)
  dropout_idx <- result$dropout_indices[1]
  expect_true(gender_vec[dropout_idx] == "f")
  # Dropout's end date should be before term end
  dropout_end <- as.Date(result$df$res_entry_end[dropout_idx], format = "%d%b%Y")
  term_end <- as.Date("14jan2014", format = "%d%b%Y")
  expect_true(dropout_end < term_end)
})

test_that("apply_dropouts_to_df returns empty indices for 0 dropouts", {
  df <- data.frame(
    pers_id = "A",
    res_entry_start = "15jan2010",
    res_entry_end = "14jan2014",
    stringsAsFactors = FALSE
  )
  result <- apply_dropouts_to_df(df, 1L, "f", "f", 0L, format_pcc_date)
  expect_equal(length(result$dropout_indices), 0)
  expect_equal(result$df$res_entry_end[1], "14jan2014")
})

test_that("apply_dropouts_to_df does not modify non-dropout rows", {
  df <- data.frame(
    pers_id = c("A", "B"),
    res_entry_start = c("15jan2010", "15jan2010"),
    res_entry_end = c("14jan2014", "14jan2014"),
    stringsAsFactors = FALSE
  )
  gender_vec <- c("f", "m")
  set.seed(1)
  result <- apply_dropouts_to_df(df, 1:2, gender_vec, "f", 1L, format_pcc_date)
  # Male MP should be unchanged
  expect_equal(result$df$res_entry_end[2], "14jan2014")
})
