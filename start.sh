#!/data/data/com.termux/files/usr/bin/bash
# ================================================================
# ASTUBE - Start Backend
# Usage: bash start.sh
# ================================================================

echo ""
echo "╔══════════════════════════════════════╗"
echo "║   🎬 ASTUBE Backend                  ║"
echo "╚══════════════════════════════════════╝"
echo ""

# Check config exists
if [ ! -f "config.json" ]; then
    echo "❌ config.json missing! Run: bash setup.sh"
    exit 1
fi

# Check server.py exists
if [ ! -f "server.py" ]; then
    echo "❌ server.py missing!"
    exit 1
fi

# Kill existing processes
echo "🔄 Stopping old processes..."
pkill -f "python server.py" 2>/dev/null
pkill -f "cloudflared" 2>/dev/null
sleep 1

# Start Flask server
echo "⚙️  Starting Flask server..."
python server.py > server.log 2>&1 &
FLASK_PID=$!
echo "   Flask PID: $FLASK_PID"

# Wait for Flask to start
echo "   Waiting for Flask..."
sleep 3

# Check Flask is actually running
HEALTH=$(curl -s "http://localhost:5000/health" 2>/dev/null)
if echo "$HEALTH" | grep -q '"ok"'; then
    echo "   ✅ Flask is running"
else
    echo "   ❌ Flask failed to start. Check server.log:"
    tail -20 server.log
    exit 1
fi

echo ""
echo "🌐 Starting Cloudflare tunnel..."
echo "   Waiting for tunnel URL (this takes ~10 seconds)..."
echo ""

# Flag to track if URL was saved
URL_SAVED=0

# Start tunnel and parse output line by line
cloudflared tunnel --url http://localhost:5000 2>&1 | while IFS= read -r line; do
    # Show all output for debugging
    echo "   [tunnel] $line"

    # Look for the trycloudflare.com URL
    if echo "$line" | grep -qE 'https://[a-zA-Z0-9_-]+\.trycloudflare\.com'; then
        URL=$(echo "$line" | grep -oE 'https://[a-zA-Z0-9_-]+\.trycloudflare\.com')

        if [ -n "$URL" ] && [ "$URL_SAVED" = "0" ]; then
            URL_SAVED=1
            echo ""
            echo "╔══════════════════════════════════════════════════╗"
            echo "║  🚀 ASTUBE IS LIVE!                              ║"
            echo "╠══════════════════════════════════════════════════╣"
            echo "║  URL: $URL"
            echo "╚══════════════════════════════════════════════════╝"
            echo ""

            # Save to Firebase
            python save_url.py "$URL"

            echo ""
            echo "📱 Open your GitHub Pages site — it will connect automatically!"
            echo "⚠️  Keep this terminal open to stay online."
            echo ""
        fi
    fi

    # Also try localhost.run format if used
    if echo "$line" | grep -qE 'https://[a-zA-Z0-9_-]+\.lhr\.life'; then
        URL=$(echo "$line" | grep -oE 'https://[a-zA-Z0-9_-]+\.lhr\.life')
        if [ -n "$URL" ] && [ "$URL_SAVED" = "0" ]; then
            URL_SAVED=1
            echo ""
            echo "🚀 ASTUBE live at: $URL"
            python save_url.py "$URL"
        fi
    fi
done
