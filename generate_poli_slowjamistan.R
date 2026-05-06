set.seed(52001)

setwd("/home/tomas/projects/ProjectR054_PCCSyntheticData")
# We generate different variants of synthetic data (cases) controlled by a
# shared config file. Change the CASE variable in config.R to switch between
# cases; all scripts read from the same file so settings stay in sync.
# Variables set by config.R:
#   CASE                             - which case to generate
#   output_case                      - output subfolder name
#   GENERATE_PARL_ASSIGNMENTS        - whether POLI gets a parl_group column
#   USE_PARL_ASSIGNMENTS_FROM_POLI   - whether RESE reads parl_group from POLI
#   pct_female_by_group              - gender ratio per parliament group
#   N_FEMALE_DROPOUTS                - number of women who drop out per term
#   N_MALE_DROPOUTS                  - number of men who drop out per term
#   N_F_REPLACED                     - female dropouts that get replaced
#   N_M_REPLACED                     - male dropouts that get replaced
#   N_REPLACEMENT_GENDER_F           - total female replacements
#   N_REPLACEMENT_GENDER_M           - total male replacements
#   N_MALE_DROPOUTS                  - number of men who drop out per term
source("config.R")
output_dir <- file.path(getwd(), "output", output_case)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

clean_name <- function(x) {
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- gsub("['`]", "", x)
  x <- gsub("[[:space:]]+", "-", trimws(x))
  gsub("[^A-Za-z0-9-]", "", x)
}

format_pcc_date <- function(x) {
  paste0(format(x, "%d"), tolower(format(x, "%b")), format(x, "%Y"))
}

first_names <- c(
  "Amina", "Tariq", "Laila", "Samir", "Nadia", "Omar", "Zoya", "Farid",
  "Mina", "Karim", "Safiya", "Bilal", "Dalia", "Rami", "Yasmin", "Hadi",
  "Soraya", "Idris", "Leila", "Nabil", "Arman", "Noor", "Selim", "Mariam",
  "Azra", "Jamal", "Inaya", "Kamal", "Rana", "Zain"
)

last_names <- c(
  "Rahmani", "Qadiri", "Soleymani", "Darzi", "Bahram", "Nawabi",
  "Jalili", "Sadr", "Khoury", "Mazari", "Hamidi", "Bakhtari",
  "Nouri", "Safar", "Kashani", "Jabari", "Latifi", "Mehran",
  "Daryabi", "Ansari", "Zahidi", "Parsa", "Azimi", "Taheri",
  "Saberi", "Mansouri", "Hakimi", "Faruqi", "Rostami", "Nazari"
)

genders <- c("m", "f")
n <- 300L

first_name_raw <- sample(first_names, n, replace = TRUE)
last_name_raw <- sample(last_names, n, replace = TRUE)
birth_year <- as.integer(round(rnorm(n, mean = 1975, sd = 10)))
birth_month <- sample(1:12, n, replace = TRUE)
birth_day <- sample(1:28, n, replace = TRUE)
birth_date_raw <- as.Date(sprintf("%04d-%02d-%02d", birth_year, birth_month, birth_day))

first_name <- clean_name(first_name_raw)
last_name <- clean_name(last_name_raw)
birth_date <- format_pcc_date(birth_date_raw)

birth_month_abb <- tolower(format(birth_date_raw, "%b"))
birth_day_pad <- sprintf("%02d", birth_day)

id_base <- sprintf("SJ_%s_%s_%s", last_name, first_name, birth_year)
id_with_month <- sprintf("SJ_%s_%s_%s%s", last_name, first_name, birth_year, birth_month_abb)
id_with_day <- sprintf("SJ_%s_%s_%s%s%s", last_name, first_name, birth_year, birth_month_abb, birth_day_pad)

# Step 1: find names that share last_name + first_name + birth_year
base_key <- paste(last_name, first_name, birth_year)
base_dup <- duplicated(base_key) | duplicated(base_key, fromLast = TRUE)

# Step 2: among those, check if adding month disambiguates
month_key <- paste(last_name, first_name, birth_year, birth_month_abb)
month_dup <- duplicated(month_key) | duplicated(month_key, fromLast = TRUE)

# Step 3: build pers_id with cascading disambiguation
pers_id <- id_base
pers_id[base_dup] <- id_with_month[base_dup]
pers_id[base_dup & month_dup] <- id_with_day[base_dup & month_dup]

if (GENERATE_PARL_ASSIGNMENTS) {
  group_size <- n / 3L
  gender_by_group <- unlist(lapply(pct_female_by_group, function(pf) {
    nf <- round(group_size * pf)
    nm <- group_size - nf
    sample(c(rep("f", nf), rep("m", nm)))
  }))
  parl_group <- rep(1:3, each = group_size)
  # Shuffle within each group (people are random, but group totals are exact)
  shuffle_idx <- unlist(lapply(1:3, function(g) {
    idx <- which(parl_group == g)
    sample(idx)
  }))
  gender_vec <- gender_by_group[shuffle_idx]
  parl_group_vec <- parl_group[shuffle_idx]
} else {
  group_size <- n / 3L
  gender_vec <- unlist(lapply(1:3, function(g) {
    sample(rep(genders, each = group_size / 2L))
  }))
  parl_group_vec <- NULL
}

df <- data.frame(
  pers_id = pers_id,
  last_name = last_name,
  first_name = first_name,
  gender = gender_vec,
  birth_date = birth_date,
  stringsAsFactors = FALSE,
  check.names = FALSE
)
if (GENERATE_PARL_ASSIGNMENTS) {
  df$parl_group <- parl_group_vec
}

# Generate replacement MPs if configured
n_repl_f <- if (!is.null(N_REPLACEMENT_GENDER_F)) N_REPLACEMENT_GENDER_F else 0L
n_repl_m <- if (!is.null(N_REPLACEMENT_GENDER_M)) N_REPLACEMENT_GENDER_M else 0L
n_repl_per_term <- n_repl_f + n_repl_m
n_terms <- 3L

if (n_repl_per_term > 0L) {
  n_repl_total <- n_repl_per_term * n_terms
  repl_first_raw <- sample(first_names, n_repl_total, replace = TRUE)
  repl_last_raw <- sample(last_names, n_repl_total, replace = TRUE)
  repl_birth_year <- as.integer(round(rnorm(n_repl_total, mean = 1975, sd = 10)))
  repl_birth_month <- sample(1:12, n_repl_total, replace = TRUE)
  repl_birth_day <- sample(1:28, n_repl_total, replace = TRUE)
  repl_birth_raw <- as.Date(sprintf("%04d-%02d-%02d",
    repl_birth_year, repl_birth_month, repl_birth_day))

  repl_first <- clean_name(repl_first_raw)
  repl_last <- clean_name(repl_last_raw)
  repl_birth <- format_pcc_date(repl_birth_raw)
  repl_month_abb <- tolower(format(repl_birth_raw, "%b"))
  repl_day_pad <- sprintf("%02d", repl_birth_day)

  # Build pers_id for replacements (must be unique across all MPs)
  all_first <- c(first_name, repl_first)
  all_last <- c(last_name, repl_last)
  all_byear <- c(birth_year, repl_birth_year)
  all_mabb <- c(birth_month_abb, repl_month_abb)
  all_dpad <- c(birth_day_pad, repl_day_pad)

  all_id_base <- sprintf("SJ_%s_%s_%s", all_last, all_first, all_byear)
  all_id_month <- sprintf("SJ_%s_%s_%s%s", all_last, all_first, all_byear, all_mabb)
  all_id_day <- sprintf("SJ_%s_%s_%s%s%s", all_last, all_first, all_byear, all_mabb, all_dpad)

  all_base_key <- paste(all_last, all_first, all_byear)
  all_base_dup <- duplicated(all_base_key) | duplicated(all_base_key, fromLast = TRUE)
  all_month_key <- paste(all_last, all_first, all_byear, all_mabb)
  all_month_dup <- duplicated(all_month_key) | duplicated(all_month_key, fromLast = TRUE)

  all_pers_id <- all_id_base
  all_pers_id[all_base_dup] <- all_id_month[all_base_dup]
  all_pers_id[all_base_dup & all_month_dup] <- all_id_day[all_base_dup & all_month_dup]

  # Update base MP pers_ids (may have changed due to new collisions)
  df$pers_id <- all_pers_id[1:n]
  repl_pers_id <- all_pers_id[(n + 1):(n + n_repl_total)]

  repl_gender <- rep(
    unlist(lapply(1:n_terms, function(t) {
      c(rep("f", n_repl_f), rep("m", n_repl_m))
    })),
    length.out = n_repl_total
  )
  repl_term <- rep(1:n_terms, each = n_repl_per_term)

  repl_df <- data.frame(
    pers_id = repl_pers_id,
    last_name = repl_last,
    first_name = repl_first,
    gender = repl_gender,
    birth_date = repl_birth,
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
  repl_df$replacement_term <- repl_term

  df <- rbind(df, repl_df[, names(df)])
  df$replacement_term <- c(rep(NA_integer_, n), repl_term)

  message("Generated ", n_repl_total, " replacement MPs (",
          n_repl_f, "f + ", n_repl_m, "m per term)")
}

stopifnot(!anyDuplicated(df$pers_id))

out_file <- file.path(output_dir, "POLI_slowjamistan.csv")
write.table(
  df,
  file = out_file,
  sep = ";",
  row.names = FALSE,
  col.names = TRUE,
  quote = TRUE,
  na = ""
)

writeLines(paste0("SyntheticExport_", format(Sys.time(), "%Y-%m-%d_%H-%M-%S")),
           file.path(output_dir, "dataversion.txt"))

message("Wrote ", nrow(df), " synthetic POLI rows to ", out_file)
