# --- Build stage: compile and package the jar ---
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build

# Cache dependencies first: only re-download when pom.xml changes.
COPY pom.xml .
RUN mvn -q -B dependency:go-offline

COPY src ./src
RUN mvn -q -B clean package -DskipTests

# --- Runtime stage: small JRE image, non-root ---
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Copy only the built artifact from the build stage.
COPY --from=build /build/target/*.jar app.jar

# Run as an unprivileged user.
RUN addgroup -S app && adduser -S app -G app
USER app

ENV SERVER_PORT=8080
EXPOSE 8080

# Container-level liveness check hitting Actuator's liveness group.
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/actuator/health/liveness || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
