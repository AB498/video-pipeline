# Multi-stage Dockerfile for Video Pipeline
# Base image: Python 3.11 slim for minimal footprint
FROM python:3.11-slim AS base

# Set working directory
WORKDIR /app

# Copy all phase scripts
COPY phase0.py phase1.py phase2.py phase3.py ./

# Create non-root user for security
RUN groupadd -r appuser && useradd -r -g appuser -u 1000 appuser

# Create data directory and set permissions
RUN mkdir -p /data && chown -R appuser:appuser /app /data

# Switch to non-root user
USER appuser

# Set default data directory
ENV DATA_DIR=/data

# Health check (optional, for Kubernetes probes)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python --version || exit 1

# Default command (can be overridden)
CMD ["python", "phase0.py", "--data-dir", "/data"]
