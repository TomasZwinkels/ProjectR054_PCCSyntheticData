# === Synthetic data configuration ===
# Set the case name here. All scripts source this file.
CASE <- "returning_equal_dropout_full_repl_female_bias"

# --- Case definitions ---
# All rates are proportions in [0, 1].
#
# Dropout: proportion of seated MPs of that gender who leave mid-term.
# Replacement: fraction of all dropouts that get replaced, and gender of replacements.
# Survival: per-MP Bernoulli probability of returning for the next term.
#   "Core" = elected at start of term (includes returning MPs from previous term).
#   "Replacement" = entered mid-term (by-election entrant).
# New entrant gender: gender ratio of fresh election entrants filling empty seats.
case_settings <- list(

  all_replaced = list(
    output_case = "case_all_replaced",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0, dropout_rate_male = 0,
    replacement_rate = 0, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  female_dropout_no_replacement = list(
    output_case = "case_female_dropout_no_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.5, dropout_rate_male = 0,
    replacement_rate = 0, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  equal_dropout_no_replacement = list(
    output_case = "case_equal_dropout_no_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.5, dropout_rate_male = 0.5,
    replacement_rate = 0, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  female_dropout_partial_replacement = list(
    output_case = "case_female_dropout_partial_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.8, dropout_rate_male = 0,
    replacement_rate = 0.5, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  equal_dropout_partial_replacement = list(
    output_case = "case_equal_dropout_partial_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.6, dropout_rate_male = 0.6,
    replacement_rate = 0.5, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  equal_dropout_full_replacement = list(
    output_case = "case_equal_dropout_full_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.6, dropout_rate_male = 0.6,
    replacement_rate = 1.0, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  equal_dropout_full_repl_female_bias = list(
    output_case = "case_equal_dropout_full_replacement_female_bias",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.6, dropout_rate_male = 0.6,
    replacement_rate = 1.0, replacement_pct_female = 0.75,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  returning_equal_dropout_full_replacement = list(
    output_case = "case_returning_equal_dropout_full_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.2, dropout_rate_male = 0.2,
    replacement_rate = 1.0, replacement_pct_female = 0.5,
    survival_rate_core_female = 0.625, survival_rate_core_male = 0.625,
    survival_rate_repl_female = 0.625, survival_rate_repl_male = 0.625,
    new_entrant_pct_female = 0.5
  ),

  returning_equal_dropout_full_repl_female_bias = list(
    output_case = "case_returning_equal_dropout_full_repl_female_bias",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.6, dropout_rate_male = 0.6,
    replacement_rate = 1.0, replacement_pct_female = 0.75,
    survival_rate_core_female = 0.625, survival_rate_core_male = 0.625,
    survival_rate_repl_female = 0.625, survival_rate_repl_male = 0.625,
    new_entrant_pct_female = 0.5
  )
)

# --- Resolve settings ---
if (!CASE %in% names(case_settings)) {
  stop("Unknown CASE: '", CASE, "'. Options: ",
       paste(names(case_settings), collapse = ", "))
}

cfg <- case_settings[[CASE]]
PARL_SIZE                <- cfg$parl_size
INITIAL_PCT_FEMALE       <- cfg$initial_pct_female
DROPOUT_RATE_FEMALE      <- cfg$dropout_rate_female
DROPOUT_RATE_MALE        <- cfg$dropout_rate_male
REPLACEMENT_RATE         <- cfg$replacement_rate
REPLACEMENT_PCT_FEMALE   <- cfg$replacement_pct_female
SURVIVAL_RATE_CORE_F     <- cfg$survival_rate_core_female
SURVIVAL_RATE_CORE_M     <- cfg$survival_rate_core_male
SURVIVAL_RATE_REPL_F     <- cfg$survival_rate_repl_female
SURVIVAL_RATE_REPL_M     <- cfg$survival_rate_repl_male
NEW_ENTRANT_PCT_FEMALE   <- cfg$new_entrant_pct_female
output_case              <- cfg$output_case

# --- Validate rates ---
rate_params <- c(
  INITIAL_PCT_FEMALE, DROPOUT_RATE_FEMALE, DROPOUT_RATE_MALE,
  REPLACEMENT_RATE, REPLACEMENT_PCT_FEMALE,
  SURVIVAL_RATE_CORE_F, SURVIVAL_RATE_CORE_M,
  SURVIVAL_RATE_REPL_F, SURVIVAL_RATE_REPL_M,
  NEW_ENTRANT_PCT_FEMALE
)
if (any(rate_params < 0 | rate_params > 1)) {
  bad <- which(rate_params < 0 | rate_params > 1)
  stop("All rate parameters must be in [0, 1]. Check config for CASE '",
       CASE, "'.")
}

message("Config: CASE = '", CASE, "' -> output/", output_case)
