# Valoric — Hackathon Demo

> Supervised agents on the BEAM. Zero-setup. Real-time dashboard.

## Run

```bash
mix deps.get
mix phx.server
```

Open http://localhost:4000 — that's it.

## Demo Flow

1. **Dashboard** — 3 pre-seeded agents appear with real-time state
2. **Deploy** — create a new agent via the form → it appears in the fleet
3. **Process** — type a prompt → agent responds, tokens/cost update live
4. **Crash** — click "Boom" → agent dies, supervisor restarts, dashboard recovers

## Stack

| Layer | Tech |
|---|---|
| Runtime | Elixir 1.17 / OTP 27 / BEAM |
| Web | Phoenix 1.7 + LiveView |
| Database | SQLite (embedded, zero setup) |
| CSS | Tachyons (CDN, zero build) |
| JS | Alpine.js (CDN, zero build) |
| Process model | Supervisor + GenServer + Registry + PubSub |

## Architecture

```
ValoricDemo.Supervisor (:one_for_one)
├── Repo (SQLite)
├── PubSub
├── AgentRegistry (via Registry)
├── Endpoint (Phoenix)
└── AgentSupervisor (DynamicSupervisor)
    ├── Agent.<id> (GenServer, :transient)
    ├── Agent.<id> (GenServer, :transient)
    └── Agent.<id> (GenServer, :transient)
```

## Thesis

Your agents are running on a web server. They should be running on a supervision tree.

**This demo proves:** agents as supervised processes, real-time dashboard via PubSub, cost attribution, zero-config deployment.

**The full product adds:** multi-tenancy, Valoric Lisp → BEAM compiler, clustering, provider failover (Anthropic/OpenAI/Gemini), durable workflows.

## Verify

```bash
./verify.sh
```

## License

MIT
