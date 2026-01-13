# pg-schema-diff-image

[![Build and Push Docker Image](https://github.com/tom-ludwig/pg-schema-diff-image/actions/workflows/build-and-publish.yml/badge.svg)](https://github.com/tom-ludwig/pg-schema-diff-image/actions/workflows/build-and-publish.yml)

A lightweight, multi-architecture Docker image for `stripe/pg-schema-diff`.

This image packages the tool into a Debian Slim container, ready for use in CI/CD pipelines and Kubernetes Hooks.

## Image Details

Base Image: debian:trixie-slim (Includes CA Certificates for SSL/TLS)

Architectures: `linux/amd64`, `linux/arm64`

Registry: `ghcr.io/tom-ludwig/pg-schema-diff-image`

## Usage

1. Run Locally (Docker)
   You can run the tool directly against a database by mounting your local schema directory.

```bash
docker run --rm \
 -v $(pwd)/schema:/schema \
 ghcr.io/tom-ludwig/pg-schema-diff-image:latest \
 apply \
 --from-dsn "postgres://user:pass@localhost:5432/dbname" \
 --to-dir "/schema" \
 --allow-hazards DELETES_DATA,INDEX_BUILD 2. Kubernetes / Helm Hook
```

This is the recommended configuration for running database migrations before a Helm install/upgrade.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: schema-migration
  annotations:
    "helm.sh/hook": pre-install,pre-upgrade
spec:
  template:
    spec:
      containers:
        - name: schema-migration
          image: { { .Values.migrations.image } }
          command: ["/bin/sh", "-c"]
          args:
            - |
              set -e
              # Construct Connection String
              export DATABASE_URL="postgres://${PG_USER}:${PG_PASSWORD}@${PG_HOST}:${PG_PORT}/${PG_DB}"

              # Run Diff
              pg-schema-diff apply \
                --from-dsn "${DATABASE_URL}" \
                --to-dir "/schema" \
                --skip-confirm-prompt
          volumeMounts:
            - name: schema
              mountPath: /schema
              readOnly: true
          env:
            # Add your Postgres env vars here (PG_USER, etc.)
      volumes:
        - name: schema
          configMap:
            name: my-app-schema
```

## Building Locally

To build the image yourself:

```bash
docker build -t pg-schema-diff .
```
