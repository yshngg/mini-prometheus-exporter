# syntax=docker/dockerfile:1

# Build stage
FROM --platform=$BUILDPLATFORM golang:1.25 AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

ARG TARGETOS
ARG TARGETARCH

RUN CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH:-amd64} \
    go build -o mininal-prometheus-exporter .

# Final image
FROM alpine:3.23

LABEL org.opencontainers.image.source=https://github.com/yshngg/mini-prometheus-exporter
LABEL org.opencontainers.image.description="A minimal example of prometheus exporter."
LABEL org.opencontainers.image.licenses=Apache-2.0

WORKDIR /

COPY --from=builder /app/mininal-prometheus-exporter /mininal-prometheus-exporter

USER nobody

ENTRYPOINT ["/mininal-prometheus-exporter"]
