# --- Stage 1: Build Dependencies ---
FROM node:20-alpine AS builder

WORKDIR /usr/src/app

# Copy package files
COPY package*.json ./

# Install all dependencies
RUN npm ci

# --- Stage 2: Production Runner ---
FROM node:20-alpine AS runner

# Set NODE_ENV to production
ENV NODE_ENV=production

WORKDIR /usr/src/app

# Copy package files
COPY package*.json ./

# Install only production dependencies
RUN npm ci --only=production

# Copy source code
COPY server.js ./server.js
COPY config/ ./config/
COPY controllers/ ./controllers/
COPY middleware/ ./middleware/
COPY models/ ./models/
COPY routes/ ./routes/
COPY utils/ ./utils/

# Create uploads directory structure and set correct ownership
RUN mkdir -p uploads/originals uploads/temp uploads/downloaded && \
    chown -R node:node /usr/src/app

# Expose server port
EXPOSE 3000

# Use non-root node user
USER node

# Start the application
CMD ["node", "server.js"]
