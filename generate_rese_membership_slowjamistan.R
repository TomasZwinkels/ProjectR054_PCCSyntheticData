set.seed(52003)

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

n <- nrow(poli)
stopifnot(n == 300L, nrow(parl) == 3L)

if (USE_PARL_ASSIGNMENTS_FROM_POLI) {
  stopifnot("parl_group" %in% names(poli))
  parl_assignment <- poli$parl_group
} else {
  parl_assignment <- rep(1:3, each = 100L)
}

df <- data.frame(
  res_entry_id = paste0(poli$pers_id, "__01"),
  pers_id = poli$pers_id,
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

# Apply mid-term female dropouts if configured
if (!is.null(N_FEMALE_DROPOUTS) && N_FEMALE_DROPOUTS > 0L) {
  start_dates <- as.Date(df$res_entry_start, format = "%d%b%Y")
  end_dates <- as.Date(df$res_entry_end, format = "%d%b%Y")

  for (p in seq_len(nrow(parl))) {
    pid <- parl$parliament_id[p]
    women_in_parl <- which(
      df$parliament_id == pid & poli$gender == "f"
    )
    dropouts <- sample(women_in_parl, N_FEMALE_DROPOUTS)
    for (i in dropouts) {
      dropout_day <- start_dates[i] +
        sample.int(as.integer(end_dates[i] - start_dates[i]) - 1L, 1L)
      df$res_entry_end[i] <- format_pcc_date(dropout_day)
    }
  }
  message("Applied ", N_FEMALE_DROPOUTS,
          " female dropouts per term (", nrow(parl), " terms)")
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
