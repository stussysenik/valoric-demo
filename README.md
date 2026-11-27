# valoric-demo

Phoenix LiveView agents die on cue and return under a supervisor.

**Reviewed 2026-11-27** · 2026-08-18 → 2026-08-18 · 1 commit

- **What it is** — One-commit hackathon app: SQLite, PubSub, Registry, and a dynamic agent supervisor
- **Focus** — Shows process-level recovery instead of describing fault tolerance
- **Learning outcome** — Deploy an agent, send a prompt, watch cost update, then crash and recover it
- **Innovation** — The Boom button makes supervisor restart visible in the live dashboard
- **Build** — one-day build, 1 commit

## Screenshots / evidence

`./verify.sh`, run 2026-11-27 (excerpt):

```
🔧 Valoric Hackathon Demo — Verify
===================================
→ Compiling...
→ Running tests...
There are no tests to run
✅ All green. Hackathon-ready.
```

## Run

```bash
mix deps.get
mix phx.server
./verify.sh
```
