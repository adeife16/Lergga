#!/usr/bin/env bash
set -euo pipefail

: "${BASE_URL:=http://localhost:4000}"

live="$(curl --fail --silent --show-error "$BASE_URL/health/live")"
ready="$(curl --fail --silent --show-error "$BASE_URL/health/ready")"
printf 'live=%s\nready=%s\n' "$live" "$ready"
