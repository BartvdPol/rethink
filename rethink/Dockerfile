FROM node:24-alpine AS build

RUN apk add --no-cache git
WORKDIR /app
COPY upstream-dependencies.patch /tmp/upstream-dependencies.patch
RUN git clone https://github.com/anszom/rethink /app && \
    git checkout --detach e1ebe57ee8e66b4444800fa752e3192f5832b930 && \
    git apply /tmp/upstream-dependencies.patch && \
    npm ci --ignore-scripts && \
    npm run build && \
    npm prune --omit=dev --ignore-scripts

FROM node:24-alpine
RUN apk add --no-cache jq
WORKDIR /app
COPY --from=build /app/dist ./dist
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/package.json ./package.json
COPY --chmod=755 run.sh /run.sh
ENTRYPOINT ["/run.sh"]
