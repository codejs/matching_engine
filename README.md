# Matching Engine

A stock exchange matching engine written in Rust, with a React/TypeScript web UI for monitoring and testing.

## Layout

```
backend/                 Cargo workspace (Rust)
  crates/engine/         core order book + matching logic (library)
  crates/server/         HTTP/WebSocket API (axum) on 127.0.0.1:8080
  package.json           pnpm script wrapper around cargo
frontend/                React + TypeScript UI (Vite) on localhost:5173
package.json             root pnpm scripts
pnpm-workspace.yaml
```

## Prerequisites

- Rust (stable, via rustup)
- Node.js + pnpm

## Commands (from the repo root)

| Command             | What it does                                      |
| ------------------- | ------------------------------------------------- |
| `pnpm install`      | install frontend dependencies                     |
| `pnpm dev`          | run backend (`cargo run`) and Vite dev server together |
| `pnpm dev:backend`  | backend only                                      |
| `pnpm dev:frontend` | frontend only                                     |
| `pnpm build`        | `cargo build --release` + frontend production build |
| `pnpm test`         | `cargo test --workspace` (+ frontend tests when added) |
| `pnpm lint`         | `cargo clippy -D warnings` + `oxlint`             |
| `pnpm archive`      | package the repo into `archives/` (see `scripts/archive.sh -h`) |

In dev, the Vite server proxies `/api/*` (HTTP and WebSocket) to the backend.
Override with `BACKEND_URL` (frontend) or `BIND_ADDR` (backend).

Cargo can also be used directly inside `backend/`, e.g. `cargo test -p engine`.
