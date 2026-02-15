# Build Phases

## Phase 0 — Architecture & Setup
- [x] Monorepo initialized
- [x] Docker Compose (api + postgres)
- [x] Health endpoint (`GET /health`)
- [x] Environment config system (pydantic-settings)
- [x] Base README.md
- [x] ARCHITECTURE.md
- [x] PHASES.md checklist
- [x] .gitignore
- [x] Health endpoint test

**Verification:** `docker compose up --build` + `curl localhost:8000/health`

---

## Phase 1 — Core MVP (Single User + Analysis Engine)
- [x] User model + auth (register/login/refresh)
- [x] Property model + CRUD endpoints
- [x] Status enum (Watching → Completed)
- [x] Analysis snapshot model
- [x] Scoring engine (yield, discount, growth, confidence)
- [x] Free-tier enforcement (3 properties, 3-week retention)
- [x] Unit tests for scoring logic (19 tests)
- [x] API tests for property CRUD (10 tests)
- [x] Free-tier enforcement tests (3 tests)
- [x] Auth endpoint tests (6 tests)
- [x] iOS: Auth screens
- [x] iOS: Property list + detail
- [x] iOS: Add property screen
- [x] iOS: Score breakdown card
- [x] iOS: Status filtering
- [x] SCORING.md documentation
- [x] Postcode validation service (Postcodes.io)

**Verification:** All tests pass, scoring is explainable, free-tier limits enforced.

---

## Phase 2 — Subscription & Entitlements
- [x] Stripe integration (checkout sessions, customer portal)
- [x] Webhook validation (signature verification)
- [x] Entitlement middleware (`require_paid` dependency)
- [x] Subscription states (active/cancelled/grace via webhook events)
- [x] CSV export endpoint (paid-only)
- [x] iOS: Paywall screen with feature list
- [x] iOS: Upgrade prompts in settings
- [x] iOS: Manage subscription link
- [x] 7 subscription/entitlement tests

**Verification:** Stripe test events pass, full subscription lifecycle works.

---

## Phase 3 — Collaboration Layer
- [x] Group model + create/get endpoints
- [x] Membership model + roles (owner/member)
- [x] Invite by email endpoint
- [x] Rating system (1-10 + notes, upsert)
- [x] Alignment score (variance-based, aligned if var <= 2.0)
- [x] Photo upload endpoint (S3 placeholder, file type validation)
- [x] Minimal audit log (status changes, ratings, photo uploads)
- [x] Access control (group members can rate shared properties)
- [x] iOS: Invite partner view
- [x] iOS: Rating view with 1-10 selector
- [x] iOS: Alignment indicator component
- [x] iOS: Photo gallery view
- [x] 13 collaboration tests (59 total, all passing)

**Verification:** Multi-user access works, photos upload, alignment scores compute.

---

## Phase 4 — Intelligence Enhancements
- [x] Area price-per-bedroom heuristic
- [x] Comparable proxy logic (area stats from stored properties)
- [x] Over/under visual indicator (price position endpoint)
- [x] Manual price change tracking (auto-recorded on update)
- [x] Price history endpoint
- [x] Area intelligence endpoint (count, avg, min, max, ppb)
- [x] 6 intelligence tests (65 total, all passing)
- [ ] Optional licensed risk index (future)
- [ ] Optional widgets (future)

**Verification:** Enhanced scoring is accurate and explainable.
