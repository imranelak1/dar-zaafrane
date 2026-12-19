# syntax=docker/dockerfile:1
# Le chemin par défaut reconstruit les deux applications à partir des sources.
# La CI peut réutiliser le JAR qu'elle vient de tester avec APP_STAGE=verified.
ARG APP_STAGE=source
ARG FLUTTER_PLATFORM=linux/amd64
FROM --platform=${FLUTTER_PLATFORM} debian:bookworm-slim AS web
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git unzip xz-utils libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*
ENV PATH="/opt/flutter/bin:${PATH}" CI=true FLUTTER_SUPPRESS_ANALYTICS=true
RUN curl -fsSL --retry 3 -o /tmp/flutter.txz https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz \
    && echo "4ad17fc8462fbcef2ba19ff4a78c0a16b7147fde1add8578e267ea62cdb92678  /tmp/flutter.txz" | sha256sum -c - \
    && tar -xf /tmp/flutter.txz -C /opt && rm /tmp/flutter.txz \
    && git config --global --add safe.directory /opt/flutter
WORKDIR /project
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile
COPY assets/ assets/
COPY lib/ lib/
COPY web/ web/
RUN flutter build web --no-pub --release --no-wasm-dry-run --no-web-resources-cdn --dart-define=API_BASE_URL=same-origin

FROM maven:3.9.9-eclipse-temurin-17 AS source
WORKDIR /project/backend
COPY backend/pom.xml backend/ci-settings.xml ./
COPY backend/src/ src/
COPY --from=web /project/build/web /project/build/web
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp -s ci-settings.xml verify -Pweb && cp target/dar-zaafrane-1.0.0.jar /app.jar

FROM scratch AS verified
COPY backend/target/dar-zaafrane-1.0.0.jar /app.jar

FROM ${APP_STAGE} AS artifact

FROM eclipse-temurin:17-jre-jammy AS runtime
LABEL org.opencontainers.image.source="https://github.com/imranelak1/dar-zaafrane"
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 dar && useradd --uid 10001 --gid dar --no-create-home dar \
    && install -d -o dar -g dar /app/data /var/log/dar-zaafrane
WORKDIR /app
COPY --from=artifact /app.jar /app/app.jar
USER 10001:10001
ENV SERVER_ADDRESS=0.0.0.0
EXPOSE 8080
HEALTHCHECK --start-period=40s --interval=10s --timeout=4s --retries=6 \
    CMD curl -fsS http://127.0.0.1:8080/api/health || exit 1
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
