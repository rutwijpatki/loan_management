package com.fintech.loan.domain;

import com.fintech.loan.exception.LoanNotFoundException;

import java.math.BigDecimal;
import java.util.function.Consumer;
import java.util.function.Function;
import java.util.function.Predicate;
import java.util.stream.Stream;

public class Day6Demo {
    public static void main(String[] args) {

        Customer rutu  = new Customer(1L, "Rutu Patki", "rutu@example.com",  "ABCDE1234F", bd("85000"));
        Customer amit  = new Customer(2L, "Amit Shah",  "amit@example.com",  "PQRSX5678Z");
        Customer priya = new Customer(3L, "Priya Nair", "priya@example.com", "LMNOP4321Q", bd("120000"));

        LoanRepository repo = new LoanRepository();
        repo.save(new HomeLoan(101L, rutu, bd("2500000"), bd("8.5"), 240, bd("3500000")));
        repo.save(new PersonalLoan(102L, amit, bd("300000"), bd("12"), 36));
        repo.save(new CarLoan(103L, rutu, bd("800000"), bd("9"), 60, bd("1000000")));
        repo.save(new PersonalLoan(104L, priya, bd("500000"), bd("11"), 48));
        repo.save(new HomeLoan(105L, priya, bd("4000000"), bd("8.75"), 300, bd("6000000")));
        repo.save(new CarLoan(106L, amit, bd("600000"), bd("9.5"), 60, bd("700000")));
        repo.findByIdOrThrow(101L).approve();
        repo.findByIdOrThrow(103L).approve();
        repo.findByIdOrThrow(105L).approve();
        repo.findByIdOrThrow(102L).reject();
        repo.findByIdOrThrow(106L).reject();

        // ---------- 1. Functional interfaces ----------
        System.out.println("=== 1. Functional interfaces ===");
        Predicate<Loan> isHomeLoan = loan -> loan instanceof HomeLoan;
        Predicate<Loan> isAbove10Lakh = loan -> loan.getPrincipal().compareTo(bd("1000000")) > 0;
        Function<Loan, String> label = loan -> loan.getId() + " " + loan.getLoanType();
        Consumer<Loan> printer = loan -> System.out.println("  " + label.apply(loan) + " principal=" + loan.getPrincipal());

        System.out.println("Home loans above 10 lakh (and):");
        repo.findBy(isHomeLoan.and(isAbove10Lakh)).forEach(printer);

        System.out.println("NOT home loans (negate):");
        repo.findBy(isHomeLoan.negate()).forEach(printer);

        // ---------- 2. Streams ----------
        System.out.println("\n=== 2. Streams ===");
        System.out.println("Total principal (all)      : " + repo.totalPrincipal(loan -> true));
        System.out.println("Total principal (approved) : " + repo.totalPrincipal(loan -> loan.getStatus() == LoanStatus.Approved));
        System.out.println("Largest loan               : " + repo.findLargestLoan().map(label).orElse("none"));
        System.out.println("Any pending loans?         : " + repo.hasPendingLoans());
        System.out.println("Customers with approvals   : " + repo.customerNamesWithApprovedLoans());
        System.out.println("Count by type              : " + repo.countByType());

        // ---------- 3. Optional ----------
        System.out.println("\n=== 3. Optional ===");
        repo.findById(103L).ifPresent(loan -> System.out.println("Found: " + label.apply(loan)));
        System.out.println("Loan 999: " + repo.findById(999L).map(label).orElse("No such loan"));
        try {
            repo.findByIdOrThrow(999L);
        } catch (LoanNotFoundException e) {
            System.out.println("orElseThrow -> " + e.getMessage());
        }

        // ---------- 4. Streams are LAZY ----------
        System.out.println("\n=== 4. Lazy evaluation ===");
        Stream<Loan> pipeline = repo.findAll().stream()
                .filter(loan -> {
                    System.out.println("  checking loan " + loan.getId());
                    return isAbove10Lakh.test(loan);
                });
        System.out.println("Pipeline built - nothing checked yet!");
        System.out.println("First loan above 10 lakh: " + pipeline.findFirst().map(label).orElse("none"));
    }

    private static BigDecimal bd(String value) {
        return new BigDecimal(value);
    }
}