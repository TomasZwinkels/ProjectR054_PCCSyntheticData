# === Synthetic data configuration ===
# Set the case name here. All scripts source this file.
CASE <- "equal_dropout_full_replacement"  # Options: "all_replaced", "all_replaced_simplegrowth", "female_dropout_no_replacement", "equal_dropout_no_replacement", "female_dropout_partial_replacement", "equal_dropout_partial_replacement"

# --- Case definitions ---
case_settings <- list(
  all_replaced = list(
    output_case = "case_all_replaced",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = NULL,
    n_male_dropouts = NULL,
    n_replacements_female = NULL,
    n_replacements_male = NULL
  ),
  all_replaced_simplegrowth = list(
    output_case = "case_all_replaced_simplegrowth",
    generate_parl_assignments = TRUE,
    use_parl_assignments_from_poli = TRUE,
    pct_female_by_group = c(0.4, 0.5, 0.6),
    n_female_dropouts = NULL,
    n_male_dropouts = NULL,
    n_replacements_female = NULL,
    n_replacements_male = NULL
  ),
  female_dropout_no_replacement = list(
    output_case = "case_female_dropout_no_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 25L,
    n_male_dropouts = NULL,
    n_replacements_female = NULL,
    n_replacements_male = NULL
  ),
  equal_dropout_no_replacement = list(
    output_case = "case_equal_dropout_no_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 25L,
    n_male_dropouts = 25L,
    n_replacements_female = NULL,
    n_replacements_male = NULL
  ),
  female_dropout_partial_replacement = list(
    output_case = "case_female_dropout_partial_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 40L,
    n_male_dropouts = NULL,
    n_replacements_female = 10L,
    n_replacements_male = 10L
  ),
  equal_dropout_partial_replacement = list(
    output_case = "case_equal_dropout_partial_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 30L,
    n_male_dropouts = 30L,
    n_replacements_female = 15L,
    n_replacements_male = 15L
  ),
  equal_dropout_full_replacement = list(
    output_case = "case_equal_dropout_full_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 30L,
    n_male_dropouts = 30L,
    n_replacements_female = 30L,
    n_replacements_male = 30L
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
N_MALE_DROPOUTS                  <- cfg$n_male_dropouts
N_REPLACEMENTS_FEMALE            <- cfg$n_replacements_female
N_REPLACEMENTS_MALE              <- cfg$n_replacements_male

message("Config: CASE = '", CASE, "' -> output/", output_case)
