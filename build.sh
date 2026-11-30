#!/bin/sh
set -e

# 1. Install Rust and the WebAssembly target
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --target wasm32-unknown-unknown
export PATH="$HOME/.cargo/bin:$PATH"

# 2. Older worker-build that still accepts worker 0.5.0
cargo install -q "worker-build@^0.1"

# 3. Require wasm-bindgen 0.2.105, the version worker-build uses
cat >> Cargo.toml <<'EOF'

[target.'cfg(all())'.dependencies]
wasm-bindgen = "=0.2.105"
EOF

# 4. Remove the wasm-bindgen family from the lockfile so they re-resolve together
awk -v RS= -v ORS='\n\n' '
  $0 ~ /^\[\[package\]\]\nname = "(wasm-bindgen|wasm-bindgen-macro|wasm-bindgen-macro-support|wasm-bindgen-backend|wasm-bindgen-shared|wasm-bindgen-futures|js-sys|web-sys)"\n/ { next }
  { print }
' Cargo.lock > Cargo.lock.new
mv Cargo.lock.new Cargo.lock

# 5. Build
worker-build --release
