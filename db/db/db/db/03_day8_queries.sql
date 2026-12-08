-- Q1. All customers (only for exploring; avoid SELECT * in real code)
SELECT * FROM customer;

SELECT full_name, city FROM customer;

SELECT full_name AS "Customer", monthly_income * 12 AS annual_income
FROM customer;

SELECT full_name FROM customer WHERE city = 'Pune';

SELECT full_name, monthly_income FROM customer WHERE monthly_income > 80000;

SELECT application_id, principal FROM loan_application WHERE status = 'PENDING';

SELECT application_id, principal FROM loan_application
WHERE principal BETWEEN 300000 AND 1000000;

SELECT application_id, status FROM loan_application
WHERE status IN ('APPROVED', 'PENDING');

SELECT full_name FROM customer WHERE full_name LIKE 'P%';

SELECT application_id, principal FROM loan_application
WHERE status = 'APPROVED' AND principal > 1000000;

SELECT application_id, principal FROM loan_application ORDER BY principal DESC;

SELECT application_id, status, applied_on FROM loan_application
ORDER BY status, applied_on DESC;

SELECT DISTINCT city FROM customer ORDER BY city;

SELECT DISTINCT status FROM loan_application;

SELECT application_id, principal FROM loan_application
ORDER BY principal DESC
    FETCH FIRST 3 ROWS ONLY;

SELECT product_code, interest_rate FROM loan_product
WHERE is_active = 'Y'
ORDER BY interest_rate;

SELECT full_name FROM customer WHERE monthly_income = NULL;
SELECT full_name FROM customer WHERE monthly_income IS NULL;