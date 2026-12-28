FROM node:26.13.1-bookworm-slim@sha256:0042e17d232a87a2cd485be1da7900fca4d10a4ad11b29e9285da1d2e54798c9

RUN apt-get update && apt-get install -y --no-install-recommends \
    bubblewrap ca-certificates git ripgrep \
    && rm -rf /var/lib/apt/lists/*

RUN --mount=type=cache,target=/root/.npm \
    npm install --global --no-audit --no-fund --before=2026-12-24T00:00:00Z \
    pnpm@11.28.5 @deepseek-ai/dsh@0.4.0-alpha.1

ENV DSH_HOME=/home/node/.dsh
RUN install -d -o node -g node -m 0700 "$DSH_HOME" /workspace
USER node
WORKDIR /workspace
ENTRYPOINT ["sh", "-ec", "exec dsh web --no-open --host \"$(hostname -i | cut -d' ' -f1)\" \"$@\"", "dsh"]
