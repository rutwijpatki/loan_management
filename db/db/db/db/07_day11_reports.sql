-- ================= BASIC AGGREGATES =================

-- G1. Portfolio summary: one row for the whole table
    SELECT COUNT(*)                AS applications,
           SUM(principal)          AS total_amount,
           ROUND(AVG(principal),2) AS avg_amount,
           MIN(principal)          AS smallest,
           MAX(principal)          AS largest
    FROM   loan_application;

-- ================= GROUP BY =================

-- G2. THE MILESTONE: applications by status
SELECT status,
       COUNT(*)                AS applications,
       SUM(principal)          AS total_amount,
       ROUND(AVG(principal),2) AS avg_amount
FROM   loan_application
GROUP  BY status
ORDER  BY status;

-- G3. Same report + a grand-total row (ROLLUP)
SELECT NVL(status, 'ALL') AS status, COUNT(*) AS applications, SUM(principal) AS total_amount
FROM   loan_application
GROUP  BY ROLLUP(status)
ORDER  BY status;

-- G4. Applications and amount per product (GROUP BY + JOIN)
SELECT p.product_code, COUNT(*) AS applications, SUM(a.principal) AS total_amount
FROM   loan_application a
           JOIN   loan_product p ON p.product_id = a.product_id
GROUP  BY p.product_code
ORDER  BY total_amount DESC;

-- G5. Include products with ZERO applications (LEFT JOIN + COUNT(column))
SELECT p.product_code, COUNT(a.application_id) AS applications
FROM   loan_product p
           LEFT   JOIN loan_application a ON a.product_id = p.product_id
GROUP  BY p.product_code
ORDER  BY p.product_code;

-- G6. Approved amount per product (WHERE filters rows BEFORE grouping)
SELECT p.product_code, SUM(a.principal) AS approved_amount
FROM   loan_application a
           JOIN   loan_product p ON p.product_id = a.product_id
WHERE  a.status = 'APPROVED'
GROUP  BY p.product_code
ORDER  BY approved_amount DESC;

-- G7. Status breakdown per product in ONE row each (conditional aggregation)
SELECT p.product_code,
       SUM(CASE WHEN a.status = 'APPROVED' THEN 1 ELSE 0 END) AS approved,
       SUM(CASE WHEN a.status = 'PENDING'  THEN 1 ELSE 0 END) AS pending,
       SUM(CASE WHEN a.status = 'REJECTED' THEN 1 ELSE 0 END) AS rejected
FROM   loan_application a
           JOIN   loan_product p ON p.product_id = a.product_id
GROUP  BY p.product_code
ORDER  BY p.product_code;

-- G8. Applications per month
SELECT TO_CHAR(applied_on, 'YYYY-MM') AS month, COUNT(*) AS applications
FROM   loan_application
GROUP  BY TO_CHAR(applied_on, 'YYYY-MM')
ORDER  BY month;

-- ================= HAVING =================

-- G9. Customers with MORE THAN ONE application
SELECT c.full_name, COUNT(*) AS applications, SUM(a.principal) AS total_borrowed
FROM   loan_application a
           JOIN   customer c ON c.customer_id = a.customer_id
GROUP  BY c.full_name
HAVING COUNT(*) > 1
ORDER  BY total_borrowed DESC;

-- G10. Customers who applied for more than 40 lakh in total
SELECT c.full_name, SUM(a.principal) AS total_borrowed
FROM   loan_application a
           JOIN   customer c ON c.customer_id = a.customer_id
GROUP  BY c.full_name
HAVING SUM(a.principal) > 4000000
ORDER  BY total_borrowed DESC;

-- G11. WHERE + HAVING together: customers with more than 30 lakh APPROVED
SELECT c.full_name, SUM(a.principal) AS approved_total
FROM   loan_application a
           JOIN   customer c ON c.customer_id = a.customer_id
WHERE  a.status = 'APPROVED'              -- rows first
GROUP  BY c.full_name
HAVING SUM(a.principal) > 3000000         -- then groups
ORDER  BY approved_total DESC;

-- G12. Cities with more than one customer
SELECT city, COUNT(*) AS customers
FROM   customer
GROUP  BY city
HAVING COUNT(*) > 1
ORDER  BY customers DESC;

-- ================= NULL + AGGREGATE TRAP =================

-- G13. Average income: NULLs are SKIPPED by AVG
SELECT COUNT(*)                          AS customers,
       COUNT(monthly_income)             AS with_income,
       ROUND(AVG(monthly_income), 2)     AS avg_ignoring_nulls,
       ROUND(AVG(NVL(monthly_income,0)),2) AS avg_nulls_as_zero
FROM   customer;
