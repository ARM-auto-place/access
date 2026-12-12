# syntax=docker/dockerfile:1.7

FROM --platform=$BUILDPLATFORM golang:1.26-alpine AS build

WORKDIR /src

# Keep module downloads cached when application source changes.
COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod \
    apk add --no-cache ca-certificates && go mod download

COPY cmd ./cmd
COPY internal ./internal
COPY pkg ./pkg

ARG TARGETOS
ARG TARGETARCH
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath -buildvcs=false -ldflags="-s -w" \
    -o /out/internalApi ./cmd/internalApi

FROM alpine:3.21 AS runtime

COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build /out/internalApi /usr/local/bin/internalApi

USER 65532:65532
EXPOSE 9000 9090 9091
ENTRYPOINT ["/usr/local/bin/internalApi"]
