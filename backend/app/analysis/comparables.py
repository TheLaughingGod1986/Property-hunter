"""Comparable proxy logic and area intelligence.

Provides area-level heuristics using stored property data and public datasets.
No scraping — all data is user-entered or from licensed APIs.
"""

from decimal import Decimal
from typing import Optional

from sqlalchemy.ext.asyncio import AsyncSession
from sqlmodel import func, select

from app.models.property import Property


async def get_area_price_per_bedroom(
    postcode_prefix: str,
    session: AsyncSession,
) -> Optional[Decimal]:
    """Calculate average price-per-bedroom for properties in the same postcode area.

    Uses the first part of the postcode (e.g. "SW1A" from "SW1A 1AA") to find
    comparable properties in the database.
    """
    result = await session.execute(
        select(
            func.avg(Property.asking_price / Property.bedrooms)
        ).where(
            Property.postcode.startswith(postcode_prefix),
            Property.bedrooms > 0,
        )
    )
    avg = result.scalar_one_or_none()
    if avg is not None:
        return Decimal(str(round(float(avg), 2)))
    return None


async def get_area_stats(
    postcode_prefix: str,
    session: AsyncSession,
) -> dict:
    """Get area-level statistics from stored properties."""
    count_result = await session.execute(
        select(func.count()).select_from(Property).where(
            Property.postcode.startswith(postcode_prefix),
        )
    )
    count = count_result.scalar_one()

    avg_price_result = await session.execute(
        select(func.avg(Property.asking_price)).where(
            Property.postcode.startswith(postcode_prefix),
        )
    )
    avg_price = avg_price_result.scalar_one_or_none()

    min_price_result = await session.execute(
        select(func.min(Property.asking_price)).where(
            Property.postcode.startswith(postcode_prefix),
        )
    )
    min_price = min_price_result.scalar_one_or_none()

    max_price_result = await session.execute(
        select(func.max(Property.asking_price)).where(
            Property.postcode.startswith(postcode_prefix),
        )
    )
    max_price = max_price_result.scalar_one_or_none()

    return {
        "postcode_prefix": postcode_prefix,
        "property_count": count,
        "avg_price": str(round(float(avg_price), 2)) if avg_price else None,
        "min_price": str(round(float(min_price), 2)) if min_price else None,
        "max_price": str(round(float(max_price), 2)) if max_price else None,
    }


def compute_price_position(
    asking_price: Decimal,
    area_avg_price: Optional[Decimal],
) -> Optional[str]:
    """Determine if a property is over or under the area average.

    Returns: "under", "at", or "over" with a percentage.
    """
    if area_avg_price is None or area_avg_price == 0:
        return None

    diff_pct = (float(asking_price) - float(area_avg_price)) / float(area_avg_price) * 100

    if diff_pct < -5:
        return f"under ({abs(diff_pct):.0f}% below average)"
    elif diff_pct > 5:
        return f"over ({diff_pct:.0f}% above average)"
    else:
        return f"at average (within 5%)"
