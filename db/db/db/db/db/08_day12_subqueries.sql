-- ================= SINGLE-ROW SUBQUERY =================

-- S1. Applications larger than the overall average (avg = 1606666.67)
SELECT application_id, principal
FROM   loan_application
WHERE  principal > (SELECT AVG(principal) FROM loan_application)
ORDER  BY principal DESC;

-- ================= IN / NOT IN =================

-- S2. Customers who have at least one APPROVED loan
SELECT full_name
FROM   customer
WHERE  customer_id IN (SELECT customer_id FROM loan_application WHERE status = 'APPROVED')
ORDER  BY customer_id;

-- S3. Customers who have never applied (NOT IN is safe here: customer_id is never NULL)
SELECT full_name
FROM   customer
WHERE  customer_id NOT IN (SELECT customer_id FROM loan_application);

-- ================= THE MILESTONE =================

-- S4. Customers with MULTIPLE applications (subquery + GROUP BY + HAVING)
SELECT customer_id, full_name, city
FROM   customer
WHERE  customer_id IN (SELECT customer_id
                       FROM   loan_application
                       GROUP  BY customer_id
                       HAVING COUNT(*) > 1)
ORDER  BY customer_id;

-- ================= EXISTS / NOT EXISTS =================

-- S5. Customers waiting on at least one PENDING application
SELECT c.full_name
FROM   customer c
WHERE  EXISTS (SELECT 1 FROM loan_application a
               WHERE  a.customer_id = c.customer_id AND a.status = 'PENDING')
ORDER  BY c.customer_id;

-- S6. Customers with NO approved loan yet
SELECT c.full_name
FROM   customer c
WHERE  NOT EXISTS (SELECT 1 FROM loan_application a
                   WHERE  a.customer_id = c.customer_id AND a.status = 'APPROVED')
ORDER  BY c.customer_id;

-- ================= CORRELATED SUBQUERIES =================

-- S7. Number of applications per customer (scalar subquery in SELECT)
SELECT c.full_name,
       (SELECT COUNT(*) FROM loan_application a WHERE a.customer_id = c.customer_id) AS applications
FROM   customer c
ORDER  BY c.customer_id;

-- S8. Applications above the average OF THEIR OWN PRODUCT
SELECT a.application_id, a.product_id, a.principal
FROM   loan_application a
WHERE  a.principal > (SELECT AVG(a2.principal)
                      FROM   loan_application a2
                      WHERE  a2.product_id = a.product_id)   -- correlated!
ORDER  BY a.application_id;

-- ================= INLINE VIEW (subquery in FROM) =================

-- S9. Customers whose total applied amount is over 40 lakh
SELECT c.full_name, t.total_borrowed
FROM   (SELECT customer_id, SUM(principal) AS total_borrowed
        FROM   loan_application
        GROUP  BY customer_id) t
           JOIN   customer c ON c.customer_id = t.customer_id
WHERE  t.total_borrowed > 4000000
ORDER  BY t.total_borrowed DESC;

-- ================= CTE (WITH) =================

-- S10. Same as S9, written as readable steps
WITH customer_totals AS (
    SELECT customer_id, SUM(principal) AS total_borrowed, COUNT(*) AS applications
    FROM   loan_application
    GROUP  BY customer_id
),
     big_borrowers AS (
         SELECT * FROM customer_totals WHERE total_borrowed > 4000000
     )
SELECT c.full_name, b.applications, b.total_borrowed
FROM   big_borrowers b
           JOIN   customer c ON c.customer_id = b.customer_id
ORDER  BY b.total_borrowed DESC;

-- S11. S8 rewritten as a CTE, showing the product average next to each loan
WITH product_avg AS (
    SELECT product_id, AVG(principal) AS avg_amount
    FROM   loan_application
    GROUP  BY product_id
)
SELECT a.application_id, p.product_code, a.principal, ROUND(pa.avg_amount) AS product_avg
FROM   loan_application a
           JOIN   product_avg  pa ON pa.product_id = a.product_id
           JOIN   loan_product p  ON p.product_id  = a.product_id
WHERE  a.principal > pa.avg_amount
ORDER  BY a.application_id;