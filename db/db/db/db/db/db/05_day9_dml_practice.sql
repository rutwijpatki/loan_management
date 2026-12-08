-- ============ 1. Backfill decision dates for already-decided loans ============
UPDATE loan_application
SET    decided_on = applied_on + 3
WHERE  status IN ('APPROVED', 'REJECTED')
  AND    decided_on IS NULL;

-- ============ 2. Loan officer approves application 104 ============
UPDATE loan_application
SET    status = 'APPROVED', decided_on = DATE '2026-11-05'
WHERE  application_id = 104
  AND    status = 'PENDING';

-- ============ 3. Reject 110: personal loan, income not verified ============
UPDATE loan_application
SET    status = 'REJECTED', decided_on = DATE '2026-11-27'
WHERE  application_id = 110
  AND    status = 'PENDING';

-- ============ 4. Bank raises home loan rates by 0.25% ============
UPDATE loan_product
SET    interest_rate = interest_rate + 0.25
WHERE  loan_type = 'HOME';

-- ============ 5. Amit uploads salary slips: income verified ============
UPDATE customer
SET    monthly_income = 55000
WHERE  customer_id = 2;

-- ============ 6. Insert a test customer by mistake, then delete it ============
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (99, 'Test User', 'test@example.com', 'ZZZZZ0000Z', 1, 'Test');
DELETE FROM customer WHERE customer_id = 99;
-- Expected: 1 row inserted, then 1 row deleted

-- ============ 7. Archive rejected loans with INSERT ... SELECT ============
CREATE TABLE rejected_loan_archive AS
SELECT * FROM loan_application WHERE 1 = 0;   -- copies the structure, no rows
INSERT INTO rejected_loan_archive
SELECT * FROM loan_application WHERE status = 'REJECTED';

COMMIT;

-- ============ Check the final state ============
SELECT status, COUNT(*) FROM loan_application GROUP BY status ORDER BY status;