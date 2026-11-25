package com.fintech.loan.domain;

import com.fintech.loan.exception.LoanNotFoundException;

import java.math.BigDecimal;
import java.util.*;
import java.util.function.Predicate;
import java.util.stream.Collectors;

public class LoanRepository implements Repository<Loan, Long> {

    private final List<Loan> loans = new ArrayList<>();
    private final Map<Long, Loan> loansById = new HashMap<>();

    // ---------- Save & find ----------
    @Override
    public void save(Loan loan) {
        if (loansById.containsKey(loan.getId())) {
            throw new IllegalArgumentException("Loan id " + loan.getId() + " already exists");
        }
        loans.add(loan);
        loansById.put(loan.getId(), loan);
    }

    @Override
    public Optional<Loan> findById(Long id) {
        return Optional.ofNullable(loansById.get(id));      // no more null!
    }

    public Loan findByIdOrThrow(Long id) {
        return findById(id).orElseThrow(() -> new LoanNotFoundException(id));
    }

    @Override
    public List<Loan> findAll() {
        return Collections.unmodifiableList(loans);
    }

    @Override
    public int count() {
        return loans.size();
    }

    // ---------- Search with a Predicate (pass ANY condition) ----------
    public List<Loan> findBy(Predicate<Loan> condition) {
        return loans.stream().filter(condition).toList();
    }

    public List<Loan> findByStatus(LoanStatus status) {
        return findBy(loan -> loan.getStatus() == status);
    }

    public List<Loan> findByCustomerPan(String pan) {
        return findBy(loan -> loan.getCustomer().getPan().equals(pan));
    }

    // ---------- Grouping & counting with Collectors ----------
    public Map<LoanStatus, List<Loan>> groupByStatus() {
        return loans.stream()
                .collect(Collectors.groupingBy(Loan::getStatus,
                        () -> new EnumMap<>(LoanStatus.class),
                        Collectors.toList()));
    }

    public Map<String, Long> countByType() {
        return loans.stream()
                .collect(Collectors.groupingBy(Loan::getLoanType, TreeMap::new, Collectors.counting()));
    }

    public Map<String, BigDecimal> totalPrincipalByCustomer() {
        return loans.stream()
                .collect(Collectors.groupingBy(loan -> loan.getCustomer().getName(),
                        LinkedHashMap::new,
                        Collectors.reducing(BigDecimal.ZERO, Loan::getPrincipal, BigDecimal::add)));
    }

    // ---------- Sorting ----------
    public List<Loan> sortedByPrincipalDesc() {
        return loans.stream()
                .sorted(Comparator.comparing(Loan::getPrincipal).reversed())
                .toList();
    }

    // ---------- Removal (removeIf replaces the Iterator loop) ----------
    public int removeRejected() {
        int before = loans.size();
        loans.removeIf(loan -> loan.getStatus() == LoanStatus.Rejected);
        loansById.values().removeIf(loan -> loan.getStatus() == LoanStatus.Rejected);
        return before - loans.size();
    }

    // ---------- NEW (Day 6) ----------
    public BigDecimal totalPrincipal(Predicate<Loan> condition) {
        return loans.stream()
                .filter(condition)
                .map(Loan::getPrincipal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    public Optional<Loan> findLargestLoan() {
        return loans.stream().max(Comparator.comparing(Loan::getPrincipal));
    }

    public boolean hasPendingLoans() {
        return loans.stream().anyMatch(loan -> loan.getStatus() == LoanStatus.Pending);
    }

    public List<String> customerNamesWithApprovedLoans() {
        return loans.stream()
                .filter(loan -> loan.getStatus() == LoanStatus.Approved)
                .map(loan -> loan.getCustomer().getName())
                .distinct()
                .sorted()
                .toList();
    }
}