# === Synthetic data configuration ===
# Set the case name here. All scripts source this file.
CASE <- "equal_dropout_full_replacement_female_bias"

# =============================================================================
# Parameter definitions
# All rates are proportions in [0, 1]. Set to 0 when not applicable.
#
# --- Parliament structure ---
# parl_size:              Number of seats in parliament. (e.g. 100)
# initial_pct_female:     Proportion of women in the first parliament.
#                         0.5 = 50 women + 50 men in a 100-seat parliament.
#
# --- Mid-term dropout ---
# dropout_rate_female:    Proportion of seated WOMEN who leave mid-term.
#                         Applied each term: round(n_seated_f * rate) women
#                         are randomly selected and their membership is
#                         truncated to a random day during the term.
#                         0.6 with 50 women seated = 30 women drop out.
# dropout_rate_male:      Same for men.
#
# --- Mid-term replacement (by-elections) ---
# replacement_rate:       Fraction of ALL dropouts (male + female combined)
#                         that get replaced by a new MP mid-term.
#                         1.0 = every dropout is replaced. 0.5 = half are
#                         replaced, half leave unfilled vacancies.
#                         Set to 0 if no replacements should occur.
# replacement_pct_female: Gender of the replacement MPs.
#                         0.75 = 75% of replacements are women.
#                         This is independent of the dropout's gender --
#                         a male dropout can be replaced by a woman.
#                         Set to 0 when replacement_rate is 0.
#
# --- Election survival ---
# Each MP who is still seated at the end of a term independently survives
# (returns for the next term) with a Bernoulli probability based on their
# type and gender. MPs are classified as:
#   "Core" = entered at the START of the term (via election). This includes
#            both fresh entrants and returning MPs from the previous term.
#   "Replacement" = entered MID-TERM (via by-election).
#
# survival_rate_core_female:  P(return) for core women. 0.6 = 60% of core
#                             women who survive to end of term will return.
# survival_rate_core_male:    Same for core men.
# survival_rate_repl_female:  P(return) for replacement women. Can differ
#                             from core rate -- e.g. by-election entrants
#                             may have lower re-election chances.
# survival_rate_repl_male:    Same for replacement men.
#
# The number of returning MPs varies stochastically each term. The remaining
# seats (parl_size - n_returning) are filled by new entrants.
#
# --- New election entrants ---
# new_entrant_pct_female: Gender ratio of fresh MPs entering at elections
#                         (those filling seats not taken by returning MPs).
#                         0.5 = 50/50 gender split among new entrants.
#                         Set to 0 when survival rates are all 0 and
#                         initial_pct_female already controls gender.
# =============================================================================

case_settings <- list(

  all_replaced = list(
    output_case = "case_all_replaced",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0, dropout_rate_male = 0,
    replacement_rate = 0, replacement_pct_female = 0,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0
  ),

  female_dropout_no_replacement = list(
    output_case = "case_female_dropout_no_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.5, dropout_rate_male = 0,
    replacement_rate = 0, replacement_pct_female = 0,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  equal_dropout_no_replacement = list(
    output_case = "case_equal_dropout_no_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.5, dropout_rate_male = 0.5,
    replacement_rate = 0, replacement_pct_female = 0,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  female_dropout_partial_replacement = list(
    output_case = "case_female_dropout_partial_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.5, dropout_rate_male = 0.0,
    replacement_rate = 0.75, replacement_pct_female = 0.5,
    survival_rate_core_female = 0, survival_rate_core_male = 0,
    survival_rate_repl_female = 0, survival_rate_repl_male = 0,
    new_entrant_pct_female = 0.5
  ),

  equal_dropout_partial_replacement = list(
    output_case = "case_equal_dropout_partial_replacement",
    parl_size = 100L,
    initial_pct_female = 0.5,
    dropout_rate_female = 0.6, dropout_rate_male = 0.6,
    replacement_rate = 0.75, replacement_pct_female = 0.5,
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

  equal_dropout_full_replacement_female_bias = list(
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

  returning_equal_dropout_full_replacement_female_bias = list(
    output_case = "case_returning_equal_dropout_full_replacement_female_bias",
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
