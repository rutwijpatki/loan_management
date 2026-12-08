-- Day 9: more customers and applications

INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (7,  'Rohan Deshmukh', 'rohan@example.com',  'RSTUV1122A', NULL,  'Pune'),
       (8,  'Kavya Iyer',     'kavya@example.com',  'BCDEF3344G', 95000, 'Chennai'),
       (9,  'Vikram Singh',   'vikram@example.com', 'GHIJK5566L', 70000, 'Delhi'),
       (10, 'Ananya Rao',     'ananya@example.com', 'MNOPQ7788R', NULL,  'Hyderabad');

-- ---------- 6 new applications, all PENDING ----------
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (110, 7,  4,  150000,  24, NULL,    'PENDING', DATE '2026-11-25'),
       (111, 8,  1, 3500000, 240, 5000000, 'PENDING', DATE '2026-11-26'),
       (112, 8,  3,  700000,  60, 900000,  'PENDING', DATE '2026-11-27'),
       (113, 9,  4,  400000,  36, NULL,    'PENDING', DATE '2026-11-28'),
       (114, 10, 2, 2800000, 300, 4000000, 'PENDING', DATE '2026-11-29'),
       (115, 5,  3, 1200000,  72, 1500000, 'PENDING', DATE '2026-12-01');

COMMIT;

-- Check: customers 10, applications 15
SELECT COUNT(*) FROM customer;
SELECT COUNT(*) FROM loan_application;