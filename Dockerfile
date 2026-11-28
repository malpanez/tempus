# Build stage
# Pins golang:1.26.11-alpine (GOLANG_VERSION=1.26.11, built 2026-11-10).
# Digest resolved 2026-11-28 from the multi-arch manifest index (serves
# linux/amd64 and linux/arm64, both required by release.yml). Digest-only
# (no tag) per SonarCloud S6596 — a tag+digest combo is flagged as
# redundant since the digest alone is what's pulled.
FROM golang@sha256:ecb67f987aa1a57794c91d19ade7ae0209f2f0f5496aaef9e6ae85ddf92d02ab AS builder

# Version injected at build time (release.yml passes --build-arg VERSION=vX.Y.Z)
ARG VERSION=dev

# Install build dependencies
RUN apk add --no-cache git ca-certificates tzdata

WORKDIR /build

# Copy go mod files
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Build the binary
RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-s -w -X main.version=${VERSION}" \
    -o tempus .

# Final stage
# Pins alpine:3.24 (built 2026-11-05; 3.21 reached EOL 2026-11-01).
# Digest resolved 2026-11-28 from the multi-arch manifest index (serves
# linux/amd64 and linux/arm64, both required by release.yml).
# Digest-only (no tag) per SonarCloud S6596.
FROM alpine@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

# Install dependencies, create user, and set up directories in one layer
RUN apk --no-cache add ca-certificates tzdata && \
    addgroup -g 1000 tempus && \
    adduser -D -u 1000 -G tempus tempus

WORKDIR /home/tempus

# Copy all files from builder in one layer
COPY --from=builder /build/tempus /usr/local/bin/tempus
COPY --from=builder /build/timezones /home/tempus/timezones
COPY --from=builder /build/locales /home/tempus/locales

# Set ownership after all copies
RUN chown -R tempus:tempus /home/tempus

# Switch to non-root user
USER tempus

# Set environment
ENV HOME=/home/tempus
ENV PATH=/usr/local/bin:$PATH

# Default command
ENTRYPOINT ["tempus"]
CMD ["--help"]

# Labels
LABEL org.opencontainers.image.title="Tempus"
LABEL org.opencontainers.image.description="Neurodivergent-friendly ICS calendar generator for ADHD, Autism, Dyslexia"
LABEL org.opencontainers.image.authors="Tempus Contributors"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.documentation="https://github.com/malpanez/tempus"
