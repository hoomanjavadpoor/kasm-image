#!/usr/bin/env bash
set -euo pipefail

test "$(id -u)" = 1000
/usr/local/bin/wstunnel --version
test -x /dockerstartup/chrome_startup.sh
if env -u WSTUNNEL_URL -u WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX /dockerstartup/custom_startup.sh; then
    echo 'Startup unexpectedly accepted missing settings' >&2
    exit 1
fi

export HOME="$(mktemp -d)"
export SSL_CERT_FILE=/fixture/ca.pem
unset HTTP_PROXY HTTPS_PROXY ALL_PROXY http_proxy https_proxy all_proxy NO_COLOR

python3 -m http.server 18389 -b 127.0.0.1 -d /fixture/origin >/tmp/origin.log 2>&1 &
origin_pid=$!
RUST_LOG=off /usr/local/bin/wstunnel server --tls-certificate /fixture/server.pem \
    --tls-private-key /fixture/server.key --restrict-to 127.0.0.1:18389 \
    --restrict-http-upgrade-path-prefix smoke-runtime-only wss://127.0.0.1:18390 >/tmp/server.log 2>&1 &
server_pid=$!
/dockerstartup/custom_startup.sh >/tmp/kasm-hook.log 2>&1 &
hook_pid=$!
trap 'kill "$hook_pid" "$server_pid" "$origin_pid" 2>/dev/null || true' EXIT

origin=http://127.0.0.1:18389/marker.html
for _ in {1..20}; do
    if curl --silent --fail --max-time 1 --noproxy '' --socks5-hostname 127.0.0.1:1080 "$origin" >/tmp/proxy-marker; then
        break
    fi
    sleep .25
done
grep -Fx kasm-runtime-tunnel-ok /tmp/proxy-marker || {
    cat /tmp/kasm-hook.log /tmp/server.log
    exit 1
}

timeout 30s /opt/google/chrome/google-chrome --headless --disable-gpu --no-sandbox --disable-dev-shm-usage \
    --user-data-dir="$HOME/chrome-tunnel-on" --dump-dom "$origin" >/tmp/chrome-on.out 2>/tmp/chrome-on.log || {
    cat /tmp/chrome-on.log /tmp/kasm-hook.log
    exit 1
}
grep -q kasm-runtime-tunnel-ok /tmp/chrome-on.out || {
    cat /tmp/chrome-on.log /tmp/kasm-hook.log
    exit 1
}

kill "$hook_pid"
wait "$hook_pid" || test "$?" = 143
curl -fsS "$origin" | grep -Fx kasm-runtime-tunnel-ok
timeout 30s /opt/google/chrome/google-chrome --headless --disable-gpu --no-sandbox --disable-dev-shm-usage \
    --user-data-dir="$HOME/chrome-tunnel-off" --dump-dom "$origin" >/tmp/chrome-off.out 2>/tmp/chrome-off.log || true
grep -q ERR_PROXY_CONNECTION_FAILED /tmp/chrome-off.out /tmp/chrome-off.log || {
    cat /tmp/chrome-off.log
    exit 1
}
echo 'Chrome reached the origin through wstunnel and failed closed when the tunnel stopped.'
