USE gad;

SELECT
    YEAR(ph.date)  AS year,
    MONTH(ph.date) AS month,
    AVG(ph.close) AS avg_close,
    AVG(i.inflation_rate) AS avg_inflation
FROM price_history ph
JOIN inflation i
      ON YEAR(ph.date) = i.year   
GROUP BY
    YEAR(ph.date),
    MONTH(ph.date)
ORDER BY
    year, month;



SELECT ticker,
       AVG(CASE WHEN YEAR(date)=2020 THEN close END) AS price_2020,
       AVG(CASE WHEN YEAR(date)=2021 THEN close END) AS price_2021,
       (AVG(CASE WHEN YEAR(date)=2021 THEN close END) -
        AVG(CASE WHEN YEAR(date)=2020 THEN close END)) AS recovery
FROM price_history
GROUP BY ticker
ORDER BY recovery DESC;


SELECT ph.ticker,
       AVG(ph.volume) AS avg_volume,
       AVG(i.inflation_rate) AS avg_inflation
FROM price_history ph
JOIN inflation i
      ON YEAR(ph.date) = i.year   
GROUP BY ph.ticker
HAVING avg_inflation > 5
   AND avg_volume > 1.3 * (
       SELECT AVG(volume) FROM price_history
   );



SELECT s.sector_id, 
       AVG(ph.close) AS avg_close
FROM price_history ph
JOIN stocks s ON ph.ticker = s.ticker
GROUP BY s.sector_id
ORDER BY avg_close DESC;


SELECT ticker, date, open, close, (close-open) AS drop_amount
FROM price_history
WHERE date >= '2020-01-01'
ORDER BY drop_amount ASC
LIMIT 10;


SELECT ticker,
       AVG(high - low) AS avg_daily_range
FROM price_history
GROUP BY ticker
ORDER BY avg_daily_range DESC;


SELECT YEAR(date),
       AVG(close-open) AS avg_daily_return,
       CASE 
           WHEN AVG(close-open) > 0 THEN 'Bull'
           ELSE 'Bear'
       END AS market_type
FROM price_history
GROUP BY YEAR(date)
ORDER BY YEAR(date);


SELECT 
    ph.ticker,
    i.year,
    AVG(ph.close) AS avg_price,
    i.inflation_rate
FROM price_history ph
JOIN inflation i ON YEAR(ph.date) = i.year
GROUP BY ph.ticker, i.year;


SELECT 
    s.sector_id,
    i.year,
    AVG(ph.close) AS avg_close,
    i.inflation_rate
FROM price_history ph
JOIN stocks s ON ph.ticker = s.ticker
JOIN inflation i ON YEAR(ph.date) = i.year
GROUP BY s.sector_id, i.year;


DROP PROCEDURE IF EXISTS add_price;

DELIMITER //
CREATE PROCEDURE add_price(
  in p_ticker VARCHAR(10),
  in p_date DATE,
  in p_open DECIMAL(10,2),
  in p_close DECIMAL(10,2),
  in p_volume BIGINT
)
BEGIN
  DECLARE sql_error TINYINT DEFAULT FALSE;
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET sql_error = TRUE;

  START TRANSACTION;

  INSERT INTO price_history(ticker, date, open, close, volume)
  VALUES(p_ticker, p_date, p_open, p_close, p_volume);

  IF sql_error = FALSE THEN
        COMMIT;
  ELSE 
        ROLLBACK;
  END IF;
END //
DELIMITER ;



