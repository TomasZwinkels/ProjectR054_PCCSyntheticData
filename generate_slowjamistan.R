set.seed(52001)

setwd("/home/tomas/projects/ProjectR054_PCCSyntheticData")
# Central config controls all settings. See config.R for case definitions.
source("config.R")
source("R054_functions.R")

output_dir <- file.path(getwd(), "output", output_case)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Read parliament structure
parl <- read.table(
  file.path(output_dir, "PARL_slowjamistan.csv"),
  sep = ";", header = TRUE, stringsAsFactors = FALSE, quote = "\""
)
n_terms <- nrow(parl)
stopifnot(n_terms >= 1L)

# Survival rates as named list for select_survivors()
survival_rates <- list(
  core_female = SURVIVAL_RATE_CORE_F,
  core_male = SURVIVAL_RATE_CORE_M,
  repl_female = SURVIVAL_RATE_REPL_F,
  repl_male = SURVIVAL_RATE_REPL_M
)

# =============================================================================
# Simulation: term-by-term generation of POLI and RESE
# =============================================================================

all_poli <- data.frame()      # accumulate all generated people
rese_df <- data.frame()       # accumulate all RESE entries
entry_count <- list()         # track RESE entry count per pers_id
returning_pers_ids <- NULL    # who returns from previous term
membership_types <- list()    # track core/replacement per pers_id per term

for (p in seq_len(n_terms)) {
  pid <- parl$parliament_id[p]
  term_start <- parl$leg_period_start[p]
  term_end <- parl$leg_period_end[p]

  # === 1. Seat the parliament ===
  if (p == 1L) {
    # Term 1: generate all parl_size people
    term_people <- generate_people(PARL_SIZE,
                                   pct_female = INITIAL_PCT_FEMALE)
    term_people$pers_id <- assign_pers_ids(term_people)
    all_poli <- term_people
    term_types <- rep("core", PARL_SIZE)
  } else {
    # Terms 2+: returning MPs + new entrants
    n_returning <- length(returning_pers_ids)
    ne <- compute_new_entrants(PARL_SIZE, n_returning,
                               NEW_ENTRANT_PCT_FEMALE)

    new_people <- generate_people(ne$n_total,
                                  pct_female = if (ne$n_total > 0)
                                    ne$n_female / ne$n_total else 0.5)

    # Assign pers_ids to new people, unique against all existing
    new_people$pers_id <- assign_new_pers_ids(new_people, all_poli)
    all_poli <- rbind(all_poli, new_people)

    # Assemble term roster: returning + new
    ret_poli <- all_poli[all_poli$pers_id %in% returning_pers_ids, ]
    ret_poli <- ret_poli[!duplicated(ret_poli$pers_id), ]
    term_people <- rbind(ret_poli, new_people)
    term_types <- c(rep("core", nrow(ret_poli)),
                    rep("core", nrow(new_people)))
  }

  stopifnot(nrow(term_people) == PARL_SIZE)

  # === 2. Create RESE entries ===
  rese_start_idx <- nrow(rese_df) + 1L
  suffixes <- sapply(term_people$pers_id, function(mp_id) {
    cnt <- if (is.null(entry_count[[mp_id]])) 0L
           else entry_count[[mp_id]]
    entry_count[[mp_id]] <<- cnt + 1L
    sprintf("%02d", cnt + 1L)
  })

  new_entries <- data.frame(
    res_entry_id = paste0(term_people$pers_id, "__", suffixes),
    pers_id = term_people$pers_id,
    country_abb = "SJ",
    res_entry_type = "pol",
    res_entry_index = as.integer(suffixes),
    res_entry_start = term_start,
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
  rese_df <- rbind(rese_df, new_entries)
  rese_end_idx <- nrow(rese_df)
  term_idx <- rese_start_idx:rese_end_idx

  # Gender vector over ALL rese rows (for indexing by term_idx)
  gender_vec <- all_poli$gender[match(rese_df$pers_id, all_poli$pers_id)]

  # === 3. Apply dropouts (every term) ===
  n_f_seated <- sum(gender_vec[term_idx] == "f")
  n_m_seated <- sum(gender_vec[term_idx] == "m")
  n_dropout_f <- compute_dropouts(n_f_seated, DROPOUT_RATE_FEMALE)
  n_dropout_m <- compute_dropouts(n_m_seated, DROPOUT_RATE_MALE)

  result_f <- apply_dropouts_to_df(
    rese_df, term_idx, gender_vec, "f", n_dropout_f, format_pcc_date)
  rese_df <- result_f$df
  result_m <- apply_dropouts_to_df(
    rese_df, term_idx, gender_vec, "m", n_dropout_m, format_pcc_date)
  rese_df <- result_m$df

  total_dropouts <- n_dropout_f + n_dropout_m
  if (total_dropouts > 0)
    message("Term ", p, ": ", n_dropout_f, "f + ", n_dropout_m,
            "m dropouts (of ", n_f_seated, "f + ", n_m_seated, "m seated)")

  # Track types: dropouts remain their type, we just need the indices
  # for replacement selection
  all_dropout_idx <- c(result_f$dropout_indices, result_m$dropout_indices)

  # === 4. Apply replacements (every term) ===
  repl_info <- compute_replacements(total_dropouts, REPLACEMENT_RATE,
                                    REPLACEMENT_PCT_FEMALE)

  if (repl_info$n_total > 0L) {
    # Select which dropouts get replaced (random subset)
    replaced_idx <- sample(all_dropout_idx,
                           min(repl_info$n_total, length(all_dropout_idx)))

    # Generate replacement people
    repl_people <- generate_people(
      repl_info$n_total,
      pct_female = repl_info$n_female / repl_info$n_total
    )
    # Assign pers_ids unique against all existing
    repl_people$pers_id <- assign_new_pers_ids(repl_people, all_poli)
    all_poli <- rbind(all_poli, repl_people)

    # Shuffle replaced indices so gender assignment is random
    replaced_idx <- sample(replaced_idx)

    # Create RESE entries for replacements
    for (r in seq_len(repl_info$n_total)) {
      ri <- replaced_idx[r]
      dropout_end <- as.Date(rese_df$res_entry_end[ri],
                             format = "%d%b%Y")
      repl_start <- dropout_end + 1L
      repl_pid <- repl_people$pers_id[r]

      cnt <- if (is.null(entry_count[[repl_pid]])) 0L
             else entry_count[[repl_pid]]
      entry_count[[repl_pid]] <- cnt + 1L
      suffix <- sprintf("%02d", cnt + 1L)

      repl_row <- data.frame(
        res_entry_id = paste0(repl_pid, "__", suffix),
        pers_id = repl_pid,
        country_abb = "SJ",
        res_entry_type = "pol",
        res_entry_index = as.integer(suffix),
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
      rese_df <- rbind(rese_df, repl_row)
      # Track replacement type
      term_types <- c(term_types, "replacement")
    }

    message("Term ", p, ": ", repl_info$n_total, " replacements (",
            repl_info$n_female, "f + ", repl_info$n_male, "m)")
  }

  # === 5. Select returning MPs (skip for last term) ===
  if (p < n_terms) {
    has_survival <- any(c(SURVIVAL_RATE_CORE_F, SURVIVAL_RATE_CORE_M,
                          SURVIVAL_RATE_REPL_F, SURVIVAL_RATE_REPL_M) > 0)
    if (has_survival) {
      # Build roster of everyone in this term (base + replacements)
      term_all_idx <- which(rese_df$parliament_id == pid)
      term_pers_ids <- rese_df$pers_id[term_all_idx]
      term_end_date <- as.Date(term_end, format = "%d%b%Y")
      term_end_dates <- as.Date(rese_df$res_entry_end[term_all_idx],
                                format = "%d%b%Y")

      # Only survivors (seated at end of term) are eligible
      survivor_mask <- term_end_dates == term_end_date
      surv_pids <- term_pers_ids[survivor_mask]
      surv_genders <- all_poli$gender[match(surv_pids, all_poli$pers_id)]

      # Determine membership type for each survivor
      # Base entries (first parl_size in this term) are "core",
      # later entries are "replacement"
      surv_types <- character(length(surv_pids))
      for (si in seq_along(surv_pids)) {
        # Find position in term_all_idx
        pos <- which(term_pers_ids == surv_pids[si])[1]
        if (pos <= PARL_SIZE) {
          surv_types[si] <- "core"
        } else {
          surv_types[si] <- "replacement"
        }
      }

      survives <- select_survivors(surv_pids, surv_genders,
                                   surv_types, survival_rates)
      returning_pers_ids <- surv_pids[survives]

      ret_genders <- surv_genders[survives]
      message("Term ", p, " -> ", p + 1, ": ",
              length(returning_pers_ids), " returning (",
              sum(ret_genders == "f"), "f + ",
              sum(ret_genders == "m"), "m)")
    } else {
      returning_pers_ids <- NULL
    }
  }
}

# =============================================================================
# Write output files
# =============================================================================

# POLI: select standard columns
poli_out <- data.frame(
  pers_id = all_poli$pers_id,
  last_name = all_poli$last_name,
  first_name = all_poli$first_name,
  gender = all_poli$gender,
  birth_date = all_poli$birth_date,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

poli_file <- file.path(output_dir, "POLI_slowjamistan.csv")
write.table(poli_out, file = poli_file, sep = ";", row.names = FALSE,
            col.names = TRUE, quote = TRUE, na = "")
message("Wrote ", nrow(poli_out), " POLI rows to ", poli_file)

rese_file <- file.path(output_dir, "RESE_membership_slowjamistan.csv")
write.table(rese_df, file = rese_file, sep = ";", row.names = FALSE,
            col.names = TRUE, quote = TRUE, na = "")
message("Wrote ", nrow(rese_df), " RESE rows to ", rese_file)

# Config summary for R051 graph annotation
summary_lines <- c(
  paste0("case: ", CASE),
  paste0("parl_size: ", PARL_SIZE),
  paste0("initial_pct_female: ", INITIAL_PCT_FEMALE),
  paste0("dropout_rate_female: ", DROPOUT_RATE_FEMALE),
  paste0("dropout_rate_male: ", DROPOUT_RATE_MALE),
  paste0("replacement_rate: ", REPLACEMENT_RATE),
  paste0("replacement_pct_female: ", REPLACEMENT_PCT_FEMALE),
  paste0("survival_rate_core_female: ", SURVIVAL_RATE_CORE_F),
  paste0("survival_rate_core_male: ", SURVIVAL_RATE_CORE_M),
  paste0("survival_rate_repl_female: ", SURVIVAL_RATE_REPL_F),
  paste0("survival_rate_repl_male: ", SURVIVAL_RATE_REPL_M),
  paste0("new_entrant_pct_female: ", NEW_ENTRANT_PCT_FEMALE)
)
writeLines(summary_lines,
           file.path(output_dir, "config_summary.txt"))

writeLines(paste0("SyntheticExport_",
                  format(Sys.time(), "%Y-%m-%d_%H-%M-%S")),
           file.path(output_dir, "dataversion.txt"))

message("Done: ", CASE)
