# Stage 1: build
FROM node:18-alpine AS builder
WORKDIR /app

# add a non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# copy package manifests and install deps (cached)
COPY package.json package-lock.json ./
RUN npm ci --production=false

# copy source
COPY . .

# run build steps if any (not needed for this simple app)
# e.g. RUN npm run build

# Stage 2: runtime
FROM node:18-alpine AS runtime
WORKDIR /app

# create non-root user and use it
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# copy only production deps and app files from builder
COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/server.js ./server.js

ENV NODE_ENV=production
EXPOSE 3000

HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://localhost:3000/health || exit 1

CMD ["node", "server.js"]
