# infra-demo

A small **Spring Boot** service packaged the way real platform teams ship software: **containerized with Docker, deployed to Kubernetes, provisioned with Terraform, and delivered through CI/CD.**

The application itself is deliberately tiny — the point of this repo is the **platform** around it: the container, the manifests, the infrastructure-as-code, the pipeline, and the operational concerns (health probes, graceful shutdown, resource limits, metrics) that separate a demo from something you'd actually run.

> Reference/portfolio project. Built on Spring Boot 3 + Java 17, using **Actuator** for production-grade health and metrics — the same way real Spring services expose them.

---

## What this demonstrates

| Area | Where to look | What it shows |
|---|---|---|
| **Containers** | [`Dockerfile`](Dockerfile) | Multi-stage build (Maven → slim JRE), non-root user, pinned base, `HEALTHCHECK` |
| **Kubernetes** | [`k8s/`](k8s/) | Startup/liveness/readiness probes wired to Actuator, resource requests & limits, rolling updates, hardened `securityContext`, HPA autoscaling |
| **Infrastructure as Code** | [`terraform/`](terraform/) | Terraform module provisioning the container registry (ECR) with image scanning + a lifecycle policy, variables, and outputs |
| **CI/CD** | [`.github/workflows/ci.yml`](.github/workflows/ci.yml) | Pipeline: Maven test → Terraform validate → Docker build → publish image on `main` |
| **Observability** | [`src/main/resources/application.yml`](src/main/resources/application.yml) | Prometheus scrape endpoint via Micrometer (`/actuator/prometheus`) |
| **Reliability** | [`application.yml`](src/main/resources/application.yml) | Actuator liveness/readiness health groups + Spring Boot graceful shutdown |

---

## Architecture

```
                       ┌──────────────────────────────────────┐
   git push  ──────▶   │  CI/CD (GitHub Actions)               │
                       │  mvn verify → tf validate →           │
                       │  docker build → publish (on main)     │
                       └───────────────┬──────────────────────┘
                                       │ image
                                       ▼
   Terraform  ──────▶   Container Registry (ECR)
   (provisions infra)                  │ pull
                                       ▼
                       ┌──────────────────────────────────────┐
                       │  Kubernetes                           │
                       │  Deployment (2 replicas)              │
                       │   ├─ startup  /actuator/health/liveness
                       │   ├─ liveness /actuator/health/liveness
                       │   ├─ readiness /actuator/health/readiness
                       │   ├─ resources requests/limits        │
                       │   └─ HPA (CPU-based autoscaling)      │
                       │  Service (ClusterIP)                  │
                       └──────────────────────────────────────┘
```

---

## Repository layout

```
infra-demo/
├── pom.xml                                  # Spring Boot 3 / Java 17
├── src/main/java/.../InfraDemoApplication.java
├── src/main/java/.../HelloController.java    # GET /
├── src/main/resources/application.yml        # Actuator: health groups + Prometheus + graceful shutdown
├── src/test/java/.../InfraDemoApplicationTests.java
├── Dockerfile                                # multi-stage build, non-root
├── docker-compose.yml
├── Makefile
├── k8s/
│   ├── deployment.yaml                       # probes + resources + securityContext
│   ├── service.yaml                          # ClusterIP Service
│   └── hpa.yaml                              # HorizontalPodAutoscaler
├── terraform/                                # ECR repository + lifecycle policy
└── .github/workflows/ci.yml                  # CI/CD pipeline
```

---

## Quickstart

### Run locally
```bash
make run                                        # mvn spring-boot:run
curl localhost:8080/                            # {"service":"infra-demo",...}
curl localhost:8080/actuator/health/liveness    # {"status":"UP",...}
curl localhost:8080/actuator/health/readiness   # {"status":"UP",...}
curl localhost:8080/actuator/prometheus         # Prometheus metrics
make test                                       # mvn test
```

### Run in a container
```bash
make docker-build
make docker-run
```

### Deploy to Kubernetes
```bash
# against any cluster (minikube, kind, EKS, OpenShift...)
kubectl apply -f k8s/
kubectl get pods -l app=infra-demo
kubectl port-forward svc/infra-demo 8080:80
```

### Provision the registry with Terraform
```bash
cd terraform
terraform init
terraform plan -var="environment=dev"
# terraform apply   # requires AWS credentials
```

---

## Production-readiness notes

The details that matter when a service actually runs in production:

- **Startup, liveness, and readiness are distinct.** A `startupProbe` absorbs JVM warmup so a slow start isn't mistaken for a crash; liveness restarts a wedged pod; readiness gates traffic and drains the pod during shutdown. All three map to Actuator health groups.
- **Graceful shutdown.** `server.shutdown: graceful` lets in-flight requests complete on `SIGTERM` before the process exits, so rolling deploys don't drop connections.
- **Resource requests & limits** let the scheduler bin-pack pods and give the HPA a signal to scale on.
- **Runs as non-root** with a read-only root filesystem, dropped capabilities, and a writable `/tmp` mounted separately (the JVM needs it).
- **Metrics** are exposed in Prometheus format via Micrometer; Actuator surfaces health and info alongside.

## Scope / honesty

Intentionally scoped as a reference project. It does **not** stand up a full cloud environment or a managed cluster — the Terraform provisions the registry, and the Kubernetes manifests target any cluster you point `kubectl` at. The goal is to show *how* these pieces fit together and are configured, not to be a turnkey production deployment.
