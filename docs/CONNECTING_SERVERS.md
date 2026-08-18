# Connecting CS2 servers (MatchZy)

Your Tournament Box drives CS2 game servers over **RCON**, and the servers report
match events and stats back to the box over **HTTP**. This guide gets a server
talking to the box.

You'll do this once per server.

---

## 1. Prepare the CS2 server

Each server needs the **MatchZy** plugin, which implements the Get5 web API that
this panel speaks.

1. Install, in order (follow MatchZy's own docs — they're the source of truth):
   - [Metamod:Source](https://www.sourcemm.net/)
   - [CounterStrikeSharp](https://docs.cssharp.dev/)
   - [MatchZy](https://shobhit-pathak.github.io/MatchZy/getting-started/installation/)

2. Enable RCON on the server. In your server config (e.g. `autoexec.cfg` or the
   command line), set a strong RCON password:

   ```
   rcon_password "a-strong-rcon-password"
   ```

3. Make sure the box can reach the server's **game port** (default `27015`,
   TCP+UDP) — this is the port RCON uses. If the server is behind a firewall,
   allow the box's IP.

4. Make sure the **server can reach the box** at your `HOST_URL` (the address you
   set during setup). On the same LAN this normally just works. The server posts
   stats to `HOST_URL/api/...`, so if the box is on `http://192.168.1.50`, the
   server must be able to open that URL.

> You do **not** need to hand-edit any API key or URL on the server. The panel
> pushes the match config and API key to the server automatically over RCON when
> you load a match (`get5_loadmatch_url`).

---

## 2. Add the server in the web panel

1. Open the box in your browser and **log in with Steam** (you must be a super
   admin — the SteamID64 you entered during setup).
2. Go to the **Servers** page and click **Create / Add Server**.
3. Fill in:
   - **Display name** — anything, e.g. "Server 1 — Stage".
   - **IP / hostname** — the server's address *as seen from the box*.
   - **Port** — the game port (usually `27015`).
   - **RCON password** — the one you set above. (It's encrypted at rest using the
     `DBKEY` from your `.env`.)
   - **Public / owner** options — set as you like for a LAN.
4. Save. The panel immediately checks the server via RCON. A green / "available"
   status means MatchZy answered and the server is ready.

If it shows offline, jump to
[Troubleshooting → A server shows offline](TROUBLESHOOTING.md#a-server-shows-offline).

---

## 3. Run a match

1. Create teams (or let players join via the match page).
2. Create a **Match**, choose the server you added, set the map pool / veto
   settings, and start it.
3. The box loads the match onto the server over RCON. Players connect, MatchZy
   runs the veto/knife/match, and stats stream back to the box in real time.
4. When it's done, demos (if `UPLOAD_DEMOS=true`) and stats are stored on the box.

---

## How it fits together

```
Panel (you)                Box (G5API)                 CS2 server (MatchZy)
    │  create match            │                              │
    │─────────────────────────▶│                              │
    │                          │  RCON: get5_loadmatch_url     │
    │                          │─────────────────────────────▶│
    │                          │                              │  pulls match
    │                          │◀─────────────────────────────│  config over HTTP
    │                          │                              │
    │                          │◀──── HTTP: match events ──────│  stats/demos
    │  live scoreboard         │      & stats                 │
    │◀─────────────────────────│                              │
```

- **RCON (box → server):** loading matches, knife/veto control, backups.
- **HTTP (server → box):** MatchZy posts events and stats to `HOST_URL/api`,
  authenticated with a per-match key the box set over RCON.

Both directions must work, which is why the box needs RCON access to the server
**and** the server needs HTTP access to the box.
