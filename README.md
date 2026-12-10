# FinTech Loan Management System

A full-stack loan management application for customers, loan officers and admins.
Customers apply for loans, officers review and approve/reject them, and the system
calculates EMIs and tracks application status.

> 🚧 Work in progress — built as part of a 60-day Java full-stack learning plan (Nov–Dec 2026).

## Tech Stack

| Layer | Technology | Status |
|---|---|---|
| Language | Java 21 | ✅ In progress |
| Database | Oracle SQL | ✅ In progress |
| Backend | Spring Boot, REST, JPA/Hibernate | ⏳ Planned |
| Security | Spring Security + JWT | ⏳ Planned |
| Frontend | Angular + TypeScript | ⏳ Planned |
| DevOps | Docker, Docker Compose | ⏳ Planned |

## Features

- [x] Customer and Loan domain model with validation (PAN format, positive amounts)
- [x] Loan status lifecycle: PENDING → APPROVED / REJECTED
- [x] EMI calculation using BigDecimal for precise money handling
- [x] Loan type hierarchy: abstract Loan → HomeLoan, PersonalLoan, CarLoan
- [x] Collateralized interface with Loan-to-Value (LTV) calculation
- [x] Type-specific rules: max tenure, processing fee, LTV limits
- [x] Oracle database schema
- [x] Seed data and practice queries in db/ (Oracle AI Database 26ai Free)
- [x] Loan workflow in SQL: approve/reject with UPDATE, archive with INSERT ... SELECT, NULL-safe queries
- [x] JOIN queries: application + customer + product, anti-joins, self-join referrals
- [x] SQL reports: applications by status/product/month, HAVING filters, ROLLUP totals, conditional aggregation
- [x] Subqueries, EXISTS/NOT EXISTS, correlated queries and CTEs (customers with multiple applications, above-average loans)
- [x] Data integrity: primary/foreign keys, UNIQUE PAN and email, CHECK rules (PAN format, positive amounts, valid status)
- [x] Sequences for automatic ID generation
- [x] Indexes on foreign keys and the officer work-queue (status, applied_on)
- [x] Audit trail table (loan_status_history) with transactional approve + log
- [x] 15 interview-style SQL queries: window functions, top-N per group, running totals, LISTAGG
- [ ] REST API for customers, loan products and applications
- [ ] JWT login with roles: CUSTOMER, LOAN_OFFICER, ADMIN
- [ ] Angular dashboard and loan application form
- [ ] Dockerized setup
- [x] In-memory LoanRepository: save, find by id/status/customer, group, count, sort
- [x] CustomerRegistry with unique PAN enforcement
- [x] Custom exception hierarchy: LoanAppException → DuplicateCustomer, LoanNotFound, InvalidLoanState, LoanEligibility
- [x] Generic Repository<T, ID> interface implemented by LoanRepository
- [x] CSV export with try-with-resources (checked IOException)
- [x] Stream-based queries, Predicate search, Optional findById, Collectors.groupingBy
- [x] JVM demo: heap/stack, pass-by-value, garbage collection, StackOverflowError

## Domain Model

```mermaid
classDiagram
    class Loan {
        <<abstract>>
        -Long id
        -BigDecimal principal
        -LoanStatus status
        +approve()
        +reject()
        +calculateEmi() BigDecimal
        +getLoanType()* String
        +calculateProcessingFee()* BigDecimal
    }
    class Collateralized {
        <<interface>>
        +getCollateralValue() BigDecimal
        +getLoanToValueRatio() BigDecimal
    }
    class Repository {
        <<interface>>
        +save(T)
        +findById(ID) Optional~T~
    }
    Loan <|-- HomeLoan
    Loan <|-- CarLoan
    Loan <|-- PersonalLoan
    Collateralized <|.. HomeLoan
    Collateralized <|.. CarLoan
    Loan --> Customer : belongs to
    Loan --> LoanStatus
    Repository <|.. LoanRepository
    LoanRepository o-- Loan
    CustomerRegistry o-- Customer
```

## Project Structure

```
ssrc/main/java/com/fintech/loan/
├── domain/
│   ├── Customer.java, Loan.java, HomeLoan.java, CarLoan.java, PersonalLoan.java
│   ├── Collateralized.java, LoanStatus.java
│   ├── Repository.java          # Generic Repository<T, ID>
│   ├── LoanRepository.java, CustomerRegistry.java
│   ├── LoanReportExporter.java  # CSV export, generic totals
│   ├── InterviewTraps.java, Day5Demo.java
│   └── App.java
    ├── Day6Demo.java and notes/system-design.md
└── exception/
    ├── LoanAppException.java    # Base (unchecked)
    ├── DuplicateCustomerException.java
    ├── LoanNotFoundException.java
    ├── InvalidLoanStateException.java
    └── LoanEligibilityException.java
└── db/
    ├── 01_schema.sql        # CUSTOMER, LOAN_PRODUCT, LOAN_APPLICATION
    ├── 02_seed_data.sql     # Sample customers, products, applications
    └── 03_day8_queries.sql  # SELECT / WHERE / ORDER BY / DISTINCT practice  
    ├── 04_more_seed_data.sql     # More customers and applications (multi-row INSERT)
    └── 05_day9_dml_practice.sql  # UPDATE/DELETE workflow, NULL handling (NVL, COALESCE)
    └── 06_day10_joins.sql        # INNER / LEFT / SELF joins, outer-join trap, fees per loan
    └── 07_day11_reports.sql      # GROUP BY / HAVING / aggregates: portfolio reports
    └── 08_day12_subqueries.sql   # Subqueries, EXISTS, correlated queries, CTEs
    └── 09_day13_constraints.sql  # PK, FK, UNIQUE, CHECK constraints, sequences
    ├── 10_day14_indexes_transactions.sql  # Indexes, audit table, COMMIT/ROLLBACK/SAVEPOINT
    └── 11_day14_interview_queries.sql     # 15 interview-style queries
```

## How to Run

Requirements: JDK 21, Maven

```
git clone https://github.com/YOUR-USERNAME/fintech-loan-management.git
cd fintech-loan-management
```

Open in IntelliJ IDEA and run `App.java`.

### Database
1. Install Oracle AI Database 26ai Free and connect to FREEPDB1 as SYSTEM.
2. Create the app user: `CREATE USER loan_app ...` (see db/README or Day 8 notes).
3. As loan_app, run `db/01_schema.sql`, then `db/02_seed_data.sql`.


## Design Decisions

- **BigDecimal for money:** avoids floating-point errors (0.1 + 0.2 ≠ 0.3 with double).
- **Status changes through methods** (`approve()`, `reject()`), not setters, so invalid
  transitions like approving a rejected loan are blocked.
- **Abstract class for shared loan logic, interface for capabilities:** every loan *is a* Loan,
  but only secured loans *can be* Collateralized. New loan types need just one new class.
- **PersonalLoan does not implement Collateralized:** it is unsecured, so it uses an income
  check instead of LTV (Interface Segregation Principle).
- **List + Map in the repository:** the List keeps insertion order for listing; the HashMap
    gives O(1) lookup by id. The trade-off is keeping both in sync on save and delete.
- **Unchecked custom exceptions with a common base:** business rule violations extend
  LoanAppException (RuntimeException), so callers can catch one type for all business errors.
  This maps directly to a global exception handler in Spring Boot.
- **Generic Repository<T, ID>:** same shape as Spring Data's JpaRepository, so the move to JPA is easy.
- **findById returns Optional:** forces callers to handle "not found" explicitly, matching
    Spring Data's JpaRepository. findByIdOrThrow builds on it with orElseThrow.
- **Validation in Java and in the database:** Java gives clear errors early; database constraints
    guarantee integrity even for data that bypasses the application.
- **No ON DELETE CASCADE on loans:** financial records must be kept for audit.


## Author

Rutwij Patki · rutupatki25@gmail.com