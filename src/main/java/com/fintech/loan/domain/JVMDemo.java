package com.fintech.loan.domain;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class JVMDemo {
    private static final long MB = 1024 * 1024;
    private static int depth = 0;

    public static void main(String[] args) {
        section1MemoryInfo();
        section2StackVsHeap();
        section3GarbageCollection();
        section4StackOverflow();
    }

    // ---------- 1. What memory does the JVM have? ----------
    static void section1MemoryInfo() {
        System.out.println("=== 1. JVM memory ===");
        Runtime rt = Runtime.getRuntime();
        System.out.println("Max heap (-Xmx)  : " + rt.maxMemory() / MB + " MB");
        System.out.println("Current heap     : " + rt.totalMemory() / MB + " MB");
        System.out.println("Used heap        : " + usedMb() + " MB");
        System.out.println("CPU cores        : " + rt.availableProcessors());
        System.out.println("Java version     : " + System.getProperty("java.version"));
    }

    // ---------- 2. Stack vs heap, and pass-by-value ----------
    static void section2StackVsHeap() {
        System.out.println("\n=== 2. Stack vs heap ===");
        int tenure = 240;   // primitive -> value lives on the STACK
        Customer rutu = new Customer(1L, "Rutu Patki", "rutu@example.com", "ABCDE1234F", new BigDecimal("85000"));
        // 'rutu' (the reference) is on the STACK; the Customer object is on the HEAP

        Customer sameCustomer = rutu;   // copies the reference, NOT the object
        System.out.println("rutu == sameCustomer      : " + (rutu == sameCustomer));

        changeTenure(tenure);
        System.out.println("tenure after changeTenure : " + tenure + "  (method got a COPY of the value)");

        changeEmail(rutu);
        System.out.println("email after changeEmail   : " + rutu.getEmail() + "  (copy of reference -> same object)");

        replaceCustomer(rutu);
        System.out.println("name after replaceCustomer: " + rutu.getName() + "  (can't re-point the caller's variable)");
    }

    static void changeTenure(int t) { t = 999; }
    static void changeEmail(Customer c) { c.setEmail("new@example.com"); }
    static void replaceCustomer(Customer c) {
        c = new Customer(9L, "Someone Else", "x@y.com", "ZZZZZ9999Z");
    }

    // ---------- 3. Garbage collection ----------
    static void section3GarbageCollection() {
        System.out.println("\n=== 3. Garbage collection ===");
        System.out.println("Used before creating loans  : " + usedMb() + " MB");

        Customer customer = new Customer(2L, "Load Test", "load@example.com", "LOADT1234X", new BigDecimal("50000"));
        List<Loan> loans = new ArrayList<>();
        for (long i = 0; i < 500_000; i++) {
            loans.add(new PersonalLoan(i, customer, new BigDecimal("100000"), new BigDecimal("12"), 36));
        }
        System.out.println("Used with 500,000 loans     : " + usedMb() + " MB");

        loans = null;    // the list and its loans are now UNREACHABLE -> eligible for GC
        System.gc();     // only a REQUEST - the JVM decides
        System.out.println("Used after loans=null + gc  : " + usedMb() + " MB");
    }

    // ---------- 4. StackOverflowError ----------
    static void section4StackOverflow() {
        System.out.println("\n=== 4. StackOverflowError ===");
        try {
            recurse();
        } catch (StackOverflowError e) {
            System.out.println("StackOverflowError after " + depth + " nested calls");
        }
    }

    static void recurse() {
        depth++;
        recurse();   // no stop condition -> each call adds a stack frame
    }

    static long usedMb() {
        Runtime rt = Runtime.getRuntime();
        return (rt.totalMemory() - rt.freeMemory()) / MB;
    }
}