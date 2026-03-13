#!/usr/bin/env python3
# ================================================================
# ASTUBE - Save Tunnel URL to Firebase
# Called automatically by start.sh when tunnel starts
# Usage: python save_url.py "https://abc-xyz.trycloudflare.com"
# ================================================================

import sys
import json
import requests

def save_url(tunnel_url):
    # Load config
    try:
        with open('config.json') as f:
            config = json.load(f)
    except FileNotFoundError:
        print('❌ config.json not found. Run: bash setup.sh')
        return False

    firebase_db_url = config.get('firebase_db_url', '').rstrip('/')
    if not firebase_db_url or 'YOUR_PROJECT' in firebase_db_url:
        print('❌ firebase_db_url not set in config.json')
        return False

    endpoint = f'{firebase_db_url}/config/backendUrl.json'

    try:
        response = requests.put(
            endpoint,
            json=tunnel_url,
            timeout=10
        )

        if response.status_code == 200:
            print(f'✅ Saved to Firebase: {tunnel_url}')
            return True
        else:
            print(f'❌ Firebase error {response.status_code}: {response.text}')
            return False

    except requests.exceptions.ConnectionError:
        print('❌ No internet connection')
        return False
    except Exception as e:
        print(f'❌ Error saving URL: {e}')
        return False


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('Usage: python save_url.py <tunnel_url>')
        sys.exit(1)

    url = sys.argv[1].strip()

    if not url.startswith('https://'):
        print(f'❌ Invalid URL (must start with https://): {url}')
        sys.exit(1)

    success = save_url(url)
    sys.exit(0 if success else 1)
