#!/usr/bin/env bash
set -euo pipefail

MODEL="${1:-qwen3.5:0.8b}"

echo "=== Remote VM specs ==="
nproc
free -h | sed -n '1,2p'
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null || echo "GPU: none (CPU runtime)"

if ! command -v ollama >/dev/null 2>&1; then
  echo "=== Installing prerequisites (zstd, pciutils) ==="
  SUDO=""
  if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
  fi
  if ! command -v zstd >/dev/null 2>&1; then
    $SUDO apt-get update -qq
    DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq zstd pciutils
  fi
  echo "=== Installing Ollama ==="
  curl -fsSL https://ollama.com/install.sh | sh
fi

if ! pgrep -x ollama >/dev/null 2>&1; then
  echo "=== Starting Ollama daemon ==="
  nohup env OLLAMA_HOST=127.0.0.1:11434 OLLAMA_ORIGINS='*' OLLAMA_KEEP_ALIVE=1h ollama serve >/tmp/ollama.log 2>&1 </dev/null &
  disown || true
fi

echo "=== Waiting for Ollama API ==="
for i in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
    echo "Ollama is up!"
    break
  fi
  sleep 1
done

echo "=== Pulling model: ${MODEL} ==="
ollama pull "${MODEL}"

echo "=== Warming up model & CUDA JIT cache (one-time per fresh VM) ==="
curl -fsS http://127.0.0.1:11434/api/chat \
  -H "Content-Type: application/json" \
  -d "{\"model\":\"${MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}],\"stream\":false,\"think\":false,\"options\":{\"num_predict\":1}}" >/dev/null

echo "=== Available models ==="
ollama list
