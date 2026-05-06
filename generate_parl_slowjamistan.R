set.seed(52002)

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

assembly_name <- "Supreme Assembly"
assembly_abb <- "SA"
country_abb <- "SJ"
level <- "NT"
n_parl <- 3L

leg_period_start_raw <- as.Date(c("2010-01-15", "2014-01-15", "2018-01-15"))
leg_period_end_raw <- as.Date(c("2014-01-14", "2018-01-14", "2022-01-14"))
leg_period <- 1:n_parl
parliament_size <- c(100L, 100L, 100L)

parliament_id <- sprintf("%s_%s-%s_%s",
  country_abb, level, assembly_abb,
  format(leg_period_start_raw, "%Y")
)

previous_parliament <- c(NA_character_, parliament_id[1:2])
next_parliament <- c(parliament_id[2:3], NA_character_)

df <- data.frame(
  parliament_id = parliament_id,
  leg_period_start = format_pcc_date(leg_period_start_raw),
  leg_period_end = format_pcc_date(leg_period_end_raw),
  level = level,
  country_abb = country_abb,
  region_abb = NA_character_,
  leg_period = leg_period,
  assembly_name = assembly_name,
  assembly_abb = assembly_abb,
  previous_parliament = previous_parliament,
  next_parliament = next_parliament,
  parliament_size = parliament_size,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

out_file <- file.path(output_dir, "PARL_slowjamistan.csv")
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

message("Wrote ", nrow(df), " synthetic PARL rows to ", out_file)
