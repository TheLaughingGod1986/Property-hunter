"""Investment scoring engine.

Weighted scoring model:
- 30% Gross Yield
- 30% Price vs Area Estimate (discount)
- 20% Historical Growth (5yr CAGR)
- 20% Data Confidence

All formulas documented in /docs/SCORING.md
"""

from dataclasses import dataclass
from decimal import Decimal
from typing import Optional


@dataclass
class AnalysisInput:
    asking_price: Decimal
    monthly_rent: Optional[Decimal] = None
    estimated_market_value: Optional[Decimal] = None
    past_growth_5yr_pct: Optional[Decimal] = None
    postcode_validated: bool = False
    bedrooms: Optional[int] = None


@dataclass
class ScoreComponent:
    score: float
    weight: float
    detail: str


@dataclass
class AnalysisResult:
    avg_rent_estimate: Optional[Decimal]
    gross_yield: Optional[Decimal]
    past_growth_5yr_proxy: Optional[Decimal]
    future_projection_cagr: Optional[Decimal]
    estimated_market_value_proxy: Optional[Decimal]
    price_vs_estimate_pct: Optional[Decimal]
    investment_score: Decimal
    data_confidence: Decimal
    explanation_breakdown: dict


# --- Component scorers ---

def _interpolate(value: float, low: float, high: float, score_low: float, score_high: float) -> float:
    """Linear interpolation between two score bands."""
    if value <= low:
        return score_low
    if value >= high:
        return score_high
    ratio = (value - low) / (high - low)
    return score_low + ratio * (score_high - score_low)


def score_yield(gross_yield_pct: float) -> ScoreComponent:
    """Score gross yield on a 0-100 scale."""
    if gross_yield_pct >= 8:
        score = 100.0
    elif gross_yield_pct >= 6:
        score = _interpolate(gross_yield_pct, 6, 8, 70, 100)
    elif gross_yield_pct >= 4:
        score = _interpolate(gross_yield_pct, 4, 6, 40, 70)
    elif gross_yield_pct >= 2:
        score = _interpolate(gross_yield_pct, 2, 4, 10, 40)
    else:
        score = _interpolate(gross_yield_pct, 0, 2, 0, 10)

    return ScoreComponent(
        score=round(score, 1),
        weight=0.30,
        detail=f"Gross yield {gross_yield_pct:.1f}%",
    )


def score_discount(price_vs_estimate_pct: float) -> ScoreComponent:
    """Score price positioning vs area estimate. Negative = discount (good)."""
    # Invert: -15% means 15% below estimate = good
    discount = -price_vs_estimate_pct

    if discount >= 15:
        score = 100.0
    elif discount >= 5:
        score = _interpolate(discount, 5, 15, 60, 100)
    elif discount >= -5:
        score = _interpolate(discount, -5, 5, 40, 60)
    elif discount >= -15:
        score = _interpolate(discount, -15, -5, 10, 40)
    else:
        score = _interpolate(discount, -30, -15, 0, 10)

    return ScoreComponent(
        score=round(score, 1),
        weight=0.30,
        detail=f"{abs(price_vs_estimate_pct):.0f}% {'below' if price_vs_estimate_pct < 0 else 'above'} area estimate",
    )


def score_growth(cagr_pct: float) -> ScoreComponent:
    """Score 5-year historical area growth."""
    if cagr_pct >= 5:
        score = 100.0
    elif cagr_pct >= 3:
        score = _interpolate(cagr_pct, 3, 5, 60, 100)
    elif cagr_pct >= 1:
        score = _interpolate(cagr_pct, 1, 3, 30, 60)
    elif cagr_pct >= 0:
        score = _interpolate(cagr_pct, 0, 1, 10, 30)
    else:
        score = _interpolate(cagr_pct, -5, 0, 0, 10)

    return ScoreComponent(
        score=round(score, 1),
        weight=0.20,
        detail=f"{cagr_pct:.1f}% 5yr CAGR",
    )


def compute_confidence(inp: AnalysisInput) -> float:
    """Compute data confidence score 0.0-1.0 based on data completeness."""
    confidence = 0.0
    if inp.monthly_rent is not None:
        confidence += 0.30
    if inp.estimated_market_value is not None:
        confidence += 0.25
    if inp.past_growth_5yr_pct is not None:
        confidence += 0.25
    if inp.postcode_validated:
        confidence += 0.10
    if inp.bedrooms is not None and inp.bedrooms > 0:
        confidence += 0.10
    return round(confidence, 2)


def analyse(inp: AnalysisInput) -> AnalysisResult:
    """Run full analysis and produce an investment score."""
    confidence = compute_confidence(inp)
    asking = float(inp.asking_price)

    # --- Yield ---
    gross_yield_pct = None
    yield_component = None
    avg_rent = None
    if inp.monthly_rent is not None and asking > 0:
        avg_rent = inp.monthly_rent
        gross_yield_pct = (float(avg_rent) * 12) / asking * 100
        yield_component = score_yield(gross_yield_pct)
    else:
        yield_component = ScoreComponent(score=0, weight=0.30, detail="No rent data")

    # --- Discount ---
    price_vs_estimate = None
    discount_component = None
    estimated_value = inp.estimated_market_value
    if estimated_value is not None and float(estimated_value) > 0:
        price_vs_estimate = (asking - float(estimated_value)) / float(estimated_value) * 100
        discount_component = score_discount(price_vs_estimate)
    else:
        discount_component = ScoreComponent(score=0, weight=0.30, detail="No area estimate")

    # --- Growth ---
    growth_component = None
    past_growth = inp.past_growth_5yr_pct
    if past_growth is not None:
        growth_component = score_growth(float(past_growth))
    else:
        growth_component = ScoreComponent(score=0, weight=0.20, detail="No growth data")

    # --- Confidence component ---
    confidence_component = ScoreComponent(
        score=round(confidence * 100, 1),
        weight=0.20,
        detail=f"Data confidence {confidence:.0%}",
    )

    # --- Weighted total ---
    investment_score = (
        yield_component.score * yield_component.weight
        + discount_component.score * discount_component.weight
        + growth_component.score * growth_component.weight
        + confidence_component.score * confidence_component.weight
    )

    # --- Future projection (conservative) ---
    default_cagr = Decimal("0.03")
    max_cagr = Decimal("0.05")
    if past_growth is not None:
        future_cagr = min(Decimal(str(past_growth)) / 100, max_cagr)
        future_cagr = max(future_cagr, Decimal("0"))
    else:
        future_cagr = default_cagr

    breakdown = {
        "yield": {"score": yield_component.score, "weight": yield_component.weight, "detail": yield_component.detail},
        "discount": {"score": discount_component.score, "weight": discount_component.weight, "detail": discount_component.detail},
        "growth": {"score": growth_component.score, "weight": growth_component.weight, "detail": growth_component.detail},
        "confidence": {"score": confidence_component.score, "weight": confidence_component.weight, "detail": confidence_component.detail},
    }

    return AnalysisResult(
        avg_rent_estimate=avg_rent,
        gross_yield=Decimal(str(round(gross_yield_pct, 2))) if gross_yield_pct is not None else None,
        past_growth_5yr_proxy=past_growth,
        future_projection_cagr=future_cagr,
        estimated_market_value_proxy=estimated_value,
        price_vs_estimate_pct=Decimal(str(round(price_vs_estimate, 2))) if price_vs_estimate is not None else None,
        investment_score=Decimal(str(round(investment_score, 2))),
        data_confidence=Decimal(str(confidence)),
        explanation_breakdown=breakdown,
    )
