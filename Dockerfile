# syntax=docker/dockerfile:1
FROM rust:1-trixie AS build
RUN cargo install firecrawl-local --root /out --locked

FROM oven/bun:1 AS bunbuild
WORKDIR /app
COPY index.ts .
RUN bun compile --trim-locales en index.ts --outfile /app/server

FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates chromium \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /usr/sbin/nologin firecrawl

COPY --from=build /out/bin/firecrawl-local /usr/local/bin/firecrawl-local
COPY --from=bunbuild /app/server /app/server

ENV FIRECRAWL_CHROME_PATH=/usr/bin/chromium \
    FIRECRAWL_CLOUD=off \
    FIRECRAWL_LOCAL_URL=http://127.0.0.1:3003

EXPOSE 3002
USER firecrawl
CMD ["sh", "-c", "firecrawl-local serve --host 127.0.0.1 --port 3003 --allowed-host \"$FIRECRAWL_LOCAL_ALLOWED_HOST\" & exec /app/server"]
