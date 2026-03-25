FROM alpine:3.19

WORKDIR /app

RUN apk add --no-cache bash curl

COPY . .

RUN chmod +x add_data.sh

CMD ["sh", "-c", "sleep 10 && ./add_data.sh goals.mmd goals.mmv"]