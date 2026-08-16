# syntax=docker/dockerfile:1.7

# FileCodeBox v2.5.4, pinned to the official multi-architecture OCI index.
# Keep the human-readable tag and immutable digest together for auditable upgrades.
FROM docker.io/lanol/filecodebox:2.5.4@sha256:cd1cf049d8c466b5992a4e51454e1a5558fa957068970d02702d86ca58478dc2

LABEL org.opencontainers.image.title="FileCodeBox for Railway" \
      org.opencontainers.image.description="Railway-ready wrapper for FileCodeBox" \
      org.opencontainers.image.version="2.5.4" \
      org.opencontainers.image.base.name="docker.io/lanol/filecodebox:2.5.4" \
      org.opencontainers.image.base.digest="sha256:cd1cf049d8c466b5992a4e51454e1a5558fa957068970d02702d86ca58478dc2"

# The upstream image already uses these variables in its Uvicorn command. Railway's
# edge proxy is the only public ingress, so trusting its forwarded headers preserves
# per-client upload and extraction-code rate limiting.
ENV HOST="0.0.0.0" \
    PORT="12345" \
    WORKERS="1" \
    LOG_LEVEL="info" \
    FORWARDED_ALLOW_IPS="*"

EXPOSE 12345

# Railway uses /health through railway.toml. This image-level check also makes local
# container inspection useful without adding curl or another package to the image.
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ["python", "-c", "import os,urllib.request; urllib.request.urlopen('http://127.0.0.1:'+os.getenv('PORT','12345')+'/health',timeout=3).read()"]

# Inherit the upstream CMD so PORT and the other runtime variables remain supported.
