#!/usr/bin/env bash
set -euo pipefail

echo "🔧 Valoric Hackathon Demo — Verify"
echo "==================================="

echo "→ Compiling..."
mix compile --warnings-as-errors

echo "→ Running tests..."
mix test

echo "→ Demo flow..."
echo "  1. Start server: mix phx.server"
echo "  2. Open: http://localhost:4000"
echo "  3. Deploy agents via the Deploy tab"
echo "  4. Send prompts — watch tokens/cost update in real-time"
echo "  5. Click 'Boom' — agent crashes, supervisor restarts, dashboard recovers"

echo ""
echo "✅ All green. Hackathon-ready."
