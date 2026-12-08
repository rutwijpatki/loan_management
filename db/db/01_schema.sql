-- FinTech Loan Management System: schema
-- Run as: loan_app on FREEPDB1

CREATE TABLE customer (
                          customer_id     NUMBER(10)      NOT NULL,
                          full_name       VARCHAR2(100)   NOT NULL,
                          email           VARCHAR2(150)   NOT NULL,
                          pan             CHAR(10)        NOT NULL,
                          monthly_income  NUMBER(12,2),            -- NULL = income not verified yet
                          city            VARCHAR2(50),
                          created_at      DATE            DEFAULT SYSDATE
);

CREATE TABLE loan_product (
                              product_id          NUMBER(5)      NOT NULL,
                              product_code        VARCHAR2(20)   NOT NULL,
                              product_name        VARCHAR2(100)  NOT NULL,
                              loan_type           VARCHAR2(20)   NOT NULL,   -- HOME, CAR, PERSONAL, EDUCATION
                              interest_rate       NUMBER(5,2)    NOT NULL,   -- yearly %, e.g. 8.50
                              max_tenure_months   NUMBER(3)      NOT NULL,
                              processing_fee_pct  NUMBER(4,2)    NOT NULL,
                              is_active           CHAR(1)        DEFAULT 'Y'
);

CREATE TABLE loan_application (
                                  application_id    NUMBER(10)     NOT NULL,
                                  customer_id       NUMBER(10)     NOT NULL,
                                  product_id        NUMBER(5)      NOT NULL,
                                  principal         NUMBER(12,2)   NOT NULL,
                                  tenure_months     NUMBER(3)      NOT NULL,
                                  collateral_value  NUMBER(14,2),             -- NULL for unsecured (personal) loans
                                  status            VARCHAR2(20)   DEFAULT 'PENDING' NOT NULL,
                                  applied_on        DATE           NOT NULL,
                                  decided_on        DATE
);