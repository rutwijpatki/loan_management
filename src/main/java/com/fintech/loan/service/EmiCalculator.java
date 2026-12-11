package com.fintech.loan.service;

import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

@Service   // Spring creates ONE instance of this and manages it
public class EmiCalculator {

    public EmiCalculator() {
        System.out.println(">>> EmiCalculator created by Spring, hash = " + System.identityHashCode(this));
    }

    // EMI = P * r * (1+r)^n / ((1+r)^n - 1), r = monthly rate
    public BigDecimal calculateEmi(BigDecimal principal, BigDecimal annualRatePercent, int months) {
        if (principal.compareTo(BigDecimal.ZERO) <= 0 || months <= 0) {
            throw new IllegalArgumentException("Principal and months must be positive");
        }
        MathContext mc = MathContext.DECIMAL64;
        BigDecimal r = annualRatePercent.divide(BigDecimal.valueOf(1200), mc);
        BigDecimal onePlusRPowN = BigDecimal.ONE.add(r).pow(months, mc);
        BigDecimal emi = principal.multiply(r, mc).multiply(onePlusRPowN, mc)
                .divide(onePlusRPowN.subtract(BigDecimal.ONE), mc);
        return emi.setScale(2, RoundingMode.HALF_UP);
    }
}