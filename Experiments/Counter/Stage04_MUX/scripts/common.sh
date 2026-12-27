#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
need_message() {
  grep -Fx -- "$2" "$1"
}
require_prepared() {
  test -f reports/prepared.ok
  sha256sum -c --quiet reference/mux_sources.sha256
  sha256sum -c --quiet reference/external_inputs.sha256
}
