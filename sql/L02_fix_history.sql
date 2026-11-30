USE SCHEMA de_learning.raw;

CREATE OR REPLACE TABLE customers_v2 (
    customer_id INT,
    name VARCHAR(),
    segment VARCHAR(),
    valid_from DATE,
    valid_to DATE
);

INSERT INTO customers_v2 VALUES 
  (1, 'Asha',  'retail',     '2026-01-01', '9999-12-31'),
  (2, 'Bruno', 'smb',        '2026-01-01', '9999-12-31'),
  (3, 'Chen',  'smb',        '2026-01-01', '2026-08-01'),  
  (3, 'Chen',  'enterprise', '2026-08-01', '9999-12-31');
  

SELECT c.segment, SUM(p.amount_usd) AS revenue_usd
FROM payments p
JOIN customers_v2 c
    ON p.customer_id = c.customer_id
    AND p.paid_on >= c.valid_from
    AND p.paid_on < c.valid_to
WHERE p.status = 'settled'
GROUP BY c.segment
ORDER BY c.segment;

