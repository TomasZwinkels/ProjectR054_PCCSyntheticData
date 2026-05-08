# PCC Synthetic Data (ProjectR054)

Synthetic datasets for testing PCC scripts (primarily R051). The data uses a fictional country, **Slowjamistan** (country code `SJ`), so it cannot be confused with real parliamentary data.

## How to use

1. Set `CASE` in `config.R` to the desired scenario
2. Run `generate_parl_slowjamistan.R` (parliament structure)
3. Run `generate_slowjamistan.R` (simulates POLI + RESE)
4. Point R051's `synthetic_dir` to the output subfolder

## Files

| File | Description |
|------|-------------|
| `config.R` | Central configuration: case definitions with percentage-based parameters |
| `R054_functions.R` | Shared functions: person generation, pers_id construction, simulation logic |
| `R054_unittests.R` | Unit tests for all functions |
| `generate_parl_slowjamistan.R` | Generates parliament structure (PARL) |
| `generate_slowjamistan.R` | Runs term-by-term simulation, writes both POLI and RESE |

## Config Parameters

All rates are proportions in [0, 1].

| Parameter | Description |
|-----------|-------------|
| `parl_size` | Number of seats in parliament |
| `initial_pct_female` | Gender ratio for term-1 parliament |
| `dropout_rate_female` | Proportion of seated women who leave mid-term |
| `dropout_rate_male` | Proportion of seated men who leave mid-term |
| `replacement_rate` | Fraction of all dropouts that get replaced |
| `replacement_pct_female` | Gender ratio of replacement MPs |
| `survival_rate_core_female` | Bernoulli probability: core women return next term |
| `survival_rate_core_male` | Bernoulli probability: core men return next term |
| `survival_rate_repl_female` | Bernoulli probability: replacement women return next term |
| `survival_rate_repl_male` | Bernoulli probability: replacement men return next term |
| `new_entrant_pct_female` | Gender ratio of fresh election entrants |

"Core" = elected at start of term (includes returning MPs). "Replacement" = entered mid-term via by-election.

## Cases

| `CASE` | Output subfolder | Description |
|--------|------------------|-------------|
| `all_replaced` | `case_all_replaced` | Baseline: no dropouts, no returning, 50/50 |
| `female_dropout_no_replacement` | `case_female_dropout_no_replacement` | 50% women drop out, no replacements |
| `equal_dropout_no_replacement` | `case_equal_dropout_no_replacement` | 50% of each gender drop out |
| `female_dropout_partial_replacement` | `case_female_dropout_partial_replacement` | 80% women drop out, half replaced |
| `equal_dropout_partial_replacement` | `case_equal_dropout_partial_replacement` | 60% each drop out, half replaced |
| `equal_dropout_full_replacement` | `case_equal_dropout_full_replacement` | 60% each drop out, all replaced 50/50 |
| `equal_dropout_full_repl_female_bias` | `case_equal_dropout_full_replacement_female_bias` | 60% each drop out, all replaced, 75% female |
| `returning_equal_dropout_full_replacement` | `case_returning_equal_dropout_full_replacement` | 20% dropout, full replacement, 62.5% survival |
| `returning_equal_dropout_full_repl_female_bias` | `case_returning_equal_dropout_full_repl_female_bias` | 60% dropout, 75% female replacement, 62.5% survival |

## Simulation Logic

Each term is processed sequentially:

1. **Seat parliament**: returning MPs (core) + new entrants (core)
2. **Create RESE entries** for all seated MPs
3. **Apply dropouts** (every term): `round(n_seated_gender * dropout_rate)` leave at random days
4. **Apply replacements** (every term): `round(n_dropouts * replacement_rate)` enter the day after a dropout
5. **Select returning** (skip last term): Bernoulli trial per MP based on type + gender

## Data Generation Principles

### POLI
- People generated on-the-fly during simulation (term-1 base + new entrants + replacements)
- Names from pools of 30 first/last names, birth years ~N(1975, 10)
- Person IDs follow PCC codebook disambiguation: year -> year+month -> year+month+day

### PARL
- 3 consecutive 4-year terms: 2010-2014, 2014-2018, 2018-2022
- Parliament size from config (`parl_size`, default 100)

### RESE
- One membership entry per person per term served
- Entry suffixes: `__01`, `__02`, etc. for multi-term MPs
- Dropout dates uniformly random within term
- Replacement starts day after predecessor's departure

### Output Format
- Semicolon-delimited CSV with quoted fields
- `config_summary.txt` in each output folder lists all rates used
- `dataversion.txt` timestamps for R051 cache invalidation
