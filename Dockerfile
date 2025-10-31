# Use the official Rust image as the base image for building
FROM rust:1.82-slim AS builder

# Set the working directory inside the container
WORKDIR /app

# Copy the Cargo.toml and Cargo.lock files to cache dependencies
COPY Cargo.toml Cargo.lock ./

# Copy the source code
COPY src ./src
COPY build.rs ./

# Build the application in release mode
RUN cargo build --release

# Use a smaller base image for the runtime
FROM debian:bookworm-slim

# Install SQLite runtime library (required for database-logging feature)
RUN apt-get update && apt-get install -y libsqlite3-0 && rm -rf /var/lib/apt/lists/*

# Set the working directory
WORKDIR /app

# Copy the compiled binary from the builder stage
COPY --from=builder /app/target/release/ollama-proxy /app/ollama-proxy

# Expose the default port
EXPOSE 11434

# Set the binary as the entrypoint
CMD ["./ollama-proxy"]