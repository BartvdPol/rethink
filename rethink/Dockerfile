ARG NODE_IMAGE=node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f
FROM ${NODE_IMAGE} AS build

RUN apk add --no-cache git
WORKDIR /app
COPY upstream-dependencies.patch upstream-ca-key-usage.patch upstream-filter-date.patch /tmp/
RUN git clone https://github.com/anszom/rethink /app && \
    git checkout --detach e1ebe57ee8e66b4444800fa752e3192f5832b930 && \
    git apply /tmp/upstream-dependencies.patch /tmp/upstream-ca-key-usage.patch /tmp/upstream-filter-date.patch && \
    npm ci --ignore-scripts && \
    npm run build && \
    npm prune --omit=dev --ignore-scripts

FROM ${NODE_IMAGE}
RUN apk add --no-cache jq
WORKDIR /app
COPY --from=build /app/dist ./dist
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/package.json ./package.json
COPY --chmod=755 run.sh /run.sh
ENTRYPOINT ["/run.sh"]
