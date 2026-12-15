# Multi-stage Dockerfile for AgentCopilot Spring Boot Backend
FROM maven:3.9.8-eclipse-temurin-21 AS build
WORKDIR /app

# Cache dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Compile and package application
COPY src ./src
RUN mvn clean package -DskipTests

# Production JRE 21 Runtime
FROM eclipse-temurin:21-jre-jammy
WORKDIR /app

# Copy executable jar and policy knowledge documents
COPY --from=build /app/target/agentcopilot-*.jar app.jar
COPY data ./data

# Support dynamic port (Render sets $PORT)
ENV PORT=8080
EXPOSE 8080

ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]
