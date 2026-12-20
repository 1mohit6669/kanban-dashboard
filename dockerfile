
```dockerfile
# =====================================
# STAGE 1: BUILDER
# =====================================

FROM node:22-alpine AS builder

WORKDIR /app

# Copy dependency files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy application source code
COPY . .

# Build production application
RUN npm run build


# =====================================
# STAGE 2: SECURE RUNTIME
# =====================================

FROM nginxinc/nginx-unprivileged:alpine

# Copy only production build artifacts
COPY --from=builder --chown=101:101 /app/dist /usr/share/nginx/html

# Run container as non-root user
USER 101

# Expose application port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
 CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]
