#!/data/data/com.termux/files/usr/bin/bash
# ================================================================
# ASTUBE - Termux Backend Setup
# Run ONCE: bash setup.sh
# ================================================================

echo ""
echo "╔══════════════════════════════════════╗"
echo "║   ASTUBE Backend Setup               ║"
echo "╚══════════════════════════════════════╝"
echo ""

# ── Step 1: Update Termux ──────────────────────────────────────
echo "📦 [1/5] Updating Termux packages..."
pkg update -y && pkg upgrade -y
echo ""

# ── Step 2: System packages ────────────────────────────────────
echo "🔧 [2/5] Installing system packages..."
pkg install -y python python-pip git curl cloudflared
echo ""

# ── Step 3: Python packages ────────────────────────────────────
echo "🐍 [3/5] Installing Python packages..."

# Use --break-system-packages for newer pip versions that require it
PIP_FLAGS="--break-system-packages --quiet"

pip install $PIP_FLAGS flask
pip install $PIP_FLAGS flask-cors
pip install $PIP_FLAGS requests
pip install $PIP_FLAGS yt-dlp

echo "   ✅ Flask, Flask-CORS, requests, yt-dlp installed"
echo ""

# ── Step 4: Update yt-dlp to absolute latest ──────────────────
echo "🔄 [4/5] Updating yt-dlp to latest version..."
pip install $PIP_FLAGS --upgrade yt-dlp
# Show version so user knows it's fresh
python -m yt_dlp --version 2>/dev/null && echo "   ✅ yt-dlp is up to date" || echo "   ⚠️  yt-dlp version check failed (may still work)"
echo ""

# ── Step 5: Create config.json ────────────────────────────────
echo "⚙️  [5/5] Creating config.json..."
cat > config.json << 'EOF'
{
  "firebase_db_url": "https://astube-asdeveloper-default-rtdb.firebaseio.com",
  "port": 5000,
  "cache_hours": 5
}
EOF
echo "   ✅ config.json created"
echo ""

# ── Verify installations ──────────────────────────────────────
echo "🔍 Verifying installations..."

check() {
  if command -v "$1" &>/dev/null || python -c "import $2" &>/dev/null 2>&1; then
    echo "   ✅ $3"
  else
    echo "   ❌ $3 — FAILED (try running setup.sh again)"
  fi
}

python -c "import flask"      &>/dev/null && echo "   ✅ Flask" || echo "   ❌ Flask MISSING"
python -c "import flask_cors" &>/dev/null && echo "   ✅ Flask-CORS" || echo "   ❌ Flask-CORS MISSING"
python -c "import requests"   &>/dev/null && echo "   ✅ requests" || echo "   ❌ requests MISSING"
python -c "import yt_dlp"     &>/dev/null && echo "   ✅ yt-dlp" || echo "   ❌ yt-dlp MISSING"
command -v cloudflared        &>/dev/null && echo "   ✅ cloudflared" || echo "   ❌ cloudflared MISSING"

echo ""
echo "╔══════════════════════════════════════╗"
echo "║  ✅ Setup complete!                  ║"
echo "║                                      ║"
echo "║  Start the server:                   ║"
echo "║  bash start.sh                       ║"
echo "╚══════════════════════════════════════╝"
echo ""
