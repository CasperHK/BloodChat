# Agent Engineering Contract (BloodChat)

This document sets mandatory rules for AI coding agents working on this repository. All code must compile cleanly and pass automated verification before any task is marked complete.

## 1. Core Architectural Guardrails

• Explicit Effects Only: Declare all I/O, storage, clock, and broadcast capabilities explicitly in function signatures using needs { ... }. Never hide side effects inside pure domain functions.
• No Hidden Globals: Do not use global mutable state, string-keyed service locators, or runtime reflection. Pass typed configuration structs explicitly from src/config/.
• Co-Located Modules: Keep every feature vertical inside src/modules/<feature>/ using four standard files:
	• model.blood: Data structures, validation rules, and serialization macros.
	• service.blood: Pure business logic and effect-annotated workflows.
	• routes.blood: Request/response schemas and HTTP/SSE endpoint definitions.
	• test.blood: Zero-port loopback integration and property tests.
• Explicit Registration: Register all new routes and database migrations manually in src/main.blood and src/migrations/. Do not rely on directory auto-scanning.

## 2. Security & Deployment Boundaries

• No Native Crypto/TLS: Blood is pre-1.0 with unaudited cryptographic primitives. Never implement custom password hashing, JWT signing, or direct TLS listeners in Blood code.
• Proxy-Delegated Identity: Trust identity headers (such as X-Forwarded-User) only when CHAT_AUTH_MODE is set to proxy_header and the server is bound to a loopback or private interface.
• Strict Input Validation: Validate all message lengths, channel slugs, and cursor pagination parameters at the route boundary before invoking service functions.

## 3. Real-Time & Storage Conventions

• Pub/Sub Abstraction: Route all live message broadcasts, presence updates, and typing events through an explicit Broker effect capability so tests can swap in a deterministic mock broker.
• Dual-Backend SQL: Write standard SQL migrations compatible with both SQLite (default single-node) and PostgreSQL. Avoid vendor-specific SQL extensions unless isolated behind a driver adapter.
• Cursor Pagination: Use opaque timestamp or monotonic ID cursors for chat history queries rather than OFFSET pagination.

## 4. Mandatory Verification Loop

Before finishing any code modification, execute these commands in order and resolve all errors or warnings:
1. Type & Effect Check:bash
```
blood check
```

2. Zero-Port Loopback Tests:bash
```
blood test
```

3. Test Isolation Rule: Every new endpoint or permission rule must include a loopback test in test.blood using in-memory database fixtures and injected provide { ... } handlers. Never bind real TCP ports during automated tests.

## 5. Code Style & Naming

• Files & Directories: snake_case (e.g., message_service.blood).
• Types & Effects: PascalCase (e.g., ChannelMember, MessageBroker).
• Functions & Variables: snake_case (e.g., post_message, verify_acl).
• Error Envelopes: Return structured, typed error variants mapped to consistent HTTP status codes rather than raw strings.
