# ---------- BUILD STAGE ----------
FROM golang:1.25.4-alpine AS builder

WORKDIR /app

# Install git (needed for Go modules sometimes)
RUN apk add --no-cache git

# Copy go mod files first (for caching)
COPY go.mod go.sum ./
RUN go mod download

# Copy rest of the code
COPY . .

# Build the binary
RUN go build -o backend .

# ---------- RUNTIME STAGE ----------
FROM alpine:3.19

WORKDIR /app

# Copy only the binary (small image)
COPY --from=builder /app/backend .

# Expose port
EXPOSE 8000

# Run the app
CMD ["./backend"]
