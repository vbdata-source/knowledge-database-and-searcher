#!/bin/bash
# ============================================================
# Setup Script für OpenClaw + MCP Integration
# ============================================================
# Führe dieses Script auf dem Hetzner-Server aus (via SSH)
# ============================================================

set -e

echo "🔧 OpenClaw + MCP Integration Setup"
echo "===================================="
echo ""

# 1. Prüfe ob Docker läuft
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker läuft nicht. Bitte starte Docker."
    exit 1
fi
echo "✅ Docker läuft"

# 2. Erstelle externes Netzwerk (falls nicht vorhanden)
NETWORK_NAME="openclaw-mcp-net"

if docker network inspect $NETWORK_NAME > /dev/null 2>&1; then
    echo "✅ Netzwerk '$NETWORK_NAME' existiert bereits"
else
    echo "📡 Erstelle Netzwerk '$NETWORK_NAME'..."
    docker network create $NETWORK_NAME
    echo "✅ Netzwerk erstellt"
fi

# 3. Zeige Netzwerk-Info
echo ""
echo "📋 Netzwerk-Details:"
docker network inspect $NETWORK_NAME --format '{{.Name}}: {{range .Containers}}{{.Name}} {{end}}'

echo ""
echo "===================================="
echo "✅ Setup abgeschlossen!"
echo ""
echo "Nächste Schritte:"
echo "1. In Coolify: JET Knowledge Hub neu deployen"
echo "2. In Coolify: OpenClaw neu deployen"
echo "3. Testen: docker exec -it openclaw mcporter list"
echo ""
