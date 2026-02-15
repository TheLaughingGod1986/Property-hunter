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
- [ ] Group model
- [ ] Membership model + roles
- [ ] Rating system (1-10 + notes)
- [ ] Alignment score (variance calculation)
- [ ] Photo upload (S3)
- [ ] Minimal audit log
- [ ] iOS: Invite partner
- [ ] iOS: Shared dashboard
- [ ] iOS: Ratings + photos
- [ ] Access control tests

**Verification:** Multi-user access works, photos upload, alignment scores compute.

---

## Phase 4 — Intelligence Enhancements
- [ ] Area price-per-bedroom heuristic
- [ ] Comparable proxy logic
- [ ] Over/under visual indicator
- [ ] Manual price change tracking
- [ ] Optional licensed risk index
- [ ] Optional widgets

**Verification:** Enhanced scoring is accurate and explainable.
