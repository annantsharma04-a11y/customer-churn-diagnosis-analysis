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

## 4. Types after cleaning

| Column | Type |
|---|---|
| `TotalCharges` | `float64` (was `object`/string) |
| `MonthlyCharges` | `float64` (unchanged) |
| `tenure`, `SeniorCitizen` | `int64` (unchanged) |
| All other columns | `object` (categorical strings, unchanged) |

## 5. Row count

7,043 rows in → 7,043 rows out. No rows dropped.
