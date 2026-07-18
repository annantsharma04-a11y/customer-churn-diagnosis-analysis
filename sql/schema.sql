-- Schema for the cleaned Telco Customer Churn table.
-- Applied after Phase 1 cleaning (see notebooks/01_cleaning.ipynb and
-- reports/data_cleaning_notes.md for the cleaning decisions behind these types/constraints).

DROP TABLE IF EXISTS customers_clean;

CREATE TABLE customers_clean (
    customer_id        TEXT PRIMARY KEY,
    gender              TEXT    NOT NULL CHECK (gender IN ('Male', 'Female')),
    senior_citizen       SMALLINT NOT NULL CHECK (senior_citizen IN (0, 1)),
    partner              TEXT    NOT NULL CHECK (partner IN ('Yes', 'No')),
    dependents           TEXT    NOT NULL CHECK (dependents IN ('Yes', 'No')),
    tenure               SMALLINT NOT NULL CHECK (tenure >= 0),
    phone_service        TEXT    NOT NULL CHECK (phone_service IN ('Yes', 'No')),
    multiple_lines       TEXT    NOT NULL CHECK (multiple_lines IN ('Yes', 'No')),
    internet_service     TEXT    NOT NULL CHECK (internet_service IN ('DSL', 'Fiber optic', 'No')),
    online_security      TEXT    NOT NULL CHECK (online_security IN ('Yes', 'No')),
    online_backup        TEXT    NOT NULL CHECK (online_backup IN ('Yes', 'No')),
    device_protection    TEXT    NOT NULL CHECK (device_protection IN ('Yes', 'No')),
    tech_support         TEXT    NOT NULL CHECK (tech_support IN ('Yes', 'No')),
    streaming_tv         TEXT    NOT NULL CHECK (streaming_tv IN ('Yes', 'No')),
    streaming_movies     TEXT    NOT NULL CHECK (streaming_movies IN ('Yes', 'No')),
    contract             TEXT    NOT NULL CHECK (contract IN ('Month-to-month', 'One year', 'Two year')),
    paperless_billing    TEXT    NOT NULL CHECK (paperless_billing IN ('Yes', 'No')),
    payment_method       TEXT    NOT NULL CHECK (payment_method IN (
                             'Electronic check', 'Mailed check',
                             'Bank transfer (automatic)', 'Credit card (automatic)'
                         )),
    monthly_charges      NUMERIC(8, 2) NOT NULL CHECK (monthly_charges >= 0),
    total_charges        NUMERIC(10, 2) NOT NULL CHECK (total_charges >= 0),
    churn                TEXT    NOT NULL CHECK (churn IN ('Yes', 'No'))
);

CREATE INDEX idx_customers_clean_contract ON customers_clean (contract);
CREATE INDEX idx_customers_clean_churn    ON customers_clean (churn);
CREATE INDEX idx_customers_clean_internet ON customers_clean (internet_service);
