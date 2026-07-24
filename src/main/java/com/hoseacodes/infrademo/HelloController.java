package com.hoseacodes.infrademo;

import java.lang.management.ManagementFactory;
import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * A minimal endpoint. The application is intentionally small — the point of this
 * repo is the platform around it (container, k8s, Terraform, CI/CD). Liveness,
 * readiness, and metrics are handled by Spring Boot Actuator, not hand-rolled here.
 */
@RestController
public class HelloController {

    @GetMapping("/")
    public Map<String, Object> root() {
        long uptimeSeconds = ManagementFactory.getRuntimeMXBean().getUptime() / 1000;
        return Map.of(
                "service", "infra-demo",
                "message", "ok",
                "uptimeSeconds", uptimeSeconds);
    }
}
