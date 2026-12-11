package com.fintech.loan.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;

@RestController
@RequestMapping("/api")
public class HealthController {

    private final String appName;
    private final String appVersion;

    // Values come from application.properties
    public HealthController(@Value("${spring.application.name}") String appName,
                            @Value("${app.version}") String appVersion) {
        this.appName = appName;
        this.appVersion = appVersion;
    }

    @GetMapping("/health")
    public HealthResponse health() {
        return new HealthResponse("RUNNING", appName, appVersion, Instant.now());
    }

    // A record is a short immutable data class; Spring turns it into JSON automatically
    public record HealthResponse(String status, String service, String version, Instant timestamp) {}
}