USE gad;

DROP TABLE IF EXISTS insider_transactions;
DROP TABLE IF EXISTS insiders;
DROP TABLE IF EXISTS analyst_ratings;
DROP TABLE IF EXISTS analysts;
DROP TABLE IF EXISTS price_history;
DROP TABLE IF EXISTS financial_ratios;
DROP TABLE IF EXISTS fundamentals;
DROP TABLE IF EXISTS stocks;
DROP TABLE IF EXISTS industries;
DROP TABLE IF EXISTS sectors;

CREATE TABLE sectors (
    sector_id   INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE industries (
    industry_id INT AUTO_INCREMENT PRIMARY KEY,
    sector_id   INT NOT NULL,
    name        VARCHAR(100) NOT NULL,
    CONSTRAINT fk_industry_sector
        FOREIGN KEY (sector_id) REFERENCES sectors(sector_id),
    CONSTRAINT uq_industry_name UNIQUE (name)
) ENGINE = InnoDB;

CREATE TABLE stocks (
    ticker          VARCHAR(20) PRIMARY KEY,
    company_name    VARCHAR(255) NOT NULL,
    sector_id       INT NOT NULL,
    industry_id     INT NOT NULL,
    exchange        VARCHAR(50),
    ipo_date        DATE,
    CONSTRAINT fk_stock_sector
        FOREIGN KEY (sector_id)  REFERENCES sectors(sector_id),
    CONSTRAINT fk_stock_industry
        FOREIGN KEY (industry_id) REFERENCES industries(industry_id)
) ENGINE = InnoDB;

CREATE TABLE fundamentals (
    fundamentals_id INT AUTO_INCREMENT PRIMARY KEY,
    ticker          VARCHAR(20) NOT NULL,
    fiscal_year     INT NOT NULL,
    fiscal_quarter  TINYINT NULL,        -- NULL if only yearly
    market_cap      DECIMAL(18,2),       -- in same currency
    eps             DECIMAL(10,4),       -- earnings per share
    revenue         DECIMAL(18,2),
    net_income      DECIMAL(18,2),
    shares_outstanding DECIMAL(18,2),
    dividend_yield  DECIMAL(6,4),        -- e.g. 0.0325 = 3.25%
    roe             DECIMAL(6,4),        -- return on equity (fraction)
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_fundamentals_stock
        FOREIGN KEY (ticker) REFERENCES stocks(ticker),
    CONSTRAINT uq_fundamentals_period
        UNIQUE (ticker, fiscal_year, fiscal_quarter)
) ENGINE = InnoDB;

CREATE TABLE financial_ratios (
    ratio_id        INT AUTO_INCREMENT PRIMARY KEY,
    ticker          VARCHAR(20) NOT NULL,
    fiscal_year     INT NOT NULL,
    fiscal_quarter  TINYINT NULL,
    debt_to_equity  DECIMAL(8,4),
    revenue_growth  DECIMAL(8,4),   -- year-over-year or QoQ
    eps_growth      DECIMAL(8,4),
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ratios_stock
        FOREIGN KEY (ticker) REFERENCES stocks(ticker),
    CONSTRAINT uq_ratios_period
        UNIQUE (ticker, fiscal_year, fiscal_quarter)
) ENGINE = InnoDB;

CREATE TABLE price_history (
    ticker      VARCHAR(20) NOT NULL,
    date        DATE NOT NULL,
    open        DOUBLE NOT NULL,
    high        DOUBLE,
    low         DOUBLE,
    close       DOUBLE NOT NULL,
    volume      BIGINT NOT NULL,
    PRIMARY KEY (ticker, date)
) ENGINE = InnoDB;


CREATE TABLE analysts (
    analyst_id  INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(255) NOT NULL,
    firm        VARCHAR(255)
) ENGINE = InnoDB;

CREATE TABLE analyst_ratings (
    rating_id       INT AUTO_INCREMENT PRIMARY KEY,
    ticker          VARCHAR(20) NOT NULL,
    analyst_id      INT NOT NULL,
    rating_date     DATE NOT NULL,
    rating          ENUM('Strong Buy','Buy','Hold','Sell','Strong Sell'),
    target_price    DECIMAL(10,4) NOT NULL,
    notes           TEXT,
    CONSTRAINT fk_ratings_stock
        FOREIGN KEY (ticker) REFERENCES stocks(ticker),
    CONSTRAINT fk_ratings_analyst
        FOREIGN KEY (analyst_id) REFERENCES analysts(analyst_id)
) ENGINE = InnoDB;

CREATE TABLE insiders (
    insider_id      INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(255) NOT NULL,
    role            VARCHAR(255),
    company_ticker  VARCHAR(20) NOT NULL,
    CONSTRAINT fk_insider_stock
        FOREIGN KEY (company_ticker) REFERENCES stocks(ticker)
) ENGINE = InnoDB;

CREATE TABLE insider_transactions (
    transaction_id      INT AUTO_INCREMENT PRIMARY KEY,
    insider_id          INT NOT NULL,
    ticker              VARCHAR(20) NOT NULL,
    trade_date          DATE NOT NULL,
    transaction_type    ENUM('Buy','Sell') NOT NULL,
    shares              BIGINT NOT NULL,
    price_per_share     DECIMAL(10,4) NOT NULL,
    CONSTRAINT fk_tx_insider
        FOREIGN KEY (insider_id) REFERENCES insiders(insider_id),
    CONSTRAINT fk_tx_stock
        FOREIGN KEY (ticker) REFERENCES stocks(ticker)
) ENGINE = InnoDB;

CREATE TABLE inflation (
    year INT PRIMARY KEY,
    inflation_rate DECIMAL(5,2)
);




