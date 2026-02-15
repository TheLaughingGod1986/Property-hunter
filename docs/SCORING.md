# Scoring Model

## Overview

The Property Investment Decision Engine produces an **Investment Score (0–100)** for each property, along with a **Data Confidence indicator (0.0–1.0)** and an **explanation breakdown**.

All scoring is transparent and explainable. No black-box models.

## Weighted Components

| Component | Weight | Description |
|-----------|--------|-------------|
| Gross Yield | 30% | Annual rent / asking price |
| Price vs Area Estimate | 30% | Discount or premium vs estimated market value |
| Historical Growth | 20% | 5-year area price growth proxy |
| Data Confidence | 20% | Quality and completeness of input data |

**Total: 100%**

## Component Scoring

### 1. Gross Yield (30%)

```
gross_yield = (avg_rent_estimate * 12) / asking_price * 100
```

Scoring bands:
- ≥ 8% → 100 points
- 6–8% → 70–100 (linear interpolation)
- 4–6% → 40–70
- 2–4% → 10–40
- < 2% → 0–10

### 2. Price vs Area Estimate (30%)

```
price_vs_estimate_pct = (asking_price - estimated_market_value) / estimated_market_value * 100
```

- ≥ 15% below estimate → 100 points (strong discount)
- 5–15% below → 60–100
- At estimate (±5%) → 40–60
- 5–15% above → 10–40
- ≥ 15% above → 0–10

### 3. Historical Growth (20%)

Uses 5-year CAGR from area price data.

- ≥ 5% CAGR → 100 points
- 3–5% → 60–100
- 1–3% → 30–60
- 0–1% → 10–30
- Negative → 0–10

### 4. Data Confidence (20%)

Confidence is calculated based on data completeness:

| Data Point | Available | Weight |
|------------|-----------|--------|
| Rent estimate | Yes/No | 0.30 |
| Area market value | Yes/No | 0.25 |
| Historical growth data | Yes/No | 0.25 |
| Postcode validated | Yes/No | 0.10 |
| Bedrooms specified | Yes/No | 0.10 |

Confidence score (0.0–1.0) is converted to 0–100 for the component score.

## Final Score Calculation

```
investment_score = (
    yield_score * 0.30 +
    discount_score * 0.30 +
    growth_score * 0.20 +
    confidence_score * 0.20
)
```

## Future Projection

Future value projections use a **conservative capped CAGR**:
- Maximum projection CAGR: 5%
- Default assumption: 3% if no data available
- Projections are clearly labelled as estimates

```
future_value_5yr = asking_price * (1 + cagr) ^ 5
```

## Assumptions & Limitations

1. Rent estimates may be user-provided or area averages — accuracy varies.
2. Area estimates use public data proxies, not comparable sales.
3. Historical growth is area-level, not property-specific.
4. Score is a decision-support tool, not financial advice.
5. All projections are conservative by design.

## Explanation Breakdown

Every score includes a JSON breakdown:

```json
{
  "yield": {"score": 72, "weight": 0.30, "detail": "Gross yield 6.2%"},
  "discount": {"score": 85, "weight": 0.30, "detail": "12% below area estimate"},
  "growth": {"score": 60, "weight": 0.20, "detail": "3.1% 5yr CAGR"},
  "confidence": {"score": 80, "weight": 0.20, "detail": "4/5 data points available"}
}
```
