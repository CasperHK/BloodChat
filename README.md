# BloodChat

An open-source, self-hosted internal web chat application for teams and organizations, built with Blood (anomalyco/blood) and the BloodRail framework architecture.
Designed as a fast, single-binary monolith with explicit effect boundaries, zero-port loopback testing, and strict AI-agent guardrails—giving organizations full data sovereignty without heavyweight runtime dependencies.
Status: Experimental / Pre-Alpha. Built on Blood (v0.0.26+), which is currently pre-1.0 with unaudited crypto/TLS and evolving compiler checks. Deploy strictly on isolated internal networks behind a hardened reverse proxy and external SSO/OIDC provider.

## Core Features

* Single-Binary Deployment: Compiles into one self-contained executable with embedded migrations and static frontend assets.
* Channels & Direct Messaging: Public channels, private team rooms, threaded replies, and 1:1 direct messages.
* Real-Time Delivery: Low-latency message broadcasting via Server-Sent Events (SSE) / WebSockets with presence and typing indicators.
* Effect-Enforced Architecture: Pure message routing and permission checks isolated from database (sql.sqlite / pg), clock, and network I/O via Blood's needs { ... } capability system.
* Zero-Port Loopback Tests: Full integration test suite covering message delivery, channel ACLs, and history pagination using provide { ... } and sql.sqlite.Memory.
* AI-Agent Friendly: Co-located module contracts (@derive(http.Api), @derive(sql.Row)), deterministic CLI scaffolding, and machine-readable diagnostics (AGENTS.md).

## Architecture & Tech Stack


Layer	Technology	Role
Backend Runtime
	Blood (anomalyco/blood)	Core systems language with algebraic effects
Web Framework
	BloodRail	Convention-driven routing, typed contracts, CLI scaffolder
Database
	SQLite (default) / PostgreSQL	Single-node embedded storage or multi-node clustering
Real-Time Broker
	In-Memory Pub/Sub (needs { Broker })	Channel fan-out, presence heartbeats, typing events
Frontend UI
	Solid.js (or blood-web islands)	Lightweight, fine-grained reactive chat client
Edge / Security
	Reverse Proxy (Caddy / Nginx) + OIDC	TLS termination and enterprise SSO authentication

## Architecture & Tech Stack

## Project Layout
```
.
├── AGENTS.md                  # Architectural rules & agent feedback loop contracts
├── package.blood              # Blood manifest (http, sql, sql.sqlite, pg, std.Json)
├── src/
│   ├── main.blood             # Entrypoint, middleware wiring, router registration
│   ├── config/                # Typed environment & deployment configuration
│   ├── migrations/            # Ordered SQL schema migrations (users, channels, messages)
│   └── modules/
│       ├── auth/              # OIDC header verification & session context
│       ├── channels/          # Channel creation, membership, & ACL enforcement
│       ├── messages/          # Message persistence, threads, & cursor pagination
│       └── realtime/          # SSE/WebSocket stream handlers & pub/sub broker
├── web/                       # Reactive frontend client (Solid.js)
└── tools/                     # CLI utilities & seed scripts
```

## Quick Start


## Prerequisites

* Blood Toolchain (v0.0.26+):bash
	```
	curl -fsSL https://blood-lang.org/install.sh | sh
	export PATH="$HOME/.blood/bin:$PATH"
	```
* Reverse Proxy (Caddy or Nginx) for TLS termination in internal deployments.

## Local Development

bash
# 1. Clone the repository
```
git clone https://github.com/CasperHK/BloodChat.git
cd BloodChat
```

# 2. Verify compiler & type/effect contracts
```
blood check
```

# 3. Run zero-port loopback tests (in-memory SQLite + mock clocks)
```
blood test
```

# 4. Start the local server (defaults to SQLite on 127.0.0.1:8080)
```
blood run src/main.blood
```

## Configuration

All configuration is parsed into typed structs at startup (src/config/) with no hidden global lookups:

Variable	Default	Description
CHAT_BIND_ADDR
	127.0.0.1:8080	Internal listener address (keep behind reverse proxy)
CHAT_DB_DRIVER
	sqlite	Database backend (sqlite or postgres)
CHAT_DB_DSN
	./data/bloodchat.db	SQLite file path or PostgreSQL connection string
CHAT_AUTH_MODE
	proxy_header	proxy_header (Trusted SSO proxy) or dev_local
CHAT_TRUSTED_USER_HEADER
	X-Forwarded-User	Identity header injected by Authentik / Keycloak / Authelia

Configuration匯出到試算表

## Security & Deployment Guidelines

Because Blood's standard library crypto and TLS implementations are currently unaudited:
1. Never expose BloodChat directly to the public internet. Bind strictly to localhost (127.0.0.1) or a private VLAN interface.
2. Terminate TLS at the edge. Use Caddy, Nginx, or Traefik to handle HTTPS certificates.
3. Delegate Authentication. Use an external identity provider (e.g., Authentik, Keycloak, or Authelia) with forward-auth headers (X-Forwarded-User, X-Forwarded-Email) rather than storing local passwords in BloodChat.

## Roadmap

• [ ] Core Messaging: Channels, DMs, threaded replies, and Markdown rendering.
• [ ] Real-Time Stream: SSE / WebSocket event multiplexers with automatic client reconnection.
• [ ] File Attachments: Local disk and S3-compatible object storage drivers via needs { ObjectStore }.
• [ ] Full-Text Search: SQLite FTS5 / PostgreSQL tsvector message indexing.
• [ ] Webhooks & Bots: Outbound slash commands and inbound JSON webhooks for internal CI/CD alerts.

#3 License

MIT License. See LICENSE for details.
