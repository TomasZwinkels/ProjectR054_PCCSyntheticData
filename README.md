# PCC Synthetic Data

Synthetic datasets for testing PCC scripts (primarily R051). The data uses a fictional country, **Slowjamistan** (country code `SJ`), so it cannot be confused with real parliamentary data.

## Configuration

All scripts source the central `config.R` file. To switch between cases, change the `CASE` variable in `config.R` -- this controls the output subfolder, gender distribution, and parliament assignment logic for all scripts at once.

Scripts must be run in order: first POLI, then PARL, then RESE (RESE depends on both POLI and PARL output). Each script also writes a `dataversion.txt` timestamp to the output folder, used by R051's caching system to detect when synthetic data has changed.

## Files

| File | Description |
|------|-------------|
| `config.R` | Central configuration: sets `CASE` and derives all settings |
| `generate_poli_slowjamistan.R` | Generates `POLI_slowjamistan.csv` (politicians) |
| `generate_parl_slowjamistan.R` | Generates `PARL_slowjamistan.csv` (parliaments) |
| `generate_rese_membership_slowjamistan.R` | Generates `RESE_membership_slowjamistan.csv` (membership episodes) |

## Cases

Each case writes to its own subfolder under `output/`.

| `CASE` value | Output subfolder | Description |
|--------------|------------------|-------------|
| `"all_replaced"` | `case_all_replaced` | Baseline: 100 new MPs per parliament, 50/50 gender, sequential assignment |
| `"all_replaced_simplegrowth"` | `case_all_replaced_simplegrowth` | 40% women in parliament 1, 50% in parliament 2, 60% in parliament 3 |
| `"female_dropout_no_replacement"` | `case_female_dropout_no_replacement` | 25 women per term drop out at a random day mid-term, no replacements |
| `"equal_dropout_no_replacement"` | `case_equal_dropout_no_replacement` | 25 women and 25 men per term drop out at a random day mid-term, no replacements |
| `"female_dropout_partial_replacement"` | `case_female_dropout_partial_replacement` | 40 women drop out, 20 randomly replaced (10f + 10m), 20 unfilled |
| `"equal_dropout_partial_replacement"` | `case_equal_dropout_partial_replacement` | 30f + 30m drop out, 15f + 15m replaced (same-gender), 30 unfilled |
| `"equal_dropout_full_replacement"` | `case_equal_dropout_full_replacement` | 30f + 30m drop out, all replaced same-gender, no unfilled vacancies |

### Settings derived per case

| `CASE` | `GENERATE_PARL_ASSIGNMENTS` | `USE_PARL_ASSIGNMENTS_FROM_POLI` | `pct_female_by_group` | `N_FEMALE_DROPOUTS` | `N_MALE_DROPOUTS` | `N_REPLACEMENTS_FEMALE` | `N_REPLACEMENTS_MALE` |
|--------|:--:|:--:|---|:--:|:--:|:--:|:--:|
| `"all_replaced"` | `FALSE` | `FALSE` | n/a | n/a | n/a | n/a | n/a |
| `"all_replaced_simplegrowth"` | `TRUE` | `TRUE` | `c(0.4, 0.5, 0.6)` | n/a | n/a | n/a | n/a |
| `"female_dropout_no_replacement"` | `FALSE` | `FALSE` | n/a | `25` | n/a | n/a | n/a |
| `"equal_dropout_no_replacement"` | `FALSE` | `FALSE` | n/a | `25` | `25` | n/a | n/a |
| `"female_dropout_partial_replacement"` | `FALSE` | `FALSE` | n/a | `40` | n/a | `10` | `10` |
| `"equal_dropout_partial_replacement"` | `FALSE` | `FALSE` | n/a | `30` | `30` | `15` | `15` |
| `"equal_dropout_full_replacement"` | `FALSE` | `FALSE` | n/a | `30` | `30` | `30` | `30` |

- `GENERATE_PARL_ASSIGNMENTS`: when `TRUE`, POLI gets a `parl_group` column (1/2/3) with gender counts per group matching `pct_female_by_group`.
- `USE_PARL_ASSIGNMENTS_FROM_POLI`: when `TRUE`, RESE reads `parl_group` from POLI to assign people to parliaments. When `FALSE`, assigns sequentially (rows 1--100 to parliament 1, etc.).
- `pct_female_by_group`: proportion of women in groups 1, 2, 3. Only used when `GENERATE_PARL_ASSIGNMENTS = TRUE`.
- `N_FEMALE_DROPOUTS`: number of women per parliament term whose membership is truncated at a uniformly random day mid-term.
- `N_MALE_DROPOUTS`: number of men per parliament term whose membership is truncated at a uniformly random day mid-term.
- `N_REPLACEMENTS_FEMALE`: number of female replacement MPs entering mid-term per parliament. POLI generates these extra rows; RESE assigns them to randomly selected dropouts, starting the day after the dropout left.
- `N_REPLACEMENTS_MALE`: number of male replacement MPs entering mid-term per parliament.

## POLI_slowjamistan

300 synthetic politician records. Seed: `52001`.

### Columns

| Column | Description |
|--------|-------------|
| `pers_id` | Unique identifier: `SJ_Last_First_BirthYear` |
| `last_name` | Sampled from a pool of 30 last names |
| `first_name` | Sampled from a pool of 30 first names |
| `gender` | `m` or `f` |
| `birth_date` | Format `DDmonYYYY` (e.g. `25jun1994`) |
| `parl_group` | Parliament group assignment (1, 2, or 3). Only present when `GENERATE_PARL_ASSIGNMENTS = TRUE`. |

### Data generation principles

**Gender**

- Two categories: `m` and `f`.
- When `GENERATE_PARL_ASSIGNMENTS = FALSE`: exactly 50/50 split (150 of each), randomly shuffled.
- When `GENERATE_PARL_ASSIGNMENTS = TRUE`: gender counts per group are determined by `pct_female_by_group`. With defaults (0.4, 0.5, 0.6), group 1 has 40 women + 60 men, group 2 has 50 + 50, group 3 has 60 + 40. Overall total is still 150/150. Assignment within each group is randomly shuffled.

**Birth date**

- *Year*: drawn from a normal distribution with mean **1975** and standard deviation **10**. No clamping -- extreme draws are kept as-is.
- *Month*: uniform random, 1--12.
- *Day*: uniform random, 1--28 (capped at 28 to avoid generating invalid dates).

**Names**

- First and last names are sampled independently and uniformly (with replacement) from pools of 30 names each.
- Names are transliterated to ASCII and cleaned of special characters.

**Person ID**

- Constructed as `SJ_<last>_<first>_<birth_year>`.
- If that is not unique, the birth month is appended directly to the year: `SJ_Nazari_Kamal_1961dec`.
- If the month still does not disambiguate, the day is appended as well: `SJ_Nazari_Kamal_1961dec06`.
- This follows the PCC codebook (V4.0.0) disambiguation rules for `pers_id`.
- A `stopifnot()` assertion verifies uniqueness.

### Output format

- Semicolon-delimited CSV with quoted fields.

## PARL_slowjamistan

3 synthetic legislative periods for the Slowjamistan "Supreme Assembly" (`SA`). Seed: `52002`.

### Columns

| Column | Description |
|--------|-------------|
| `parliament_id` | Unique identifier: `SJ_NT-SA_<year>` |
| `leg_period_start` | Start date of the legislative period |
| `leg_period_end` | End date of the legislative period |
| `level` | `NT` (national) for all records |
| `country_abb` | `SJ` |
| `region_abb` | Empty (national level) |
| `leg_period` | Sequential number (1, 2, 3) |
| `assembly_name` | `Supreme Assembly` |
| `assembly_abb` | `SA` |
| `previous_parliament` | `parliament_id` of the preceding term (empty for the first) |
| `next_parliament` | `parliament_id` of the following term (empty for the last) |
| `parliament_size` | Number of seats |

### Data generation principles

- Three consecutive 4-year legislative periods: 2010--2014, 2014--2018, 2018--2022.
- Parliament size is 100 for all three terms.
- `previous_parliament` and `next_parliament` form a linked chain across the three terms.
- All values are hardcoded (no randomness) since PARL is structural data.

### Output format

- Semicolon-delimited CSV with quoted fields.

## RESE_membership_slowjamistan

300 parliamentary membership episodes (one per POLI person). Seed: `52003`. Depends on POLI and PARL outputs.

### Columns

| Column | Description |
|--------|-------------|
| `res_entry_id` | `<pers_id>__01` |
| `pers_id` | From POLI |
| `country_abb` | `SJ` |
| `res_entry_type` | `pol` (political) |
| `res_entry_index` | `1` |
| `res_entry_start` | Start of the assigned parliament's legislative period |
| `res_entry_end` | End of the assigned parliament's legislative period |
| `political_function` | `NT_LE_T3_NA_01` (national, legislative, rank-and-file member) |
| `pf_geolevel` | `NT` |
| `pf_instdomain` | `LE` |
| `pf_orglevel` | `T3` |
| `pf_policy_area` | Empty |
| `pf_position` | `01` (member) |
| `parliament_id` | The parliament the person is assigned to |

### Data generation principles

- When `USE_PARL_ASSIGNMENTS_FROM_POLI = FALSE`: POLI rows 1--100 are assigned to parliament 1, 101--200 to parliament 2, 201--300 to parliament 3.
- When `USE_PARL_ASSIGNMENTS_FROM_POLI = TRUE`: the `parl_group` column from POLI determines parliament assignment.
- Each person serves exactly one term (no re-election across parliaments).
- Membership start/end dates match the legislative period dates from PARL.
- All members are rank-and-file (`pf_position = 01`, `pf_orglevel = T3`).

### Output format

- Semicolon-delimited CSV with quoted fields.
