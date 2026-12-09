FROM eclipse-temurin:25-jre-alpine AS capas
RUN apk upgrade --no-cache
RUN addgroup -S dazma && adduser -S dazma -G dazma
WORKDIR /app
COPY target/dazma.jar app.jar
RUN java -Djarmode=tools -jar app.jar extract --layers --launcher --destination extraido

FROM eclipse-temurin:25-jre-alpine
RUN addgroup -S dazma && adduser -S dazma -G dazma
RUN apk upgrade --no-cache libexpat brotli-libs
WORKDIR /app
COPY --from=capas /app/extraido/dependencies/ ./
COPY --from=capas /app/extraido/spring-boot-loader/ ./
COPY --from=capas /app/extraido/snapshot-dependencies/ ./
COPY --from=capas /app/extraido/application/ ./
USER dazma
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-Duser.timezone=UTC", "org.springframework.boot.loader.launch.JarLauncher"]
