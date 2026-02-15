# Property Investment Decision Engine

A subscription-based SaaS platform for property investors to analyse, score, compare, and collaborate on UK property deals.

**This is an investment decision platform — not a scraping tool.** All property data is entered manually or sourced from licensed/public APIs.

## Architecture

- **Backend:** Python 3.12+ / FastAPI / PostgreSQL
- **iOS:** SwiftUI / async-await / SwiftData
- **Auth:** JWT (access + refresh tokens)
- **Payments:** Stripe subscriptions
- **Storage:** S3-compatible (photos)

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for full details.

## Quick Start

### Prerequisites

- Docker & Docker Compose
- Python 3.12+ (for local development)

### Run with Docker

```bash
cd backend
cp .env.example .env
docker compose up --build
```

### Verify

```bash
curl http://localhost:8000/health
# {"status":"healthy","version":"0.1.0"}
```

### Run Tests

```bash
cd backend
pip install -r requirements.txt
pytest
```

### API Docs

Once running: [http://localhost:8000/docs](http://localhost:8000/docs)

## Project Structure

```
property-investment-engine/
├── backend/          # FastAPI backend
│   ├── app/          # Application code
│   ├── alembic/      # Database migrations
│   ├── tests/        # Test suite
│   └── docker-compose.yml
├── ios/              # SwiftUI iOS app
├── docs/             # Architecture & design docs
└── README.md
```

## Data Sources (No Scraping)

- **Postcodes.io** — postcode normalization & geo data
- **UK Land Registry** — house price index
- **ONS** — rent statistics
- **User input** — manual property data entry

## Build Phases

See [docs/PHASES.md](docs/PHASES.md) for the full delivery roadmap.

## License

Proprietary. All rights reserved.
