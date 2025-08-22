#!/usr/bin/env bash
set -euo pipefail

# Linux start script corresponding to start-retrieval-hello.bat
# Starts: FastAPI backend, Gradio UI, Vue frontend

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Paths (adjust if your layout differs) ---
API_DIR="/home/hsh/surf/api"
VUE_DIR="/home/hsh/surf/poster/surf-vue-project"

# Updated Gradio UI candidates with gradio_chat.py
GRADIO_UI_CANDIDATES=(
  "/home/hsh/surf/poster/gradio_chat.py"
  "/home/hsh/surf/poster/retrieval_demo.py"
)

# Function to check if a service is running on a specific port
check_service_health() {
  local port="$1"
  local service_name="$2"
  local max_attempts=30
  local attempt=1
  
  echo "    Checking ${service_name} health on port ${port}..."
  
  while [[ $attempt -le $max_attempts ]]; do
    if curl -s "http://127.0.0.1:${port}/" >/dev/null 2>&1 || \
       curl -s "http://localhost:${port}/" >/dev/null 2>&1; then
      echo "    ✓ ${service_name} is healthy on port ${port}"
      return 0
    fi
    
    echo "    Attempt ${attempt}/${max_attempts}: ${service_name} not ready yet..."
    sleep 2
    ((attempt++))
  done
  
  echo "    ✗ ${service_name} failed to start on port ${port} after ${max_attempts} attempts"
  return 1
}

start_process() {
  local title="$1"; shift
  local cmd=("$@")
  echo "[+] Starting ${title}..."
  nohup "${cmd[@]}" >/dev/null 2>&1 &
  echo "    ${title} started in background"
}

echo "Starting all services for SURF Retrieval System in sequence..."
echo

# 1) FastAPI Backend (检索后端api)
echo "=== Step 1: Starting FastAPI Backend ==="
if [[ -d "${API_DIR}" ]]; then
  pushd "${API_DIR}" >/dev/null
  start_process "FastAPI Backend" uvicorn main:app --reload --host 127.0.0.1 --port 8002
  popd >/dev/null
  
  if check_service_health "8002" "FastAPI Backend"; then
    echo "    FastAPI Backend started successfully at http://127.0.0.1:8002"
  else
    echo "[!] FastAPI Backend failed to start. Stopping execution."
    exit 1
  fi
else
  echo "[!] FastAPI directory not found: ${API_DIR}"
  exit 1
fi

echo

# 2) Retrieval Gradio (检索gradio)
echo "=== Step 2: Starting Retrieval Gradio ==="
RETRIEVAL_GRADIO="/home/hsh/surf/poster/retrieval_demo.py"
if [[ -f "${RETRIEVAL_GRADIO}" ]]; then
  start_process "Retrieval Gradio" python "${RETRIEVAL_GRADIO}"
  
  if check_service_health "7860" "Retrieval Gradio"; then
    echo "    Retrieval Gradio started successfully at http://127.0.0.1:7860"
  else
    echo "[!] Retrieval Gradio failed to start. Stopping execution."
    exit 1
  fi
else
  echo "[!] Retrieval Gradio not found: ${RETRIEVAL_GRADIO}"
  exit 1
fi

echo

# 3) Chat Gradio (问答gradio)
echo "=== Step 3: Starting Chat Gradio ==="
CHAT_GRADIO="/home/hsh/surf/poster/gradio_chat.py"
if [[ -f "${CHAT_GRADIO}" ]]; then
  start_process "Chat Gradio" python "${CHAT_GRADIO}"
  
  if check_service_health "7861" "Chat Gradio"; then
    echo "    Chat Gradio started successfully at http://127.0.0.1:7861"
  else
    echo "[!] Chat Gradio failed to start. Stopping execution."
    exit 1
  fi
else
  echo "[!] Chat Gradio not found: ${CHAT_GRADIO}"
  exit 1
fi

echo

# 4) Vue Frontend (vue前端)
echo "=== Step 4: Starting Vue Frontend ==="
if [[ -d "${VUE_DIR}" ]]; then
  pushd "${VUE_DIR}" >/dev/null
  # Ensure deps are installed if node_modules missing
  if [[ ! -d node_modules ]]; then
    echo "[i] Installing npm dependencies..."
    npm ci || npm install
  fi
  start_process "Vue Frontend" npm run serve -- --port 8080
  popd >/dev/null
  
  if check_service_health "8080" "Vue Frontend"; then
    echo "    Vue Frontend started successfully at http://localhost:8080"
  else
    echo "[!] Vue Frontend failed to start. Stopping execution."
    exit 1
  fi
else
  echo "[!] Vue project directory not found: ${VUE_DIR}"
  exit 1
fi

echo
echo "✓ All services started successfully!"
echo
echo "Service endpoints:"
echo "  - FastAPI Backend:    http://127.0.0.1:8002"
echo "  - Retrieval Gradio:   http://127.0.0.1:7860"
echo "  - Chat Gradio:        http://127.0.0.1:7861"
echo "  - Vue Frontend:       http://localhost:8080"



