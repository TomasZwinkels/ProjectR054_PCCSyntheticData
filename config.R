# === Synthetic data configuration ===
# Set the case name here. All scripts source this file.
CASE <- "female_dropout_no_replacement"  # Options: "all_replaced", "all_replaced_simplegrowth", "female_dropout_no_replacement"

# --- Case definitions ---
case_settings <- list(
  all_replaced = list(
    output_case = "case_all_replaced",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = NULL,
    replace_dropouts = FALSE
  ),
  all_replaced_simplegrowth = list(
    output_case = "case_all_replaced_simplegrowth",
    generate_parl_assignments = TRUE,
    use_parl_assignments_from_poli = TRUE,
    pct_female_by_group = c(0.4, 0.5, 0.6),
    n_female_dropouts = NULL,
    replace_dropouts = FALSE
  ),
  female_dropout_no_replacement = list(
    output_case = "case_female_dropout_no_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 25L,
    replace_dropouts = FALSE
  )
)

# --- Resolve settings ---
if (!CASE %in% names(case_settings)) {
  stop("Unknown CASE: '", CASE, "'. Options: ",
       paste(names(case_settings), collapse = ", "))
}

cfg <- case_settings[[CASE]]
output_case                      <- cfg$output_case
GENERATE_PARL_ASSIGNMENTS        <- cfg$generate_parl_assignments
USE_PARL_ASSIGNMENTS_FROM_POLI   <- cfg$use_parl_assignments_from_poli
pct_female_by_group              <- cfg$pct_female_by_group
N_FEMALE_DROPOUTS                <- cfg$n_female_dropouts
REPLACE_DROPOUTS                 <- cfg$replace_dropouts

message("Config: CASE = '", CASE, "' -> output/", output_case)
