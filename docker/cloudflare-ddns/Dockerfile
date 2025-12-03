FROM alpine:latest

RUN apk add --no-cache bash curl jq

WORKDIR /app
COPY cloudflare.sh /app/cloudflare.sh
COPY entrypoint.sh /app/entrypoint.sh

RUN chmod +x /app/*.sh

CMD ["/app/entrypoint.sh"]