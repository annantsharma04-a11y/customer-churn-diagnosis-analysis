# Data Cleaning Notes

Source: `data/raw/Telco-Customer-Churn.csv` (7,043 rows, 21 columns)
Output: `data/cleaned/customers_clean.csv` and Postgres table `customers_clean`

## 1. `TotalCharges` typed as string, 11 blank values

`TotalCharges` loaded as a string column. Coercing to numeric (`pd.to_numeric(..., errors='coerce')`)
surfaced 11 rows that were blank (`""`) rather than a valid number — these weren't caught by
`isnull()` on the raw load since an empty string isn't `NaN`.

All 11 rows have `tenure == 0`. These are customers who signed up but haven't completed a
billing cycle yet, not a data-entry error. **Decision:** fill with `0`, since a zero-tenure
customer has by definition been charged nothing to date. Verified via assertion that every
blank row has `tenure == 0` before filling — if a nonzero-tenure row had shown up with a blank
`TotalCharges`, that would have indicated a real data problem requiring a different fix (e.g.
imputing from `MonthlyCharges × tenure`).

Rows affected: `4472-LVYGI`, `3115-CZMZD`, `5709-LVOEQ`, `4367-NUYAO`, `1371-DWPAZ`, `7644-OMVMY`,
`3213-VVOLG`, `2520-SGTTA`, `2923-ARZLG`, `4075-WKNIU`, `2775-SEFEE` — all `Churn = No`.

## 2. Redundant "no service" categories collapsed to "No"

Six service columns (`OnlineSecurity`, `OnlineBackup`, `DeviceProtection`, `TechSupport`,
`StreamingTV`, `StreamingMovies`) used `"No internet service"` as a third category, and
`MultipleLines` used `"No phone service"`. Both values are fully redundant with
`InternetService == 'No'` / `PhoneService == 'No'` respectively — every customer without
internet/phone service necessarily has "No" for every dependent add-on.

**Decision:** replace `"No internet service"` → `"No"` and `"No phone service"` → `"No"`.
Reduces each affected column from 3 categories to 2 and avoids the segmentation/chi-square
analysis in Phase 3 treating "doesn't have the underlying service" as a distinct answer to
"does this specific add-on affect churn."

## 3. No duplicate customers, no other nulls

`customerID` has zero duplicates. After the `TotalCharges` fix, `df.isnull().sum().sum() == 0`
across all 21 columns — no other missing-data handling was required.

## 4. Data types before vs. after cleaning (pandas)

| Column | Before | After | Changed? |
|---|---|---|---|
| customerID | object | object | No |
| gender | object | object | No |
| SeniorCitizen | int64 | int64 | No |
| Partner | object | object | No |
| Dependents | object | object | No |
| tenure | int64 | int64 | No |
| PhoneService | object | object | No |
| MultipleLines | object | object | No (values standardized, type unchanged) |
| InternetService | object | object | No |
| OnlineSecurity | object | object | No (values standardized, type unchanged) |
| OnlineBackup | object | object | No (values standardized, type unchanged) |
| DeviceProtection | object | object | No (values standardized, type unchanged) |
| TechSupport | object | object | No (values standardized, type unchanged) |
| StreamingTV | object | object | No (values standardized, type unchanged) |
| StreamingMovies | object | object | No (values standardized, type unchanged) |
| Contract | object | object | No |
| PaperlessBilling | object | object | No |
| PaymentMethod | object | object | No |
| MonthlyCharges | float64 | float64 | No |
| **TotalCharges** | **object (string)** | **float64** | **Yes** — coerced numeric + 11 blanks filled with 0 |
| Churn | object | object | No |

Generated programmatically in `notebooks/01_cleaning.ipynb` (`dtypes_before` vs. `dtypes_after`
comparison) — see that notebook for the live, re-runnable version of this table.

## 5. Data validation checks

Beyond the null/duplicate/type checks above, `01_cleaning.ipynb` runs an explicit validation
pass before export that fails loudly (raises `AssertionError`) if any of the following don't hold:

- Row count is exactly 7,043 (cleaning must not silently drop customers)
- `customerID` has no duplicates and no nulls (primary-key integrity)
- Zero nulls across all 21 columns
- `tenure` is within [0, 72] months
- `MonthlyCharges` is strictly positive
- `TotalCharges` is non-negative
- `TotalCharges >= MonthlyCharges` for any customer with `tenure > 0` (a tenured customer can't
  have paid less in total than one month's charge)
- Every binary Yes/No column (`Partner`, `Dependents`, `PhoneService`, `MultipleLines`,
  `OnlineSecurity`, `OnlineBackup`, `DeviceProtection`, `TechSupport`, `StreamingTV`,
  `StreamingMovies`, `PaperlessBilling`, `Churn`) contains only `{Yes, No}`
- `gender`, `SeniorCitizen`, `InternetService`, `Contract`, `PaymentMethod` contain only their
  expected category sets

## 6. Row count

7,043 rows in → 7,043 rows out. No rows dropped.

## 7. SQL schema and PostgreSQL table

The cleaned table is created from an explicit schema (`sql/schema.sql`) rather than
pandas-inferred types — includes a primary key on `customer_id`, `CHECK` constraints matching
every validation rule above, and indexes on `contract`, `churn`, and `internet_service` (the
columns most queried in Phase 2). Live table details (columns, constraints, indexes, row count,
size) are recorded in `reports/postgres_table_details.md`, generated directly from Postgres
system catalogs so it always reflects the actual deployed table.
