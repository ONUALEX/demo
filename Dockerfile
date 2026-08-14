# ==========================================
# STAGE 1: Build the Maven Project
# ==========================================
FROM maven:3.9-eclipse-temurin-25-alpine AS builder

WORKDIR /build

# Copy only the project file first to cache dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source directory and compile the package
COPY src ./src
RUN mvn package -DskipTests

# ==========================================
# STAGE 2: Create the Lightweight Runtime Image
# ==========================================
FROM eclipse-temurin:25-jre-alpine

WORKDIR /app

# Copy the compiled JAR file from Stage 1
COPY --from=builder /build/target/*.jar app.jar

EXPOSE 8080

# Configure execution parameter
CMD ["java", "-jar", "app.jar"]