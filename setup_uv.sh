#!/usr/bin/env bash
set -euo pipefail

echo "Ensuring uv is installed..."
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

# Optional: ensure & pin a project Python (recommended for reproducibility)
uv python install 3.12
uv python pin 3.12

echo "Syncing Python deps from requirements.txt (fast, no manual venvs)..."
uv sync   # pip-compatible fast installer via uv :contentReference[oaicite:3]{index=3}

# Create .env if missing (kept from your script)
if [ ! -f ".env" ]; then
  echo "Creating .env file..."
  cat > .env << 'EOL'
# Google OAuth credentials
GOOGLE_CLIENT_ID=your_google_client_id_here

# Application secrets
SECRET_KEY=$(python - <<'PY'
import secrets; print(secrets.token_hex(32))
PY
)
JWT_SECRET_KEY=$(python - <<'PY'
import secrets; print(secrets.token_hex(32))
PY
)

# Database configuration
MYSQL_HOST=localhost
MYSQL_PORT=3306
MYSQL_USER=root
MYSQL_PASSWORD=your_mysql_password
MYSQL_DATABASE=learnai

# Database Pool Configuration
DB_POOL_SIZE=10
DB_POOL_TIMEOUT=30
DB_POOL_RECYCLE=1800
DB_MAX_OVERFLOW=20
EOL
  echo ".env created. Update GOOGLE_CLIENT_ID and MYSQL_PASSWORD."
fi

echo "Done! Run the app with: uv run python app.py"
