# === Synthetic data configuration ===
# Set the case name here. All scripts source this file.
CASE <- "all_replaced_simplegrowth"  # Options: "all_replaced", "all_replaced_simplegrowth"

# --- Case definitions ---
case_settings <- list(
  all_replaced = list(
    output_case = "case_all_replaced",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL
  ),
  all_replaced_simplegrowth = list(
    output_case = "case_all_replaced_simplegrowth",
    generate_parl_assignments = TRUE,
    use_parl_assignments_from_poli = TRUE,
    pct_female_by_group = c(0.4, 0.5, 0.6)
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

message("Config: CASE = '", CASE, "' -> output/", output_case)
