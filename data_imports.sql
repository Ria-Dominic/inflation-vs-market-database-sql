USE gad;
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE price_history;
TRUNCATE TABLE fundamentals;
TRUNCATE TABLE financial_ratios;
TRUNCATE TABLE insider_transactions;
TRUNCATE TABLE insiders;
TRUNCATE TABLE analyst_ratings;
TRUNCATE TABLE analysts;
TRUNCATE TABLE stocks;
TRUNCATE TABLE industries;
TRUNCATE TABLE sectors;
TRUNCATE TABLE inflation;

SET FOREIGN_KEY_CHECKS = 1;

                            
-- 2) RELOAD DIMENSION TABLES (sectors, industries, stocks)

INSERT INTO sectors (name)
VALUES 
  ('Technology'),
  ('Healthcare'),
  ('Financials');

INSERT INTO industries (sector_id, name)
VALUES
  (1, 'Consumer Electronics'),               -- AAPL
  (1, 'Software'),                           -- MSFT
  (1, 'Semiconductors'),                     -- NVDA, AMD
  (2, 'Pharmaceuticals'),                    -- PFE, JNJ
  (2, 'Health Care Providers & Services'),   -- UNH
  (3, 'Banks'),                              -- JPM, BAC
  (3, 'Investment Banking & Brokerage');     -- GS

INSERT INTO stocks (ticker, company_name, sector_id, industry_id, exchange, ipo_date)
VALUES
  -- Technology
  ('AAPL', 'Apple Inc.', 1, 1, 'NASDAQ', '1980-12-12'),   -- Consumer Electronics
  ('MSFT', 'Microsoft Corporation', 1, 2, 'NASDAQ', '1986-03-13'), -- Software
  ('NVDA', 'NVIDIA Corporation', 1, 3, 'NASDAQ', '1999-01-22'),    -- Semiconductors
  ('AMD',  'Advanced Micro Devices, Inc.', 1, 3, 'NASDAQ', '1972-09-27'),
  -- Healthcare
  ('PFE',  'Pfizer Inc.', 2, 4, 'NYSE', '1942-01-01'),    -- Pharmaceuticals
  ('JNJ',  'Johnson & Johnson', 2, 4, 'NYSE', '1944-09-24'),
  ('UNH',  'UnitedHealth Group Incorporated', 2, 5, 'NYSE', '1984-10-26'),
  -- Financials
  ('JPM',  'JPMorgan Chase & Co.', 3, 6, 'NYSE', '1969-03-18'),   -- Banks
  ('BAC',  'Bank of America Corporation', 3, 6, 'NYSE', '1970-01-01'),
  ('GS',   'The Goldman Sachs Group, Inc.', 3, 7, 'NYSE', '1999-05-04');

-- 3) INSERT PRICE HISTORY, FILTERING OUT BAD/BLANK DATES
--    (this avoids the STR_TO_DATE / BAD DATETIME errors)

-- helper condition you’ll repeat:
--   WHERE date <> '' AND date IS NOT NULL
--     AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31'

-- AAPL
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM aapl_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- MSFT
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM msft_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- NVDA
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM nvda_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- AMD
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM amd_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- PFE
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM pfe_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- JNJ
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM jnj_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- UNH
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM unh_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- JPM
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM jpm_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- BAC
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM bac_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- GS
INSERT INTO price_history (ticker, date, open, high, low, close, volume)
SELECT ticker,
       STR_TO_DATE(date, '%m/%d/%Y') AS date,
       open, high, low, close, volume
FROM gs_us_d
WHERE date <> '' AND date IS NOT NULL
  AND STR_TO_DATE(date, '%m/%d/%Y') BETWEEN '2020-01-01' AND '2023-12-31';

-- 4) CREATE AND LOAD INFLATION TABLE (FOR YOUR RESEARCH QUESTION)

CREATE TABLE IF NOT EXISTS inflation (
    year INT PRIMARY KEY,
    inflation_rate DECIMAL(5,2) NOT NULL
) ENGINE = InnoDB;

INSERT INTO inflation (year, inflation_rate) VALUES
    (2020, 1.25),
    (2021, 4.70),
    (2022, 8.00),
    (2023, 4.10);

-- sanity checks
SELECT ticker, COUNT(*) FROM price_history GROUP BY ticker;
SELECT MIN(date), MAX(date) FROM price_history;
