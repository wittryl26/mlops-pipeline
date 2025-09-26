# Dockerfile for ML Pipeline
FROM python:3.10-slim

WORKDIR /app

# Install system dependencies (if needed)
RUN apt-get update && apt-get install -y \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy pipeline code
COPY . .

# Default command (can be overridden)
CMD ["python", "pipeline.py"]
