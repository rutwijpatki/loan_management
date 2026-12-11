package com.fintech.loan.controller;

import com.fintech.loan.service.EmiCalculator;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;

@RestController
@RequestMapping("/api/calculator")
public class EmiController {

    private final EmiCalculator emiCalculator;

    // Constructor injection: Spring passes in its EmiCalculator bean. No "new" anywhere!
    public EmiController(EmiCalculator emiCalculator) {
        this.emiCalculator = emiCalculator;
    }

    // GET /api/calculator/emi?principal=2500000&rate=8.5&months=240
    @GetMapping("/emi")
    public EmiResponse emi(@RequestParam BigDecimal principal,
                           @RequestParam BigDecimal rate,
                           @RequestParam int months) {
        BigDecimal emi = emiCalculator.calculateEmi(principal, rate, months);
        BigDecimal totalPayable = emi.multiply(BigDecimal.valueOf(months));
        return new EmiResponse(principal, rate, months, emi, totalPayable, totalPayable.subtract(principal));
    }

    public record EmiResponse(BigDecimal principal, BigDecimal annualRate, int months,
                              BigDecimal monthlyEmi, BigDecimal totalPayable, BigDecimal totalInterest) {}
}