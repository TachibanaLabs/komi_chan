# KomiChan

A bulletin-board (imageboard-style) web application built with Phoenix. Boards contain threads, and threads contain posts.

## Stack

- Elixir 1.18.4 / Erlang OTP 28.1
- Phoenix 1.8, LiveView, Ecto
- PostgreSQL
- Tailwind CSS v4, esbuild
- Deployed to Fly.io (single-region)

## Setup

```bash
mix setup      # install dependencies, create/migrate database, seed data
mix phx.server # start the dev server on http://localhost:4000
```

Requires PostgreSQL running locally (config in `config/dev.exs`).

## Data model

| Context | Schema | Description |
|---------|--------|-------------|
| Boards  | `Board`  | Top-level categories (e.g. /b/, /g/) |
| Threads | `Thread` | Discussions within a board, with a title |
| Posts   | `Post`   | Messages within a thread |

## Routes

| Route | Purpose |
|-------|---------|
| `/boards` | List boards |
| `/boards/:id` | View a board's threads |
| `/threads/:id` | View a thread's posts |
| `/posts` | List posts |

## QA

```bash
mix precommit # compile, format, credo, sobelow, tests with coverage, dialyzer, clone/smell checks
```

## Production

Environment variables: `DATABASE_URL`, `SECRET_KEY_BASE`, `PHX_HOST`, `PORT`, `POOL_SIZE`, `DNS_CLUSTER_QUERY`.

Build and deploy with `mix release` and the Fly.io CLI.