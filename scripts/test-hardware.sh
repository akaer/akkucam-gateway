#!/usr/bin/env sh
set -eu

: "${AKKUCAM_TEST_IP:?set AKKUCAM_TEST_IP}"
: "${AKKUCAM_TEST_DID:?set AKKUCAM_TEST_DID}"
: "${AKKUCAM_TEST_SECURITY_CODE:?set AKKUCAM_TEST_SECURITY_CODE}"

if docker ps --format '{{.Names}}' | grep -qx 'akkucam-gateway'; then
  echo "error: stop the running gateway first: docker compose stop" >&2
  echo "the basis station may authenticate a competing session without sending it video" >&2
  exit 2
fi

GO_VERSION=$(sed -n 's/^FROM golang:\([0-9][0-9.]*\)-alpine.*/\1/p' Dockerfile)
: "${GO_VERSION:?cannot read the Go version from the Dockerfile}"
IMAGE="${GO_HARDWARE_IMAGE:-golang:${GO_VERSION}-alpine}"

docker run --rm --network host \
  -e AKKUCAM_TEST_IP \
  -e AKKUCAM_TEST_DID \
  -e AKKUCAM_TEST_SECURITY_CODE \
  -e AKKUCAM_TEST_CHANNEL="${AKKUCAM_TEST_CHANNEL:-0}" \
  -v "$PWD:/src" -w /src \
  "$IMAGE" \
  go test -tags=hardware -count=1 -v ./internal/ppcs -run TestHardware
