-- Q1. Second-highest loan amount
SELECT MAX(principal) FROM loan_application
WHERE  principal < (SELECT MAX(principal) FROM loan_application);
-- Expected: 4000000

-- Q2. Third-highest loan amount (works for any N)
SELECT application_id, principal FROM (
                                          SELECT application_id, principal,
                                                 DENSE_RANK() OVER (ORDER BY principal DESC) AS rnk
                                          FROM   loan_application)
WHERE  rnk = 3;
-- Expected: 111  3500000

-- Q3. Biggest loan in EACH product (top-1 per group)
SELECT product_code, application_id, principal FROM (
                                                        SELECT p.product_code, a.application_id, a.principal,
                                                               ROW_NUMBER() OVER (PARTITION BY a.product_id ORDER BY a.principal DESC) AS rn
                                                        FROM   loan_application a JOIN loan_product p ON p.product_id = a.product_id)
WHERE  rn = 1
ORDER  BY principal DESC;
-- Expected: HOME_STD 108 6000000 | HOME_PLUS 105 4000000 | CAR_NEW 115 1200000 | PERS_STD 104 500000

-- Q4. ROW_NUMBER vs RANK vs DENSE_RANK: customers by number of applications
SELECT c.full_name, COUNT(*) AS apps,
       ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC, c.customer_id) AS row_num,
       RANK()       OVER (ORDER BY COUNT(*) DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS dense_rnk
FROM   loan_application a JOIN customer c ON c.customer_id = a.customer_id
GROUP  BY c.customer_id, c.full_name
ORDER  BY row_num;
-- Expected: the 5 customers with 2 apps → row_num 1–5, rnk 1, dense_rnk 1
--           the 5 customers with 1 app  → row_num 6–10, rnk 6, dense_rnk 2

-- Q5. Running total of approved amounts by decision date
SELECT application_id, decided_on, principal,
       SUM(principal) OVER (ORDER BY decided_on) AS running_total
FROM   loan_application
WHERE  status = 'APPROVED'
ORDER  BY decided_on;
-- Expected running_total: 101 → 2500000, 103 → 3300000, 105 → 7300000,
--                         104 → 7800000, 109 → 8250000, 107 → 8450000

-- Q6. Approval rate (%)
SELECT ROUND(100 * SUM(CASE WHEN status = 'APPROVED' THEN 1 ELSE 0 END) / COUNT(*), 2) AS approval_pct
FROM   loan_application;
-- Expected: 40

-- Q7. Approval rate per product
SELECT p.product_code,
       ROUND(100 * SUM(CASE WHEN a.status = 'APPROVED' THEN 1 ELSE 0 END) / COUNT(*), 2) AS approval_pct
FROM   loan_application a JOIN loan_product p ON p.product_id = a.product_id
GROUP  BY p.product_code
ORDER  BY p.product_code;
-- Expected: CAR_NEW 40 | HOME_PLUS 50 | HOME_STD 33.33 | PERS_STD 40

-- Q8. Customers in the same city as Rutu (not Rutu herself)
SELECT full_name FROM customer
WHERE  city = (SELECT city FROM customer WHERE customer_id = 1)
  AND    customer_id <> 1;
-- Expected: Neha Kulkarni, Rohan Deshmukh

-- Q9. Products per customer in one cell (LISTAGG), customers with 2+ loans only
SELECT c.full_name,
       LISTAGG(p.product_code, ', ') WITHIN GROUP (ORDER BY p.product_code) AS products
FROM   loan_application a
           JOIN   customer c     ON c.customer_id = a.customer_id
           JOIN   loan_product p ON p.product_id  = a.product_id
GROUP  BY c.customer_id, c.full_name
HAVING COUNT(*) > 1
ORDER  BY c.customer_id;
-- Expected: Rutu Patki  CAR_NEW, HOME_STD | Amit Shah   CAR_NEW, PERS_STD
--           Priya Nair  HOME_PLUS, PERS_STD | Arjun Mehta CAR_NEW, HOME_STD
--           Kavya Iyer  CAR_NEW, HOME_STD

-- Q10. Bucket loans by size (CASE)
SELECT CASE WHEN principal < 500000   THEN 'SMALL'
            WHEN principal <= 2500000 THEN 'MEDIUM'
            ELSE 'LARGE' END AS loan_size,
       COUNT(*) AS loans
FROM   loan_application
GROUP  BY CASE WHEN principal < 500000   THEN 'SMALL'
               WHEN principal <= 2500000 THEN 'MEDIUM'
               ELSE 'LARGE' END
ORDER  BY loans DESC;
-- Expected: MEDIUM 6 | SMALL 5 | LARGE 4

-- Q11. Mask the PAN for display (data privacy)
SELECT full_name, SUBSTR(pan, 1, 5) || '****' || SUBSTR(pan, 10, 1) AS masked_pan
FROM   customer ORDER BY customer_id FETCH FIRST 3 ROWS ONLY;
-- Expected: Rutu Patki ABCDE****F | Amit Shah PQRSX****Z | Priya Nair LMNOP****Q

-- Q12. Customers whose applications were ALL rejected
SELECT c.full_name
FROM   loan_application a JOIN customer c ON c.customer_id = a.customer_id
GROUP  BY c.customer_id, c.full_name
HAVING SUM(CASE WHEN a.status <> 'REJECTED' THEN 1 ELSE 0 END) = 0
ORDER  BY c.customer_id;
-- Expected: Amit Shah, Rohan Deshmukh

-- Q13. Customers referred by someone who has an APPROVED loan
SELECT c.full_name AS customer, r.full_name AS referrer
FROM   customer c JOIN customer r ON r.customer_id = c.referred_by
WHERE  EXISTS (SELECT 1 FROM loan_application a
               WHERE a.customer_id = r.customer_id AND a.status = 'APPROVED')
ORDER  BY c.customer_id;
-- Expected: Neha Kulkarni - Rutu Patki | Rohan Deshmukh - Rutu Patki | Kavya Iyer - Priya Nair

-- Q14. Busiest month for applications
SELECT TO_CHAR(applied_on, 'YYYY-MM') AS month, COUNT(*) AS apps
FROM   loan_application
GROUP  BY TO_CHAR(applied_on, 'YYYY-MM')
ORDER  BY apps DESC
    FETCH  FIRST 1 ROW ONLY;
-- Expected: 2026-11  9

-- Q15. UNION vs UNION ALL: cities with approved loans + cities with pending loans
SELECT c.city FROM loan_application a JOIN customer c ON c.customer_id = a.customer_id WHERE a.status = 'APPROVED'
UNION
SELECT c.city FROM loan_application a JOIN customer c ON c.customer_id = a.customer_id WHERE a.status = 'PENDING';
-- Expected: 7 rows (UNION removes duplicates)
-- Change UNION to UNION ALL → 12 rows (keeps every row, and it's faster)