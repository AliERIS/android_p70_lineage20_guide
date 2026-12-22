#!/usr/bin/env bash
set -euo pipefail

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec podman run --rm --userns=keep-id \
  -w /los20 \
  -v "$BASE/los20:/los20:Z" \
  -v "$BASE/device/lenovo/p70:/los20/device/lenovo/p70:Z" \
  -v "$BASE/vendor/lenovo/p70:/los20/vendor/lenovo/p70:Z" \
  -v "$BASE/hardware/lenovo/p70:/los20/hardware/lenovo/p70:Z" \
  -v "$BASE/kernel:/los20/kernel/lenovo/p70:Z" \
  -v "$BASE/ccache:/ccache:Z" \
  los20-builder bash -lc "$*"
