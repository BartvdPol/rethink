FROM node:20-alpine

RUN apk add --no-cache git openssl jq bash

RUN git clone https://github.com/anszom/rethink /app && \
    cd /app && \
    npm install && \
    npm run build

COPY run.sh /run.sh
RUN chmod +x /run.sh

ENTRYPOINT ["/run.sh"]
