# Contributing

Thanks for helping make Tournament Box easier to run! 🎉

This repo is **packaging and glue** — Docker Compose, a setup script, an nginx
config, and docs — that wires together [G5V](https://github.com/PhlexPlexico/G5V)
and [G5API](https://github.com/PhlexPlexico/G5API). Bugs in the panel or API
itself should go to those upstream projects; this repo is about making the whole
thing trivial to stand up.

## Good contributions here

- Making setup simpler or more robust (`setup.sh`, `.env.example`).
- Compose/nginx fixes and sensible defaults.
- Clearer docs and troubleshooting entries.
- Support for more environments (distros, arm64, HTTPS front-ends).

## Before you open a PR

1. **Validate the compose file** renders with a sample env:
   ```bash
   cp .env.example .env      # fill in dummy values
   docker compose config     # must succeed with no errors
   ```
2. **Do a real run if you can.** Bring the stack up, log in with Steam, and
   confirm nothing you changed broke the happy path:
   ```bash
   ./setup.sh
   docker compose ps         # everything up / healthy
   ```
3. **Check the shell script.** If you touched `setup.sh`, run it through
   [ShellCheck](https://www.shellcheck.net/): `shellcheck setup.sh`.
4. **Never commit secrets.** `.env` is git-ignored — keep it that way. Only ever
   commit `.env.example` with placeholder values.

## Style

- Keep it simple. The whole point of this repo is that a tournament organizer can
  clone it and run one command. Prefer clarity over cleverness.
- Comment the *why*, especially in the compose file and nginx config.
- Match the existing tone in the docs — friendly and step-by-step.

## Reporting bugs

Open an issue with:

- What you ran and what happened.
- `docker compose ps` output.
- Relevant logs (`docker compose logs g5api`, etc.) — **redact secrets and keys**.
- Your OS / Docker version.

By contributing, you agree your work is licensed under the repo's
[MIT License](LICENSE).
