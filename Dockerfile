FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    HOST=0.0.0.0 \
    PORT=7860 \
    DATABASE_URL=sqlite+aiosqlite:////data/filebot.db \
    TELEGRAM_SESSION_PATH=/data/streamer_bot

WORKDIR /app

# Create non-root user (UID 1000 required by Hugging Face Spaces)
RUN useradd -m -u 1000 user

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code and assets
COPY --chown=user:user . .

# Create writable data directory for SQLite WAL database and Telethon session
RUN mkdir -p /data && chown -R user:user /data /app && chmod -R 775 /data /app

USER user

EXPOSE 7860 8080

# Launch unified supervisor running both Web Gateway and Telegram Bot
CMD ["python", "scripts/run_all.py"]
