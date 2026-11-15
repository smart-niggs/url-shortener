# Build stage: needs the whole toolchain - @nestjs/cli, webpack, typescript.
# No cache clean here: the entire stage is discarded, so cleaning it is work
# that buys nothing.
FROM node:24-slim AS build
WORKDIR /app
COPY ./ ./
RUN npm ci && npm run build

# Runtime stage: starts from a bare base, so package.json and the lockfile have
# to be copied again - nothing carries over from a previous stage implicitly.
FROM node:24-slim AS runtime
# autoIndex is keyed off this in url.schema.ts, so production means the
# create-indexes job is mandatory. Compose overrides it back to development.
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
USER node
EXPOSE 3000
CMD ["node", "dist/main.js"]
