# kasm-image

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Ten ready-to-use [Kasm Workspaces](https://kasmweb.com/) single-app images, rebuilt daily and published to the GitHub Container Registry. Add them to any Kasm deployment in seconds via the built-in registry.

## Available workspaces

| Workspace | What's inside |
|-----------|---------------|
| **Lens + Cloud CLIs** | Lens Desktop Kubernetes IDE · kubectl · Helm · Azure CLI · AWS CLI · Google Cloud CLI · GitHub CLI |
| **FreeLens + Cloud CLIs** | FreeLens (open-source K8s IDE) · kubectl · Helm · Azure CLI · AWS CLI · Google Cloud CLI · GitHub CLI |
| **OpenAI Codex CLI** | Codex CLI in xterm · GitHub CLI |
| **Bruno** | Bruno open-source API client for exploring and testing APIs |
| **Google Antigravity** | Google Antigravity Hub desktop app |
| **Claude Code** | Anthropic Claude Code CLI in an xterm terminal — run `claude` to start |
| **Warp + Cloud CLIs** | Warp Terminal · Azure CLI · AWS CLI · Google Cloud CLI · GitHub CLI · kubectl |
| **AnyDesk** | AnyDesk remote desktop client |
| **Tor Browser** | Official Tor Browser with the Safest security level enabled |
| **Chrome + wstunnel** | Google Chrome with a SOCKS5 proxy through a wstunnel client |

> The original nine images ship with **Go** (latest stable) and **Python 3** with pip/venv.

All images are tagged `rolling-daily` and rebuilt every night at 02:00 UTC. Chrome + wstunnel uses `kasmweb/chrome:1.19.0-rolling-daily`. The other workspaces use `kasmweb/core-ubuntu-jammy:1.19.0-rolling-daily`.

---

## Option 1 — Kasm Registry (recommended)

Add the entire collection to Kasm in one step.

1. In the Kasm admin UI go to **Admin → Registries → Add Registry**.
2. Set the registry URL to:
   ```
   https://hoomanjavadpoor.github.io/kasm-image/
   ```
   > Kasm auto-discovers the schema version — add the base URL above (without `/1.1/`).
3. Click **Save**. All ten workspaces will appear under **Workspaces → Add Workspace → From Registry**.


---

## Option 2 — Add a single image manually

1. Go to **Admin → Workspaces → Add Workspace**.
2. Set **Workspace Type** to `Container`.
3. Paste the GHCR image tag:

   | Workspace | Docker image |
   |-----------|-------------|
   | Lens + Cloud CLIs | `ghcr.io/hoomanjavadpoor/kasm-lens-cloudcli:rolling-daily` |
   | FreeLens + Cloud CLIs | `ghcr.io/hoomanjavadpoor/kasm-freelens-cloudcli:rolling-daily` |
   | OpenAI Codex CLI | `ghcr.io/hoomanjavadpoor/kasm-codex:rolling-daily` |
   | Bruno | `ghcr.io/hoomanjavadpoor/kasm-bruno:rolling-daily` |
   | Google Antigravity | `ghcr.io/hoomanjavadpoor/kasm-antigravity:rolling-daily` |
   | Claude Code | `ghcr.io/hoomanjavadpoor/kasm-claude-code:rolling-daily` |
   | Warp + Cloud CLIs | `ghcr.io/hoomanjavadpoor/kasm-warp-cloudcli:rolling-daily` |
   | AnyDesk | `ghcr.io/hoomanjavadpoor/kasm-anydesk:rolling-daily` |
   | Tor Browser | `ghcr.io/hoomanjavadpoor/kasm-tor-browser:rolling-daily` |
   | Chrome + wstunnel | `ghcr.io/hoomanjavadpoor/kasm-chrome-wstunnel:rolling-daily` |

4. For Chrome + wstunnel, configure the [runtime environment](#chrome--wstunnel-runtime-configuration). Click **Save**.

---

## Notes

### Codex — API key
The Codex workspace opens an xterm terminal. Set your OpenAI API key inside the session before running `codex`:
```bash
export OPENAI_API_KEY="sk-..."
```
Use Kasm [Workspace Environment Variables](https://www.kasmweb.com/docs/latest/how_to/persistent_data.html) or a launch form to inject it automatically.

### Warp Terminal — GPU rendering
Warp uses GPU-accelerated rendering. If the session fails to start or shows a blank window, add `--disable-gpu` to the **Docker Run Config Override → Environment** in the workspace settings:
```
APP_ARGS=--disable-gpu
```

### Tor Browser — privacy limitations
The Tor Browser image downloads the latest stable Linux release during each daily build and verifies its official signing-key fingerprint and archive signature. It keeps Tor Browser's built-in protections, enables the Safest security level, and does not install extensions or maximize the browser window. Browser traffic is routed through Tor, but this cannot guarantee anonymity: your Kasm host/network can still identify your connection to the workspace, and logging into personal accounts or sharing identifying information can reveal who you are. See the [Tor Project's safety guidance](https://support.torproject.org/faq/staying-anonymous/).

### Chrome + wstunnel runtime configuration

In **Admin → Workspaces → Chrome + wstunnel → Docker Run Config Override**, add the following JSON and replace the example values in Kasm. Launch a new session after saving.

```json
{
  "environment": {
    "WSTUNNEL_URL": "wss://tunnel.example.invalid",
    "WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX": "REPLACE_WITH_SERVER_PREFIX"
  }
}
```

Kasm supplies both values when it creates the session. Keep your real values in your Kasm deployment. The wstunnel client verifies the server's TLS certificate and listens on `127.0.0.1:1080` inside the session. Chrome uses that SOCKS5 listener through a managed policy. If the tunnel is down, proxied Chrome requests fail. Kasm's session connection and other container traffic use their normal network paths.

### GHCR visibility
All images are published as **public** packages on GHCR. No authentication is needed to pull them.


---

## License

The Dockerfiles, scripts, and configuration files in this repository are released under the [MIT License](LICENSE) — you are free to use, copy, modify, merge, publish, distribute, sublicense, or sell them.

## Disclaimer

This repository **automates the download and installation of third-party software** inside container images. It does not redistribute, repackage, or claim ownership of any of those applications. Each application is subject to its own license and terms of service:

| Application | License / Terms |
|-------------|----------------|
| Lens Desktop | [Terms of Service](https://lenshq.io/legal/tos) — **requires a paid subscription** |
| FreeLens | [MIT](https://github.com/freelensapp/freelens/blob/main/LICENSE) |
| Warp Terminal | [Terms of Service](https://www.warp.dev/terms-of-service) |
| AnyDesk | [Terms](https://anydesk.com/en/terms) |
| Tor Browser | [MPL 2.0](https://gitlab.torproject.org/tpo/applications/tor-browser/-/blob/main/LICENSE) |
| Bruno | [MIT](https://github.com/usebruno/bruno/blob/main/license.md) |
| OpenAI Codex CLI | [Terms of Use](https://openai.com/policies/terms-of-use) |
| Claude Code CLI | [Consumer Terms](https://www.anthropic.com/legal/consumer-terms) |
| Google Antigravity | Google applicable terms of service |
| Helm | [Apache 2.0](https://github.com/helm/helm/blob/main/LICENSE) |
| kubectl | [Apache 2.0](https://github.com/kubernetes/kubectl/blob/master/LICENSE) |
| Azure CLI | [MIT](https://aka.ms/azure-cli-license) |
| AWS CLI v2 | [Apache 2.0](https://github.com/aws/aws-cli/blob/develop/LICENSE.txt) |
| Google Cloud CLI | [Terms](https://cloud.google.com/terms) |
| GitHub CLI | [MIT](https://github.com/cli/cli/blob/trunk/LICENSE) |

**By pulling or running these images you agree to the terms of each included application.**

All product names, logos, and trademarks are the property of their respective owners. This project is not affiliated with, endorsed by, or sponsored by any of the vendors listed above.
