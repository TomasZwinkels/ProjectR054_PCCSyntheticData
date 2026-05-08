# =============================================================================
# R054_functions.R
# Reusable functions for synthetic PCC data generation (Slowjamistan).
# Used by generate_slowjamistan.R and tested by R054_unittests.R.
# =============================================================================

# --- Name and date helpers ---------------------------------------------------

clean_name <- function(x) {
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- gsub("['`]", "", x)
  x <- gsub("[[:space:]]+", "-", trimws(x))
  gsub("[^A-Za-z0-9-]", "", x)
}

format_pcc_date <- function(x) {
  paste0(format(x, "%d"), tolower(format(x, "%b")), format(x, "%Y"))
}

# --- Person generation -------------------------------------------------------

#' Generate n synthetic people with random names, birth dates, and gender.
#' Gender is assigned as exactly round(n * pct_female) women, rest men, shuffled.
#' Returns a data.frame with columns: first_name, last_name, gender,
#'   birth_year, birth_month, birth_day, birth_date, birth_date_raw,
#'   birth_month_abb, birth_day_pad
generate_people <- function(n, pct_female = 0.5, first_names = NULL,
                            last_names = NULL) {
  if (is.null(first_names)) {
    first_names <- c(
      "Amina", "Tariq", "Laila", "Samir", "Nadia", "Omar", "Zoya", "Farid",
      "Mina", "Karim", "Safiya", "Bilal", "Dalia", "Rami", "Yasmin", "Hadi",
      "Soraya", "Idris", "Leila", "Nabil", "Arman", "Noor", "Selim", "Mariam",
      "Azra", "Jamal", "Inaya", "Kamal", "Rana", "Zain"
    )
  }
  if (is.null(last_names)) {
    last_names <- c(
      "Rahmani", "Qadiri", "Soleymani", "Darzi", "Bahram", "Nawabi",
      "Jalili", "Sadr", "Khoury", "Mazari", "Hamidi", "Bakhtari",
      "Nouri", "Safar", "Kashani", "Jabari", "Latifi", "Mehran",
      "Daryabi", "Ansari", "Zahidi", "Parsa", "Azimi", "Taheri",
      "Saberi", "Mansouri", "Hakimi", "Faruqi", "Rostami", "Nazari"
    )
  }

  if (n == 0L) {
    return(data.frame(
      first_name = character(0), last_name = character(0),
      gender = character(0), birth_year = integer(0),
      birth_month = integer(0), birth_day = integer(0),
      birth_date = character(0), birth_date_raw = as.Date(character(0)),
      birth_month_abb = character(0), birth_day_pad = character(0),
      stringsAsFactors = FALSE
    ))
  }

  fn_raw <- sample(first_names, n, replace = TRUE)
  ln_raw <- sample(last_names, n, replace = TRUE)
  by <- as.integer(round(rnorm(n, mean = 1975, sd = 10)))
  bm <- sample(1:12, n, replace = TRUE)
  bd <- sample(1:28, n, replace = TRUE)
  bd_raw <- as.Date(sprintf("%04d-%02d-%02d", by, bm, bd))

  nf <- round(n * pct_female)
  nm <- n - nf
  gender <- sample(c(rep("f", nf), rep("m", nm)))

  data.frame(
    first_name = clean_name(fn_raw),
    last_name = clean_name(ln_raw),
    gender = gender,
    birth_year = by,
    birth_month = bm,
    birth_day = bd,
    birth_date = format_pcc_date(bd_raw),
    birth_date_raw = bd_raw,
    birth_month_abb = tolower(format(bd_raw, "%b")),
    birth_day_pad = sprintf("%02d", bd),
    stringsAsFactors = FALSE
  )
}

# --- Person ID construction --------------------------------------------------

#' Build PCC-style pers_ids with cascading disambiguation:
#' SJ_Last_First_Year -> SJ_Last_First_Yearmon -> SJ_Last_First_Yearmondd
#' All inputs must be character/integer vectors of the same length.
build_pers_ids <- function(first_name, last_name, birth_year,
                           birth_month_abb, birth_day_pad) {
  id_base <- sprintf("SJ_%s_%s_%s", last_name, first_name, birth_year)
  id_month <- sprintf("SJ_%s_%s_%s%s",
    last_name, first_name, birth_year, birth_month_abb)
  id_day <- sprintf("SJ_%s_%s_%s%s%s",
    last_name, first_name, birth_year, birth_month_abb, birth_day_pad)

  base_key <- paste(last_name, first_name, birth_year)
  base_dup <- duplicated(base_key) | duplicated(base_key, fromLast = TRUE)
  month_key <- paste(last_name, first_name, birth_year, birth_month_abb)
  month_dup <- duplicated(month_key) | duplicated(month_key, fromLast = TRUE)

  ids <- id_base
  ids[base_dup] <- id_month[base_dup]
  ids[base_dup & month_dup] <- id_day[base_dup & month_dup]
  ids
}

#' Assign pers_ids to a people data.frame (from generate_people).
#' Ensures uniqueness across all provided people.
assign_pers_ids <- function(people_df) {
  build_pers_ids(
    people_df$first_name, people_df$last_name, people_df$birth_year,
    people_df$birth_month_abb, people_df$birth_day_pad
  )
}

#' Assign pers_ids to new people, ensuring uniqueness against existing_ids.
#' Builds ids for ALL people combined (existing + new) to handle disambiguation,
#' but only returns the ids for the new people. Existing ids are NOT changed.
assign_new_pers_ids <- function(new_people_df, existing_poli_df) {
  if (nrow(new_people_df) == 0L) return(character(0))
  cols <- c("first_name", "last_name", "birth_year",
            "birth_month_abb", "birth_day_pad")
  combined <- rbind(existing_poli_df[, cols], new_people_df[, cols])
  all_ids <- build_pers_ids(
    combined$first_name, combined$last_name, combined$birth_year,
    combined$birth_month_abb, combined$birth_day_pad
  )
  n_existing <- nrow(existing_poli_df)
  all_ids[(n_existing + 1):nrow(combined)]
}

# --- Simulation functions ----------------------------------------------------

#' Compute how many members of a given gender drop out, from a rate.
#' Returns an integer count.
compute_dropouts <- function(n_seated_gender, dropout_rate) {
  if (is.null(dropout_rate) || dropout_rate == 0) return(0L)
  as.integer(round(n_seated_gender * dropout_rate))
}

#' Apply dropouts to a RESE data.frame for one gender in one term.
#' Selects n_dropouts members randomly from eligible indices,
#' truncates their res_entry_end to a uniformly random day mid-term.
#' Returns list(df, dropout_indices).
apply_dropouts_to_df <- function(df, term_idx, gender_vec,
                                 gender_code, n_dropouts, format_date_fn) {
  if (n_dropouts == 0L) {
    return(list(df = df, dropout_indices = integer(0)))
  }
  eligible <- term_idx[gender_vec[term_idx] == gender_code]
  stopifnot(length(eligible) >= n_dropouts)
  dropouts <- sample(eligible, n_dropouts)

  start_dates <- as.Date(df$res_entry_start, format = "%d%b%Y")
  end_dates <- as.Date(df$res_entry_end, format = "%d%b%Y")
  for (i in dropouts) {
    term_length <- as.integer(end_dates[i] - start_dates[i])
    dropout_day <- start_dates[i] + sample.int(term_length - 1L, 1L)
    df$res_entry_end[i] <- format_date_fn(dropout_day)
  }
  list(df = df, dropout_indices = dropouts)
}

#' Compute how many replacements to generate and their gender split.
#' Returns list(n_total, n_female, n_male).
compute_replacements <- function(n_total_dropouts, replacement_rate,
                                 replacement_pct_female) {
  if (is.null(replacement_rate) || replacement_rate == 0 ||
      n_total_dropouts == 0L) {
    return(list(n_total = 0L, n_female = 0L, n_male = 0L))
  }
  n_total <- as.integer(round(n_total_dropouts * replacement_rate))
  n_female <- as.integer(round(n_total * replacement_pct_female))
  n_male <- n_total - n_female
  list(n_total = n_total, n_female = n_female, n_male = n_male)
}

#' Apply Bernoulli survival to each MP based on their type and gender.
#' membership_types: character vector, "core" or "replacement"
#' genders: character vector, "f" or "m"
#' survival_rates: named list with core_female, core_male, repl_female, repl_male
#' Returns logical vector (TRUE = survives / returns for next term).
select_survivors <- function(pers_ids, genders, membership_types,
                             survival_rates) {
  n <- length(pers_ids)
  survives <- logical(n)
  for (i in seq_len(n)) {
    rate_key <- paste0(
      ifelse(membership_types[i] == "core", "core", "repl"),
      "_",
      ifelse(genders[i] == "f", "female", "male")
    )
    rate <- survival_rates[[rate_key]]
    if (is.null(rate)) rate <- 0
    survives[i] <- runif(1) < rate
  }
  survives
}

#' Compute how many new entrants are needed and their gender split.
#' Returns list(n_total, n_female, n_male).
compute_new_entrants <- function(parl_size, n_returning,
                                 new_entrant_pct_female) {
  n_total <- as.integer(parl_size - n_returning)
  if (n_total <= 0L) return(list(n_total = 0L, n_female = 0L, n_male = 0L))
  n_female <- as.integer(round(n_total * new_entrant_pct_female))
  n_male <- n_total - n_female
  list(n_total = n_total, n_female = n_female, n_male = n_male)
}
