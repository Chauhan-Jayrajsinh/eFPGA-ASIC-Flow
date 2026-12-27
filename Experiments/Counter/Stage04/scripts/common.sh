#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

# Same Yosys version as the reference experiment; mount the parent so
# the frozen Stage 03 checkpoint is visible inside Docker.
choose_yosys() {
  local requested_workdir="${1:-$PWD}"
  [[ "$requested_workdir" == "$PWD" || "$requested_workdir" == "$PWD/"* ]] || return 1
  local relative_workdir="${requested_workdir#"$PWD"}"
  if command -v yosys >/dev/null && [[ "$(yosys -V)" == *"0.68+153 (git sha1 e0bf46ebc,"* ]]; then
    YOSYS=(yosys)
    YOSYS_ID=native
  else
    local image
    image=$(<reference/docker_image_id.txt)
    docker image inspect "$image" >/dev/null
    YOSYS=(docker run --rm --user "$(id -u):$(id -g)"
      -v "$(dirname "$PWD"):/work" -w "/work/$(basename "$PWD")$relative_workdir"
      --entrypoint yosys "$image")
    YOSYS_ID=$image
  fi
  local version
  version=$("${YOSYS[@]}" -V)
  [[ "$version" == *"0.68+153 (git sha1 e0bf46ebc,"* ]] ||
    { echo "ERROR: Reference Yosys version required." >&2; return 1; }
}

require_prepared() {
  test -f reports/prepared.ok || { echo "ERROR: Run prepare.sh first." >&2; return 1; }
}

need_message() {
  grep -Fx "$2" "$1"
}
