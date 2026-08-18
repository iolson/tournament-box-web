# 🏆 Tournament Box

**A one-command, self-hosted web panel for running CS2 tournaments on your own hardware.**

Tournament Box bundles [G5V](https://github.com/PhlexPlexico/G5V) (the web
front-end) and [G5API](https://github.com/PhlexPlexico/G5API) (the back-end),
together with their database and cache, into a single Docker Compose stack that
you can stand up in minutes. Point it at your CS2 servers running the
[MatchZy](https://shobhit-pathak.github.io/MatchZy/) plugin and you have a
complete "tournament box" for LAN events: create matches, load them onto
servers, run knife rounds and vetoes, collect stats, and store demos — all from
a browser.

> This repo is **glue and packaging**. All the heavy lifting is done by
> [PhlexPlexico/G5V](https://github.com/PhlexPlexico/G5V) and
> [PhlexPlexico/G5API](https://github.com/PhlexPlexico/G5API) — please star and
> support those projects.

---

## What you get

```
                         ┌──────────────────────────────────────────┐
                         │           Tournament Box VM              │
   Browser ── http ────▶ │  ┌────────┐   /        ┌──────────┐      │
   (admins/players)      │  │ nginx  │──────────▶ │   G5V    │      │
                         │  │ proxy  │            │ frontend │      │
   CS2 servers ── http ─▶ │  │  :80   │  /api      └──────────┘      │
   (MatchZy stats)       │  │        │──────┐     ┌──────────┐      │
                         │  └────────┘      └───▶ │  G5API   │      │
                         │                        │ backend  │      │
                         │              ┌─────────┴────┬─────┘      │
                         │              ▼              ▼            │
                         │        ┌──────────┐   ┌──────────┐      │
                         │        │ MariaDB  │   │  Redis   │      │
                         │        └──────────┘   └──────────┘      │
                         └───────────────┬──────────────────────────┘
                                         │ RCON (outbound)
                                         ▼
                            ┌───────────────────────────┐
                            │  CS2 servers + MatchZy    │  (separate VMs/boxes)
                            └───────────────────────────┘
```

Five containers, one command, one config file.

---

## Requirements

- A **Linux machine or VM** (Ubuntu/Debian work great) that will be your box.
- **Docker Engine** + the **Docker Compose plugin**
  ([install guide](https://docs.docker.com/engine/install/)).
- A **Steam Web API key** — free, from <https://steamcommunity.com/dev/apikey>.
- Your **SteamID64** (so you can be the owner) — look it up at <https://steamid.io>.
- One or more **CS2 servers running MatchZy** that this box can reach over the
  network (see [docs/CONNECTING_SERVERS.md](docs/CONNECTING_SERVERS.md)).

Everything else (Node, MariaDB, Redis, nginx) runs inside containers — you don't
install any of it yourself.

---

## Quick start

```bash
git clone https://github.com/<your-user>/tournament-box-web.git
cd tournament-box-web
./setup.sh
```

`setup.sh` will:

1. Check Docker is installed and running.
2. Ask three things: the **address** people use to reach the box (it suggests
   your LAN IP), your **Steam API key**, and your **SteamID64**.
3. Generate all passwords and secrets for you and write them to `.env`.
4. Pull the images and start the stack.

When it finishes, open the URL it prints (e.g. `http://192.168.1.50`) and log in
with Steam. That's it. 🎉

> First boot runs database migrations and can take a minute or two. Watch it with
> `docker compose logs -f g5api` — you're ready when the API stops restarting.

### Prefer to do it by hand?

```bash
cp .env.example .env
nano .env            # fill in HOST_URL, STEAM_API_KEY, SUPER_ADMINS, and secrets
docker compose up -d
```

See `.env.example` for what every value means.

---

## Day-to-day

A `Makefile` wraps the common commands (all optional — `docker compose ...`
works too):

| Command         | What it does                                    |
| --------------- | ----------------------------------------------- |
| `make up`       | Start everything                                |
| `make down`     | Stop everything (data is kept)                  |
| `make logs`     | Follow all logs                                 |
| `make logs-api` | Follow just the backend (most useful for debug) |
| `make ps`       | Show service status                             |
| `make update`   | Pull the latest images and recreate containers  |
| `make backup`   | Dump the database to `backups/`                 |

---

## Connecting your CS2 servers

Once the panel is up, you add each CS2 server (IP, game port, RCON password) from
the **Servers** page in the web UI. The box talks to servers over RCON to load
matches, and servers post stats back to the box over HTTP.

Full walkthrough, including the MatchZy cvars you need:
**[docs/CONNECTING_SERVERS.md](docs/CONNECTING_SERVERS.md)**.

---

## Updating & backups

- **Update to the latest G5V/G5API:** `make update` (pulls `:latest` images and
  recreates the containers). Your data is preserved in Docker volumes.
- **Back up the database:** `make backup` writes a timestamped `.sql` dump to
  `backups/`. Demos live in `./data/public`.
- **Move to another box:** copy your `.env`, the `data/` folder, and a database
  dump.

---

## Data & where things live

| Data              | Location                                  |
| ----------------- | ----------------------------------------- |
| Database          | Docker volume `tournament-box_db_data`    |
| Redis cache       | Docker volume `tournament-box_redis_data` |
| Demos / uploads   | `./data/public` (bind mount)              |
| Your config       | `./.env` (**keep private, never commit**) |

---

## Security notes

- This stack is designed for a **trusted LAN**. It serves plain HTTP by default,
  which is fine inside a tournament network.
- **Do not expose it directly to the internet** without putting real HTTPS in
  front of it (a reverse proxy like Caddy or Cloudflare Tunnel). See
  [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md#running-behind-https).
- `.env` holds all your secrets and is git-ignored. Keep it that way.

---

## Notes & known limitations

- **Challonge integration is v1-only (currently non-functional for new keys).**
  The optional Challonge features (import a bracket as a Season, import teams, and
  auto-report match results back to the bracket) use Challonge's **v1 API**, which
  authenticates with a single API key from
  [challonge.com/settings/developer](https://challonge.com/settings/developer).
  Challonge is migrating everyone to the **v2 OAuth** flow (Client ID + Client
  Secret via [connect.challonge.com](https://connect.challonge.com)), which the
  upstream G5API/G5V **do not support yet**. Until upstream adds OAuth2, paste a
  **v1** API key if you still have one; the v2 Client ID/Secret will not work.
  Everything else in the panel is independent of Challonge — it's a fully optional
  feature.
- **Challonge needs internet.** It talks to `api.challonge.com`, so it won't work
  on a fully air-gapped LAN. Run brackets manually in that case.
- **The default map pool lives in the G5API image**, not in `.env`. Each user's
  map list is seeded from it on first Steam login; after that, edit maps per-user
  from the panel's Maps page.

## Troubleshooting

Common issues (can't log in, server shows offline, port already in use, etc.) are
covered in **[docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)**.

---

## Credits & license

- **[G5V](https://github.com/PhlexPlexico/G5V)** and
  **[G5API](https://github.com/PhlexPlexico/G5API)** by
  [PhlexPlexico](https://github.com/PhlexPlexico) — the actual application.
- **[MatchZy](https://github.com/shobhit-pathak/MatchZy)** by Shobhit Pathak —
  the CS2 server plugin.

This packaging repo is released under the [MIT License](LICENSE). G5V, G5API, and
MatchZy are covered by their own licenses.

Contributions welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).
