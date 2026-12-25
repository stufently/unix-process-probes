FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends procps python3 jq strace && rm -rf /var/lib/apt/lists/*
USER 1000:1000
