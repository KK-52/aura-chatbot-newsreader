# Single stage build for simplicity and reliability
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Upgrade pip
RUN pip install --no-cache-dir --upgrade pip

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8080

# Pre-create chroma_db directory and ensure writable paths for non-root hosts (e.g. HF Spaces)
RUN mkdir -p /app/chroma_db /tmp/chroma_db \
    && chmod -R 777 /app/chroma_db /tmp/chroma_db \
    && chmod 666 /app/users.json

# Respect host-assigned PORT (Render injects PORT; HF Spaces & Cloud Run default to 8080)
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT:-8080} --workers 1 --timeout-keep-alive 120"]
