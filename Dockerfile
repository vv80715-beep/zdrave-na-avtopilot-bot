# Render Docker service for Eli's existing Telegram bot.
# Keep the application model and business logic unchanged.
FROM node:22-bookworm-slim

# Required to transcribe Telegram audio and send OGG/Opus voice replies.
RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production
WORKDIR /app/bot

# Install only the Telegram bot's locked production dependencies.
COPY bot/package.json bot/package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund \
    --maxsockets=1000 \
    --fetch-retries=5 \
    --fetch-retry-mintimeout=10000 \
    --fetch-retry-maxtimeout=120000

# Copy application code only, never local data files or .env secrets.
COPY --chown=node:node bot/*.js ./
COPY --chown=node:node bot/commands/ ./commands/
COPY --chown=node:node bot/scenes/ ./scenes/
RUN chown -R node:node /app/bot

USER node
EXPOSE 10000
CMD ["node", "index.js"]
