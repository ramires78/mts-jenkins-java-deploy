FROM eclipse-temurin:17-jre-jammy
WORKDIR /app
COPY app42.jar app42.jar
EXPOSE 8080
CMD ["java", "-jar", "app42.jar"]
