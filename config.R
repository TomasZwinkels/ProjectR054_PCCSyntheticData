# === Synthetic data configuration ===
# Set the case name here. All scripts source this file.
CASE <- "equal_dropout_full_replacement_female_bias"

# --- Case definitions ---
# Replacement parameters explained:
#   n_f_replaced / n_m_replaced:
#     How many female/male dropouts get a replacement (must be <= dropouts)
#   n_replacement_gender_f / n_replacement_gender_m:
#     How many of the total replacements are female/male
#   Constraint: n_f_replaced + n_m_replaced == n_replacement_gender_f + n_replacement_gender_m
case_settings <- list(
  all_replaced = list(
    output_case = "case_all_replaced",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = NULL,
    n_male_dropouts = NULL,
    n_f_replaced = NULL,
    n_m_replaced = NULL,
    n_replacement_gender_f = NULL,
    n_replacement_gender_m = NULL
  ),
  all_replaced_simplegrowth = list(
    output_case = "case_all_replaced_simplegrowth",
    generate_parl_assignments = TRUE,
    use_parl_assignments_from_poli = TRUE,
    pct_female_by_group = c(0.4, 0.5, 0.6),
    n_female_dropouts = NULL,
    n_male_dropouts = NULL,
    n_f_replaced = NULL,
    n_m_replaced = NULL,
    n_replacement_gender_f = NULL,
    n_replacement_gender_m = NULL
  ),
  female_dropout_no_replacement = list(
    output_case = "case_female_dropout_no_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 25L,
    n_male_dropouts = NULL,
    n_f_replaced = NULL,
    n_m_replaced = NULL,
    n_replacement_gender_f = NULL,
    n_replacement_gender_m = NULL
  ),
  equal_dropout_no_replacement = list(
    output_case = "case_equal_dropout_no_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 25L,
    n_male_dropouts = 25L,
    n_f_replaced = NULL,
    n_m_replaced = NULL,
    n_replacement_gender_f = NULL,
    n_replacement_gender_m = NULL
  ),
  female_dropout_partial_replacement = list(
    output_case = "case_female_dropout_partial_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 40L,
    n_male_dropouts = NULL,
    n_f_replaced = 20L,
    n_m_replaced = NULL,
    n_replacement_gender_f = 10L,
    n_replacement_gender_m = 10L
  ),
  equal_dropout_partial_replacement = list(
    output_case = "case_equal_dropout_partial_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 30L,
    n_male_dropouts = 30L,
    n_f_replaced = 15L,
    n_m_replaced = 15L,
    n_replacement_gender_f = 15L,
    n_replacement_gender_m = 15L
  ),
  equal_dropout_full_replacement = list(
    output_case = "case_equal_dropout_full_replacement",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 30L,
    n_male_dropouts = 30L,
    n_f_replaced = 30L,
    n_m_replaced = 30L,
    n_replacement_gender_f = 30L,
    n_replacement_gender_m = 30L
  ),
  equal_dropout_full_replacement_female_bias = list(
    output_case = "case_equal_dropout_full_replacement_female_bias",
    generate_parl_assignments = FALSE,
    use_parl_assignments_from_poli = FALSE,
    pct_female_by_group = NULL,
    n_female_dropouts = 30L,
    n_male_dropouts = 30L,
    n_f_replaced = 30L,
    n_m_replaced = 30L,
    n_replacement_gender_f = 45L,
    n_replacement_gender_m = 15L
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
N_F_REPLACED                     <- cfg$n_f_replaced
N_M_REPLACED                     <- cfg$n_m_replaced
N_REPLACEMENT_GENDER_F           <- cfg$n_replacement_gender_f
N_REPLACEMENT_GENDER_M           <- cfg$n_replacement_gender_m

# --- Validate replacement settings ---
n_f_repl <- if (!is.null(N_F_REPLACED)) N_F_REPLACED else 0L
n_m_repl <- if (!is.null(N_M_REPLACED)) N_M_REPLACED else 0L
n_rg_f <- if (!is.null(N_REPLACEMENT_GENDER_F)) N_REPLACEMENT_GENDER_F else 0L
n_rg_m <- if (!is.null(N_REPLACEMENT_GENDER_M)) N_REPLACEMENT_GENDER_M else 0L
total_replaced <- n_f_repl + n_m_repl
total_repl_gender <- n_rg_f + n_rg_m

if (total_replaced != total_repl_gender) {
  stop(
    "Replacement config mismatch for CASE '", CASE, "':\n",
    "  n_f_replaced + n_m_replaced = ", n_f_repl, " + ", n_m_repl,
    " = ", total_replaced, "\n",
    "  n_replacement_gender_f + n_replacement_gender_m = ", n_rg_f, " + ", n_rg_m,
    " = ", total_repl_gender, "\n",
    "These must be equal. The first pair controls how many dropouts of each\n",
    "gender get replaced. The second pair controls the gender of the\n",
    "replacement MPs. The totals must match because each replaced dropout\n",
    "gets exactly one replacement."
  )
}

n_fd <- if (!is.null(N_FEMALE_DROPOUTS)) N_FEMALE_DROPOUTS else 0L
n_md <- if (!is.null(N_MALE_DROPOUTS)) N_MALE_DROPOUTS else 0L
if (n_f_repl > n_fd) {
  stop("n_f_replaced (", n_f_repl, ") exceeds n_female_dropouts (", n_fd,
       "). Cannot replace more dropouts than exist.")
}
if (n_m_repl > n_md) {
  stop("n_m_replaced (", n_m_repl, ") exceeds n_male_dropouts (", n_md,
       "). Cannot replace more dropouts than exist.")
}

message("Config: CASE = '", CASE, "' -> output/", output_case)
