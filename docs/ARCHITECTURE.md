# Architecture

## Overview

The Property Investment Decision Engine is a SaaS platform with two primary components:

1. **FastAPI Backend** — REST API serving property data, analysis, auth, and payments
2. **SwiftUI iOS App** — Native mobile client for investors

## System Design

```
┌─────────────┐     HTTPS/JSON     ┌──────────────┐     SQL      ┌────────────┐
│   iOS App   │ ◄──────────────► │  FastAPI API  │ ◄──────────► │ PostgreSQL │
└─────────────┘                    └──────────────┘              └────────────┘
                                          │
                                          ├──► Stripe (payments)
                                          ├──► S3 (photo storage)
                                          ├──► Postcodes.io (geo data)
                                          └──► ONS / Land Registry (market data)
```

## Backend Architecture

### Layers

| Layer | Path | Responsibility |
|-------|------|----------------|
| API | `app/api/` | HTTP routes, request/response handling |
| Schemas | `app/schemas/` | Pydantic v2 request/response models |
| Services | `app/services/` | Business logic orchestration |
| Analysis | `app/analysis/` | Scoring engine, yield calculations |
| Models | `app/models/` | SQLModel ORM definitions |
| DB | `app/db/` | Session management, connection pooling |
| Core | `app/core/` | Config, security, dependencies |

### Key Design Decisions

1. **SQLModel over raw SQLAlchemy** — Combines Pydantic validation with SQLAlchemy ORM, reducing boilerplate while maintaining type safety.

2. **Async throughout** — `asyncpg` + `async/await` for non-blocking database access. Critical for concurrent API requests.

3. **Immutable analysis snapshots** — Each analysis run creates a new `AnalysisSnapshot` record. Historical scores are never overwritten, enabling trend tracking.

4. **Background tasks over Celery** — FastAPI's built-in `BackgroundTasks` avoids the operational overhead of Redis + Celery for the current scale. Can migrate later if needed.

5. **JWT with refresh tokens** — Access tokens (30 min) for API calls, refresh tokens (7 days) for seamless re-authentication without storing sessions server-side.

## Database Schema (Phase 1)

```
users
├── id (UUID, PK)
├── email (unique)
├── hashed_password
├── subscription_tier (free/paid)
├── created_at
└── updated_at

properties
├── id (UUID, PK)
├── user_id (FK → users)
├── url (optional)
├── address_line (optional)
├── postcode
├── bedrooms
├── asking_price
├── status (enum)
├── created_at
└── updated_at

analysis_snapshots
├── id (UUID, PK)
├── property_id (FK → properties)
├── avg_rent_estimate
├── gross_yield
├── past_growth_5yr_proxy
├── future_projection_cagr
├── estimated_market_value_proxy
├── price_vs_estimate_pct
├── investment_score (0-100)
├── data_confidence (0-1)
├── explanation_breakdown (JSON)
└── created_at
```

## Authentication Flow

1. `POST /api/v1/auth/register` — Create account, return tokens
2. `POST /api/v1/auth/login` — Verify credentials, return tokens
3. `POST /api/v1/auth/refresh` — Exchange refresh token for new access token
4. All protected routes require `Authorization: Bearer <access_token>`

## Scoring Engine

See [SCORING.md](SCORING.md) for the full scoring methodology.

## Deployment

### Development
- Docker Compose: API + PostgreSQL
- Hot-reload via mounted volumes

### Production (Future)
- Container orchestration (ECS or Kubernetes)
- Managed PostgreSQL (RDS)
- CloudFront CDN for static assets
- S3 for photo storage
