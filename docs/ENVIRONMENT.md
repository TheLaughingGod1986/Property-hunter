# Environment Setup

## Prerequisites

- Docker & Docker Compose v2
- Python 3.12+ (for local development)
- Xcode 15+ (for iOS development)

## Backend Setup

### Docker (Recommended)

```bash
cd backend
cp .env.example .env
docker compose up --build
```

This starts:
- **API** on `http://localhost:8000`
- **PostgreSQL** on `localhost:5432`

### Local Development

```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env to point DATABASE_URL to your local postgres
uvicorn app.main:app --reload
```

### Running Tests

```bash
cd backend
pytest -v
```

## Environment Variables

See `.env.example` for all available configuration options.

| Variable | Required | Description |
|----------|----------|-------------|
| `DATABASE_URL` | Yes | PostgreSQL connection string |
| `SECRET_KEY` | Yes | JWT signing key (change in prod!) |
| `STRIPE_SECRET_KEY` | Phase 2 | Stripe API key |
| `STRIPE_WEBHOOK_SECRET` | Phase 2 | Stripe webhook signing secret |
| `S3_BUCKET` | Phase 3 | S3 bucket for photo uploads |

## iOS Setup

Open `ios/PropertyEngineApp.xcodeproj` in Xcode 15+.

Configure the API base URL in the networking layer before building.
