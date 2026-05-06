set.seed(52003)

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

format_pcc_date <- function(x) {
  paste0(format(x, "%d"), tolower(format(x, "%b")), format(x, "%Y"))
}

poli <- read.table(
  file.path(output_dir, "POLI_slowjamistan.csv"),
  sep = ";", header = TRUE, stringsAsFactors = FALSE,
  quote = "\""
)

parl <- read.table(
  file.path(output_dir, "PARL_slowjamistan.csv"),
  sep = ";", header = TRUE, stringsAsFactors = FALSE,
  quote = "\""
)

n_base <- 300L
has_replacements <- "replacement_term" %in% names(poli)
base_poli <- poli[1:n_base, ]
stopifnot(nrow(base_poli) == n_base, nrow(parl) == 3L)

if (USE_PARL_ASSIGNMENTS_FROM_POLI) {
  stopifnot("parl_group" %in% names(base_poli))
  parl_assignment <- base_poli$parl_group
} else {
  parl_assignment <- rep(1:3, each = 100L)
}

df <- data.frame(
  res_entry_id = paste0(base_poli$pers_id, "__01"),
  pers_id = base_poli$pers_id,
  country_abb = "SJ",
  res_entry_type = "pol",
  res_entry_index = 1L,
  res_entry_start = parl$leg_period_start[parl_assignment],
  res_entry_end = parl$leg_period_end[parl_assignment],
  political_function = "NT_LE_T3_NA_01",
  pf_geolevel = "NT",
  pf_instdomain = "LE",
  pf_orglevel = "T3",
  pf_policy_area = NA_character_,
  pf_position = "01",
  parliament_id = parl$parliament_id[parl_assignment],
  stringsAsFactors = FALSE,
  check.names = FALSE
)

# Apply mid-term dropouts and track who dropped out per term
apply_dropouts <- function(df, parl, base_poli, gender_code, n_dropouts) {
  if (is.null(n_dropouts) || n_dropouts == 0L) {
    return(list(df = df, dropout_indices = list()))
  }
  start_dates <- as.Date(df$res_entry_start, format = "%d%b%Y")
  end_dates <- as.Date(df$res_entry_end, format = "%d%b%Y")
  dropout_indices <- list()
  for (p in seq_len(nrow(parl))) {
    pid <- parl$parliament_id[p]
    eligible <- which(df$parliament_id == pid & base_poli$gender == gender_code)
    dropouts <- sample(eligible, n_dropouts)
    for (i in dropouts) {
      dropout_day <- start_dates[i] +
        sample.int(as.integer(end_dates[i] - start_dates[i]) - 1L, 1L)
      df$res_entry_end[i] <- format_pcc_date(dropout_day)
    }
    dropout_indices[[p]] <- dropouts
  }
  label <- if (gender_code == "f") "female" else "male"
  message("Applied ", n_dropouts, " ", label,
          " dropouts per term (", nrow(parl), " terms)")
  list(df = df, dropout_indices = dropout_indices)
}

result_f <- apply_dropouts(df, parl, base_poli, "f", N_FEMALE_DROPOUTS)
df <- result_f$df
result_m <- apply_dropouts(df, parl, base_poli, "m", N_MALE_DROPOUTS)
df <- result_m$df

# Generate RESE entries for replacement MPs if configured
n_f_repl <- if (!is.null(N_F_REPLACED)) N_F_REPLACED else 0L
n_m_repl <- if (!is.null(N_M_REPLACED)) N_M_REPLACED else 0L
n_repl_per_term <- n_f_repl + n_m_repl

if (n_repl_per_term > 0L && has_replacements) {
  repl_poli <- poli[(n_base + 1):nrow(poli), ]

  for (p in seq_len(nrow(parl))) {
    pid <- parl$parliament_id[p]
    term_end <- parl$leg_period_end[p]

    # Pick random dropouts to be replaced, separately by gender
    replaced <- c()
    if (n_f_repl > 0L && length(result_f$dropout_indices) >= p) {
      replaced <- c(replaced, sample(result_f$dropout_indices[[p]], n_f_repl))
    }
    if (n_m_repl > 0L && length(result_m$dropout_indices) >= p) {
      replaced <- c(replaced, sample(result_m$dropout_indices[[p]], n_m_repl))
    }

    # Get replacement MPs for this term
    repl_this_term <- repl_poli[repl_poli$replacement_term == p, ]
    stopifnot(nrow(repl_this_term) == n_repl_per_term)

    # Shuffle the replaced indices so that the assignment of replacement
    # gender (f first, m second in repl_this_term) to specific dropouts
    # is random rather than systematic
    replaced <- sample(replaced)

    for (r in seq_len(n_repl_per_term)) {
      replaced_idx <- replaced[r]
      dropout_end <- as.Date(df$res_entry_end[replaced_idx], format = "%d%b%Y")
      repl_start <- dropout_end + 1L

      repl_row <- data.frame(
        res_entry_id = paste0(repl_this_term$pers_id[r], "__01"),
        pers_id = repl_this_term$pers_id[r],
        country_abb = "SJ",
        res_entry_type = "pol",
        res_entry_index = 1L,
        res_entry_start = format_pcc_date(repl_start),
        res_entry_end = term_end,
        political_function = "NT_LE_T3_NA_01",
        pf_geolevel = "NT",
        pf_instdomain = "LE",
        pf_orglevel = "T3",
        pf_policy_area = NA_character_,
        pf_position = "01",
        parliament_id = pid,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )
      df <- rbind(df, repl_row)
    }
  }
  n_rg_f <- if (!is.null(N_REPLACEMENT_GENDER_F)) N_REPLACEMENT_GENDER_F else 0L
  n_rg_m <- if (!is.null(N_REPLACEMENT_GENDER_M)) N_REPLACEMENT_GENDER_M else 0L
  message("Generated ", n_repl_per_term,
          " replacement RESE entries per term (",
          n_f_repl, " f dropouts + ", n_m_repl, " m dropouts replaced; ",
          n_rg_f, "f + ", n_rg_m, "m replacement MPs)")
}

out_file <- file.path(output_dir, "RESE_membership_slowjamistan.csv")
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

message("Wrote ", nrow(df), " synthetic RESE membership rows to ", out_file)
