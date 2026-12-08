-- ---------- Customers ----------
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (1, 'Rutu Patki', 'rutu@example.com', 'ABCDE1234F', 85000, 'Pune');
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (2, 'Amit Shah', 'amit@example.com', 'PQRSX5678Z', NULL, 'Mumbai');
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (3, 'Priya Nair', 'priya@example.com', 'LMNOP4321Q', 120000, 'Bengaluru');
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (4, 'Neha Kulkarni', 'neha@example.com', 'KLMNO2345P', 65000, 'Pune');
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (5, 'Arjun Mehta', 'arjun@example.com', 'FGHIJ6789K', 150000, 'Mumbai');
INSERT INTO customer (customer_id, full_name, email, pan, monthly_income, city)
VALUES (6, 'Sneha Joshi', 'sneha@example.com', 'UVWXY3456M', 40000, 'Nashik');

-- ---------- Loan products ----------
INSERT INTO loan_product VALUES (1, 'HOME_STD',  'Home Loan Standard', 'HOME',      8.50, 360, 0.50, 'Y');
INSERT INTO loan_product VALUES (2, 'HOME_PLUS', 'Home Loan Plus',     'HOME',      8.75, 300, 0.50, 'Y');
INSERT INTO loan_product VALUES (3, 'CAR_NEW',   'New Car Loan',       'CAR',       9.00,  84, 1.00, 'Y');
INSERT INTO loan_product VALUES (4, 'PERS_STD',  'Personal Loan',      'PERSONAL', 12.00,  60, 2.00, 'Y');
INSERT INTO loan_product VALUES (5, 'EDU_STD',   'Education Loan',     'EDUCATION',10.50, 180, 0.00, 'N');

-- ---------- Loan applications ----------
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (101, 1, 1, 2500000, 240, 3500000, 'APPROVED', DATE '2026-10-05');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (102, 2, 4,  300000,  36, NULL,    'REJECTED', DATE '2026-10-08');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (103, 1, 3,  800000,  60, 1000000, 'APPROVED', DATE '2026-10-12');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (104, 3, 4,  500000,  48, NULL,    'PENDING',  DATE '2026-11-02');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (105, 3, 2, 4000000, 300, 6000000, 'APPROVED', DATE '2026-10-20');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (106, 2, 3,  600000,  60, 700000,  'REJECTED', DATE '2026-10-25');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (107, 4, 4,  200000,  24, NULL,    'PENDING',  DATE '2026-11-15');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (108, 5, 1, 6000000, 240, 9000000, 'PENDING',  DATE '2026-11-20');
INSERT INTO loan_application (application_id, customer_id, product_id, principal, tenure_months, collateral_value, status, applied_on)
VALUES (109, 6, 3,  450000,  60, 550000,  'APPROVED', DATE '2026-11-10');

COMMIT;