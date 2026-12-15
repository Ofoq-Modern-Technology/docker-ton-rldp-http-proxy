# TON HTTP Proxy (Docker)

Dockerized [Tonutils-Proxy](https://github.com/xssnick/Tonutils-Proxy), an HTTP proxy that opens `.ton` websites over the TON network. Point your browser or any HTTP client at it and browse TON Sites (e.g. `http://foundation.ton`) like normal websites.

**Docker Hub:** [tonnamespace/rldp-http-proxy](https://hub.docker.com/r/tonnamespace/rldp-http-proxy)

> **Why Tonutils-Proxy?** The `rldp-http-proxy` binary was removed from the main [ton-blockchain/ton](https://github.com/ton-blockchain/ton) releases. The TON team now points to Tonutils-Proxy for browsing TON Sites, so this image uses it. It needs no ADNL keys, no public IP and no open UDP port.

---

## How It Works

The container runs `tonutils-proxy`. On start it fetches the TON network config, resolves `.ton` domains through TON DNS, finds the site in the TON DHT and loads it over RLDP. It exposes a normal HTTP proxy on port `8080`.

Regular `http://` websites pass through too, unless you set `NO_HTTP=true`.

---

## Quick Start

### Docker Compose

```bash
git clone https://github.com/Ofoq-Modern-Technology/docker-ton-rldp-http-proxy.git
cd docker-ton-rldp-http-proxy
docker compose up -d
docker compose logs -f
```

### Docker Run

```bash
docker run -d --name ton-proxy -p 8080:8080 --restart unless-stopped tonnamespace/rldp-http-proxy:latest
```

### Check It Works

```bash
curl -x localhost:8080 http://foundation.ton
```

If you get HTML back, the proxy is working. A `502` with "value is not found in DHT" means that site is offline right now; try another `.ton` site.

---

## Browse `.ton` Sites in Your Browser (Windows)

1. Open the Start menu and search for **"Proxy settings"**:

   ![Search for Proxy settings in Windows Start menu](https://hebbkx1anhila5yf.public.blob.vercel-storage.com/image-sxERzWMQSpxltRwqGCXzXaeZsoz10E.png)

2. Under **Manual proxy setup**:
   - Turn **"Use a proxy server"** on
   - **Address**: `127.0.0.1` if the proxy runs on the same machine, otherwise your server's IP
   - **Port**: `8080`
   - Tick **"Don't use the proxy server for local (intranet) addresses"**
   - Click **Save**

   ![Windows Manual Proxy Setup showing address and port 8080](https://hebbkx1anhila5yf.public.blob.vercel-storage.com/image-BKLhsRfSU60uTxAxX04v7p9HbjdhIM.png)

3. Open any `.ton` website in your browser:

   ![A TON Site loaded in Chrome through the TON proxy](https://hebbkx1anhila5yf.public.blob.vercel-storage.com/image-CRgGoo9Z73aUGSI8pVaO7F3Jc7zFn2.png)

> **Note:** While the Windows proxy is on, all your HTTP traffic goes through it. Turn it off when you're not browsing `.ton` sites if you notice slowdowns.

> **Security:** if you run the proxy on a public server, don't leave port `8080` open to the whole internet; anyone could use it as an open proxy. Restrict it with a firewall to your own IP, or set `NO_HTTP=true`.

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `PORT` | `8080` | Proxy port inside the container |
| `LISTEN_IP` | `0.0.0.0` | Listen address inside the container |
| `VERBOSITY` | `2` | Log level (number) |
| `NO_HTTP` | `false` | `true` = only proxy `.ton` sites, block ordinary HTTP |
| `CONFIG_PATH` | `/ton-proxy/global.config.json` | Optional custom TON network config. If the file isn't there, the default config is fetched automatically |

### Proxy identity

On first start the proxy writes `/ton-proxy/config.json` with its generated keys and settings. A new container generates a new one, which is fine for browsing. To keep the same identity across restarts, mount a folder:

```yaml
    volumes:
      - ./data:/ton-proxy
```

### Custom liteservers (optional)

If the default liteservers are slow or unreliable, use your own config:

1. Register at [tonconsole.com](https://tonconsole.com) → **TON API** → **Liteservers** and download the `global.config.json`
2. Put it next to `docker-compose.yml` and uncomment the `volumes` lines:

```yaml
    volumes:
      - ./global.config.json:/ton-proxy/global.config.json:ro
```

| tonconsole plan | Rate limit | Best for |
|-----------------|-----------|----------|
| Free | 1 request/sec | Personal use |
| Lite | 50 requests/sec | Sharing the proxy with others |

---

## Ports

| Port | Protocol | Description |
|------|----------|-------------|
| `8080` | TCP | HTTP proxy endpoint |

---

## Image Builds

GitHub Actions builds the image on every push to `main` and on `v*` tags. Each build downloads the **newest Tonutils-Proxy release**, so re-running the workflow (Actions → *Build and Push Docker Image* → *Run workflow*) updates the image to the latest binary.

The image is `linux/amd64` only, because Tonutils-Proxy publishes no Linux ARM binary.

Build locally:

```bash
docker build -t ton-proxy .
# or pin a version
docker build --build-arg TONUTILS_PROXY_VERSION=v1.8.3 -t ton-proxy .
```

---

## Related: Host a Website on the TON Network

To **serve your own website as a `.ton` site**, use the companion image:

- **Docker Hub:** [tonnamespace/reverse-proxy](https://hub.docker.com/r/tonnamespace/reverse-proxy)
- **GitHub:** [Ofoq-Modern-Technology/docker-ton-reverse-proxy](https://github.com/Ofoq-Modern-Technology/docker-ton-reverse-proxy)

| Project | Purpose |
|---------|---------|
| **docker-ton-rldp-http-proxy** (this repo) | Browse `.ton` websites (forward HTTP proxy) |
| **docker-ton-reverse-proxy** | Host `.ton` websites (reverse proxy for your backend) |

---

## License

This project packages [Tonutils-Proxy](https://github.com/xssnick/Tonutils-Proxy). See that repository for licensing details.
