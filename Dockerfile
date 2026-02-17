# ============================================================
# OpenClaw + MCP Integration (JET Knowledge Hub)
# ============================================================

FROM ghcr.io/openclaw/openclaw:latest

LABEL maintainer="Juergen Viertbauer"
LABEL description="OpenClaw with MCP Integration (Graphiti + SearXNG)"

USER root

# ── mcporter installieren ──────────────────────────────────
RUN npm install -g mcporter

# ── mcporter Konfiguration ─────────────────────────────────
RUN mkdir -p /home/node/.config/mcporter
COPY mcporter.json /home/node/.config/mcporter/config.json

# ── JET Knowledge Skill ────────────────────────────────────
COPY skills/jet-knowledge /app/skills/jet-knowledge

# ── Berechtigungen setzen ──────────────────────────────────
RUN chown -R node:node /home/node/.config && \
    chown -R node:node /app/skills/jet-knowledge

USER node

# ── Environment Variables ──────────────────────────────────
ENV MCPORTER_CONFIG=/home/node/.config/mcporter/config.json

# Default command (inherited)
# CMD ["openclaw", "gateway"]
