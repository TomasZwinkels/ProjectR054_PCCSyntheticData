set.seed(52001)

setwd("/home/tomas/projects/pcc-synthetic-data")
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
#   REPLACE_DROPOUTS                 - whether dropouts are replaced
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
