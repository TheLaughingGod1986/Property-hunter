"""Analysis service — orchestrates scoring for a property."""

from decimal import Decimal
from typing import Optional

from sqlalchemy.ext.asyncio import AsyncSession

from app.analysis.scoring import AnalysisInput, AnalysisResult, analyse
from app.models.property import AnalysisSnapshot, Property
from app.services.postcode import validate_postcode


async def run_analysis(
    prop: Property,
    session: AsyncSession,
    monthly_rent_override: Optional[Decimal] = None,
    estimated_value_override: Optional[Decimal] = None,
) -> AnalysisSnapshot:
    """Run investment analysis on a property and persist an immutable snapshot."""
    # Validate postcode
    postcode_info = await validate_postcode(prop.postcode)

    # Build analysis input
    inp = AnalysisInput(
        asking_price=prop.asking_price,
        monthly_rent=monthly_rent_override,
        estimated_market_value=estimated_value_override,
        past_growth_5yr_pct=None,  # Future: fetch from ONS / Land Registry
        postcode_validated=postcode_info.valid,
        bedrooms=prop.bedrooms,
    )

    result: AnalysisResult = analyse(inp)

    snapshot = AnalysisSnapshot(
        property_id=prop.id,
        avg_rent_estimate=result.avg_rent_estimate,
        gross_yield=result.gross_yield,
        past_growth_5yr_proxy=result.past_growth_5yr_proxy,
        future_projection_cagr=result.future_projection_cagr,
        estimated_market_value_proxy=result.estimated_market_value_proxy,
        price_vs_estimate_pct=result.price_vs_estimate_pct,
        investment_score=result.investment_score,
        data_confidence=result.data_confidence,
        explanation_breakdown=result.explanation_breakdown,
    )
    session.add(snapshot)
    await session.commit()
    await session.refresh(snapshot)
    return snapshot
