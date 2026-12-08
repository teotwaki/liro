# Build stage
FROM rust:1.100.1 AS builder

RUN \
  apt-get update \
  && apt-get install -y \
  ca-certificates \
  musl-tools \
  upx \
  && rustup target add aarch64-unknown-linux-musl \
  && cargo new /src
WORKDIR /src

# Cache dependencies. This will be invalidated with every version bump.
COPY Cargo.toml Cargo.lock ./
RUN cargo build --release --target aarch64-unknown-linux-musl

# Build actual library & application
COPY src ./src
COPY templates ./templates
RUN \
  cargo build --release --target aarch64-unknown-linux-musl \
  && upx --lzma target/aarch64-unknown-linux-musl/release/liro

FROM scratch
ENV RUST_LOG=info
ENV RUST_BACKTRACE=full

COPY assets /assets
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=builder /src/target/aarch64-unknown-linux-musl/release/liro /app

CMD ["./app"]
