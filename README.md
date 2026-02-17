# OpenClaw + MCP Integration (JET Knowledge Hub)

Verbindet OpenClaw mit den MCP-Servern:
- **Graphiti MCP** - Knowledge Graph (FalkorDB)
- **SearXNG MCP** - Suchmaschine

---

## Setup-Übersicht

```
┌─────────────────────────────────────────────────────────────┐
│                     Coolify (Hetzner)                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────┐     ┌─────────────────────────────┐   │
│  │   OpenClaw      │     │   JET Knowledge Hub         │   │
│  │                 │     │                             │   │
│  │  ┌───────────┐  │     │  ┌─────────┐ ┌──────────┐  │   │
│  │  │ mcporter  │──┼─────┼─▶│Graphiti │ │ SearXNG  │  │   │
│  │  └───────────┘  │     │  │  MCP    │ │   MCP    │  │   │
│  │                 │     │  └────┬────┘ └────┬─────┘  │   │
│  └─────────────────┘     │       │           │        │   │
│           │              │  ┌────▼────┐ ┌────▼─────┐  │   │
│           │              │  │FalkorDB │ │ SearXNG  │  │   │
│           │              │  └─────────┘ └──────────┘  │   │
│           │              └─────────────────────────────┘   │
│           │                            │                   │
│           └────────────────────────────┘                   │
│                  openclaw-mcp-net (shared network)         │
└─────────────────────────────────────────────────────────────┘
```

---

## Schritt 1: Externes Netzwerk erstellen

SSH auf Hetzner Server:

```bash
docker network create openclaw-mcp-net
```

---

## Schritt 2: JET Knowledge Hub anpassen

In Coolify → JET Knowledge Hub → docker-compose.yml:

```yaml
networks:
  jet-knowledge:
    driver: bridge
  openclaw-mcp:
    external: true
    name: openclaw-mcp-net

services:
  falkordb:
    # ... existing config ...
    networks:
      - jet-knowledge

  graphiti-mcp:
    # ... existing config ...
    networks:
      - jet-knowledge
      - openclaw-mcp  # ← NEU

  searxng:
    # ... existing config ...
    networks:
      - jet-knowledge

  searxng-mcp:
    # ... existing config ...
    networks:
      - jet-knowledge
      - openclaw-mcp  # ← NEU
```

---

## Schritt 3: OpenClaw anpassen

### Option A: Existierende OpenClaw-Installation

In Coolify → OpenClaw → docker-compose.yml:

```yaml
networks:
  openclaw-mcp:
    external: true
    name: openclaw-mcp-net

services:
  openclaw:
    # ... existing config ...
    networks:
      - openclaw-mcp
    volumes:
      # ... existing volumes ...
      - mcporter-config:/home/node/.config/mcporter

volumes:
  mcporter-config:
```

### Option B: Custom Dockerfile (empfohlen)

Nutze das openclaw-google-workspace Dockerfile und erweitere es:

```dockerfile
FROM ghcr.io/openclaw/openclaw:latest

# mcporter für MCP-Server
RUN npm install -g mcporter

# mcporter config
COPY mcporter.json /home/node/.config/mcporter/config.json
```

---

## Schritt 4: mcporter Konfiguration

Die `mcporter.json` liegt in diesem Verzeichnis und wird ins Image kopiert.

---

## Schritt 5: Testen

Nach dem Deployment:

```bash
# In OpenClaw Container
docker exec -it <openclaw-container> bash

# MCP Server prüfen
mcporter list

# Graphiti Tools
mcporter list graphiti --schema

# SearXNG Tools
mcporter list searxng --schema

# Test-Call
mcporter call graphiti.search_nodes query="JET Tankstelle"
```

---

## Verwendung in OpenClaw

Nach der Einrichtung kannst du fragen:

- *"Suche nach GAP-Konzepten im Knowledge Graph"*
- *"Was wissen wir über DOMS-Schnittstellen?"*
- *"Suche im Web nach FalkorDB Dokumentation"*

Der `mcporter` Skill wird automatisch aktiviert.

---

## Troubleshooting

### "Connection refused"

Netzwerk-Problem. Prüfe:
```bash
docker network inspect openclaw-mcp-net
```

Beide Container müssen drin sein.

### "mcporter: command not found"

mcporter nicht installiert. Im Container:
```bash
npm install -g mcporter
```

### "Server not found"

mcporter config prüfen:
```bash
cat ~/.config/mcporter/config.json
```
