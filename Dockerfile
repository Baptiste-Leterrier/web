FROM node:24-alpine AS build

WORKDIR /app

RUN corepack enable \
    && corepack prepare pnpm@10.32.1 --activate

COPY . .

RUN pnpm install --frozen-lockfile
RUN pnpm --filter meshtastic-web build

FROM nginx:1.29-alpine-slim AS runtime

RUN rm -rf /usr/share/nginx/html/*

COPY --from=build /app/packages/web/dist/ /usr/share/nginx/html/
COPY packages/web/infra/default.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://127.0.0.1:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
