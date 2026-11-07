#!/usr/bin/env bash
# Stop then remove Docker containers, or tear down a Compose project.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  docker-remove.sh [--volumes] <container>...
  docker-remove.sh --compose [--volumes] [compose-file]
  docker-remove.sh --images

Stop running targets, then remove them.
  --compose   Tear down the Compose project (docker compose down)
  --volumes   Also remove anonymous/named volumes attached to the tear-down
  --images    Force-remove all local images: docker rmi -f $(docker images -q)
  -h, --help  Show this help
EOF
}

COMPOSE=0
VOLUMES=0
IMAGES=0
TARGETS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --compose) COMPOSE=1; shift ;;
    --volumes) VOLUMES=1; shift ;;
    --images) IMAGES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *) TARGETS+=("$1"); shift ;;
  esac
done

while [[ $# -gt 0 ]]; do
  TARGETS+=("$1")
  shift
done

if ! command -v docker >/dev/null 2>&1; then
  echo "docker not found on PATH" >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "Docker daemon is unreachable" >&2
  exit 1
fi

find_compose_file() {
  local candidates=(compose.yaml compose.yml docker-compose.yml docker-compose.yaml)
  local f
  for f in "${candidates[@]}"; do
    if [[ -f "$f" ]]; then
      echo "$f"
      return 0
    fi
  done
  return 1
}

if [[ "$IMAGES" -eq 1 ]]; then
  if [[ "$COMPOSE" -eq 1 || "$VOLUMES" -eq 1 || ${#TARGETS[@]} -gt 0 ]]; then
    echo "--images cannot be combined with other targets or flags" >&2
    exit 2
  fi
  ids="$(docker images -q)"
  if [[ -z "$ids" ]]; then
    echo "No images to remove."
    exit 0
  fi
  echo "Force-removing all local images..."
  # Intentionally matches: docker rmi -f $(docker images -q)
  # shellcheck disable=SC2046
  docker rmi -f $(docker images -q)
  echo "Done."
  exit 0
fi

if [[ "$COMPOSE" -eq 1 ]]; then
  compose_file=""
  if [[ ${#TARGETS[@]} -gt 0 ]]; then
    compose_file="${TARGETS[0]}"
    if [[ ${#TARGETS[@]} -gt 1 ]]; then
      echo "Compose mode accepts at most one compose-file path" >&2
      exit 2
    fi
    if [[ ! -f "$compose_file" ]]; then
      echo "Compose file not found: $compose_file" >&2
      exit 1
    fi
  else
    if ! compose_file="$(find_compose_file)"; then
      echo "No compose file found in $(pwd). Pass a path after --compose." >&2
      exit 1
    fi
  fi

  down_args=(compose -f "$compose_file" down)
  if [[ "$VOLUMES" -eq 1 ]]; then
    down_args+=(-v)
  fi

  echo "Tearing down Compose project: $compose_file"
  docker "${down_args[@]}"
  echo "Done."
  exit 0
fi

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  echo "No containers specified." >&2
  usage >&2
  exit 2
fi

stopped=()
removed=()
missing=()
failed=()

for c in "${TARGETS[@]}"; do
  if ! docker container inspect "$c" >/dev/null 2>&1; then
    missing+=("$c")
    echo "Missing: $c"
    continue
  fi

  state="$(docker inspect -f '{{.State.Status}}' "$c" 2>/dev/null || true)"
  if [[ "$state" == "running" || "$state" == "paused" || "$state" == "restarting" ]]; then
    if docker stop "$c" >/dev/null; then
      stopped+=("$c")
      echo "Stopped: $c"
    else
      failed+=("$c")
      echo "Failed to stop: $c" >&2
      continue
    fi
  else
    echo "Already stopped: $c ($state)"
  fi

  rm_args=(rm)
  if [[ "$VOLUMES" -eq 1 ]]; then
    rm_args+=(-v)
  fi
  rm_args+=("$c")

  if docker "${rm_args[@]}" >/dev/null; then
    removed+=("$c")
    echo "Removed: $c"
  else
    failed+=("$c")
    echo "Failed to remove: $c" >&2
  fi
done

echo "---"
echo "Stopped: ${#stopped[@]}"
echo "Removed: ${#removed[@]}"
echo "Missing: ${#missing[@]}"
echo "Failed:  ${#failed[@]}"

if [[ ${#failed[@]} -gt 0 ]]; then
  exit 1
fi
