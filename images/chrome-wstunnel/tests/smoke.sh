#!/usr/bin/env bash
set -euo pipefail

test_dir=$(cd "$(dirname "$0")" && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT

openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=Kasm Smoke CA' \
    -keyout "$fixture/ca.key" -out "$fixture/ca.pem" 2>/dev/null
openssl req -new -newkey rsa:2048 -nodes -subj '/CN=localhost' \
    -keyout "$fixture/server.key" -out "$fixture/server.csr" 2>/dev/null
printf 'subjectAltName=DNS:localhost\nextendedKeyUsage=serverAuth\n' > "$fixture/server.ext"
openssl x509 -req -in "$fixture/server.csr" -CA "$fixture/ca.pem" -CAkey "$fixture/ca.key" \
    -CAcreateserial -days 1 -extfile "$fixture/server.ext" -out "$fixture/server.pem" 2>/dev/null

mkdir "$fixture/origin"
printf 'kasm-runtime-tunnel-ok\n' > "$fixture/origin/marker.html"
chmod 0755 "$fixture"
chmod 0644 "$fixture/server.key"

docker run --rm --network none \
    --env WSTUNNEL_URL=wss://localhost:18390 \
    --env WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX=smoke-runtime-only \
    --mount "type=bind,src=$fixture,dst=/fixture,readonly" \
    --mount "type=bind,src=$test_dir/container.sh,dst=/smoke.sh,readonly" \
    --entrypoint /bin/bash "$1" /smoke.sh
