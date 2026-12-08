# Neckrez CLI in a container: docker run --rm -e NECKREZ_API_KEY ghcr.io/sauberr/neckrez ls
# The CLI is one Python file with no dependencies; openssh-client is there for `neckrez ssh`.
FROM python:3.13-alpine

ARG VERSION=dev
LABEL org.opencontainers.image.title="neckrez" \
      org.opencontainers.image.description="Command-line client for Neckrez: rent VPS, dedicated CPU and GPU servers paid in crypto" \
      org.opencontainers.image.url="https://neckrez.tech/docs/sdk" \
      org.opencontainers.image.documentation="https://github.com/Sauberr/neckrez-cli#readme" \
      org.opencontainers.image.source="https://github.com/Sauberr/neckrez-cli" \
      org.opencontainers.image.vendor="Neckrez" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${VERSION}"

RUN apk add --no-cache openssh-client \
 && adduser -D -h /home/neckrez neckrez \
 && mkdir -p /home/neckrez/.config/neckrez \
 && chown -R neckrez:neckrez /home/neckrez/.config

COPY --chmod=755 neckrez /usr/local/bin/neckrez

USER neckrez
WORKDIR /home/neckrez
ENV PYTHONUNBUFFERED=1
# Saved login lives here; mount a volume to keep it between runs.
VOLUME ["/home/neckrez/.config/neckrez"]

ENTRYPOINT ["neckrez"]
CMD ["--help"]
