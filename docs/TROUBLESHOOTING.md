# Troubleshooting

First, look at the logs — they answer most questions:

```bash
docker compose logs -f g5api     # backend (auth, DB, RCON, matches)
docker compose logs -f g5v       # frontend
docker compose logs -f proxy     # nginx reverse proxy
docker compose ps                # is everything running / healthy?
```

---

## The stack won't start

### `g5api` keeps restarting on first boot
The very first start runs database migrations, and the API waits for MariaDB.
Give it a minute. If it's still looping after a few minutes:

- Check the DB is healthy: `docker compose ps` (db should say `healthy`).
- Look for errors: `docker compose logs g5api | tail -50`.
- A common cause is a half-initialised database from an earlier failed run. If
  you have no data to lose, reset it:
  ```bash
  docker compose down -v      # ⚠️ deletes the database and redis volumes
  docker compose up -d
  ```

### `port is already allocated` / port 80 in use
Something else on the host uses port 80. Change the web port:

```bash
# in .env
HTTP_PORT=8080
```
Then `docker compose up -d` and use `http://<box>:8080`. Remember to update
`HOST_URL` to include the port too, and restart so the API picks it up.

---

## I can't log in with Steam

Steam login depends on `HOST_URL`, `STEAM_API_KEY`, and everyone reaching the box
at the **same** address.

- **`HOST_URL` must be the address you actually open in the browser.** If you set
  `HOST_URL=http://192.168.1.50` you must browse to `http://192.168.1.50` — not
  `localhost`, not a different IP. The Steam return URL is built from `HOST_URL`,
  so a mismatch breaks the round-trip.
- Changed `HOST_URL`? Apply it: `docker compose up -d` (recreates the API with
  the new value).
- **Bad/empty Steam API key** → check `STEAM_API_KEY` in `.env`. Get a key at
  <https://steamcommunity.com/dev/apikey>.
- **You log in but have no admin powers** → your SteamID64 must be in
  `SUPER_ADMINS` in `.env`. Confirm the number at <https://steamid.io> (use the
  17-digit `steamID64`), fix `.env`, then `docker compose up -d`.

---

## A server shows offline

The panel reaches servers over **RCON on the game port**. If a server you added
shows offline/unavailable:

1. **RCON password** — make sure it matches `rcon_password` on the server exactly.
2. **Reachability** — from the box, the server's IP:port must be open. Test:
   ```bash
   docker compose exec g5api sh -c "nc -vz <server-ip> 27015"
   ```
3. **MatchZy loaded** — the server must actually be running MatchZy (the panel
   calls `get5_web_available` / `get5_status`). Check the CS2 server console for
   MatchZy load messages.
4. **Server → box** — MatchZy also needs to reach the box at `HOST_URL/api`. If
   the server can't open that URL, matches load but stats never come back.

---

## Demos aren't being saved

- `UPLOAD_DEMOS=true` must be set in `.env`.
- Demos land in `./data/public` on the box. Make sure that folder is writable by
  Docker (it's created automatically on first run).
- Large demos need the proxy to accept large uploads — this repo already sets
  `client_max_body_size 512M` in `reverse-proxy/nginx.conf`. Raise it there if
  you run very long matches.

---

## Running behind HTTPS

The default stack serves plain HTTP, which is fine on a trusted LAN. To expose it
safely (or if a browser/Steam requires HTTPS), put a TLS-terminating proxy in
front and set `HOST_URL=https://your-domain`:

- **[Caddy](https://caddyserver.com/)** — easiest; automatic certificates. Point
  it at the box's `HTTP_PORT` and reverse-proxy everything.
- **Cloudflare Tunnel** — no open ports needed.
- **nginx/Traefik** with your own certs.

Whatever you use, terminate TLS in front, forward to the Tournament Box proxy,
and make sure `HOST_URL` matches the public HTTPS address exactly (then
`docker compose up -d`).

---

## Starting completely fresh

```bash
docker compose down -v      # ⚠️ removes database + redis volumes (deletes all data)
rm -rf data/                # ⚠️ removes stored demos/uploads
./setup.sh                  # reconfigure from scratch
```

---

## Still stuck?

- Confirm which piece is failing with `docker compose ps` and the per-service
  logs above.
- Issues that are really about the app itself (not this packaging) may be better
  reported upstream at [G5API](https://github.com/PhlexPlexico/G5API/issues) or
  [G5V](https://github.com/PhlexPlexico/G5V/issues).
- Otherwise, open an issue on this repo with your `docker compose ps` output and
  the relevant logs (redact secrets!).
