FROM golang:1.25-bookworm AS builder

ENV CGO_ENABLED=0

WORKDIR /build

RUN go install github.com/stripe/pg-schema-diff/cmd/pg-schema-diff@v1.0.5

FROM debian:bookworm-slim

# Install CA certificates for SSL/TLS connections 
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -r dbtool && useradd -r -g dbtool dbtool

# Copy the binary from builder
COPY --from=builder /go/bin/pg-schema-diff /usr/local/bin/pg-schema-diff

# Set permissions
USER dbtool

# Entrypoint
ENTRYPOINT ["/usr/local/bin/pg-schema-diff"]

CMD ["--help"]
