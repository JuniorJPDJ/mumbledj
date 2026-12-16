# Build environment for mumbledj - golang alpine container
FROM    golang:1.27.4-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS builder

# renovate: datasource=repology depName=alpine_3_25/opus-dev versioning=loose
ARG     OPUS_VERSION="1.6.1-r0"

ARG     branch=master

RUN     apk add --no-cache \
          ca-certificates \
          make \
          git \
          build-base \
          opus-dev=${OPUS_VERSION}

COPY    . $GOPATH/src/github.com/leoverto/mumbledj
WORKDIR $GOPATH/src/github.com/leoverto/mumbledj

RUN     make build install


# Export binary only from builder environment
FROM    alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

# renovate: datasource=repology depName=alpine_3_25/ffmpeg versioning=loose
ARG     FFMPEG_VERSION="8.1.4-r0"
# renovate: datasource=repology depName=alpine_3_25/openssl versioning=loose
ARG     OPENSSL_VERSION="3.5.10-r0"
# renovate: datasource=repology depName=alpine_3_25/aria2 versioning=loose
ARG     ARIA2_VERSION="1.37.0-r2"
# renovate: datasource=repology depName=alpine_3_25/yt-dlp versioning=loose
ARG     YT_DLP_VERSION="2026.11.23-r0"
# renovate: datasource=repology depName=alpine_3_25/opus versioning=loose
ARG     OPUS_VERSION="1.6.1-r0"

RUN     apk add --no-cache \
          ffmpeg=${FFMPEG_VERSION} \
          openssl=${OPENSSL_VERSION} \
          aria2=${ARIA2_VERSION} \
          yt-dlp=${YT_DLP_VERSION} \
          opus=${OPUS_VERSION}

COPY    --from=builder /usr/local/bin/mumbledj /usr/local/bin/mumbledj

# Drop to user level privileges
RUN     addgroup -S mumbledj && adduser -S mumbledj -G mumbledj && chmod 750 /home/mumbledj
WORKDIR /home/mumbledj
USER    mumbledj
ENV     HOME=/home/mumbledj

RUN     mkdir -p .config/mumbledj && \
        mkdir -p .cache/mumbledj

ENTRYPOINT ["/usr/local/bin/mumbledj"]
