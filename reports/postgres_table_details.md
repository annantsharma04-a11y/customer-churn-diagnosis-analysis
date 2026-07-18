# PostgreSQL Table Details

- **Database:** `churn_analysis`
- **Table:** `customers_clean`
- **Row count:** 7043
- **Total size (table + indexes):** 1592 kB

## Columns

| Column | Type | Nullable |
|---|---|---|
| customer_id | text | NO |
| gender | text | NO |
| senior_citizen | smallint | NO |
| partner | text | NO |
| dependents | text | NO |
| tenure | smallint | NO |
| phone_service | text | NO |
| multiple_lines | text | NO |
| internet_service | text | NO |
| online_security | text | NO |
| online_backup | text | NO |
| device_protection | text | NO |
| tech_support | text | NO |
| streaming_tv | text | NO |
| streaming_movies | text | NO |
| contract | text | NO |
| paperless_billing | text | NO |
| payment_method | text | NO |
| monthly_charges | numeric | NO |
| total_charges | numeric | NO |
| churn | text | NO |

## Indexes

- `customers_clean_pkey`: `CREATE UNIQUE INDEX customers_clean_pkey ON public.customers_clean USING btree (customer_id)`
- `idx_customers_clean_contract`: `CREATE INDEX idx_customers_clean_contract ON public.customers_clean USING btree (contract)`
- `idx_customers_clean_churn`: `CREATE INDEX idx_customers_clean_churn ON public.customers_clean USING btree (churn)`
- `idx_customers_clean_internet`: `CREATE INDEX idx_customers_clean_internet ON public.customers_clean USING btree (internet_service)`
