# devcontainer-templates

Ready-to-use devcontainer stacks for a specific workflow: you're on a
machine you don't code on often (little disk space, no native toolchain
installed), you need to clone a repo, ship a quick fix or feature, test it,
commit it, and clean up afterwards without leaving junk behind. Works the
same on Linux and on Windows.

## Philosophy

- **Copy, don't reference.** Each folder under `stacks/` is a complete,
  working `.devcontainer/` you copy into a project as-is. No templating
  engine, no required flags — copy it, open the project, it runs.
- **Ready-to-use, not custom-made.** Defaults are baked in (app folder names
  like `frontend`/`backend`, a db named `app`, etc.). If your project's
  layout differs, edit the two or three lines that reference it directly —
  that's the intended way to extend a stack, not a script with flags.
- **Cleanup travels with the project.** Every stack includes its own
  `devcontainer-clean.sh` inside `.devcontainer/`. Once it's copied into a
  project, that project can be cleaned up on any machine with just
  `git clone` + Docker — no need to have this repo around too.

## Stacks available

| Folder | Stack | Services |
|---|---|---|
| `node-monorepo-postgres-redis-mailhog` | Node/TypeScript monorepo (e.g. Nest + Nuxt/Vue) | Postgres, Redis, Mailhog |
| `go-postgres-redis` | Go service/API/bot | Postgres, Redis |
| `rust-postgres` | Rust service (e.g. a self-hosted server) | Postgres |
| `react-frontend-only` | React (or Vite/CRA/Next) frontend, no backend | none |

All four were built from and tested against real Docker Desktop runs
(image builds, `docker compose up`, healthchecks, cross-service
connectivity). See the "Roadmap" section for stacks not covered yet.

## Using a stack

Copy the profile into your project:

```bash
cp -r stacks/node-monorepo-postgres-redis-mailhog /path/to/your-project/.devcontainer
```

Then, inside `your-project/.devcontainer/`:

1. If your app folders aren't named `frontend`/`backend` (or your project
   is a single app, not a two-app monorepo), adjust the folder names in
   `docker-compose.yml` and `post-create.sh` — a couple of lines.
2. If the project depends on a private registry (e.g. a `GITHUB_PAT` for
   GitHub Packages), set it as a persistent **user** environment variable on
   the machine, not in a file in the repo:

   - Windows (PowerShell): `setx GITHUB_PAT "value"` — restart the terminal
     / VS Code afterwards so new processes pick it up.
   - Linux/macOS: add `export GITHUB_PAT="value"` to `~/.bashrc` /
     `~/.zshrc` (or your shell's profile) and open a new shell.
3. Rename `"name"` in `devcontainer.json` if you want.
4. Open the project in VS Code → "Dev Containers: Reopen in Container".

From here on, this is entirely self-contained: cloning the project repo
alone (without this templates repo) is enough to spin the environment back
up on any machine.

## Cleaning up

Once you're done (fix tested and committed), from the host, after closing
the devcontainer:

```bash
./.devcontainer/devcontainer-clean.sh
```

This stops the project's containers and drops its named volumes (installed
dependencies, DB data, build caches). It optionally removes the built
workspace image too. It only touches this one project.

To reclaim disk across every project on the machine at once (more
aggressive — stops/removes anything unused, not just this project):

```bash
docker system prune -af --volumes
```

## Adding a new stack profile

1. Copy an existing folder under `stacks/` as a starting point.
2. Adjust the `Dockerfile` (base image, extra CLI tools).
3. Adjust `docker-compose.yml` (which infra services this stack actually
   needs — don't include a DB/cache/queue it doesn't use).
4. Adjust `post-create.sh` (dependency install command for that language).
5. Copy `devcontainer-clean.sh` as-is — it's already generic (it just
   `cd`s to its own directory and runs `docker compose down`).

### Roadmap

Based on your GitHub activity (Go services/bots, Rust CLIs/servers, a mix of
React/Expo and Vue frontends), stacks worth adding when actually needed:

- **React Native / Expo** — not covered yet. Editing/linting/testing works
  fine in a devcontainer, but running the app on a physical device or
  simulator via Expo Go needs the Metro bundler's port reachable from that
  device, which is more fiddly to generalize than a web or API stack. Worth
  building against a real project rather than guessing upfront.
- **Rust or Go CLI-only** (no DB/cache) — for tools like a standalone CLI,
  a plain language devcontainer without `postgres`/`redis` services might be
  enough; can reuse `rust-postgres`/`go-postgres-redis` minus the DB service.

## Notes

- **Running multiple devcontainers at once**: each stack maps fixed host
  ports (e.g. `5433` for Postgres, `6379` for Redis). If two projects'
  containers run at the same time, the second one to start will fail with
  "port is already allocated". Either stop the other project's containers
  first, or change the host-side port numbers in that project's
  `docker-compose.yml`.
- **Windows: Docker Desktop isn't always running.** If `docker` commands
  fail with a pipe/connection error, Docker Desktop itself needs to be
  started first (Start Menu, or
  `Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"` in
  PowerShell) and given ~30-60s to come up.
- **Windows: Git Bash path conversion.** Absolute container paths starting
  with `/` passed to `docker compose exec` from Git Bash can get rewritten
  into a Windows path (e.g. `C:/Program Files/Git/workspaces/...`). If that
  happens, prefix the command with `MSYS_NO_PATHCONV=1`.
