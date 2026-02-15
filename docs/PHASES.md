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
- [ ] User model + auth (register/login/refresh)
- [ ] Property model + CRUD endpoints
- [ ] Status enum (Watching → Completed)
- [ ] Analysis snapshot model
- [ ] Scoring engine (yield, discount, growth, confidence)
- [ ] Free-tier enforcement (3 properties, 3-week retention)
- [ ] Unit tests for scoring logic
- [ ] API tests for property CRUD
- [ ] Free-tier enforcement tests
- [ ] iOS: Auth screens
- [ ] iOS: Property list + detail
- [ ] iOS: Add property screen
- [ ] iOS: Score breakdown card
- [ ] iOS: Status filtering
- [ ] SCORING.md documentation

**Verification:** All tests pass, scoring is explainable, free-tier limits enforced.

---

## Phase 2 — Subscription & Entitlements
- [ ] Stripe integration
- [ ] Webhook validation
- [ ] Entitlement middleware
- [ ] Subscription states (active/cancelled/grace)
- [ ] iOS: Paywall screen
- [ ] iOS: Upgrade prompts
- [ ] iOS: Manage subscription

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
