# syntax=docker/dockerfile:1
# ---------- build stage ----------
FROM rust:1-trixie AS build
RUN cargo install firecrawl-local --root /out --locked

# ---------- runtime stage ----------
FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates chromium \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /usr/sbin/nologin firecrawl

COPY --from=build /out/bin/firecrawl-local /usr/local/bin/firecrawl-local

ENV FIRECRAWL_CHROME_PATH=/usr/bin/chromium \
    FIRECRAWL_CLOUD=off

EXPOSE 3002
USER firecrawl
ENTRYPOINT ["firecrawl-local"]
CMD ["serve", "--host", "0.0.0.0", "--port", "3002", "--allowed-host", "${FIRECRAWL_LOCAL_ALLOWED_HOST}"]
