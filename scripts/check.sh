#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cargo fmt --manifest-path "$ROOT/route/Cargo.toml" -- --check
cargo test --manifest-path "$ROOT/route/Cargo.toml" --locked
cargo clippy --manifest-path "$ROOT/route/Cargo.toml" --all-targets --locked -- -D warnings
bash "$ROOT/scripts/check-route-architecture.sh"
bash "$ROOT/scripts/build.sh"
"$ROOT/scripts/petal.sh" check
