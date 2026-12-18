FROM node:24-alpine

RUN apk add --no-cache git openssl jq bash

WORKDIR /app
RUN git clone https://github.com/anszom/rethink /app && \
    git checkout --detach e1ebe57ee8e66b4444800fa752e3192f5832b930 && \
    npm ci --ignore-scripts && \
    npm run build && \
    npm prune --omit=dev --ignore-scripts

COPY run.sh /run.sh
RUN chmod +x /run.sh

ENTRYPOINT ["/run.sh"]
