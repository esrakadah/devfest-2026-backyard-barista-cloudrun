# Multi-stage Dockerfile for Google Cloud Run (gcloud run deploy backyard-barista --source .)
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app
COPY . .

ARG DEFAULT_CITY=izmir
ARG GEMINI_MODEL=gemini-3.5-flash-lite
ARG LEADERBOARD_PROJECT=devfest-backyard-barista-2026
ARG LEADERBOARD_EVENT=izmir-2026

RUN flutter pub get && \
    flutter build web --release \
      --no-web-resources-cdn \
      --dart-define=DEFAULT_CITY=${DEFAULT_CITY} \
      --dart-define=GEMINI_MODEL=${GEMINI_MODEL} \
      --dart-define=GEMINI_PROXY_PATH=/api/judge \
      --dart-define=LEADERBOARD_PROJECT=${LEADERBOARD_PROJECT} \
      --dart-define=LEADERBOARD_EVENT=${LEADERBOARD_EVENT}

FROM nginx:alpine
ARG GEMINI_MODEL=gemini-3.5-flash-lite
ARG LEADERBOARD_PROJECT=devfest-backyard-barista-2026
ENV GEMINI_MODEL=${GEMINI_MODEL}
ENV GEMINI_RATE_LIMIT=10r/s
ENV LEADERBOARD_PROJECT=${LEADERBOARD_PROJECT}
RUN apk add --no-cache python3 && mkdir -p /opt/barista
COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY nginx/15-gemini-key.envsh /docker-entrypoint.d/15-gemini-key.envsh
COPY nginx/judge_bff.py /opt/barista/judge_bff.py
COPY assets/editions/city_editions.json /opt/barista/city_editions.json
COPY nginx/admin_api.py /opt/barista/admin_api.py
COPY nginx/25-leaderboard-admin.sh /docker-entrypoint.d/25-leaderboard-admin.sh
RUN chmod +x /docker-entrypoint.d/25-leaderboard-admin.sh
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
