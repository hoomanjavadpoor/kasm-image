#!/usr/bin/env bash
set -eu

# Kasm uses the same hook to open URLs in an existing browser.
for arg in "$@"; do
    case "$arg" in
        --) break ;;
        -g|--go|-a|--assign)
            exec env -u WSTUNNEL_URL -u WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX \
                /dockerstartup/chrome_startup.sh "$@"
            ;;
    esac
done

if [[ -n "${DISABLE_CUSTOM_STARTUP:-}" && -z "${2:-}" ]]; then
    exit 0
fi

if [[ "${WSTUNNEL_URL:-}" != wss://?* || -z "${WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX:-}" ]]; then
    echo 'Set WSTUNNEL_URL (wss://) and WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX in the Kasm workspace environment.' >&2
    exit 1
fi

# Suppress client logs, which can include connection details.
env -u NO_COLOR RUST_LOG=off /usr/local/bin/wstunnel client --tls-verify-certificate \
    -L socks5://127.0.0.1:1080 "$WSTUNNEL_URL" &
tunnel_pid=$!

# Chrome keeps its managed SOCKS proxy even if the tunnel dies.
env -u WSTUNNEL_URL -u WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX \
    /dockerstartup/chrome_startup.sh "$@" &
chrome_pid=$!

cleanup() {
    kill "$tunnel_pid" "$chrome_pid" 2>/dev/null || true
    wait "$tunnel_pid" "$chrome_pid" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT

wait -n "$tunnel_pid" "$chrome_pid" || {
    echo 'Chrome startup or wstunnel exited. Check the Kasm workspace configuration.' >&2
    exit 1
}
