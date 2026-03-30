# ---------- BUILD STAGE ----------
FROM golang:1.25.4-alpine AS builder

WORKDIR /app

RUN apk add --no-cache git gcc musl-dev

COPY go.mod go.sum ./
RUN go mod download

COPY . .

ENV CGO_ENABLED=1

RUN go build -o backend .

# ---------- RUNTIME STAGE ----------
FROM alpine:3.19

WORKDIR /app

RUN apk add --no-cache ca-certificates sqlite-libs

COPY --from=builder /app/backend .

EXPOSE 8000

CMD ["./backend"]

## ---------- BUILD STAGE ----------
##FROM golang:1.25.4-alpine AS builder
#FROM golang:1.21-alpine AS builder
#
#WORKDIR /app
#
## Install git (needed for Go modules sometimes)
#RUN apk add --no-cache git
## install gcc + musl for CGO
#RUN apk add --no-cache gcc musl-dev
#
## Copy go mod files first (for caching)
#COPY go.mod go.sum ./
#RUN go mod download
#
## Copy rest of the code
#COPY . .
#
## enable CGO
#ENV CGO_ENABLED=1
#
## Build the binary
#RUN go build -o backend .
#
## ---------- RUNTIME STAGE ----------
#FROM alpine:3.19
#
#WORKDIR /app
#
#RUN apk add --no-cache ca-certificates sqlite-libs
#
## Copy only the binary (small image)
#COPY --from=builder /app/backend .
#
## Expose port
#EXPOSE 8000
#
## Run the app
#CMD ["./backend"]
