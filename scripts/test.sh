#!/usr/bin/env sh
set -eu

GO_VERSION=$(sed -n 's/^FROM golang:\([0-9][0-9.]*\)-alpine.*/\1/p' Dockerfile)
: "${GO_VERSION:?cannot read the Go version from the Dockerfile}"

IMAGE="${GO_TEST_IMAGE:-golang:${GO_VERSION}-bookworm}"

docker run --rm -v "$PWD:/src" -w /src "$IMAGE" go vet ./...
docker run --rm -v "$PWD:/src" -w /src "$IMAGE" go test -count=1 ./...
docker run --rm -v "$PWD:/src" -w /src "$IMAGE" go test -race -count=1 ./...
docker build --build-arg COMMIT="$(git rev-parse HEAD 2>/dev/null || true)" -t akkucam-gateway:test .
