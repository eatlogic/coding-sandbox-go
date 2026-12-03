# Stage 1: Pull the Go 1.26 toolchain
FROM golang:1.26 AS go

# Stage 2: Base on the Kubernetes Agent Sandbox runtime image
# Replace the tag with your specific release or locally built runtime image
FROM registry.k8s.io/agent-sandbox/python-runtime-sandbox:latest

USER root

# Copy the Go installation from the official Go image
COPY --from=go /usr/local/go /usr/local/go

# Configure Go environment variables
ENV GOROOT=/usr/local/go
ENV GOPATH=/go
ENV PATH="${GOROOT}/bin:${GOPATH}/bin:${PATH}"

# Ensure the sandbox workspace and GOPATH are writable by the agent user
RUN mkdir -p "${GOPATH}/src" "${GOPATH}/bin" /workspace && \
    chmod -R 777 "${GOPATH}" /workspace

WORKDIR /workspace

# Verify Go is available in the sandbox path
RUN go version