package com.hoseacodes.infrademo;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.actuate.observability.AutoConfigureObservability;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.http.ResponseEntity;

// @AutoConfigureObservability re-enables metrics export in tests. Spring Boot
// disables it by default under @SpringBootTest so tests don't emit to real
// backends — without this, the Prometheus endpoint isn't registered.
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureObservability
class InfraDemoApplicationTests {

    @LocalServerPort
    int port;

    @Autowired
    TestRestTemplate rest;

    private String url(String path) {
        return "http://127.0.0.1:" + port + path;
    }

    @Test
    void contextLoads() {
    }

    @Test
    void rootReturnsServiceInfo() {
        ResponseEntity<String> res = rest.getForEntity(url("/"), String.class);
        assertThat(res.getStatusCode().is2xxSuccessful()).isTrue();
        assertThat(res.getBody()).contains("infra-demo");
    }

    @Test
    void livenessProbeIsUp() {
        ResponseEntity<String> res = rest.getForEntity(url("/actuator/health/liveness"), String.class);
        assertThat(res.getStatusCode().is2xxSuccessful()).isTrue();
        assertThat(res.getBody()).contains("UP");
    }

    @Test
    void prometheusMetricsAreExposed() {
        ResponseEntity<String> res = rest.getForEntity(url("/actuator/prometheus"), String.class);
        assertThat(res.getStatusCode().is2xxSuccessful()).isTrue();
        assertThat(res.getBody()).contains("jvm_");
    }
}
