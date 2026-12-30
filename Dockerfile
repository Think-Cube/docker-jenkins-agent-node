FROM node:26.15.1-trixie-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS node

FROM jenkins/ssh-agent:9.11.0-jdk21@sha256:6e60dfb5955791ce10d735465eea81d75a352cff11133faf18ca44c30752a837

LABEL org.opencontainers.image.title="jenkins-agent-node" \
      org.opencontainers.image.description="Jenkins SSH build agent with Java and Node.js LTS" \
      org.opencontainers.image.vendor="Think-Cube" \
      org.opencontainers.image.authors="contact@thinkcube.dev" \
      org.opencontainers.image.licenses="MIT"

# The upgrade is what lets the weekly rebuild pick up security patches
# while the base image stays pinned by digest. Node.js needs libatomic1,
# which jenkins/ssh-agent does not ship.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get upgrade -y && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends libatomic1 && \
    rm -rf /var/lib/apt/lists/*

# Both images are built on Debian trixie, so the remaining libraries Node.js needs are already here.
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules

RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx && \
    node --version && \
    npm --version
